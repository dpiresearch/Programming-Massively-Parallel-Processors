# Chapter 9 — Additional Exercises

1) Strategy Comparison
- Compare atomic baseline, block-privatized, and warp-privatized histograms across bin counts {16, 64, 256, 1024}. Discuss contention vs shared memory usage.

2) Shared Memory Footprint
- For warp privatization, compute required shared memory per block and identify limits for different bin counts and blocks.

3) Non-uniform Distributions
- Generate skewed inputs (e.g., 90% of values in 10% of bins). Measure how strategies behave under skew.

4) Cache Effects (Optional)
- Try L2-friendly access (contiguous chunks per thread) vs scattered accesses to see any impact.
