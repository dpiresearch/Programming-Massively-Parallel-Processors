## Sparse Matrix-Vector Multiply (ELL)

Learning objectives:
- Implement ELL format SpMV and compare with CSR.
- Understand padding trade-offs and memory layout.

Difficulty: Medium

Build:
- make

Run:
- ./ell_spmv &lt;n&gt; &lt;nnz_per_row&gt; &lt;block&gt;

Example:
- ./ell_spmv 16384 4 256
