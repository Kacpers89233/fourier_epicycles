# Fourier Epicycles

A MATLAB project that takes a black-and-white drawing and redraws its outline using nothing but rotating arrows (epicycles). The arrows come from a Fourier series whose coefficients are computed with our own numerical integration, DFT and FFT code. The project also measures how accurate and how fast these methods are.

You can also draw your own object: take a photo, describe what is on it, and Claude turns it into a contour for the epicycles. See [Draw your own object from a photo](#draw-your-own-object-from-a-photo).

<p align="center">
  <img src="output_data/plots/epicycles_dual_arrows.gif" width="480" alt="Animation: a chain of rotating arrows traces a forked arrow sign"><br>
  <em>257 rotating arrows redrawing <code>dual_arrows.png</code> (<code>M = 512</code>, <code>N = 128</code>)</em>
</p>

| Input drawing | Reconstruction error vs. number of harmonics |
|:---:|:---:|
| <img src="contours/dual_arrows.png" width="240" alt="Input drawing: an arrow that forks into two arrows"> | <img src="output_data/plots/errors_dual_arrows_M1024.png" width="540" alt="MSE and relative error falling as N grows"> |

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

Only the longest outline in the image is traced, so separate shapes and inner holes are ignored.

## Draw your own object from a photo

`photo_to_contour` turns a photo into a contour ready for `visualize`. Claude looks at the photo and outlines the object you describe, then `tools/cut_silhouette.py` finds its exact edge, smooths it and saves a black silhouette in `contours/`. Claude checks the result and corrects the outline if needed.

| Photo | Drawn by epicycles |
|:---:|:---:|
| <img src="output_data/plots/glove_photo.jpg" width="270" alt="Photo of a black glove on a wooden table"> | <img src="output_data/plots/glove_epicycles.gif" width="360" alt="Animation: rotating arrows draw the outline of the glove"> |

*A photo of a glove and the epicycles drawing its contour (`M = 512`, `N = 128`).*

**One-time setup**

1. Install the Python packages (Python 3 is needed):
   ```bash
   python -m pip install -r requirements.txt
   ```
2. Install [Claude Code](https://code.claude.com/docs/en/setup) in PowerShell:
   ```powershell
   irm https://claude.ai/install.ps1 | iex
   ```
3. Run `claude` once and log in with your Claude subscription (a paid plan such as Pro). Do not choose an Anthropic Console / API account, which is billed separately.
4. Restart MATLAB, so it can find the `claude` command.

**Drawing an object**

Create a `photos/` folder in the project yourself (it is not in the repository, because git ignores it), put the photo there and run:

```matlab
setup
photo_to_contour("photos/mug.jpg", "White mug on a desk")
```

It usually takes up to a few minutes. A window then shows the outline on the photo next to the silhouette, which is saved as `contours/mug.png` (or `mug_2.png`, … if that name is taken). Set `plik = 'mug.png'` in `visualize.m` and run `visualize`.

Tips for a good result:

- the object should be **large, sharp and contrasting with the background**: let it fill most of the photo, keep it in focus and put it on a background of a clearly different colour or brightness (e.g. a dark object on a light table),
- one object, whole in the frame,
- avoid objects with holes or loops (a mug handle, scissors, a key ring): only the outer outline is drawn, so the holes are filled in and the shape loses its character,
- soft light without strong shadows,
- `.jpg`, `.png` or `.webp` (convert iPhone `.heic` photos first),
- a short description, optionally with where the object is ("the black glove on the left").

Each run uses a small part of your Claude usage limit: about 2% of the Pro plan's 5-hour limit with Opus 5.5 at medium effort.

## Project structure

```text
fourier_epicycles/
├── setup.m                      # run first: sets up the paths
├── visualize.m                  # epicycle animation
├── picture_reader.m             # PNG → M points on the outline
├── photo_to_contour.m           # photo → contour, with Claude Code
├── requirements.txt             # Python packages for tools/ (+ how to install Claude Code)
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
├── tools/
│   └── cut_silhouette.py        # cuts the object out of a photo, used by photo_to_contour
│
├── contours/                    # input drawings (dual_arrows.png)
├── photos/                      # your photos and their previews (create it yourself, ignored by git)
├── output_data/
│   ├── plots/                   # saved plots, the GIFs and the glove photo from this README
│   └── tables/                  # saved tables (.xlsx, .csv, .png)
│
└── project_description_english.docx   # project brief (Polish: project_description.docx)
```

## Experiments

### `errors_comparison` – how many arrows are enough?

Reconstructs one drawing with `N` from 1 to 256 (`M = 1024`) and reports the mean squared error and the relative error.

**Result:** the error falls quickly at first and then levels off. For `dual_arrows.png` it drops from 54% at `N = 1` to about 0.8% at `N = 32` (65 arrows), while going up to `N = 256` only lowers it to 0.25%. The plot is at the top of this page.

### `method_comparison` – rectangle rule or Simpson's rule?

Computes the coefficients with both integration rules and compares the relative error of the resulting reconstructions (`M = 1024`).

**Result:** the simpler method wins. Both give nearly identical errors for small `N`, but as `N` approaches `M/2`, Simpson's error climbs to 33% while the rectangle rule's falls to 0.003% (`dual_arrows.png`, `N = 511`). Simpson's alternating weights (4, 2, 4, 2, …) leak the large low-frequency coefficients into the highest frequencies. The rectangle rule on evenly spaced points is exactly the DFT, so it has no such problem.

<img src="output_data/plots/methods_dual_arrows_M1024_zoom.png" width="600" alt="Relative error for N from 300 to 511: rectangle rule and Simpson's rule">

*Relative error for `N` from 300 to 511. Solid blue: rectangle rule. Dashed orange: Simpson's rule.*

### `time_comparison` – how much faster is the FFT?

Times four implementations on the same drawing, for `M` from 16 to 4096.

| Implementation | `M = 1024` | `M = 4096` |
|---|---:|---:|
| DFT, nested loops | 101.6 ms | not measured |
| DFT, matrix form | 9.2 ms | 109.5 ms |
| Our recursive FFT | 3.0 ms | 12.7 ms |
| MATLAB's built-in `fft` | 0.005 ms | 0.016 ms |

**Result:** the DFT needs on the order of `M²` operations and the FFT only `M log M`, so the gap widens as `M` grows. At `M = 4096` our FFT is about 9 times faster than the matrix DFT. MATLAB's optimised `fft` remains far ahead of both. Exact times depend on the computer.

<img src="output_data/plots/time_dft_fft_dual_arrows.png" width="600" alt="Running time of the DFT and FFT implementations as a function of M">

*Running time in seconds. Blue: loop DFT. Orange: matrix DFT. Yellow: our FFT. Purple: built-in `fft`.*

## License

Released under the [MIT License](LICENSE).
