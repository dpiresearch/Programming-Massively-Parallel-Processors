## Tiled Matrix Multiply: Bank Conflict Demonstration

Learning objectives:
- Observe the impact of shared memory bank conflicts on performance.
- Compare padded vs non-padded shared memory tiles.

Difficulty: Medium

Build:
- make

Run:
- ./matmul_bank_conflict_demo <N> <TILE:16|32> <padded:0|1>

Examples:
- ./matmul_bank_conflict_demo 1024 32 0
- ./matmul_bank_conflict_demo 1024 32 1
