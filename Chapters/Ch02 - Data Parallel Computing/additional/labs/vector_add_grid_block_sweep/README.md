## Vector Add (Grid/Block Sizing Explorer)

Learning objectives:
- Observe how blockDim affects grid size, launched threads, and idle threads.
- Build intuition around multiples of warp size and simple utilization math.

Difficulty: Easy

Build:
- make

Run:
- ./vec_sweep &lt;n&gt; &lt;block_size&gt;

Example:
- ./vec_sweep 1000000 512
