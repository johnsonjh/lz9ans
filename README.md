<!-- Copyright (c) 2025-2026 Jeffrey H. Johnson <johnsonjh.dev@gmail.com> -->
<!-- Copyright (c) 2025-2026 The DPS8M Development Team -->
<!-- SPDX-License-Identifier: MIT -->
<!-- scspell-id: cdb21990-df71-11f1-82f3-80ee73e9b8e7 -->
<!-- vim: set cc=80 conceallevel=0 :-->
# LZ9ANS

<div align="center">
“Entropy is a figure of speech, then… a&nbsp;metaphor.”<br>
&nbsp;&nbsp;—&nbsp;John Nefastis (Pynchon, <i>The Crying of Lot&nbsp;49</i>)
</div>

---

**LZ9ANS** is a **9‑bit**
[**LZ77**](https://en.wikipedia.org/wiki/LZ77_and_LZ78) +
[**tANS**](https://en.wikipedia.org/wiki/Asymmetric_numeral_systems) codec
designed to efficiently compress **9‑bit** mainframe input data (*e.g.*,
**Multics**, **OS2200**) to standard **8‑bit** portable output streams in
hardware and&nbsp;software.

---

<!-- toc -->

- [Overview](#overview)
- [Specification](#specification)
- [Building](#building)
  * [ANSI C89](#ansi-c89)
  * [Microsoft Windows](#microsoft-windows)
    + [MSVC](#msvc)
    + [MinGW‑w64](#mingw%E2%80%91w64)
  * [Multics PL/1](#multics-pl1)
- [Contributing](#contributing)
- [Notes](#notes)
- [Code statistics](#code-statistics)
- [References](#references)
- [License](#license)

<!-- tocstop -->

## Overview

The **LZ9ANS** codec features two window sizes (32&nbsp;KiB and 64&nbsp;KiB),
deterministic runtime memory usage (with one thread, compressing in
663&nbsp;KiB or 855&nbsp;KiB, and decompressing in 209&nbsp;KiB or
273&nbsp;KiB), 8‑bit data compatibility, word‑aligned offset optimizations for
data with 36‑bit boundaries, and fast decompression&nbsp;speeds.

**LZ9ANS** uses a custom table‑based asymmetric numeral system (tANS)
implementation.  Its state transitions and decoding‑table organization follow
the same general approach used by **Finite State Entropy** (FSE), but its
descriptor encoding, table conventions, and output bitstream representation are
original and specific to **LZ9ANS**, with frequency normalization based on
K.&nbsp;Szewczyk’s Linear KL‑Optimal&nbsp;method.

The algorithm may be tuned to favor saving time or space, with the ANSI C89
reference implementation offering nine different compression profiles: four
*fast*, four *tight*, and one&nbsp;*maximum*.

**LZ9ANS** is capable of highly parallel compression and modestly parallel
decompression, with the reference implementation providing single‑threaded and
multi‑threaded encoder and decoder&nbsp;variants.

The overall codec architecture was deliberately engineered with both
performance and hardware friendliness in mind, sometimes to the detriment of
compression ratio: memory usage is deterministic, all per‑block lengths and
storage requirements are explicitly bounded (symbols per block, payload and
descriptor sizes, and window sizes), ANS state is reset independently for each
block, decode tables change only through explicit descriptors, `LIT` symbol
decoding is independent of history and previously
emitted&nbsp;output,&nbsp;etc.

These intentional design choices provide a predictable resource envelope and
explicit block‑level control, making **LZ9ANS** well suited to efficient
hardware implementations in ASIC and FPGA environments.  Achieving high
throughput will still require careful handling of the sequential dependencies
in entropy decoding and LZ match&nbsp;processing.

## Specification

* A 12‑page white paper,
  “**LZ9ANS: A High‑Performance Modern 9‑bit Compression Architecture**”
  (*view&nbsp;PDF*:
  [GitLab](https://gitlab.com/johnsonjh/lz9ans/-/raw/master/docs/lz9ans_wp/lz9ans_wp.pdf?inline=true),
  [GitHub](https://raw.githubusercontent.com/johnsonjh/lz9ans/master/docs/lz9ans_wp/lz9ans_wp.pdf)),
  details the codec design, with a focus on the features that are most valuable
  when developing independent, compatible production&nbsp;implementations.

* See the [`docs/FORMAT.md`](docs/FORMAT.md) document for the
  complete&nbsp;specification.

## Building

### ANSI C89

**LZ9ANS** needs **only an ANSI&nbsp;C89 compiler** (and optionally **GNU**
**Make**) to build on essentially any UNIX‑like platform.  It is **highly**
**recommended** to use **GNU GCC**, **LLVM Clang**, or the **Microsoft Visual**
**Studio C/C++ compiler** for the best overall experience and performance, but
**any C89‑conforming compiler** should&nbsp;suffice.

* When building the default target with `make`, a multithreaded build (using
  POSIX threads) is tried first, and if that fails, a non‑threaded build is
  attempted.  To build a native binary, just run `make` (or&nbsp;`gmake`):

  ```sh
  make
  ```

  * To explicitly build **without**&nbsp;threads:

    ```sh
    make lz9ans THREADS="none"
    ```

  * To explicitly build **with** POSIX&nbsp;threads:

    ```sh
    make lz9ans THREADS="pthreads"
    ```

* The `CC` variable can be used to specify a compiler, and various other
  environment variables (*i.e.*, `THREAD_CFLAGS`, `THREAD_LDFLAGS`,
  `EXTRA_CFLAGS`, `EXTRA_LDFLAGS`) can be set to influence the build,
  for&nbsp;example:

  * To build using **Oracle Studio C/C++** 12.6 on 64‑bit Solaris&nbsp;11.4:

    ```sh
    env CC="suncc" THREAD_CFLAGS= THREAD_LDFLAGS= \
        EXTRA_CFLAGS="-m64" gmake
    ```

  * To build using **IBM XL C/C++** V16.1 on 64‑bit IBM AIX 7.1 TL4
    and&nbsp;later:

    ```sh
    env OBJECT_MODE="64" THREAD_CFLAGS= THREAD_LDFLAGS= \
        EXTRA_CFLAGS="-q64" CC="xlc_r" gmake
    ```

  * To build using **GNU GCC** on 64‑bit IBM AIX 7.1 TL4 and&nbsp;later:

    ```sh
    env OBJECT_MODE="64" CC="gcc" \
        EXTRA_CFLAGS="-maix64" gmake
    ```

  * To build using **DMD ImportC** (tested on Linux with DMD&nbsp;v2.114.0):

    ```sh
    dmd -inline -betterC -nothrow -fPIC -fPIE \
        -O -release -check="off" -boundscheck="off" \
        -verrors="0" lz9ans.c -P-DLZ9ANS_PTHREAD
    ```

* The CRC‑32/ISO‑HDLC hardware acceleration code is *not* strictly
  C89‑conforming.  If it causes you issues when compiling, you should define
  `LZ9ANS_NO_CRC32_HW` to exclude&nbsp;it.

* MS‑DOS (non‑threaded) builds using recent versions of
  [**DJGPP**](https://www.delorie.com/djgpp/) *are*&nbsp;supported.

* Other compilers tested and known to work correctly include **Open64**,
  **CompCert&nbsp;C**, **Chamois‑CompCert&nbsp;C**,
  **NVIDIA&nbsp;HPC&nbsp;SDK&nbsp;C/C++**, and **PCC** (the
  **Portable&nbsp;C&nbsp;Compiler**).

* Advanced users should review the [`GNUmakefile`](GNUmakefile) to see all
  available targets and&nbsp;options.

* ***Most users don’t need to do any of this***, and can simply run `make`
  (or `gmake`) to build&nbsp;**LZ9ANS**.

### Microsoft Windows

#### MSVC

* To build a “*Winthread*”‑enabled binary for Windows using a recent version of
  the **Microsoft Visual Studio C/C++ compiler**, from a **Developer Command
  Prompt for Visual Studio**&nbsp;window,&nbsp;run:

  ```sh
  msvcbuild.bat
  ```

#### MinGW‑w64

* To build a “*WinPthread*”‑enabled binary for Windows using a recent version
  of the **GCC MinGW‑w64 compiler** (64‑bit and 32‑bit are
  both&nbsp;supported),&nbsp;run:

  ```sh
  env CC="x86_64-w64-mingw32ucrt-gcc" make
  ```

  **NB**: Your **GCC MinGW‑w64 compiler** may be named differently (*e.g.*,
  `x86_64‑w64‑mingw32‑gcc`, `i686‑w64‑mingw32‑gcc`).

### Multics PL/1

An *experimental* [work‑in‑progress implementation](multics/) is available for
**Multics**, written in **Multics&nbsp;PL/1**.  It is being developed on
**Multics&nbsp;MR12.9** using **Release 33f** of the
**Multics&nbsp;PL/1&nbsp;compiler**.

* To build the experimental
  **Multics&nbsp;PL/1&nbsp;**implementation,&nbsp;run:

  ```
  >sl3p>cc>e>make
  ```

  * The normal build enables full optimization (`‑ot`), but with the symbol
    table (`‑tb`) and debug data (`‑db`) options enabled; it is recommended
    that release builds disable these&nbsp;options.
  * See the [`multics/Makefile`](multics/Makefile) for more&nbsp;information.

## Contributing

* Do **not** open unsolicited pull requests with large amounts of
  LLM‑generated code.  These will be immediately&nbsp;rejected.

* Usage of AI (artificial intelligence) tools by contributors *is* currently
  permitted, subject to the same terms and conditions as the
  [LLVM AI Tool Use Policy](https://llvm.org/docs/AIToolPolicy.html) (last
  reviewed `2026‑12-21`), but this permission may be withdrawn at any time and
  without&nbsp;notice.

* In addition to the terms and conditions of the
  [LLVM AI Tool Use Policy](https://llvm.org/docs/AIToolPolicy.html), all usage
  of any large languages model or other generative artificial intelligence
  tool ***must*** include a note *in the contributed source code*
  (*e.g.*,&nbsp;`AI/LLM code generation was used for this file [or function]`).

## Notes

The author gratefully acknowledges the use of the **REDUCE Computer Algebra
System**, which was instrumental in the prototyping, design evaluation, and
early testing phases of this&nbsp;work.

## Code statistics

Code statistics (*table excludes tests*) 📈 generated
by&nbsp;[`scc`](https://github.com/boyter/scc):

<!-- scc-start -->
<table id="scc-table">
        <thead><tr>
                <th>Language</th>
                <th>Files</th>
                <th>Lines</th>
                <th>Blank</th>
                <th>Comment</th>
                <th>Code</th>
                <th>Complexity</th>
                <th>Bytes</th>
                <th>Uloc</th>
        </tr></thead>
        <tbody><tr>
                <th>C</th>
                <th>1</th>
                <th>13594</th>
                <th>2307</th>
                <th>378</th>
                <th>10909</th>
                <th>2271</th>
                <th>367227</th>
                <th>6278</th>
        </tr><tr>
                <th>PL/1</th>
                <th>1</th>
                <th>11308</th>
                <th>2463</th>
                <th>430</th>
                <th>8415</th>
                <th>1126</th>
                <th>317623</th>
                <th>5724</th>
        </tr><tr>
                <th>Markdown</th>
                <th>2</th>
                <th>2825</th>
                <th>634</th>
                <th>0</th>
                <th>2191</th>
                <th>0</th>
                <th>144383</th>
                <th>2152</th>
        </tr><tr>
                <th>Makefile</th>
                <th>3</th>
                <th>484</th>
                <th>90</th>
                <th>119</th>
                <th>275</th>
                <th>30</th>
                <th>17319</th>
                <th>258</th>
        </tr><tr>
                <th>C Header</th>
                <th>1</th>
                <th>337</th>
                <th>42</th>
                <th>42</th>
                <th>253</th>
                <th>49</th>
                <th>10223</th>
                <th>207</th>
        </tr><tr>
                <th>ALM</th>
                <th>1</th>
                <th>312</th>
                <th>52</th>
                <th>24</th>
                <th>236</th>
                <th>0</th>
                <th>9310</th>
                <th>100</th>
        </tr><tr>
                <th>Bindfile</th>
                <th>1</th>
                <th>39</th>
                <th>10</th>
                <th>23</th>
                <th>6</th>
                <th>0</th>
                <th>1097</th>
                <th>23</th>
        </tr><tr>
                <th>Batch</th>
                <th>1</th>
                <th>21</th>
                <th>2</th>
                <th>17</th>
                <th>2</th>
                <th>0</th>
                <th>955</th>
                <th>16</th>
        </tr></tbody>
        <tfoot><tr>
                <th>Total</th>
                <th>11</th>
                <th>28920</th>
                <th>5600</th>
                <th>1033</th>
                <th>22287</th>
                <th>3476</th>
                <th>868137</th>
                <th>14707</th>
        </tr></tfoot></table>
<!-- scc-end -->

## References

* J. Ziv and A. Lempel,
  “**A Universal Algorithm for Sequential Data Compression**,”
  *IEEE Trans. Inf. Theory*, vol.&nbsp;23, no.&nbsp;3, pp.&nbsp;337–343,
  May 1977,
  [doi:&nbsp;10.1109/TIT.1977.1055714](http://dx.doi.org/10.1109/TIT.1977.1055714).

* J. Duda,
  “**Asymmetric numeral systems**,” 2009,
  [arXiv:0902.0271](https://arxiv.org/abs/0902.0271).

* J. Duda,
  “**Asymmetric numeral systems: entropy coding combining speed of
  Huffman coding with compression rate of arithmetic coding**,” 2013,
  [arXiv:1311.2540](https://arxiv.org/abs/1311.2540).

* Y. Collet and M. Kucherawy,
  “**Zstandard Compression**,”
  *Internet Engineering Task Force (IETF), Request for Comments (RFC) 8878*,
  Feb. 2021, [doi:&nbsp;10.17487/RFC8878](http://dx.doi.org/10.17487/RFC8878).

* Y. Collet,
  “**Finite State Entropy**,” 2013–2024,
  [New Generation Entropy coders](https://github.com/cyan4973/finitestateentropy).

* K. Szewczyk,
  “**Linear KL–Optimal Frequency Normalisation**,” 2026,
  [arXiv:2605.00579](https://arxiv.org/abs/2605.00579).

* V. Gopal, E. Ozturk, J. Guilford, G. Wolrich, W. K. Feghali, and M. G. Dixon,
  “**Fast CRC Computation for Generic Polynomials Using `PCLMULQDQ`
  Instruction**,” *Intel Corporation*, *White Paper*, Order No. 323102,
  Dec. 2009,
  [Fossies:&nbsp;`crc‑pclmulqdq.pdf`](https://fossies.org/linux/zlib-ng/doc/crc-pclmulqdq.pdf).

* E. L. Glaser, J. F. Couleur, and G. A. Oliver,
  “**System design of a computer for time–sharing applications**,” in
  *Proceedings of the November 30–December 1, 1965, Fall Joint Computer
  Conference, Part&nbsp;I* (AFIPS&nbsp;’65), pp.&nbsp;197–202,
  [doi:&nbsp;10.1145/1463891.1463913](http://dx.doi.org/10.1145/1463891.1463913).

* A. C. Hearn, A. C. Norman, *et&nbsp;al*.,
  “**REDUCE Computer Algebra System**,” 1968–2026,
  [Reduce Algebra&nbsp;Project](https://reduce-algebra.sourceforge.io/).

## License

* **LZ9ANS** is made available under the terms of the
  [MIT&nbsp;License](LICENSE).
* Some miscellaneous files are distributed under [other licenses](LICENSES).
* An [SPDX Software Bill of Materials](SBOM.spdx) is provided.
