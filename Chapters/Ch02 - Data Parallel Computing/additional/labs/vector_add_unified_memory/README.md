## Vector Add (Unified Memory)

Learning objectives:
- Use cudaMallocManaged (Unified Memory) instead of explicit cudaMemcpy.
- Compare simplicity vs explicit memory management.

Difficulty: Easy

Build:
- make

Run:
- ./vec_um &lt;n&gt; &lt;block_size&gt;

Example:
- ./vec_um 1000000 256
