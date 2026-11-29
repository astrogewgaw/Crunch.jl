using Crunch
using Test
using Random

# These mirror the downsampling tests in riptide's `test_methods` (tests/test_time_series.py).
@testset "Crunch.jl" begin
    len = 10.0 # s
    tsamp = 1.0e-3 # s
    N = round(Int, len / tsamp)
    x = randn(Xoshiro(42), N)

    dsfactor = 10
    y = crunch(x, dsfactor)
    ycopy = zeros(N ÷ dsfactor)
    crunch!(ycopy, x, dsfactor)

    @test length(y) == N ÷ dsfactor
    @test length(ycopy) == N ÷ dsfactor

    # A real factor that does not divide N exactly.
    dsfactor = 3.7
    n = floor(Int, N / dsfactor)
    y = crunch(x, dsfactor)
    ycopy = zeros(n)
    crunch!(ycopy, x, dsfactor)

    @test length(y) == n
    @test length(ycopy) == n
    @test y == ycopy

    @test_throws ArgumentError crunch(x, 0.55) # strictly < 1
    @test_throws ArgumentError crunch(x, N * 10) # excessive
end
