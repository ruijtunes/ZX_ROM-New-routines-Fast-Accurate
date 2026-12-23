# SQR: Júlia’s progression, a straight line and one Newton step

**Replaces:** SQR (it was x ** 0.5)  
**Manual:** chapter 6 of the *New ZX Spectrum ROM Reference Manual*, below.

*Kind: improvement.*

## 6.1 What it does

The new SQR takes 91 bytes and averages 15,216 T-states (4.3 ms at 3.5 MHz), 25 times less than the 1982 routine. Its maximum error is 0.8 ulp, against 45 ulp, and 82% of its results are correctly rounded, against 16%. One ulp is one unit in the last place of the 32-bit mantissa. The 1982 routine gets SQR 25 one bit wrong (the mantissa is \$20000001 instead of \$20000000) and SQR 2 one bit wrong (\$3504F335 instead of \$3504F334); the new one gives 5 exactly, and every exact square comes out exact.

## 6.2 How it works

The 1982 ROM has no square-root routine of its own: SQR x is EXP(0.5 · LN x), through the general power routine \[15\]. It costs about 380,000 T-states for an exact square and carries the rounding errors of both functions. The new routine has three steps:

- Júlia’s progression finds the integer part of the root. It is the sum of odd numbers, n² + n + (n + 1) = (n + 1)², in the form created at age 11 by Júlia Helena Pimenta Ferreira, from Belo Horizonte (Brazil), and formalized with her mathematics teacher, Frederico Ferreira, as the “Regressão de Júlia”.
- A straight line between the two squares that surround x gives the next digits: sqrt(x) ≈ n + (x − n²)/(2n + 1), plain linear interpolation. The denominator 2n + 1 is the odd number that the progression has just added. It is computed in integers on the Z80 and gives about 5 digits (relative error 7.6E-6, about 17 bits).
- One Newton-Raphson step brings the root to the full precision of the 40-bit format.

Zero returns zero and a negative argument gives report A, as before. An exact square needs no special case: after the progression its remainder is zero, the straight line gives n exactly and the Newton step leaves it unchanged, (x/n + n)/2 = n, so it comes out exact.

Why one step is enough. Newton’s step doubles the number of correct bits. From the 17 bits of the straight line one step gives about 34, more than the 32 of the mantissa. A first guess made only from the exponent, the usual choice, has about 1 bit and needs five steps (1, 2, 4, 8, 16, 32 bits).

## 6.3 Newton-Raphson and the Spectrum

The Newton-Raphson method, new guess = (guess + x/guess)/2, finds a square root with the four basic operations. With more space, the much faster Newton-Raphson method could have been used, as in the Jupiter Ace manual (Steve Vickers), whose FORTH routine Geoff Wearmouth translated for the ZX81 and the Spectrum in 2002 \[9\]. The ROM of 1982 takes the shortest path in bytes, exponentiation by one half, which reuses LN and EXP.

The price is visible. The original Spectrum routines get the root of 25 slightly wrong, and that the Commodore 64, which also computes x^0.5 through its power routine, gets the root of 9 slightly wrong \[9\].

This ROM keeps Newton’s step and changes the starting point. A better start is cheaper than more iterations: Júlia’s progression and the straight line run in integers and replace four of the five divisions that a start from the exponent would need. There is an irony in this: in 1982 SQR was X^0.5, computed through LN and EXP. Now it is the other way round: the power operator recognizes the exponent 0.5 and calls SQR, so that X^0.5 takes about 17,000 T-states instead of 374,000 and 25^.5 is exactly 5 (the 1982 ROM gave 5.0000000019, and only 3 of 10 sampled perfect squares came out exact).

Table 6.1 — Three ways of computing SQR.

| **Method**                        | **First guess**                                    | **Newton steps**           | **Time (T-states)** | **SQR 25 mantissa**      |
|-----------------------------------|----------------------------------------------------|----------------------------|---------------------|--------------------------|
| 1982: EXP(0.5 · LN x)             | none                                               | none                       | 258,375             | \$20000001 (one bit out) |
| Looking Glass (lg18v08, measured) | exponent halved, about 1 bit                       | 5 or 6, as stated in \[7\] | 63,901              | \$20000000               |
| This ROM                          | Júlia’s progression + straight line, about 17 bits | 1                          | 11,109              | \$20000000               |

## 6.4 In the ROM

SQR is the calculator literal \$28 (91 bytes). It uses calculator memory 3 and the routine STK-STORE. Only SQR, ASN and ACS call it, so ASN and ACS are faster for this reason and because of the new ATN (Chapter 14).

## 6.5 Results

Table 6.2 — SQR in the 1982 ROM, in the real Looking Glass ROM (lg18v08) and in the new ROM, over 150 random arguments from 10⁻³⁸ to 10³⁸ and 20 exact squares (powers of 4), against the exact root.

| **Measure**                       | **1982 ROM**                        | **Looking Glass** | **New ROM** |
|-----------------------------------|-------------------------------------|-------------------|-------------|
| Time, random arguments (T-states) | 384,690                             | 96,750            | 15,216      |
| Time, exact squares (T-states)    | 382,015                             | 23,338            | 13,374      |
| Maximum error (ulp)               | 45.0                                | 0.74              | 0.75        |
| Mean error (ulp)                  | 9.25                                | 0.25              | 0.26        |
| Correctly rounded                 | 16%                                 | 84%               | 82%         |
| Bytes of the routine              | 7 (the general power does the work) | not counted       | 91          |

The Looking Glass routine, measured on its real ROM, is as accurate as this one (it is even slightly better in the share of correctly rounded results, 84% against 82%) and about 4 times faster than the 1982 routine, but 6.1 times slower than the new one: the difference is the starting point of the iteration. Neither reaches 100%, because both end with the same two operations, a division and an addition, each with its rounding: a result can be one bit from the correctly rounded value. The difference of two points is in the step itself: the straight line gives about 17 bits and one step about 34, which leaves up to 0.1 ulp of the method before the two roundings, while the Looking Glass iterates until the guess no longer changes, so that its last step starts from a converged value and has only the roundings. A second step on the result of this ROM lowered the maximum error from 0.80 to 0.75 ulp and raised the share of correctly rounded results by 1.5 points, in a sample of 400 arguments, which is the size of the difference to the Looking Glass ROM. Verification: the 170 arguments were compared with the exact root computed with 50 digits; zero and the negative arguments give the same result as in 1982.

![](images/ch6_sqr.png)

*Figure 6.1 — SQR in the 1982 ROM, in the real Looking Glass ROM (lg18v08) and in the new ROM: time, largest error and share of correctly rounded results, over 150 random arguments (Table 6.2).*

## Code

[`sqr.asm`](sqr.asm) is the part of the ROM source that implements this routine. It depends on the labels of the rest of the ROM source and is meant to be assembled inside it (sjasmplus). The labels are those of the ROM source.

## License

CC BY-NC 4.0 (see the [license](../../licenses/CC-BY-NC-4.0.txt) and the [notice](../../NOTICE.md)).
