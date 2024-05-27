<div align="center">
<h1><code>Crunch.jl</code></h1>
<h4><i>Real factor downsampling, in Julia.</i></h4>
<br/>

![License][license]
![GitHub Stars][stars]
[![Gitmoji Badge][gitmoji_badge]][gitmoji]

<br/>
</div>

<div align="justify">

This package allows downsampling an array by a real factor along a given dimension. That is, the factor by which you downsample does not need to be an integer; it can be any real number $f \in {\rm I\!R}$. The code in `Crunch.jl` is a reimplementation of the same concept in [**`riptide`**][riptide]. As per it's documentation, the concept of downsampling by a real factor works as follows. Let $N$ be the number of input samples, $n$ the number of output samples, $f$ the downsampling factor, and $k _{\mathrm{max}} = n - 1$ the index of the last output sample. Let us also assume that the indices start at 0. Then, with respect to the input data, the x coordinate of the rising edge of the output sample index $k$ is $k \times f$, and that of the falling edge is $(k + 1) \times f$. Calculating the output sample $k$ rerquires reading input samples indices between $i _{\mathrm{min}}$ and $i _{\mathrm{max}}$ inclusive, given by:

$$
i _{\mathrm{min}} = \lfloor \left(k \times f \right) \rfloor \\
i _{\mathrm{max}} = \lfloor \left((k + 1) \times f \right) \rfloor
$$

Taking the floor of $i _{\mathrm{max}}$ is correct, since the input sample index $i$ covers the input coordinate range $(i, i + 1)$. We can calculate $n$ as $n = \lfloor \frac{N}{f} \rfloor$, but there is a caveat: when $f$ divides $N$, for the last output sample $k + 1 = n$, and we thus gave $i _{\mathrm{max}} = N$. **Thus, we explicitly enforce $i _{\mathrm{max}} < N$ in the code.**

</div>

[gitmoji]: https://gitmoji.dev
[riptide]: https://github.com/v-morello/riptide
[gitmoji_badge]: https://img.shields.io/badge/gitmoji-%20😜%20😍-FFDD67.svg?style=for-the-badge
[stars]: https://img.shields.io/github/stars/astrogewgaw/Crunch.jl?style=for-the-badge
[license]: https://img.shields.io/github/license/astrogewgaw/Crunch.jl?style=for-the-badge
