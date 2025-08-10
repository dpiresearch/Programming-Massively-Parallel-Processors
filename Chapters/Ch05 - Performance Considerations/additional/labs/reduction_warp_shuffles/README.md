## Reduction with Warp Shuffles (vs Naive Atomics)

Learning objectives:
- Implement an efficient block-level reduction using __shfl_down_sync.
- Compare against a naive global atomic approach.

Difficulty: Medium

Build:
- make

Run:
- ./reduction_warp_shuffles &lt;n&gt; &lt;block&gt; &lt;grid&gt; &lt;mode:0=shfl,1=naive&gt;

Examples:
- ./reduction_warp_shuffles 16777216 256 120 0
- ./reduction_warp_shuffles 16777216 256 120 1
