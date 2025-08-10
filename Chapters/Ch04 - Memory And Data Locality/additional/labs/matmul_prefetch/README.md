## Tiled Matrix Multiply with Prefetch (Double Buffer)

Learning objectives:
- Overlap shared memory loads with compute using double-buffered tiles.
- Compare performance vs single-buffered tiling.

Difficulty: Medium

Build:
- make

Run:
- ./matmul_prefetch &lt;N&gt; &lt;TILE:16|32&gt;

Example:
- ./matmul_prefetch 2048 32
