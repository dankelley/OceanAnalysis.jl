using JLD2
DATA_DIR = joinpath(@__DIR__, "..", "data")

"""
    get_tidedata()

Return a tuple holding three items, as follows. Note that this structure
carries over from data used in the R package named `oce`, which in turn gets
its notation for the tide-analysis literature. (See the R documentation for
`oce::tidem` for more information.)

1. `constituents`, a DataFrame with columns named "`name`", "`freq`", "`kmpr`",
   "`ikmpr`", "`df`", "`d1`", "`d2`", "`d3`", "`d4`", "`d5`", "`d6`", "`semi`",
   "`nsat`", "`ishallow`", "`nshallow`", "`doodsonamp`", and
   "`doodsonspecies`".

2. `satellites`, a 5-element vector.

3. `shallow`, a DataFrame with columns named "`iconst`", "`coef`", and "`iname`"

# Examples
```julia
using OceanAnalysis
constituents, satellites, shallow = get_tidedata()
# Period (in hours) of lunar semidiurnal constituent
M2period = 1.0 / constituents.freq[constituents.name .== "M2"]
```
"""
function get_tidedata()
    file = joinpath(DATA_DIR, "tidedata.jld2")
    constituents=load(file, "constituents")
    satellites=load(file, "satellites")
    shallow=load(file, "shallow")
    return constituents, satellites, shallow
end
export get_tidedata

