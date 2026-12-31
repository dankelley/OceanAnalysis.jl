using Dates, OceanAnalysis, Test

@testset "moon angle from Meeuse book (2nd edition), tests per python version" begin
    # Part 1: tests derived from python packge 'AstroAlgorithms4Python', versus
    # what seems to be a new edition of the book I have (Meeus, Jean.
    # Astronomical Algorithms. 2nd ed. Willmann-Bell, 1991).
    t = Dates.DateTime("1992-04-12T00:00:00")
    td = datetime2julian(t)
    td == 2448724.5 || error("wrong td")
    lon, lat, dist, par = moon_ecliptic(td)
    ra, dec, = moon_position(td; full=true)
    @test lon ≈ 133.162655 atol=1e-6
    @test lat ≈ -3.229126 atol=1e-6
    @test dist ≈ 368409.7 atol=1e-1
    @test par ≈ 0.991990 atol=1e-6
    @test td ≈ 2448724.5 rtol=1e-15
    @test lon ≈ 133.162655 rtol=1e-8
    @test lat ≈ -3.229126 rtol=1e-6
    @test dist ≈ 368409.7 rtol=1e-7
    @test par ≈ 0.991990 rtol=1e-6
    @test ra ≈ 134.688470 rtol=1e-6
    @test dec ≈ 13.768368 rtol=1e-6
    # Part 2: tests of moonAngle(), versus R/oce
    # R/oce
    # library(oce)
    # t <- as.POSIXct("2026-12-30T00:00:00", tz = "UTC")
    # lat <- 44.64719592615867
    # lon <- -63.58047522847976
    # ma <- moonAngle(t, lon, lat)
    # cat("R/oce moon altitude=", ma$altitude, ", azimuth=", ma$azimuth, "\n")
    # R/oce moon altitude= -36.40403 , azimuth= 48.89651
    t=DateTime("2026-12-30T00:00:00")
    lat, lon = 44.64719592615867, -63.58047522847976
    ma=moon_angle(t, lon, lat)
    # Altitude agrees with R/oce to withing 0.002 , i.e. 0.004%
    @test ma.altitude ≈ -36.40403 atol=0.002
    @test ma.altitude ≈ -36.40403 rtol=0.004/100 # agree to 0.002°, i.e. 0.004 percent
    # Azimuth agrees with R/oce to withing 0.0006°, i.e. 0.004%
    @test ma.azimuth ≈ 48.89651 atol=0.0006
    @test ma.azimuth ≈ 48.89651 rtol=0.002/100
end
