# Helper functions used by sun.jl and moon.jl. These are patterned
# on the R source in the `oce` package, although some have modifications
# for a later Meeus textbook.

using Dates, TimeZones


"""
    tz_offset(day=today(); tz="America/Halifax")

Calculate the hour offset from UTC to a given timezone (on given day). (This
was not in R/oce. Possibly there is a Julia function that does this, and this
function may be removed if I notice such a function before February
2027.)

# Arguments

- `day` a String or Date, with default being the present day

- `tz` a specification of the timezone, with default being Halifax, Nova
  Scotia, Canada

# Example

```julia
using Dates, TimeZones
tz_offset("2026-12-31", "America/Halifax") # -4.0
tz_offset("2026-12-31", "America/Vancouver") # -7.0
```

"""
function tz_offset(day=today(); tz="America/Halifax")
    t0=DateTime(day)
    tlocal = ZonedDateTime(DateTime(day), TimeZone(tz))
    tutc=DateTime(tlocal, UTC)
    return (t0-tutc)/Hour(1)
end
export tz_offset


"""
    julian_day(t::DateTime)

Julian day number for a UTC time.
"""
julian_day(t::DateTime) = Dates.datetime2julian(t)
export julian_day

"""
    julianCenturyAnomaly(jd)

Julian centuries since 1900 January 0.5 (Meeus 1982, used for T in chapters 7 and 30).
"""
julian_century_anomaly(jd) = (jd - 2415020.0) / 36525
export julian_century_anomaly

"""
    sidereal_time(t::DateTime)

Greenwich mean sidereal time in hours, 0 to 24 (Meeus 1982, chapter 7).
"""
function sidereal_time(t::DateTime)
    jd = julian_day(t)
    jd0 = floor(jd - 0.5) + 0.5               # JD at the preceding 0h UT
    T0 = (jd0 - 2415020.0) / 36525
    theta0 = 6.6460656 + 2400.051262 * T0 + 0.00002581 * T0^2
    ut = (jd - jd0) * 24
    return mod(theta0 + 1.002737908 * ut, 24)
end
export sidereal_time

"""
    eclipticalToEquatorial(lambda, beta, epsilon)

Convert ecliptical longitude `lambda` and latitude `beta` to right ascension
and declination (Meeus 1982, eqs 8.3 and 8.4).  `epsilon` is the obliquity of
the ecliptic. All angles in degrees.  Returns `(right_ascension, declination)`.
"""
function ecliptical2equatorial(lambda, beta, epsilon)
    RPD = pi / 180
    ra = atan(sin(RPD * lambda) * cos(RPD * epsilon) - tan(RPD * beta) * sin(RPD * epsilon),
        cos(RPD * lambda))
    dec = asin(sin(RPD * beta) * cos(RPD * epsilon) +
               cos(RPD * beta) * sin(RPD * epsilon) * sin(RPD * lambda))
    return (right_ascension=ra / RPD, declination=dec / RPD)
end
export ecliptical2equatorial

"""
    equatorial2local(right_ascension, declination, t, longitude, latitude)

Convert equatorial to local horizontal coordinates (Meeus 1982, eqs 8.5 and
8.6, with the hour angle H = sidereal time + longitude - right ascension).
Angles in degrees; `longitude` is east-positive.  Returns a NamedTuple
containing `azimuth` and `altitude.` Note that azimuth is measured westward
from South, as in Meeus.

See the documentation for [sun_coordinates] for a solar example.
"""
function equatorial2local(right_ascension, declination, t::DateTime, longitude, latitude)
    RPD = pi / 180
    H = RPD * (sidereal_time(t) * 15 + longitude - right_ascension)
    dec = RPD * declination
    lat = RPD * latitude
    azi = atan(sin(H), cos(H) * sin(lat) - tan(dec) * cos(lat))
    alt = asin(sin(lat) * sin(dec) + cos(lat) * cos(dec) * cos(H))
    return (azimuth=azi / RPD, altitude=alt / RPD)
end
export equatorial2local

