# Integer powers

**Replaces:** TO-POWER for integer exponents (the 1982 ROM computes every power through LN and EXP)  
**Manual:** chapter 7 of the *New ZX Spectrum ROM Reference Manual*, below.

*Kind: improvement.*

## 7.1 What it does

The power operator ^ has a fast path, IPOW, for an integer exponent n with 1 ≤ \|n\| ≤ 64. It computes xⁿ by repeated squaring, and 1/x^\|n\| for a negative n. Positive exponents are 10 to 27 times faster and negative ones 8 to 17 times faster. Negative bases now work: (−2)^3 is −8, where the 1982 ROM gives report A. The exponent 0.5 is sent to SQR (see Chapter 6): X^0.5 is 22 times faster and its error falls from 3.0 to 1.3 units. Every other exponent goes to the general power, which computes EXP(y · LN x) in about 157,000 T-states (376,000 in 1982).

## 7.2 How it works

Write n in binary. Start with r = x for the leading 1; for each following bit, square r and, if the bit is 1, multiply by x. For x¹³ (1101₂) that is x → x² → x³ → x⁶ → x¹² → x¹³: 5 multiplications instead of 12.

The routine reads the exponent with INT-FETCH, walks the bits of n with ADD A,A and a sentinel bit, keeps x in calculator memory 0 and, for a negative n, ends with a division 1/r. The limit of 64 comes from accuracy: each squaring doubles the error accumulated so far, so above 64 the 1982 LN/EXP route is the more accurate one.

## 7.3 In the ROM

The table entry of the literal \$06 (to-power) points to IPOW (84 bytes). The 1982 TO-POWER routine is untouched and can still be reached. IPOW changes AF, BC, DE, HL and calculator memory 0. Overflow gives report 6, underflow gives 0, 0⁰ is 1, and (−2)^0.5 still gives report A. A floating-point exponent that is exactly 0.5 is handled by IPW_FL (20 bytes of the 84): it deletes Y and jumps to SQR, so that X^0.5 is SQR X.

## 7.4 Results

Table 7.1 — x^n in the 1982 ROM and in the new ROM: time (T-states) / mean error / maximum error (ulp). 45 random bases and exponents per row; x between 0.8 and 2 for \|n\| ≤ 8 and between 0.9 and 1.3 above.

| **Exponent**  | **1982 ROM**         | **New ROM**         | **Faster** |
|---------------|----------------------|---------------------|------------|
| n = 1 to 8    | 376,158 / 0.9 / 3.5  | 14,153 / 0.6 / 2.6  | 26.6×      |
| n = 9 to 64   | 377,213 / 3.6 / 13.7 | 37,769 / 5.1 / 21.0 | 10.0×      |
| n = −1 to −8  | 382,941 / 1.5 / 6.8  | 22,409 / 0.6 / 3.9  | 17.1×      |
| n = −9 to −64 | 382,926 / 3.0 / 15.2 | 45,878 / 3.9 / 13.6 | 8.3×       |

For \|n\| ≤ 8 the new results are also more accurate. For \|n\| above 8 the error of the squares is a little larger than that of LN/EXP (Chapter 22). Verification: 694 positive and 693 negative exponents gave exact results when the result fits in 32 bits; n = 0 and \|n\| above 64 give the same bytes as the 1982 routine.

![](images/ch7_powers.png)

*Figure 7.1 — The integer powers x^n in the new ROM as the number of times faster than in the 1982 ROM (45 random bases and exponents per row; Table 7.1).*

## Code

[`integer_powers.asm`](integer_powers.asm) is the part of the ROM source that implements this routine. It depends on the labels of the rest of the ROM source and is meant to be assembled inside it (sjasmplus). The labels are those of the ROM source.

## License

CC BY-NC 4.0 (see the [license](../../licenses/CC-BY-NC-4.0.txt) and the [notice](../../NOTICE.md)).
