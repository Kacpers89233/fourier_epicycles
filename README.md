# Fourier Epicycles

A MATLAB project that takes a black-and-white drawing and redraws its outline using nothing but rotating arrows (epicycles). The arrows come from a Fourier series whose coefficients are computed with our own numerical integration, DFT and FFT code. The project also measures how accurate and how fast these methods are.

<p align="center">
  <img src="output_data/plots/epicycles.gif" width="480" alt="Animation: a chain of rotating arrows traces the drawing"><br>
  <em>257 rotating arrows redrawing a test drawing (<code>M = 512</code>, <code>N = 128</code>)</em>
</p>

| Input drawing | Reconstruction error vs. number of harmonics |
|:---:|:---:|
| <img src="contours/Test_contour_3.png" width="240" alt="Input drawing: a looped arrow"> | <img src="output_data/plots/bledy_Test_contour_3_M1024.png" width="540" alt="MSE and relative error falling as N grows"> |

## How it works

1. **Read the drawing.** The outline is extracted from a PNG and sampled at `M` roughly evenly spaced points, each stored as a complex number `x + iy`.
2. **Compute the Fourier coefficients.** Each coefficient describes one arrow: its length, starting angle and rotation speed.
3. **Add the arrows up.** Arrows with frequencies from `-N` to `N` are joined tip to tail, and the tip of the last one traces the drawing.

$$z(t) \approx \sum_{n=-N}^{N} c_n e^{2\pi i n t}, \qquad c_n = \int_0^1 z(t) e^{-2\pi i n t} dt$$

Two parameters appear throughout the project:

| Parameter | Meaning | Constraint |
|:---:|---|---|
| `M` | number of points sampled from the outline | power of 2 |
| `N` | number of harmonics, which gives `2N + 1` arrows | `N < M/2` |

## Quick start

You need MATLAB R2022a or newer. No additional toolboxes are used.

```bash
git clone https://github.com/Kacpers89233/fourier_epicycles.git
```

Open the project folder in MATLAB and run:

```matlab
setup        % once per MATLAB session: adds the project folders to the path
visualize    % plays the epicycle animation
```

Then run any of the experiments:

```matlab
errors_comparison
method_comparison
time_comparison
```

Each experiment shows its plots and saves the results to `output_data/`, overwriting earlier results for the same settings.

### Try your own drawing

Put a colour-mode (RGB) PNG with one dark, connected shape on a light background in `contours/`. Then change the settings at the top of `visualize.m`:

| Setting | Meaning |
|---|---|
| `plik` | file name of the drawing |
| `M`, `N` | number of points and harmonics |
| `obiegi` | number of times the outline is traced |
| `zapisz_gif` | set to `true` to save the animation as `epicykle.gif` (slow: every frame is exported) |

Only the longest outline in the image is traced, so separate shapes and inner holes are ignored.

## Project structure

```text
fourier_epicycles/
├── setup.m                      # run first: sets up the paths
├── visualize.m                  # epicycle animation
├── picture_reader.m             # PNG → M points on the outline
│
├── analysis/                    # experiments, ready to run
│   ├── errors_comparison.m      # error vs. number of harmonics
│   ├── method_comparison.m      # rectangle rule vs. Simpson's rule
│   └── time_comparison.m        # running time of DFT vs. FFT
│
├── maths/                       # numerical methods used by the scripts
│   ├── transforms/              # DFT (loops), DFT (matrix), recursive FFT
│   ├── methods/                 # rectangle and Simpson integration
│   └── errors/                  # reconstruction and error measures
│
├── contours/                    # six test drawings
├── output_data/
│   ├── plots/                   # saved plots
│   └── tables/                  # saved tables (.xlsx, .csv, .png)
│
└── project_description_english.docx   # project brief (Polish: project_description.docx)
```

## Experiments

Labels in the plots and tables are in Polish; the captions below explain what they show.

### `errors_comparison` – how many arrows are enough?

Reconstructs one drawing with `N` from 1 to 256 (`M = 1024`) and reports the mean squared error and the relative error.

**Result:** the error falls quickly at first and then levels off. It drops from 50% at `N = 1` to about 1% at `N = 32` (65 arrows), while going up to `N = 256` only lowers it to 0.4%. The plot is at the top of this page.

### `method_comparison` – rectangle rule or Simpson's rule?

Computes the coefficients with both integration rules and compares the relative error of the resulting reconstructions (`M = 1024`).

**Result:** the simpler method wins. Both give nearly identical errors for small `N`, but as `N` approaches `M/2`, Simpson's error climbs to 33% while the rectangle rule's falls to 0.02%. Simpson's alternating weights (4, 2, 4, 2, …) leak the large low-frequency coefficients into the highest frequencies. The rectangle rule on evenly spaced points is exactly the DFT, so it has no such problem.

<img src="output_data/plots/metody_Test_contour_2_M1024_zblizenie.png" width="600" alt="Relative error for N from 300 to 511: rectangle rule and Simpson's rule">

*Relative error for `N` from 300 to 511. Solid blue: rectangle rule. Dashed orange: Simpson's rule.*

### `time_comparison` – how much faster is the FFT?

Times four implementations on the same drawing, for `M` from 16 to 4096.

| Implementation | `M = 1024` | `M = 4096` |
|---|---:|---:|
| DFT, nested loops | 98.7 ms | not measured |
| DFT, matrix form | 9.3 ms | 107.9 ms |
| Our recursive FFT | 3.0 ms | 12.4 ms |
| MATLAB's built-in `fft` | 0.005 ms | 0.016 ms |

**Result:** the DFT needs on the order of `M²` operations and the FFT only `M log M`, so the gap widens as `M` grows. At `M = 4096` our FFT is about 9 times faster than the matrix DFT. MATLAB's optimised `fft` remains far ahead of both. Exact times depend on the computer.

<img src="output_data/plots/czas_dft_fft_Test_contour_3.png" width="600" alt="Running time of the DFT and FFT implementations as a function of M">

*Running time in seconds. Blue: loop DFT. Orange: matrix DFT. Yellow: our FFT. Purple: built-in `fft`.*

## License

Released under the [MIT License](LICENSE).
