# Chapter 5 — Additional Exercises

These exercises deepen understanding of performance tuning, reductions, and occupancy.

1) Reduction Strategy Comparison
- Compare naive atomic vs block-level reduction with warp shuffles across N ∈ {1e6, 1e7, 5e7}. Report speedups and discuss memory contention.

2) Launch Configuration Tuning
- For reduction_warp_shuffles, sweep block sizes {128, 256, 512, 1024} and adjust grid to keep total threads high. Identify the sweet spot on your GPU.

3) Occupancy vs Performance
- Using occupancy_playground, vary threads per block and shared memory bytes (e.g., 0, 8KB, 32KB, 64KB). Discuss how occupancy changes correlate (or not) with runtime.

4) Launch Bounds Thought Exercise
- Discuss how __launch_bounds__ could limit registers and affect occupancy. Why doesn’t max occupancy always mean max performance?

5) Roofline-style Reasoning (Optional)
- Estimate if reduction is bandwidth- or compute-bound on your GPU. Back up your reasoning with simple measurements.
