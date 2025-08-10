## Sparse Matrix-Vector Multiply (CSR)

Learning objectives:
- Implement CSR SpMV and reason about memory access patterns.
- Explore grid/block sizing and irregular row lengths.

Difficulty: Medium

Build:
- make

Run:
- ./csr_spmv &lt;n&gt; &lt;nnz_per_row&gt; &lt;block&gt;

Example:
- ./csr_spmv 16384 4 256
