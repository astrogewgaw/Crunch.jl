using Aqua
using Crunch
using TimeDomainRadioData
using Test
using Random

"""
Reference: the integral of the piecewise-constant input over each output interval, computed
from the cumulative integral `F(t) = ∫₀ᵗ x`, where input sample `i` (0-based) covers `[i, i
+ 1)`.
"""
function reference(x, f)
    S = [0.0; cumsum(x)]
    F(t) = (i = floor(Int, t); S[i + 1] + (t - i) * (i < length(x) ? x[i + 1] : 0.0))
    return [F((k + 1) * f) - F(k * f) for k in 0:(floor(Int, length(x) / f) - 1)]
end

# These mirror the downsampling tests in riptide's `test_methods`
# (tests/test_time_series.py).
@testset "Crunch.jl" begin
    len = 10.0  # s
    tsamp = 1.0e-3  # s
    N = round(Int, len / tsamp)
    x = randn(Xoshiro(42), N)

    dsfactor = 10
    y = crunch(x, dsfactor)
    ycopy = zeros(N ÷ dsfactor)
    crunch!(ycopy, x, dsfactor)

    @test length(y) == N ÷ dsfactor
    @test length(ycopy) == N ÷ dsfactor
    @test y ≈ reference(x, dsfactor)

    # A real factor that does not divide N exactly.
    dsfactor = 3.7
    n = floor(Int, N / dsfactor)
    y = crunch(x, dsfactor)
    ycopy = zeros(n)
    crunch!(ycopy, x, dsfactor)

    @test length(y) == n
    @test length(ycopy) == n
    @test y == ycopy
    @test y ≈ reference(x, dsfactor)

    @test_throws ArgumentError crunch(x, 0.55)  # strictly < 1

    # A factor of 1 copies the input, as in riptide.
    @test crunch(x, 1) == crunch(x, 1.0) == x
    @test crunch(x, 1) !== x
    @test crunch!(zeros(5), x, 1) == x[1:5]
    @test crunch(1:5, 1) isa Vector{Float64}
    @test_throws ArgumentError crunch(x, NaN)

    # `crunch!` accepts as many samples as `crunch` makes, even when rounding in
    # N / f puts that one above the exact ⌊N / f⌋ (here 2400 against 2399).
    f = 1 / (1.0e-3 * 240)
    @test length(crunch(x, f)) == floor(Int, N / f) == 2400
    @test crunch!(zeros(2400), x, f) == crunch(x, f)
    @test_throws ArgumentError crunch(x, N * 10)  # excessive

    # A low-precision factor is as accurate as a Float64 one.
    @test all(≈(Float64(3.7f0)), crunch(ones(10^6), 3.7f0))
    @test all(==(2.5), crunch!(zeros(40_000), ones(10^5), Float16(2.5)))

    @testset "TimeSeries" begin
        ts = TimeSeries(
            x;
            tsamp = tsamp,
            tstart = 60000.0,
            dm = 26.8,
            fref = 1500.0,
            info = ObservationInfo(source = "PSR"),
        )
        for f in (10, 3.7)
            y = crunch(ts, f)
            @test y isa TimeSeries{Float64}
            @test parent(y) == crunch(x, f)
            @test sampletime(y) ≈ f * tsamp
            @test (starttime(y), dm(y), reffreq(y), source(y)) ==
                (60000.0, 26.8, 1500.0, "PSR")
            buf = zeros(length(y))
            z = crunch!(buf, ts, f)
            @test z isa TimeSeries && parent(z) === buf && z == y
        end
    end

    @testset "Aqua" begin
        Aqua.test_all(Crunch)
    end
end
