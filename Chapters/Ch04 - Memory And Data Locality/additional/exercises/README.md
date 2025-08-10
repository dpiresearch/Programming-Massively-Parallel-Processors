# Chapter 4 — Additional Exercises

These exercises deepen understanding of data locality, shared memory tiling, and coalescing.

1) Bank Conflicts
- Use the bank conflict demo to compare padded vs non-padded tiles for TILE ∈ {16, 32}. Measure runtime and discuss when padding helps.

2) Tile Shapes and Occupancy
- Vary TILE and block shapes (e.g., 16x16 vs 32x8) and measure performance. Discuss trade-offs between occupancy, bank conflicts, and coalescing.

3) Prefetching Efficiency
- Compare single-buffer vs double-buffer (prefetch) kernels across sizes N ∈ {512, 1024, 2048, 4096}. Explain trends and limits.

4) 2D Access Patterns
- For the coalescing patterns lab, vary block shapes (8x32, 16x16, 32x8). Hypothesize which shapes favor row-major and test.

5) Alignment and Padding
- Try adding padding columns to make each row width a multiple of 32. Measure changes in runtime for both kernels.

Optional:
- Use Nsight Systems/Compute to profile global memory transactions and shared memory bank conflicts to correlate metrics with performance.
