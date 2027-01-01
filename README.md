<div align="center">
<h1><code>Crunch.jl</code></h1>
<h4><i>Real factor downsampling, in Julia.</i></h4>
<br/>

![License][license]
![GitHub Stars][stars]
[![Gitmoji Badge][gitmoji_badge]][gitmoji]
[![CI][ci_badge]][ci]
[![Coverage][coverage_badge]][coverage]
[![Code Style: Blue][blue_badge]][blue]
[![Code Style: Runic][runic_badge]][runic]

<br/>
</div>

<div align="justify">

This package allows downsampling an array by a real factor along a given dimension. That is, the factor by which you downsample does not need to be an integer; it can be any real number $f \in {\rm I\!R}$. The code in `Crunch.jl` is a reimplementation of the same concept in [**`riptide`**][riptide]. As per its documentation, the concept of downsampling by a real factor works as follows. Let $N$ be the number of input samples, $n$ the number of output samples, $f$ the downsampling factor, and $k _{\mathrm{max}} = n - 1$ the index of the last output sample. Let us also assume that the indices start at 0. Then, with respect to the input data, the x coordinate of the rising edge of the output sample index $k$ is $k \times f$, and that of the falling edge is $(k + 1) \times f$. Calculating the output sample $k$ requires reading input samples indices between $i _{\mathrm{min}}$ and $i _{\mathrm{max}}$ inclusive, given by:

$$
i _{\mathrm{min}} = \lfloor \left(k \times f \right) \rfloor \\
i _{\mathrm{max}} = \lfloor \left((k + 1) \times f \right) \rfloor
$$

Taking the floor of $i _{\mathrm{max}}$ is correct, since the input sample index $i$ covers the input coordinate range $(i, i + 1)$. We can calculate $n$ as $n = \lfloor \frac{N}{f} \rfloor$, but there is a caveat: when $f$ divides $N$, for the last output sample $k + 1 = n$, and we thus have $i _{\mathrm{max}} = N$. **Thus, we explicitly enforce $i _{\mathrm{max}} < N$ in the code.**

Install it by typing and running:

```bash
] add Crunch
```

in the Julia REPL.

## Usage

```julia
using Crunch

y = crunch(x, 2.5)         # ⌊N / 2.5⌋ samples
crunch!(y, x, 2.5)         # in place, into a vector of at most ⌊N / 2.5⌋ samples
```

Each output sample is the sum of the input samples it covers, with the two at its edges weighted by how much of them falls inside it, so the total is conserved, up to the samples left over at the end. The factor must be at least 1, and a factor of 1 copies the input.

A [**`TimeDomainRadioData.jl`**][tdd] `TimeSeries` is downsampled in the same way, and keeps its metadata: the result starts at the same time, is sampled every `f * sampletime(ts)`, and has the same DM, reference frequency and header:

```julia
using Crunch, TimeDomainRadioData

ts′ = crunch(ts, 2.5)      # a TimeSeries
crunch!(y, ts, 2.5)        # in place, returned as a TimeSeries
```

</div>

[gitmoji]: https://gitmoji.dev
[riptide]: https://github.com/v-morello/riptide
[tdd]: https://github.com/astrogewgaw/TimeDomainRadioData.jl
[gitmoji_badge]: https://img.shields.io/badge/gitmoji-%20😜%20😍-FFDD67.svg?style=for-the-badge
[stars]: https://img.shields.io/github/stars/astrogewgaw/Crunch.jl?style=for-the-badge
[license]: https://img.shields.io/github/license/astrogewgaw/Crunch.jl?style=for-the-badge
[ci]: https://github.com/astrogewgaw/Crunch.jl/actions/workflows/CI.yml
[ci_badge]: https://img.shields.io/github/actions/workflow/status/astrogewgaw/Crunch.jl/CI.yml?branch=main&label=CI&style=for-the-badge
[coverage]: https://codecov.io/gh/astrogewgaw/Crunch.jl
[coverage_badge]: https://img.shields.io/codecov/c/github/astrogewgaw/Crunch.jl?style=for-the-badge
[blue]: https://github.com/JuliaDiff/BlueStyle
[blue_badge]: https://img.shields.io/badge/code%20style-blue-4495d1.svg?style=for-the-badge
[runic]: https://github.com/fredrikekre/Runic.jl
[runic_badge]: https://img.shields.io/badge/code_style-%E1%9A%B1%E1%9A%A2%E1%9A%BE%E1%9B%81%E1%9A%B2-black?style=for-the-badge
