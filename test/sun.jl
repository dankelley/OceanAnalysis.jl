using OceanAnalysis, Test

@testset "sun angle from Meeuse book (2nd edition), tests per python version" begin
    # My book is
    # Meeus, Jean. Astronomical Algorithms. 2nd ed. Willmann-Bell, 1991.
    # The tests here are from (I assume) a later edition of the same book.
    # ---- Example 25.a: 1992 October 13, 0h TD (JDE 2448908.5) ----
    # This is a revision of example 24.a in Meeus (later).
    jd = 2448908.5
    lon = mod(sun_longitude(jd), 360)
    # Number in next is 199.90987 in ex24.1, page 158 of Meeus (1991).
    # FIXME: Meeuse (1991) lists multiple similar values -- need to check.
    @test lon ≈ 199.90988 atol=0.00001 # good to all digits
    dist = sun_distance(jd; km=false)
    # Number in next is same as in my version of book (ex24.a, p158)
    @test dist ≈ 0.99766 atol=0.00001 # good to all digits
    ra, dec = sun_coordinates(jd)
    # Next two are called alpha_apparent and delta_apparent in Meeus (1991)
    # Number in next is 198.38082 in Meeus (1991).
    # FIXME: why are the results differing so much from 'true'?
    @test mod(ra, 360) ≈ 198.38083 atol=0.001 # NB the mod is required
    # Number in next is the same as in my version of the book (ex24.a, p158)
    @test dec ≈ -7.78507 atol=0.001
end
