# Image Recovery with Iterative SVD in MATLAB

A grayscale image-recovery demo based on iterative low-rank reconstruction. The program treats near-black pixels as missing, estimates them with a truncated singular value decomposition (SVD), and preserves the values of the observed pixels.

## Road-sign example

The two recovery panels are original MATLAB outputs extracted from the project presentation. In this example, the rank-10 result shows a cleaner arrow outline, while the rank-60 result retains more of the speckled texture. The supplied image on the left is the input bundled with the demo.

| Damaged input | Rank 10 | Rank 60 |
| --- | --- | --- |
| ![Damaged grayscale road sign](data/untitled1.png) | ![Original MATLAB output with rank 10](figures/matlab-rank-10.jpg) | ![Original MATLAB output with rank 60](figures/matlab-rank-60.jpg) |

## Run in MATLAB

1. Open the repository folder in MATLAB.
2. Run `run_svd_recovery` in the Command Window.

The script loads `data/untitled1.png`, uses a threshold of `0.01` on a 0-to-1 intensity scale, and runs both ranks for 20 iterations. It opens figures for the input, mask, reconstructions, singular values, and convergence, then writes `results/recovered-rank-10.png` and `results/recovered-rank-60.png`. You can edit `ranks`, `numIter`, and `threshold` near the top of the script. [MATLAB source](run_svd_recovery.m)

For the bundled input, an independent numerical check found that approximately **28.3%** of pixels are masked and that the first 10 singular values account for approximately **73.5%** of the input's squared singular-value energy. The script prints both quantities from the file it actually reads.

## Recovery method

1. Convert the input to grayscale and normalize its intensity to the range 0–1.
2. Mark pixels at or below the threshold as missing. Fill these pixels initially with the mean of the observed pixels.
3. Keep the top `k` singular components, reconstruct the image, restore the observed pixel values, and clip the intensity to 0–1.
4. Repeat for the chosen number of iterations and record the relative Frobenius-norm change between consecutive estimates.

The threshold assumes damage appears as dark pixels. Genuine dark parts of the scene can also enter the mask. The convergence curve measures changes between estimates. Measuring recovery accuracy would require a clean reference image.

## Original MATLAB diagnostics

These captures are from the presentation run. The energy plot marks about 81.4% at rank 10, and the convergence plot shows an 80-iteration run with a marker at iteration 20. The numbers printed by the bundled demo are computed from its supplied input and settings.

| Singular values and cumulative energy | Relative change by iteration |
| --- | --- |
| ![Original MATLAB singular-value and cumulative-energy plot](figures/matlab-singular-values-energy.png) | ![Original MATLAB convergence plot with a marker at iteration 20](figures/matlab-convergence.png) |

[MATLAB documentation for `svd`](https://www.mathworks.com/help/matlab/ref/double.svd.html) · [Background on low-rank recovery by singular value projection](https://proceedings.neurips.cc/paper/2010/hash/08d98638c6fcd194a4b1e6992063e944-Abstract.html)
