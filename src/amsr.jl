is_numeric_vector(x) = isa(x, AbstractVector) &&
                       (eltype(x) <: Union{Missing,Real})

function average_amsr_passes(pass1, pass2)
    n = 0
    s = 0.0
    if !ismissing(pass1) && isfinite(pass1)
        s += float(pass1)
        n += 1
    end
    if !ismissing(pass2) && isfinite(pass2)
        s += float(pass2)
        n += 1
    end
    return n == 0 ? missing : s / n
end


#println(amsr_latest("daily"))
#println(amsr_latest("3day"))
#println(amsr_latest("weekly"))
#println(amsr_latest("monthly"))
function amsr_latest(type="3day", server="https://data.remss.com/amsr2/ocean/L3/v08.2")
    permitted = ["daily", "3day", "weekly", "monthly"]
    type in permitted || error("type=\"type\" not permitted; use one of: $permitted")
    url = ifelse(type in ["daily", "3day"], "$server/$type/$(year(today()))", "$server/$type/")
    buf = IOBuffer()
    Downloads.download(url, buf; headers=["User-Agent" => "Mozzilla/5.0"])
    html = String(take!(buf))
    files = unique(m.match for m in eachmatch(r"[\w.-]+\.nc", html))
    if type == "monthly"
        m = match(r"\d{4}-\d{2}", files[end])
    else
        m = match(r"\d{4}-\d{2}-\d{2}", files[end])
    end
    return String(m.match)
end



"""
    read_amsr(filename::String, field::String="SST"; debug=0)

Reads a measurement stream from an AMSR file.

This returns a value of the [`Amsr`](@ref) type, with `metadata` containing the
`filename` along with vectors holding the `longitude` and `latitude` of the
grid and `data` holding a matrix of the data element with the indicated `name`.
Using `name="?"` sidesteps this process, instead returning a vector of strings
that may be given as `name` values.

For examples, see the documentation for [`plot_amsr`](@ref).

# Arguments

- `filename`: a String indicating the location of the local file.
- `field`: a String used to identify the data field to be extracted. If
  `field="?"` then `read_amsr` returns a vector of strings containing extractable
  data. Otherwise, if `field` names one of those items, then `read_amsr` returns
  that dataset.

# Keywords

$DEBUG_TEMPLATE
"""
function read_amsr(filename::String, field::String="SST"; debug=0)
    filename = expanduser(filename)
    oad(debug, "read_amsr() BEGIN")
    NCDataset(filename, "r") do nc
        oad(debug, " about to read SST")
        if field == "?"
            return sort(collect(keys(nc)))
        end
        if !haskey(nc, field)
            error("There is no field '$field' in file. The possibilities are $(sort(collect(keys(nc))))")
        end
        oad(debug, " setting up metadata")
        metadata = Dict()
        metadata["filename"] = filename
        metadata["longitude"] = Float64.(vec(nc["lon"][:]))
        metadata["latitude"] = Float64.(vec(nc["lat"][:]))
        metadata["field"] = field
        for a in ("sensor", "processing_level", "time_coverage_start", "time_coverage_end")
            metadata[a] = get(nc.attrib, a, missing)
        end
        oad(debug, " setting up data for field=\"$field\"")
        tmp = nc[field]
        oad(debug, " size of nc[field]: $(size(tmp))")
        if ndims(tmp) == 2
            arr = permutedims(Float64.(coalesce.(tmp, NaN)))
        elseif ndims(tmp) == 3
            if size(tmp, 3) != 2
                error("The third dimension of a \"daily\" file must be 2, but it is $(size(tmp,3))")
            end
            oad(debug, " averaging ascending and descending passes")
            tmp2 = average_amsr_passes.(tmp[:, :, 1], tmp[:, :, 2])
            arr = permutedims(Float64.(coalesce.(tmp2, NaN)))
        else
            error("Field $field must be either 2-D nor 3-D, but it is $(ndims(tmp))-D")
        end
        rval = Amsr(metadata, copy(arr))
        oad(debug, "END read_amsr()")
        return rval
    end
end
export read_amsr

"""
    get_amsr(date::Union{Symbol,String}=:latest;
        type::String="3day", destdir::String=".",
        server::String="https://data.remss.com/amsr2/ocean/L3/v08.2", debug::Integer=0)

Download (or use an existing) file containing Advanced Microwave Scanning
Radiometer data file.

This function works by constructing a filename to be downloaded from
the given `server`, based on the specified `date` and `type`. If such a file
already exists in `destdir`, then it is not downloaded again, on the
assumption that files on the remote server are not changed over time.

See [`read_amsr`](@ref), [`subset_amsr`](@ref) and [`plot_amsr`](@ref) for how
to deal with the files downloaded by `get_amsr`.

For code-maintenance reference, the following are sample URLs (valid as of
2026-11-18) for the four possible values of `type`:

* `"daily"`: https://data.remss.com/amsr2/ocean/L3/v08.2/daily/2026/RSS_AMSR2_ocean_L3_daily_2026-08-20_v08.2.nc
* `"3day"`: https://data.remss.com/amsr2/ocean/L3/v08.2/3day/2026/RSS_AMSR2_ocean_L3_3day_2026-08-20_v08.2.nc
* `"weekly"`: https://data.remss.com/amsr2/ocean/L3/v08.2/weekly/RSS_AMSR2_ocean_L3_weekly_2026-08-08_v08.2.nc
* `"monthly"`: https://data.remss.com/amsr2/ocean/L3/v08.2/monthly/RSS_AMSR2_ocean_L3_monthly_2026-06_v08.2.nc

# Arguments

- `date` either `:latest`, to get the latest file of type `type`,
  or a String indicating the date of such a file. If the latter,
  it must be of the form `"yyyy-mm-dd"` unless `type` is `monthly`,
  in which case it must be of the form `"yyyy-mm"`.

# Keywords

- `type`: The type of data requested, with default `"3day"`.
  If `type="daily"` then data from a single day are acquired, and
  this will typically leave quite a few gaps for clouds, as well
  satellite-coverage gaps. It is advisable to use
  [`plot_amsr`](@ref) to see whether the gaps affect
  the area of interest. If they do, try the default,
  i.e. `type="3day"`, for a composite covering 3 days of
  observation, which will average over most spatial-coverage
  and cloud gaps. If more averaging is desired, use
  `type="weekly"` or `type="monthly"`, but be aware that
  many time-varying features will be smeared with these averages.
  Also, note that for `"weekly"` data, the date is always
  a Sunday.

- `destdir`: Path to the destination directory. The author usually sets
  `destdir="~/data/amsr"`, so that the file will be in a central location for use
  by other analysis procedures.

- `server`: The base of the server location. The default value ought to be used
  unless the data provider changes their web scheme, although the likelihood of
  the query working in such a case is slim, since changes tend to be sweeping.
  Users are asked to report an issue, if they encounter failed server responses.

$DEBUG_TEMPLATE

# Return value

`get_amsr` returns a String that is the full pathname of the downloaded file,
which may be supplied as the first argument of [`read_amsr`](@ref).
"""
function get_amsr(date::Union{Symbol,String}=:latest;
    type::String="3day", destdir::String=".",
    server::String="https://data.remss.com/amsr2/ocean/L3/v08.2", debug::Integer=0)
    oad(debug, "get_amsr() START")
    oad(debug, "    • date=$(repr(date))")
    oad(debug, "    • type=\"$type\"")
    oad(debug, "    • destdir=\"$destdir\"")
    oad(debug, "    • server=\"$server\"")
    if date isa Symbol
        date == :latest || error("if date is a Symbol, it must be :latest")
        date = amsr_latest(type)
        oad(debug, "    converted date=:latest to \"$date\"")
    end
    #println("DAN date=\"$date\" $(typeof(date))")

    if type == "daily"
        # https://data.remss.com/amsr2/ocean/L3/v08.2/daily/2026/RSS_AMSR2_ocean_L3_daily_2026-08-20_v08.2.nc
        destfile = "RSS_AMSR2_ocean_L3_$(type)_$(date)_v08.2.nc"
        #println("DAN destfile: $destfile")
        url = "$(server)/$(type)/$(date[1:4])/$(destfile)"
        #println("DAN url: $destfile")
    elseif type == "3day"
        # https://data.remss.com/amsr2/ocean/L3/v08.2/3day/2026/RSS_AMSR2_ocean_L3_3day_2026-08-20_v08.2.nc
        destfile = "RSS_AMSR2_ocean_L3_$(type)_$(date)_v08.2.nc"
        url = "$(server)/$(type)/$(date[1:4])/$(destfile)"
    elseif type == "monthly"
        # FIXME
        # https://data.remss.com/amsr2/ocean/L3/v08.2/monthly/RSS_AMSR2_ocean_L3_monthly_2026-06_v08.2.nc
        if date == Dates.today()
            date = date - Dates.Month(2)
        end
        destfile = @sprintf(
            "RSS_AMSR2_ocean_L3_%s_%04d-%02d_v08.2.nc",
            type, year(date), month(date))
        url = @sprintf("%s/%s/%s", server, type, destfile)
    elseif type == "weekly"
        # https://data.remss.com/amsr2/ocean/L3/v08.2/weekly/RSS_AMSR2_ocean_L3_weekly_2026-08-08_v08.2.nc
        if date == Dates.today()
            date_offset = mod(Dates.dayofweek(date), 7) + 1 # go back to a Sunday
            date = date - Dates.Day(date_offset) - Dates.Week(2)
        end
        destfile = @sprintf(
            "RSS_AMSR2_ocean_L3_%s_%04d-%02d-%02d_v08.2.nc",
            type, year(date), month(date), day(date))
        url = @sprintf("%s/%s/%s", server, type, destfile)
    else
        error("type must be one of: \"3day\", \"daily\", \"monthly\" or \"weekly\" but it is \"$(type)\"")
    end
    destpath = expanduser(joinpath(destdir, destfile))
    if !isfile(destpath)
        oad(debug, "    will try to download destpath from url, where")
        oad(debug, "        destpath=\"$destpath\"")
        oad(debug, "        url=\"$url\"")
        try
            Downloads.download(url, destpath)
        catch err
            isfile(destpath) && rm(destpath; force=true) # clean up
            error("Failed to download; error is $err")
        end
        oad(debug, "    file downloaded successfully")
    else
        oad(debug, "    $destpath not downloaded, since it already exists")
    end
    oad(debug, "END get_amsr()")
    destpath
end
export get_amsr

"""
    subset_amsr(a::Amsr, lonlims, latlims; debug::Integer=0)

Subset an [`Amsr`](@ref) object to a specified longitude and latitude range.

# Arguments

- `a`: an [`Amsr`](@ref) object.

- `lonlims`: A numeric tuple of length 2 specifying the minimum and maximum
  longitude values to be retained.

- `latlims`: A numeric tuple of length 2 specifying the minimum and maximum
  latitude values to be retained.

$DEBUG_TEMPLATE
"""
function subset_amsr(a::Amsr, lonlims, latlims; debug::Integer=0)
    oad(debug, "subset_amsr BEGIN")
    2 == length(lonlims) || throw(ArgumentError("lonlims must be a tuple of length 2"))
    2 == length(latlims) || throw(ArgumentError("latlims must be a tuple of length 2"))
    lon = a.metadata["longitude"]
    lat = a.metadata["latitude"]
    lonOK = (lonlims[1] .<= lon) .& (lon .<= lonlims[2])
    latOK = (latlims[1] .<= lat) .& (lat .<= latlims[2])
    if sum(lonOK) == 0 || sum(latOK) == 0
        throw(ArgumentError("No data exist between stated longitude/latitude limits"))
    end
    metadata = copy(a.metadata)
    metadata["longitude"] = metadata["longitude"][lonOK]
    metadata["latitude"] = metadata["latitude"][latOK]
    data = copy(a.data)[latOK, lonOK]
    rval = Amsr(metadata, data)
    oad(debug, "  keeping ",
        round(100.0 * sum(lonOK) / length(lonOK), digits=2), "% of longitudes and ",
        round(100.0 * sum(latOK) / length(latOK), digits=2), "% of latitudes")
    oad(debug, "END subset_amsr()")
    rval
end
export subset_amsr


