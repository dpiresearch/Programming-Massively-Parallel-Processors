## Vector Add (Strided Access)

Learning objectives:
- Explore the effect of strided access on memory coalescing and performance.
- Practice parameterizing stride and launch configuration.

Difficulty: Easy

Build:
- make

Run:
- ./vec_strided &lt;n&gt; &lt;stride&gt; &lt;block_size&gt;

Example:
- ./vec_strided 1000000 4 256
