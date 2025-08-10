## Kahan Summation vs Naive Summation

Learning objectives:
- Observe floating-point rounding error in large accumulations.
- Implement Kahan compensated summation and compare to naive reduction.

Difficulty: Medium

Build:
- make

Run:
- ./kahan_summation &lt;n&gt; &lt;mode:0=naive,1=kahan&gt;

Example:
- ./kahan_summation 16777216 0
- ./kahan_summation 16777216 1
