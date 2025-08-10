# Chapter 2 — Additional Exercises

These exercises reinforce basic CUDA indexing, boundary checks, grid/block sizing, and memory access patterns.

Instructions:
- Use large sizes for timing to amortize overhead.
- Report averages over multiple runs.

1) Bounds Checks and Correctness
- Implement a vector add kernel with and without if (i &lt; n) and verify correctness on sizes not divisible by block size. Explain the observed behavior and performance differences.

2) Stride vs Coalescing
- Using the strided variant, sweep stride s ∈ {1, 2, 4, 8, 16, 32} for fixed n and block size. Measure runtime and interpret the trend in terms of memory coalescing.

3) Block Size Sweep
- For N = 10,000, 1,000,000, and 50,000,000, run with block sizes {64, 128, 256, 512, 1024}. For each, compute grid size, total launched threads, and idle threads. Summarize trade-offs.

4) Warp Size and “Nice” Blocks
- Query device properties (cudaGetDeviceProperties) and record warpSize. Discuss why choosing block sizes as multiples of warpSize is recommended.

5) Grid Dimension Limits (Optional)
- Experiment with extreme values of N and block sizes to observe any runtime errors or limits. Document max grid dimension observed on your device.

Notes:
- If results differ across devices, focus on reasoning about trends rather than absolute numbers.
