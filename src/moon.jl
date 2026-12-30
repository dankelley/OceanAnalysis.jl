# Meeus: Astronomical Algorithms (2nd ed.), chapter 47 -- Position of the Moon
# Julia port of moon.py. Coefficient tables were generated directly from the
# Python source (not retyped).
#
# Units: angles in degrees, distance in km, `jd` is the Julian Ephemeris Day (TD).

using Dates

export moon_ecliptic, moon_position, nutation, ecl2eq, moon_angle

# ---- Tables 47.A (longitude, distance) and 47.B (latitude) -----------------
# Columns of the argument matrices: multiples of D, M, M', F.

const ARGS_LR = [
    0 0 1 0
    2 0 -1 0
    2 0 0 0
    0 0 2 0
    0 1 0 0
    0 0 0 2
    2 0 -2 0
    2 -1 -1 0
    2 0 1 0
    2 -1 0 0
    0 1 -1 0
    1 0 0 0
    0 1 1 0
    2 0 0 -2
    0 0 1 2
    0 0 1 -2
    4 0 -1 0
    0 0 3 0
    4 0 -2 0
    2 1 -1 0
    2 1 0 0
    1 0 -1 0
    1 1 0 0
    2 -1 1 0
    2 0 2 0
    4 0 0 0
    2 0 -3 0
    0 1 -2 0
    2 0 -1 2
    2 -1 -2 0
    1 0 1 0
    2 -2 0 0
    0 1 2 0
    0 2 0 0
    2 -2 -1 0
    2 0 1 -2
    2 0 0 2
    4 -1 -1 0
    0 0 2 2
    3 0 -1 0
    2 1 1 0
    4 -1 -2 0
    0 2 -1 0
    2 2 -1 0
    2 1 -2 0
    2 -1 0 -2
    4 0 1 0
    0 0 4 0
    4 -1 0 0
    1 0 -2 0
    2 1 0 -2
    0 0 2 -2
    1 1 1 0
    3 0 -2 0
    4 0 -3 0
    2 -1 2 0
    0 2 1 0
    1 1 -1 0
    2 0 3 0
    2 0 -1 -2
]

const ARGS_B = [
    0 0 0 1
    0 0 1 1
    0 0 1 -1
    2 0 0 -1
    2 0 -1 1
    2 0 -1 -1
    2 0 0 1
    0 0 2 1
    2 0 1 -1
    0 0 2 -1
    2 -1 0 -1
    2 0 -2 -1
    2 0 1 1
    2 1 0 -1
    2 -1 -1 1
    2 -1 0 1
    2 -1 -1 -1
    0 1 -1 -1
    4 0 -1 -1
    0 1 0 1
    0 0 0 3
    0 1 -1 1
    1 0 0 1
    0 1 1 1
    0 1 1 -1
    0 1 0 -1
    1 0 0 -1
    0 0 3 1
    4 0 0 -1
    4 0 -1 1
    0 0 1 -3
    4 0 -2 1
    2 0 0 -3
    2 0 2 -1
    2 -1 1 -1
    2 0 -2 1
    0 0 3 -1
    2 0 2 1
    2 0 -3 -1
    2 1 -1 1
    2 1 0 1
    4 0 0 1
    2 -1 1 1
    2 -2 0 -1
    0 0 1 3
    2 1 1 -1
    1 1 0 -1
    1 1 0 1
    0 1 -2 -1
    2 1 -1 -1
    1 0 1 1
    2 -1 -2 -1
    0 1 2 1
    4 0 -2 -1
    4 -1 -1 -1
    1 0 1 -1
    4 0 1 -1
    1 0 -1 -1
    4 -1 0 -1
    2 -2 0 1
]

const SIN_L = [6288774, 1274027, 658314, 213618, -185116, -114332, 58793, 57066, 53322, 45758, -40923, -34720, -30383, 15327, -12528, 10980, 10675, 10034, 8548, -7888, -6766, -5163, 4987, 4036, 3994, 3861, 3665, -2689, -2602, 2390, -2348, 2236, -2120, -2069, 2048, -1773, -1595, 1215, -1110, -892, -810, 759, -713, -700, 691, 596, 549, 537, 520, -487, -399, -381, 351, -340, 330, 327, -323, 299, 294, 0]

const COS_R = [-20905355, -3699111, -2955968, -569925, 48888, -3149, 246158, -152138, -170733, -204586, -129620, 108743, 104755, 10321, 0, 79661, -34782, -23210, -21636, 24208, 30824, -8379, -16675, -12831, -10445, -11650, 14403, -7003, 0, 10056, 6322, -9884, 5751, 0, -4950, 4130, 0, -3958, 0, 3258, 2616, -1897, -2117, 2354, 0, 0, -1423, -1117, -1571, -1739, 0, -4421, 0, 0, 0, 0, 1165, 0, 0, 8752]

const SIN_B = [5128122, 280602, 277693, 173237, 55413, 46271, 32573, 17198, 9266, 8822, 8216, 4324, 4200, -3359, 2463, 2211, 2065, -1870, 1828, -1794, -1749, -1565, -1491, -1475, -1410, -1344, -1335, 1107, 1021, 833, 777, 671, 607, 596, 491, -451, 439, 422, 421, -366, -351, 331, 315, 302, -283, -229, 223, 223, -220, -220, -185, 181, -177, 176, 166, -164, 132, -119, 115, 107]

# ---- Chapter 47 ------------------------------------------------------------

"""
    moon_ecliptic(t::DateTime) -> (lon, lat, dist, par)

    moon_ecliptic(jd) -> (lon, lat, dist, par)

Geocentric ecliptic longitude and latitude (degrees, mean equinox of date,
no nutation), distance between centres in km, and equatorial horizontal
parallax in degrees.
"""
function moon_ecliptic(t::Dates.DateTime)
    return moon_ecliptic(datetime2julian(t))
end

function moon_ecliptic(jd)
    T = (jd - 2451545.0) / 36525.0

    L = deg2rad(evalpoly(T, (218.3164477, 481267.88123421, -0.0015786, 1/538841, -1/65194000)))
    D = deg2rad(evalpoly(T, (297.8501921, 445267.1114034, -0.0018819, 1/545868, -1/113065000)))
    M = deg2rad(evalpoly(T, (357.5291092, 35999.0502909, -0.0001536, 1/24490000)))
    Mm = deg2rad(evalpoly(T, (134.9633964, 477198.8675055, 0.0087414, 1/69699, -1/14712000)))
    F = deg2rad(evalpoly(T, (93.2720950, 483202.0175233, -0.0036539, -1/3526000, 1/863310000)))

    A1 = deg2rad(119.75 + 131.849 * T)
    A2 = deg2rad(53.09 + 479264.290 * T)
    A3 = deg2rad(313.45 + 481266.484 * T)

    E = 1 - 0.002516 * T - 0.0000047 * T^2
    efac(m) = (a=abs(m); a == 0 ? 1.0 : a == 1 ? E : E^2)

    fund = (D, M, Mm, F)
    l = 0.0
    r = 0.0
    b = 0.0
    for i in 1:60
        arg = sum(ARGS_LR[i, j] * fund[j] for j in 1:4)
        argb = sum(ARGS_B[i, j] * fund[j] for j in 1:4)
        ef = efac(ARGS_LR[i, 2])
        efb = efac(ARGS_B[i, 2])
        l += SIN_L[i] * sin(arg) * ef
        r += COS_R[i] * cos(arg) * ef
        b += SIN_B[i] * sin(argb) * efb
    end

    # Additive terms (Venus, Jupiter, flattening of the Earth)
    l += 3958 * sin(A1) + 1962 * sin(L - F) + 318 * sin(A2)
    b += -2235 * sin(L) + 382 * sin(A3) + 175 * sin(A1 - F) + 175 * sin(A1 + F) +
         127 * sin(L - Mm) - 115 * sin(L + Mm)

    lon = mod(rad2deg(L) + l / 1e6, 360.0)
    lat = b / 1e6
    dist = 385000.56 + r / 1000.0
    par = asind(6378.14 / dist)

    return lon, lat, dist, par
end

# ---- Helpers (stand-ins for nutation_ecliptic.py and coordinates.py) --------
# Meeus ch. 22 low-accuracy nutation (0.5" in dpsi, 0.1" in deps). Replace with
# the full 63-term series if you need more accuracy.

"Nutation in longitude and obliquity, in degrees: (dpsi, deps)."
function nutation(jd)
    T = (jd - 2451545.0) / 36525.0
    Om = deg2rad(125.04452 - 1934.136261 * T)
    Ls = deg2rad(280.4665 + 36000.7698 * T)
    Lm = deg2rad(218.3165 + 481267.8813 * T)
    dpsi = -17.20 * sin(Om) - 1.32 * sin(2Ls) - 0.23 * sin(2Lm) + 0.21 * sin(2Om)
    deps = 9.20 * cos(Om) + 0.57 * cos(2Ls) + 0.10 * cos(2Lm) - 0.09 * cos(2Om)
    return dpsi / 3600, deps / 3600
end

"Ecliptic (lon, lat) to equatorial (ra, dec), all in degrees, for obliquity `eps`."
function ecl2eq(lon, lat, eps)
    ra = mod(atand(sind(lon) * cosd(eps) - tand(lat) * sind(eps), cosd(lon)), 360.0)
    dec = asind(sind(lat) * cosd(eps) + cosd(lat) * sind(eps) * sind(lon))
    return ra, dec
end

"""
    moon_position(t::Dates.DateTime) -> ra, dec, lon, lat, dist, par

    moon_position(jd; full=false) -> ra, dec, lon, lat, dist, par

With `full=false` (which is the default), returns apparent equatorial
geocentric coordinates of the Moon in a NamedTuple with elements
`right_ascension`, and `declination`, both in degrees.

With `full=true`, returns a NamedTuple that contains the above, along with
`lon`, `lat`, `dist`, `par`.
"""
function moon_position(t::Dates.DateTime; full=false)
    return moon_position(datetime2julian(t); full=full)
end

function moon_position(jd; full=false)
    lon, lat, dist, par = moon_ecliptic(jd)
    psi, deps = nutation(jd)
    lon += psi
    eps = mean_obliquity(jd) + deps
    ra, dec = ecl2eq(lon, lat, eps)
    if full
        return (right_ascension=ra, declination=dec, lon=lon, lat=lat, dist=dist, par=par)
    else
        return (right_ascension=ra, declination=dec)
    end
end

"""
    moon_angle(t::Dates.Datetime, longitude=0.0, latitude=0.0)

Calculate things related to the moon. This mimics `moonAngle` in the oce R
package, except that it uses newer formulae, and does not return as many items.
The work is done by calling [`moon_position`](@ref) to get `right_ascension`
and `declination`, then calling [`equatorial2local`](@ref) to compute
`altitude` and `azimuth`.


# Arguments

- `time` a time, in UTC (not local).
- `longitude` local longitude.
- `latitude` local latitude.

# Return value

`moon_angle()` returns a named Tuple containing

- `azimuth` the moon azimuth, in degrees eastward of north,
  and mapped to the range (0, 360).

- `altitude` moon altitude, in degrees from -90 to 90.

- `right_ascension` in degrees.

- `declination` in degrees.

"""
function moon_angle(t::Dates.DateTime, longitude=0.0, latitude=0.0)
    #R/oce: moonAngle(t, longitude = 0, latitude = 0, useRefraction = TRUE)
    mp = moon_position(t)
    l = equatorial2local(mp.right_ascension, mp.declination, t, longitude, latitude)
    return (longitude=longitude, latitude=latitude,
        right_ascension=mp.right_ascension,
        declination=mp.declination, altitude=l.altitude, azimuth=180+l.azimuth)
end


#<testing> # ---- Example 47.a: 1992 April 12, 0h TD (JDE 2448724.5) ---------------------
#<testing> if abspath(PROGRAM_FILE) == @__FILE__
#<testing>     println("Tests below are from the Python, evidently an example\n",
#<testing>         "from 2nd edition of book, at a different date than in\n",
#<testing>         "copy of Meeuse's second book")
#<testing>     using .MeeusMoon
#<testing>     using Dates
#<testing>     t = Dates.DateTime("1992-04-12T00:00:00")
#<testing>     td = datetime2julian(t)
#<testing>     println("t=$t, td=$td")
#<testing>     td == 2448724.5 || error("wrong td")
#<testing>     lon, lat, dist, par = moon_ecliptic(td)
#<testing>     ra, dec, = moon_position(td; full=true)
#<testing>     @test lon ≈ 133.162655 atol=1e-6
#<testing>     @test lat ≈ -3.229126 atol=1e-6
#<testing>     @test dist ≈ 368409.7 atol=1e-1
#<testing>     @test par ≈ 0.991990 atol=1e-6
#<testing> 
#<testing>     @test td ≈ 2448724.5 rtol=1e-15
#<testing>     @test lon ≈ 133.162655 rtol=1e-8
#<testing>     @test lat ≈ -3.229126 rtol=1e-6
#<testing>     @test dist ≈ 368409.7 rtol=1e-7
#<testing>     @test par ≈ 0.991990 rtol=1e-6
#<testing> 
#<testing>     println("lon  = ", lon, "   (book: 133.162655)")
#<testing>     println("lat  = ", lat, "   (book: -3.229126)")
#<testing>     println("dist = ", dist, "  (book: 368409.7)")
#<testing>     println("par  = ", par, "   (book: 0.991990)")
#<testing>     @test ra ≈ 134.688470 rtol=1e-6
#<testing>     @test dec ≈ 13.768368 rtol=1e-6
#<testing>     println("apparent ra, dec = ", ra, ", ", dec, "   (book: 134.688470, 13.768368)")
#<testing> end
