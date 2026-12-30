# Meeus: Astronomical Algorithms (2nd ed.), chapter 25 -- Solar coordinates
# Julia port of sun.py (pavolgaj/AstroAlgorithms4Python).
#
# Units: angles in degrees, `jd` is the Julian Ephemeris Day (TD).

export sun_longitude, sun_distance, sun_coordinates, mean_obliquity, AU

# Stand-in for constants.AU: astronomical unit in km (IAU 2012).
const AU = 149597870.7

# Stand-in for nutation_ecliptic.ecliptic(jd): mean obliquity of the ecliptic
# in degrees (Meeus 22.2). Replace with your own function if you prefer, e.g.
# one that returns the true obliquity.
function mean_obliquity(jd)
    T = (jd - 2451545.0) / 36525.0
    return evalpoly(T, (84381.448, -46.8150, -0.00059, 0.001813)) / 3600
end

# Mean anomaly M and equation of the centre C, both in radians.
function _anomaly_and_center(T)
    M = deg2rad(evalpoly(T, (357.52911, 35999.05029, -0.0001537)))
    C = deg2rad((1.914602 - 0.004817 * T - 0.000014 * T^2) * sin(M) +
                (0.019993 - 0.000101 * T) * sin(2M) +
                0.000289 * sin(3M))
    return M, C
end

"""
    sun_longitude(jd) -> degrees

True (geometric) ecliptic longitude of the Sun, mean equinox of date.
Not reduced to 0-360, as in the Python original.
"""
function sun_longitude(jd)
    T = (jd - 2451545.0) / 36525.0
    L = deg2rad(evalpoly(T, (280.46646, 36000.76983, 0.0003032)))
    _, C = _anomaly_and_center(T)
    return rad2deg(L + C)
end

"""
    sun_distance(jd; km=true)

Earth-Sun distance in km (or AU with `km=false`).
"""
function sun_distance(jd; km=true)
    T = (jd - 2451545.0) / 36525.0
    e = 0.016708634 - 0.000042037 * T - 0.0000001267 * T^2
    M, C = _anomaly_and_center(T)
    nu = M + C
    R = 1.000001018 * (1 - e^2) / (1 + e * cos(nu))
    return km ? R * AU : R
end

"""
    sun_coordinates(t::DateTime) = sun_coordinates(datetime2julian(t))
    sun_coordinates(jd::Numeric) -> (ra, dec)

Equatorial coordinates of the Sun in degrees. The first
form takes a DateTime value, while the second takes a Julian
Day value that is converted to a DateTime using
[Dates::datetime2julian]. The coordinates can be converted
to local altitude and azimuth using [equatorial2local],
as in the example.

# Examples

```jldoctest
julia> using OceanAnalysis, Dates

julia> # Sunrise in Halifax, Nova Scotia, on the winter Solstice
       lat, lon = 44.591066, -63.531965
(44.591066, -63.531965)

julia> t = DateTime("2026-12-21T07:48:00") + Hour(4) - Second(10)
2026-12-21T11:47:50

julia> ra,dec = sun_coordinates(t)
(-90.41416791279252, -23.43523756904681)

julia> az,alt = equatorial2local(ra, dec, t, lon, lat)
(-57.02358689847073, -0.8277310459700519)
```
"""
sun_coordinates(t::DateTime) = sun_coordinates(datetime2julian(t))

function sun_coordinates(jd)
    lon = deg2rad(sun_longitude(jd))
    eps = deg2rad(mean_obliquity(jd))
    ra = rad2deg(atan(cos(eps) * sin(lon), cos(lon)))
    dec = rad2deg(asin(sin(eps) * sin(lon)))
    return ra, dec
end

"""
    sun_angle(time::DateTime, longitude, latitude)

Compute sun angle and related quantities. This mimics the `sunAngle` function
of the `oce` R package, although newer formulations of angles are used
here. A test with `time=DateTime("2026-12-27T04:00:00")`,
`longitude=-63.532` and `latitude=44.491` agrees the `sunAngle` values
within a relative tolerance of 1e-4.

# Arguments

- `time` a DateTime value
- `longitude` a numerical value giving longitude, in degrees east.
- `latitude` a numerical value giving latitude, in degrees north.

# Return

`sun_angle` returns a Tuple with the following elements.

- `altitude` and `azimuth` the sun's angle above horizon and angle clockwise
  from north, both in degrees. (Note [`equatorial2local`](@ref), which is used to
  compute `altitude` and `azimuth`, defines `azimuth` in degrees clockwise from
  south.)

- `distance` distance from earth to sun, in astronomical units. This is
  computed with [`sun_distance`](@ref).

- `diameter` diameter of sun, computed as `0.5332/distance`.

- `right_ascension` and `declination` astronomical values that are provided to
  [`equatorial2local`](@ref), to compute azimuth and altitude.

"""
function sun_angle(time::DateTime, longitude, latitude)
    jd = datetime2julian(time)
    ra, dec = sun_coordinates(time)
    azi, alt = equatorial2local(ra, dec, time, longitude, latitude)
    azi = azi - 180.0 # convert from 0=south to 0=north
    dist = sun_distance(jd, km=false)
    diam = 0.5332 / dist
    return (altitude=alt, azimuth=mod(azi, 360),
        distance=dist, diameter=diam, right_ascension=ra, declination=dec)
end
export sun_angle



#<testing> # ---- Example 25.a: 1992 October 13, 0h TD (JDE 2448908.5) -------------------
#<testing> # (Called 24.a in my earlier edition)
#<testing> if abspath(PROGRAM_FILE) == @__FILE__
#<testing>     using .MeeusSun
#<testing>     jd = 2448908.5
#<testing>     println("true longitude = ", mod(sun_longitude(jd), 360), "   (book: 199.90988)")
#<testing>     println("true longitude = ", mod(sun_longitude(jd), 360), "   (My book: 199.90987)")
#<testing>     println("distance (AU)  = ", sun_distance(jd; km=false), "   (book: 0.99766)")
#<testing>     println("distance (AU)  = ", sun_distance(jd; km=false), "   (My book: 0.99766)")
#<testing>     println("ra, dec        = ", sun_coordinates(jd), "   (book apparent: 198.38083, -7.78507)")
#<testing>     println("ra, dec        = ", sun_coordinates(jd), "   (my book apparent: 198.38082, -7.78507)")
#<testing> end
#<testing> 
#<testing> 
