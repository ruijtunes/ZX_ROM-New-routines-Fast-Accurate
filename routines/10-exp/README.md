# EXP: an accurate reduction and a faster polynomial

**Replaces:** EXP  
**Manual:** chapter 9 of the *New ZX Spectrum ROM Reference Manual*, below.

## Summary

EXP is 39% faster (about 145,000 T-states become about 88,000) and its maximum error is 1.8 ulp in 5,000 random arguments, of either sign, against 81 ulp. The error of the 1982 routine grew with the size of the argument.

## Result

- Maximum error from 81 ulp to 1.8 ulp; 39% faster

## The manual: Chapter 9: EXP: an accurate reduction and a faster polynomial


*Kind: improvement.*

### 9.1 What it does

EXP is 39% faster (about 145,000 T-states become about 88,000) and its maximum error is 1.8 ulp in 5,000 random arguments, of either sign, against 81 ulp. The error of the 1982 routine grew with the size of the argument.

### 9.2 How it works

The 1982 routine multiplied x by 1/ln 2 and rounded the product to 32 bits, so the error of that first multiplication (about 2⁻³³ of the product) went straight into the result. The new routine has four steps:

- Reduction. n is x/ln 2 truncated towards zero, and r = x − n·LN2_HI − n·LN2_LO, with ln 2 split in two parts (a technique of Cody and Waite). LN2_HI has 24 bits, so n·LN2_HI is exact for \|n\| \< 128. n is truncated towards zero so that the first subtraction shifts n·LN2_HI, which has trailing zeros, and loses no bit of x.
- Range check. If \|n\| is more than 255 the answer is known: report 6 for a positive x, zero for a negative one.
- Polynomial. e^r is 1 + r·(a₀ + r·(a₁ + … + r·a₈)), evaluated by the series literal of the calculator, the same one that SIN, COS, ATN and LN use, in 9 turns (Chapter 14). The coefficients are those of the Remez algorithm for the smallest maximum relative error on \[−ln 2, ln 2\] and are stored with only the mantissa bytes that matter (1 to 4 bytes), since the high-order terms are small.
- Result. n is added to the exponent of the result. Overflow gives report 6; underflow gives zero.

### 9.3 In the ROM

EXP calls EXP_REDUCE (49 bytes) and uses EXP_NEGT (13 bytes) for n \< 0. The polynomial is evaluated by the series literal (series-09), with its ten constants after the literal in the format of STK-DATA without the opcode; the loop of its own that EXP had (get-mem-0, multiply, addition and dec-jr-nz, and the opcode of each constant) is gone, and EXP takes 65 bytes. It uses only calculator memory 0 (the 1982 series generator also destroyed memories 1 and 2). The limits are those of 1982: EXP 88.02 is 1.6850015E+38, EXP 88.03 and above give report 6, EXP −88.72 is 2.9470911E-39 and EXP −88.73 and below give 0. The general power x^y uses this EXP.

### 9.4 Results

Table 9.1 — EXP in the 1982 ROM and in the new ROM: mean / maximum error (ulp) and mean time (T-states), 1,000 random arguments per row with all 32 bits of the mantissa, against the exact value.

| **x**      | **1982 error** | **New error** | **1982 time** | **New time** |
|------------|----------------|---------------|---------------|--------------|
| 0 to 2     | 0.50 / 2.34    | 0.32 / 1.22   | 141,688       | 85,312       |
| 2 to 10    | 1.94 / 8.97    | 0.35 / 1.84   | 142,143       | 88,403       |
| 10 to 85   | 18.04 / 76.62  | 0.37 / 1.67   | 142,292       | 88,435       |
| −10 to 0   | 2.40 / 10.68   | 0.30 / 1.09   | 150,815       | 88,174       |
| −85 to −10 | 19.43 / 80.54  | 0.29 / 1.20   | 151,224       | 88,975       |

**VERIFICATION:** 5,000 arguments in five ranges (1,000 in each) and the limits listed above were compared with the exact value; the calculator stack was balanced in every case. All tests use arguments with 32 significant bits: arguments rounded to 20 or 24 bits hide errors of the reduction, because the subtraction is then exact by chance.

What the programmer sees. PRINT EXP n, for n from −85 to −1 and from 1 to 85, prints a wrong last digit in 35 of the 170 cases in the 1982 ROM and in one in the new ROM (EXP 68, whose exact value, 3.40427604993E+29, is a hair below a rounding boundary). PRINT EXP 85 gives 8.2230126E+36 instead of 8.2230127E+36, PRINT EXP -83 gives 8.9858261E-37 instead of 8.9858259E-37, wrong in the seventh digit, and PRINT EXP 80 gives 5.5406223E+34 instead of 5.5406224E+34. Figure 9.1 shows the error of the two routines against the argument.

![](images/image15.png)

*Figure 9.1 — The error of EXP (left: 5,000 random arguments between −85 and 85) and of LN (right: 2,000 arguments from 10⁻³⁰ to 10³⁰) in the 1982 ROM (red) and in the new ROM (green), in ulp. The error of EXP in 1982 grows with the size of the argument, up to 81 ulp; in the new ROM it stays under 1.8. LN keeps the mean error of 1982.*

![](images/image26.png)

*Figure 9.2 — EXP in the 1982 ROM and in the new ROM: mean time and largest error in five ranges of the argument, with 1,000 random arguments in each (Table 9.1).*

### 9.5 The polynomial and its coefficients

eʳ is evaluated as 1 + r·(a₀ + a₁·r + … + a₈·r⁸) by Horner’s rule, with r between −ln 2 and ln 2. Table 9.2 gives the coefficients as they are stored, from the highest degree to the lowest, as the series literal reads them: a header byte (bits 7 and 6: the number of mantissa bytes minus one; bits 5 to 0: the exponent minus \$50) and the mantissa bytes, without the sign byte of a full number. The polynomial alone has a maximum relative error of 6.2×10⁻¹¹ (0.27 units of 2⁻³²) on the whole range.

Table 9.2 — The polynomial of EXP: the coefficient of each power of r, and the bytes after the literal series-09.

| **Term of eʳ**        | **Coefficient**    | **In the ROM**                    |
|-----------------------|--------------------|-----------------------------------|
| r⁹                    | 2.48930882663×10⁻⁶ | 5E 27 0E                          |
| r⁸                    | 2.51000747085×10⁻⁵ | 61 52 8E                          |
| r⁷                    | 1.9871701079×10⁻⁴  | A4 50 5E B1                       |
| r⁶                    | 0.00138878182042   | A7 36 07 C9                       |
| r⁵                    | 0.00833322294056   | AA 08 88 12                       |
| r⁴                    | 0.0416666808451    | EC 2A AA AE 79                    |
| r³                    | 0.166666681238     | EE 2A AA AB A5                    |
| r²                    | 0.499999999534     | EF 7F FF FF FC                    |
| r                     | 0.999999999534     | F0 7F FF FF FE                    |
| 1 (the constant term) | 1                  | 40 B0 00 01 (the small integer 1) |

## Code

[`exp.asm`](exp.asm) is the part of the ROM source that implements this routine. It depends on the labels of the rest of the ROM source and is meant to be assembled inside it (sjasmplus). The labels are those of the ROM source.

## License

CC BY-NC 4.0 (see the [license](../../licenses/CC-BY-NC-4.0.txt) and the [notice](../../NOTICE.md)).
