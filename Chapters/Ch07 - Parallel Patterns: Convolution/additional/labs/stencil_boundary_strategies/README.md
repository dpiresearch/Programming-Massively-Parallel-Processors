## Stencil Boundary Strategies (Clamp, Mirror, Zero)

Learning objectives:
- Implement shared-memory tiled stencil with different boundary strategies.
- Compare visual differences and performance.

Difficulty: Medium

Build:
- make

Run:
- ./stencil_boundary_strategies <W> <H> <radius> <block_dim> <strategy:0=clamp,1=mirror,2=zero>

Examples:
- ./stencil_boundary_strategies 2048 2048 1 16 0
- ./stencil_boundary_strategies 2048 2048 1 16 1
- ./stencil_boundary_strategies 2048 2048 1 16 2
