# Trigonometric functions: SIN, COS, TAN, ATN, ASN and ACS

**Replaces:** series-xx, the polynomial of SIN/COS and ATN  
**Manual:** chapter 14 of the *New ZX Spectrum ROM Reference Manual*, below.

## Summary

SIN and COS are 2.0 times faster, TAN 2.5 times, ATN 2.8 to 2.9 times, and ASN and ACS 5.7 to 7.7 times faster than in the 1982 ROM, with the same entry points. SIN and COS have an absolute error of about one unit of the last bit for angles up to 100,000 radians (up to 80,000 units in 1982), and near their zeros the relative error stays at 1.3 to 3.6 units whatever the angle (1982: up to 758 million units); ASN and ACS are far more accurate near ±1 (maximum error 2 units instead of 160), SIN and COS give an exact zero at the multiples of π/2, and ATN 1 is exactly π/4. The series generator (also used by EXP and LN) evaluates its polynomial in a Z80 loop that calls multiply and addition directly instead of dispatching five calculator literals in each turn; the functions that use it are 6% to 12% faster.

## Result

- SIN and COS 2.0 times faster, TAN 2.5 times, all accurate to about 1 unit up to 100,000 rad, also near the zeros; ATN 2.8 to 2.9 times; ASN and ACS 5.7 to 7.7 times

## Release 0.2: pi/2 in three parts

In release 0.1 pi/2 was split in two parts (HI of 16 bits and LO). The rounding of k * LO, about 2e-10 at the largest k, was one unit of the last bit of the angle, so near a zero of the sine the relative error still grew with the angle. Release 0.2 splits pi/2 in three parts (HI and MID of 16 bits, LO of 24 bits, 6.08e-11): k * HI and k * MID are exact and the rounding of k * LO is under 1e-13.

| Worst relative error of SIN at 1e-4 to 0.05 from n*pi (units of 2^-32) | n = 10 | n = 1,000 | n = 30,000 |
|---|---|---|---|
| 1982 ROM | 51,662 | 20,309,712 | 758,212,216 |
| release 0.1 (two parts) | 5.1 | 372 | 12,294 |
| release 0.2 (three parts) | 1.3 | 1.5 | 3.6 |

The cost is 5 bytes (the last free ones of the page $3A) and about 7,100 T-states in each SIN and COS (10.7%; 6.2% in TAN). Only SIN, COS and TAN change: 9,804 of the 9,920 calculator cases of the test give the same bytes as in release 0.1.

## The manual: Chapter 14: Trigonometric functions: SIN, COS, TAN, ATN, ASN and ACS


*Kind: improvement.*

### 14.1 What it does

SIN and COS are 2.0 times faster, TAN 2.5 times, ATN 2.8 to 2.9 times, and ASN and ACS 5.7 to 7.7 times faster than in the 1982 ROM, with the same entry points. SIN and COS have an absolute error of about one unit of the last bit for angles up to 100,000 radians (up to 80,000 units in 1982), and near their zeros the relative error stays at 1.3 to 3.6 units whatever the angle (1982: up to 758 million units, 14.4); ASN and ACS are far more accurate near ±1 (maximum error 2 units instead of 160), SIN and COS give an exact zero at the multiples of π/2, and ATN 1 is exactly π/4.

### 14.2 How it works

- Polynomials by Horner’s rule. The general series generator (literals \$80 to \$9F) evaluated a Chebyshev series with the recurrence of Clenshaw. It now evaluates a polynomial with Horner’s rule, in 53 bytes in three pieces instead of 33. Its loop of n turns does not go through the calculator: it calls the routines of get-mem-0, multiply, STK-DATA and addition directly, and the functions that use it (SIN, COS, TAN, ATN, ASN, ACS, EXP, LN and the power) are 6% to 12% faster than with the generator that dispatched five literals in each turn. Since this version it is also the evaluator of the polynomials of EXP and LN (Chapters 9 and 10).
- The reduction to the nearest quarter of a turn. k = INT(x · 2/π + ½) and r = x − k·HI − k·MID − k·LO, where π/2 = HI + MID + LO: HI and MID have 16 bits each, so that k·HI and k·MID are exact for every k that fits in a small integer, and LO (6.08×10⁻¹¹, 24 bits) is the rest, so small that the rounding error of k·LO is under 10⁻¹³ at the largest k. The angle r lies between −π/4 and π/4 and keeps the full relative precision of the format even when it is tiny. The 1982 ROM took the fractional part of x/2π, which carries the error of the 32-bit constant 1/2π times x: that is why its sine lost accuracy for large angles and near its zeros. Release 0.1 of this ROM split π/2 in two parts only; the rounding of k·LO, about 2×10⁻¹⁰ at the largest k (one unit of the last bit), was then the error of r, and near the zeros the relative error grew with the angle. The third part costs 5 bytes and about 7,100 T-states in each SIN and COS (10.7%; 6.2% in TAN).
- The sine, the cosine and the tangent. sin r = r · S(r²) with S of degree 4 (5 constants), and cos r = C(r²) with C of degree 5 (6 constants), both polynomials of minimum relative error (Remez). The quadrant q = k mod 4 chooses the series and the sign: sin x is sin r, cos r, −sin r and −cos r for q = 0, 1, 2 and 3, and COS x is the sine of the quadrant q + 1. TAN reduces the angle once, computes s = sin r and c = cos r, and divides: s/c when k is even and −c/s when k is odd. These are the values that sin x / cos x gave, with one reduction instead of two (the reduction is 35% of a sine).
- The arc tangent has three cases for a = \|x\|. For a \< tan(π/8) it is a series in a; for a between tan(π/8) and 1/tan(π/8) it is π/4 + atan((a − 1)/(a + 1)); above that it is π/2 − atan(1/a). Each case brings the argument of the series (seven constants, the same in all) below tan(π/8) with no square root. The sign of x is kept on the stack and applied at the end.
- ASN computes 2 · atan(x/(1 + y)) with y = sqr(1 − x²), and writes 1 − x² as (1 − x)(1 + x), which has no cancellation near \|x\| = 1 (the exact subtraction of Chapter 12 makes this possible). ACS is computed from ASN.
- The friendly zero. The reduction keeps the exponent byte of x in calculator memory 1, and the sine returns an exact 0 if the exponent of the reduced angle is 32 or more below it: then \|r\| is smaller than one unit in the last place of x, and x cannot be told from a multiple of π/2 (the stored PI is not π, and its true sine would be the error of PI). So SIN PI, SIN (2\*PI) and COS (PI/2) are 0, as in 1982; TAN (PI/2) still gives report 6, because for k odd the tangent is −c/s with s = 0.

### 14.3 In the ROM

No entry point changed: COS, SIN and TAN are now jumps of 3 bytes to the new code, and ATN, ASN and ACS are as before. RED (53 bytes) reduces the angle (its ½ is stacked with stk-half); COSB, SINB, SER_S (the sine series and the friendly zero) and SER_C (the cosine series) take 105 bytes in the page \$3B; SER_B (19 bytes, the second half of a turn of the series generator) is in the free bytes after TANB and SER_PAIR (9 bytes, which sets the registers of a binary operation) in the gap after T-GR-ZERO. TANB (32 bytes) is in the free bytes after LN. The cases 3 and 2 of ATN are in the bytes between and after the jumps of COS and SIN, and ASN_REST (7 bytes) holds the end of ASN. The literal \$39 (get-argt) is no longer used by anything: its entry points to a RET. The reduction uses calculator memory 1 (one byte) and 2 only, so the memories 3 to 5, where the arc routine keeps its values, are not touched. Above 102,942 radians (k no longer fits in a small integer) SIN, COS and TAN give report A, Invalid argument.

### 14.4 Results

Table 14.1 — The six functions in the 1982 ROM and in the new ROM: mean time (T-states) and mean / maximum error. The error is absolute in units of 2⁻³² (relative for TAN), against a 50-digit reference, with 50 to 70 random arguments per row ('near ±1' is 1 − k·2⁻³⁰).

| **Function and range**     | **1982 time** | **New time** | **Speed** | **1982 error mean / max** | **New error mean / max** |
|----------------------------|---------------|--------------|-----------|---------------------------|--------------------------|
| SIN, \|x\| ≤ 10            | 144,301       | 73,583       | 2.0×      | 2.20 / 11.5               | 0.23 / 1.0               |
| COS, \|x\| ≤ 10            | 150,822       | 73,586       | 2.0×      | 2.61 / 10.3               | 0.22 / 0.8               |
| TAN, \|x\| ≤ 10 (relative) | 302,826       | 122,527      | 2.5×      | 12.70 / 116.6             | 0.67 / 2.7               |
| ATN, \|x\| ≤ 1             | 199,965       | 72,644       | 2.8×      | 0.26 / 0.9                | 0.23 / 0.8               |
| ATN, 1 \< \|x\| ≤ 50       | 214,491       | 73,855       | 2.9×      | 0.56 / 1.2                | 0.54 / 1.2               |
| ASN, \|x\| ≤ 1             | 609,619       | 105,732      | 5.8×      | 0.67 / 6.9                | 0.39 / 1.7               |
| ASN, near ±1               | 595,433       | 91,175       | 6.5×      | 49.94 / 160.2             | 0.71 / 2.1               |
| ACS, \|x\| ≤ 1             | 617,015       | 108,499      | 5.7×      | 1.27 / 4.3                | 0.79 / 2.3               |
| ACS, near ±1               | 590,598       | 77,043       | 7.7×      | 55.02 / 160.0             | 0.72 / 1.9               |

The error no longer grows with the angle up to 102,942 radians: SIN with \|x\| up to 1,000 has a maximum error of 0.95 units and, up to 100,000, of 1.1 (1982: 977 and 81,000). Near the zeros the relative error is small too, and it does not grow with the angle: at 10⁻⁴ to 0.05 from a multiple n·π the largest is 1.3 times 2⁻³² for n = 10, 1.5 for n = 1,000 and 3.6 for n = 30,000 (1982: 51,662, 20,309,712 and 758,212,216; release 0.1, with π/2 in two parts: 5.1, 372 and 12,294). Above 102,942 radians the three functions give report A, Invalid argument, where the 1982 ROM gave wrong values.

**VERIFICATION:** 560 calls of the other functions (the four operations, SQR, EXP, LN, ATN, ASN, ACS, the power and INT) give the same bytes as before the change; 85 DRAW arcs with random angles give the same bitmap; the 40 trigonometric equalities typed in BASIC, from SIN(PI/6)=.5 to COS 2=1−2·(SIN 1)², are all true (39 before the change); and SIN, COS and TAN were compared with the exact values at 0, 10⁻³⁸, 0.5, ±1, ±100, 10⁵ and at the limit of 102,942 radians.

Figure 14.1 gives the accuracy of SIN, COS and TAN as the number of correct bits out of 32, in this ROM and in the other machines of Chapter 18, and Figure 14.2 the speed of the six functions.

![](../../images/comparisons/trig_accuracy.png)

*Figure 14.1 — Correct bits out of 32 in SIN, COS and TAN: the 1982 ROM, this ROM and four other machines (the largest error in 100 arguments per test, against a 50-digit reference; Table 18.7). The other machines were measured by running their own ROMs in an emulator.*

![](../../images/comparisons/trig_speed.png)

*Figure 14.2 — The speed of the six functions with the 1982 ROM as 1× (mean time of one call, from 50 to 70 random arguments per row; Table 14.1). The entry points are the same.*

### 14.5 The polynomials and their coefficients

The series literal (\$80 + n) evaluates P(w) = c₀ + w·(c₁ + w·(c₂ + … + w·cₙ)) by Horner’s rule. The value w is on the calculator stack; the n + 1 constants follow the literal, from cₙ to c₀, each in the format of STK-DATA without its opcode: a header byte (bits 7 and 6: the number of mantissa bytes minus one, from 1 to 4; bits 5 to 0: the exponent minus \$50) and those mantissa bytes, the first with its sign in bit 7; the bytes that are not stored are zero. The tables give, for each constant, its value and the bytes of the ROM. The sine, the cosine and the arc tangent are polynomials of minimum relative error in w = r², computed with the algorithm of Remez; the maximum error of each polynomial alone, on its range, is given under its table. The same literal evaluates the polynomials of EXP (series-09, Table 9.2) and of LN (series-04, Table 10.2).

Table 14.2 — The polynomial S(w) of the sine, w = r²: sin r = r·S(r²).

| **Term of the polynomial** | **Coefficient**     | **In the ROM** |
|----------------------------|---------------------|----------------|
| w⁴ (r⁹ in sin r)           | 2.71730823442×10⁻⁶  | 5E 36 5B       |
| w³ (r⁷)                    | −1.98392008315×10⁻⁴ | A4 D0 07 73    |
| w² (r⁵)                    | 0.00833332881666    | EA 08 88 83 AF |
| w (r³)                     | −0.166666666337     | EE AA AA AA A5 |
| 1 (r)                      | 1                   | 71 00 00       |

SIN: series-04 (5 constants). Range: r between 0 and π/4. Maximum relative error of the polynomial alone: 7.7×10⁻¹² (0.03 units of 2⁻³²).

Table 14.3 — The polynomial C(w) of the cosine, w = r²: cos r = C(r²).

| **Term of the polynomial** | **Coefficient**     | **In the ROM** |
|----------------------------|---------------------|----------------|
| w⁵ (r¹⁰ in cos r)          | −2.71727913059×10⁻⁷ | 5B 91 E2       |
| w⁴ (r⁸)                    | 2.47987918556×10⁻⁵  | 61 50 07       |
| w³ (r⁶)                    | −0.0013888879912    | A7 B6 0B 59    |
| w² (r⁴)                    | 0.0416666664241     | EC 2A AA AA 9A |
| w (r²)                     | −0.5                | 70 80 00       |
| 1                          | 1                   | 71 00 00       |

COS: series-05 (6 constants). Range: r between 0 and π/4. Maximum relative error of the polynomial alone: 8.1×10⁻¹¹ (0.35 units).

Table 14.4 — The polynomial Q(w) of the arc tangent, w = t²: atan t = t·Q(t²).

| **Term of the polynomial** | **Coefficient**  | **In the ROM** |
|----------------------------|------------------|----------------|
| w⁶ (t¹³ in atan t)         | 0.0471429824829  | 6C 41 19       |
| w⁵ (t¹¹)                   | −0.0845985412598 | 6D AD 42       |
| w⁴ (t⁹)                    | 0.11041187495    | AD 62 1F 9F    |
| w³ (t⁷)                    | −0.142816513777  | AE 92 3E 7E    |
| w² (t⁵)                    | 0.199998870492   | AE 4C CC 81    |
| w (t³)                     | −0.333333321381  | EF AA AA AA 44 |
| 1 (t)                      | 1                | 31 00          |

ATN: series-06 (7 constants). Range: t between 0 and tan(π/8) = 0.4142. Maximum relative error of the polynomial alone: 1.4×10⁻¹⁰ (0.58 units).
##### Historical note

CORDIC (Volder, 1956 to 1959 \[30\]) computes sines and cosines with shifts, additions and a table of angles, and the 8087 used it for the first bits of the angle and a rational approximation for the rest \[27\]. The Spectrum has no table of angles and evaluates series, as this chapter describes (Appendix F).

## Code

[`trigonometry.asm`](trigonometry.asm) is the part of the ROM source that implements this routine. It depends on the labels of the rest of the ROM source and is meant to be assembled inside it (sjasmplus). The labels are those of the ROM source.

## License

CC BY-NC 4.0 (see the [license](../../licenses/CC-BY-NC-4.0.txt) and the [notice](../../NOTICE.md)).

## Pictures

- [`trig_reduction.png`](images/trig_reduction.png): the reduction to the nearest quarter of a turn, with the four identities.
- [`trig_hilo.png`](images/trig_hilo.png): why pi/2 is stored as three numbers, HI, MID and LO.
- [`trig_error_geometry.png`](images/trig_error_geometry.png): why a constant error in the angle becomes a large relative error near a zero of the sine.
- [`trig_error_nPi.png`](images/trig_error_nPi.png): the measured error of SIN against the angle and against the distance to n*pi, 1982 ROM against the new ROM.
- [`trig_series.png`](images/trig_series.png): the polynomial of minimum error against the Taylor series, and how the constants are stored.
