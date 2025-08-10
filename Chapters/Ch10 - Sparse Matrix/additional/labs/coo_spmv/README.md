## Sparse Matrix-Vector Multiply (COO)

Learning objectives:
- Implement a COO SpMV baseline using atomics to accumulate row results.
- Consider contention on rows with many non-zeros.

Difficulty: Medium

Build:
- make

Run:
- ./coo_spmv &lt;n&gt; &lt;nnz_per_row&gt; &lt;block&gt;

Example:
- ./coo_spmv 16384 4 256
