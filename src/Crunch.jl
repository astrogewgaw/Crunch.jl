module Crunch

export crunch

using Printf

function crunch!(y, x, f)
    n = size(y, 1)
    N = size(x, 1)
    for k ∈ 1:n
        δₗ = k * f
        δₕ = δₗ + f
        iₗ = floor(Int64, δₗ)
        iₕ = min(floor(Int64, δₕ), N)
        wₗ = (iₗ + 1) - δₗ
        wₕ = δₕ - iₕ
        Σ = wₗ * x[iₗ]
        for i ∈ iₗ+1:iₕ-1
            Σ += x[i]
        end
        Σ += wₕ * x[iₕ]
        y[k] = Σ
    end
end

function crunch(x, f)
    N = size(x, 1)
    f = (0 < f <= N) ? f : throw(@sprintf "f ∉ (0, %d]." N)
    n = fld(N, f)
    y = zeros(eltype(x), Int64(n))
    crunch!(y, x, f)
    y
end

end
