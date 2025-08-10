# Chapter 10 — Additional Exercises

1) Format Comparison
- Compare CSR, ELL, and COO on regular (fixed nnz/row) vs irregular matrices (vary row degrees). Discuss memory access and atomics.

2) ELL Padding
- For ELL, vary maxCols and measure wasted memory vs performance. When does ELL outperform CSR?

3) Stride and Coalescing
- Change thread mapping (e.g., two rows/thread) and see impacts on coalescing and occupancy.

4) Mixed Strategy (Optional)
- Implement HYB (ELL + COO remainder) and compare to pure ELL/CSR/COO.

5) Accuracy Check
- Generate small matrices and verify all formats produce the same y as a CPU reference.
