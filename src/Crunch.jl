module Crunch

export crunch, crunch!

"""
    crunch!(y, x, f)

Downsample `x` by the real factor `f ≥ 1` into `y`, where `length(y) ≤ ⌊N / f⌋`.

With 0-based indices, the output sample `k` covers the input coordinates `[k f, (k + 1) f)`.
The input sample `i` covers `[i, i + 1)`, so the output is the sum of the input samples
`iₗ = ⌊k f⌋` through `iₕ = ⌊(k + 1) f⌋`, with the two edge samples weighted by how much of them
falls inside the output sample. When `f` divides `N`, the last output sample has `iₕ = N`,
which is past the end of `x`; its weight is 0, so that edge term is skipped.
"""
function crunch!(y::AbstractVector, x::AbstractVector, f::Real)
    N = length(x)
    n = length(y)
    f ≥ 1 || throw(ArgumentError("f = $f must be ≥ 1."))
    n ≤ fld(N, f) || throw(DimensionMismatch("y has $n samples, but at most $(floor(Int, N / f)) fit."))
    o = firstindex(x) # Offset from a 0-based input index to an index into x.
    for (k, j) ∈ zip(0:n-1, eachindex(y))
        δₗ = k * f
        δₕ = δₗ + f
        iₗ = floor(Int, δₗ)
        iₕ = floor(Int, δₕ)
        wₗ = (iₗ + 1) - δₗ
        wₕ = δₕ - iₕ
        Σ = wₗ * x[o+iₗ]
        for i ∈ iₗ+1:min(iₕ - 1, N - 1)
            Σ += x[o+i]
        end
        (iₕ < N) && (Σ += wₕ * x[o+iₕ])
        y[j] = Σ
    end
    y
end

"""
    crunch(x, f)

Downsample `x` by the real factor `f ∈ [1, N]`, returning `⌊N / f⌋` samples. Each output
sample is the (fractionally weighted) sum of the input samples it covers, so the total is
conserved up to the samples left over at the end.
"""
function crunch(x::AbstractVector, f::Real)
    N = length(x)
    1 ≤ f ≤ N || throw(ArgumentError("f = $f ∉ [1, $N]."))
    n = floor(Int, N / f)
    y = zeros(float(eltype(x)), n)
    crunch!(y, x, f)
end

end
