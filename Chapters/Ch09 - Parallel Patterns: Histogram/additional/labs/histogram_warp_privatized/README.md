## Histogram with Warp-Privatized Bins

Learning objectives:
- Further reduce contention by privatizing bins per warp.
- Compare against block-privatized approach.

Difficulty: Medium

Build:
- make

Run:
- ./histogram_warp_privatized &lt;n&gt; &lt;bins&gt; &lt;block&gt; &lt;grid&gt;

Example:
- ./histogram_warp_privatized 16777216 256 256 120
