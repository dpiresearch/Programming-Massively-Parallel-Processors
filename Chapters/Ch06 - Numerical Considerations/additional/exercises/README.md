# Chapter 6 — Additional Exercises

1) Summation Order
- Modify fp_rounding_error_demo to group terms in blocks of size B. How does grouping affect error?

2) Mixed Precision
- Compute the sum in float but periodically renormalize in double (or cast accumulators). Compare accuracy/cost.

3) Kahan on Device vs Host
- Implement host Kahan and compare with device outputs. Validate on random data ranges.

4) Catastrophic Cancellation
- Construct inputs where subtracting nearly equal numbers loses precision, explore mitigation strategies.

5) Relative vs Absolute Error
- Define error metrics for these experiments and report trends with n and precision.
