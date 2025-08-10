## Matrix Addition (Strided Access Variant)

Learning objectives:
- Observe access patterns when each thread iterates across columns vs rows.
- Discuss coalesced vs non-coalesced memory loads/stores.

Difficulty: Easy

Build:
- make

Run:
- ./mat_add_strided &lt;n&gt; &lt;stride_dim: 0=row-major,1=col-stride&gt; &lt;block_dim&gt;

Example:
- ./mat_add_strided 1024 0 16
