## Histogram with Block-Privatized Bins (Shared Memory)

Learning objectives:
- Reduce global atomic contention by privatizing bins per block in shared memory.
- Understand merge-back to global histogram.

Difficulty: Medium

Build:
- make

Run:
- ./histogram_privatized_block &lt;n&gt; &lt;bins&gt; &lt;block&gt; &lt;grid&gt;

Example:
- ./histogram_privatized_block 16777216 256 256 120
