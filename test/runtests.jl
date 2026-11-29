using Crunch
using Test
using Random

"""Reference: integrate the piecewise-constant input over each output interval exactly."""
function reference(x, f)
    n = floor(Int, length(x) / f)
    y = zeros(n)
    for k ∈ 0:n-1, (i, xᵢ) ∈ enumerate(x)
        lo, hi = max(k * f, i - 1), min((k + 1) * f, i)
        y[k+1] += max(hi - lo, 0) * xᵢ
    end
    y
end

@testset "Crunch.jl" begin
    @testset "Integer factors" begin
        x = Float64.(1:10)
        @test crunch(x, 1) == x
        @test crunch(x, 2) == [3, 7, 11, 15, 19]
        @test crunch(x, 5) == [15, 40]
        @test crunch(x, 3) == [6, 15, 24]
        @test crunch(x, 10) == [55]
    end

    @testset "Real factors" begin
        x = Float64.(1:10)
        @test crunch(x, 2.5) ≈ reference(x, 2.5)
        @test crunch(x, 1.5) ≈ reference(x, 1.5)
        @test length(crunch(x, 3.3)) == 3
    end

    @testset "Against exact integration" begin
        rng = Xoshiro(42)
        for N ∈ (17, 100, 1001), f ∈ (1.0, 1.1, 1.5, 2.0, 2.718281828, 7.25, 13.0)
            x = randn(rng, N)
            @test crunch(x, f) ≈ reference(x, f)
        end
    end

    @testset "Sum conservation" begin
        rng = Xoshiro(1)
        x = rand(rng, 1000)
        for f ∈ (1.0, 1.3, 2.0, 3.7, 10.0)
            y = crunch(x, f)
            used = length(y) * f
            covered = sum(x[1:floor(Int, used)]) + (used - floor(used)) * get(x, floor(Int, used) + 1, 0.0)
            @test sum(y) ≈ covered
        end
    end

    @testset "Constant input" begin
        for f ∈ (1.0, 1.25, 2.0, 3.6)
            @test all(crunch(ones(50), f) .≈ f)
        end
    end

    @testset "Types and indexing" begin
        @test eltype(crunch(collect(1:10), 2)) == Float64
        @test eltype(crunch(ones(Float32, 10), 2.5f0)) == Float32
        @test crunch(1:10, 2) == [3, 7, 11, 15, 19]
        @test crunch(view(Float64.(0:10), 2:11), 2) == [3, 7, 11, 15, 19]
        y = zeros(3)
        @test crunch!(y, Float64.(1:10), 2) === y
        @test y == [3, 7, 11]
    end

    @testset "Errors" begin
        @test_throws ArgumentError crunch(ones(10), 0.5)
        @test_throws ArgumentError crunch(ones(10), 11)
        @test_throws ArgumentError crunch!(zeros(2), ones(10), 0.5)
        @test_throws DimensionMismatch crunch!(zeros(6), ones(10), 2)
    end
end
