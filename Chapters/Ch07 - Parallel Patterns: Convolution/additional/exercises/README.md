# Chapter 7 — Additional Exercises

1) Boundary Strategy Comparison
- Run clamp, mirror, and zero with radius r ∈ {1, 2, 3}. Compare output histograms or mean absolute differences.

2) Block Shapes
- Test 8x32, 16x16, 32x8 blocks. Which shapes give best runtime and why?

3) Separable Convolution (Optional)
- Implement 1D horizontal then vertical passes and compare runtime vs 2D kernel.

4) Halo Loading Work Division
- Change tile loading loop to vary how threads load halos; measure any impact.

5) Shared Memory Footprint
- For fixed W,H,r, vary block size and compute shared memory usage. Relate to occupancy using device limits.
