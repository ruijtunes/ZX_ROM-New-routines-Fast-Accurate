# Integer powers

**Replaces:** TO-POWER for integer exponents (the 1982 ROM computes every power through LN and EXP)  
**Manual:** chapter 7 of the *New ZX Spectrum ROM Reference Manual* (not published yet).

## Summary

The power operator ^ has a fast path, IPOW, for an integer exponent n with 1 ≤ \|n\| ≤ 64. It computes xⁿ by repeated squaring, and 1/x^\|n\| for a negative n. Positive exponents are 10 to 27 times faster and negative ones 8 to 17 times faster. Negative bases now work: (−2)^3 is −8, where the 1982 ROM gives report A. The exponent 0.5 is sent to SQR (see Chapter 6): X^0.5 is 22 times faster and its error falls from 3.0 to 1.3 units. Every other exponent goes to the general power, which computes EXP(y · LN x) in about 174,000 T-states (376,000 in 1982).

## Result

- 10 to 27 times faster for positive exponents; X^0.5 through SQR; negative bases work

## Code

[`integer_powers.asm`](integer_powers.asm) is the part of the ROM source that implements this routine. It depends on the labels of the rest of the ROM source and is meant to be assembled inside it (sjasmplus). The labels are those of the ROM source.

## License

CC BY-NC 4.0 (see the [license](../../licenses/CC-BY-NC-4.0.txt) and the [notice](../../NOTICE.md)).
