module Crunch

using TimeDomainRadioData: TimeSeries, dm, info, reffreq, sampletime, starttime

export crunch, crunch!

"""
    crunch!(y, x, f)

Downsample `x` by the real factor `f ≥ 1` into `y`, where `length(y) ≤ ⌊N / f⌋`. A factor of
1 copies `x`, as in `riptide` v0.3.4 onwards.

With 0-based indices, the output sample `k` covers the input coordinates `[k f, (k + 1) f)`.
The input sample `i` covers `[i, i + 1)`, so the output is the sum of the input samples
`iₗ = ⌊k f⌋` through `iₕ = ⌊(k + 1) f⌋`, with the two edge samples weighted by how much of
them
falls inside the output sample. When `f` divides `N`, the last output sample has `iₕ = N`,
which is past the end of `x`, so `iₕ` is clamped to `N - 1`, as in `riptide`.
"""
function crunch!(y::AbstractVector, x::AbstractVector, f::Real)
    f = Float64(f)  # k * f loses whole samples for large k in lower precision.
    N = length(x)
    n = length(y)
    f ≥ 1 || throw(ArgumentError("f = $f must be ≥ 1."))
    n ≤ floor(Int, N / f) || throw(
        DimensionMismatch(
            "y has $n samples, but at most $(floor(Int, N / f)) fit."
        ),
    )
    o = firstindex(x)  # Offset from a 0-based input index to an index into x.
    f == 1 && return copyto!(y, firstindex(y), x, o, n)
    for (k, j) in zip(0:(n - 1), eachindex(y))
        δₗ = k * f
        δₕ = δₗ + f
        iₗ = floor(Int, δₗ)
        iₕ = min(floor(Int, δₕ), N - 1)
        wₗ = (iₗ + 1) - δₗ
        wₕ = δₕ - iₕ
        Σ = wₗ * x[o + iₗ]
        @inbounds @simd for i in (iₗ + 1):(iₕ - 1)
            Σ += x[o + i]
        end
        Σ += wₕ * x[o + iₕ]
        y[j] = Σ
    end
    return y
end

"""
    crunch(x, f)

Downsample `x` by the real factor `f ∈ [1, N]`, returning `⌊N / f⌋` samples. Each output
sample is the (fractionally weighted) sum of the input samples it covers, so the total is
conserved up to the samples left over at the end.
"""
function crunch(x::AbstractVector, f::Real)
    f = Float64(f)
    N = length(x)
    1 ≤ f ≤ N || throw(ArgumentError("f = $f ∉ [1, $N]."))
    n = floor(Int, N / f)
    y = zeros(float(eltype(x)), n)
    return crunch!(y, x, f)
end

"""
    crunch(ts::TimeSeries, f) -> TimeSeries

Downsample the time series `ts` by the real factor `f`, as `crunch(x, f)`. The
result starts at the same time and is sampled every `f * sampletime(ts)`, with
the DM, reference frequency and header of `ts`.
"""
crunch(ts::TimeSeries, f::Real) = crunched(crunch(parent(ts), f), ts, f)

"""
    crunch!(y, ts::TimeSeries, f) -> TimeSeries

In-place version of `crunch(ts, f)`: fills `y` and returns it wrapped as a
`TimeSeries`.
"""
function crunch!(y::AbstractVector, ts::TimeSeries, f::Real)
    return crunched(crunch!(y, parent(ts), f), ts, f)
end

function crunched(y, ts, f)
    return TimeSeries(
        y, f * sampletime(ts), starttime(ts), dm(ts), info(ts), reffreq(ts)
    )
end

end
