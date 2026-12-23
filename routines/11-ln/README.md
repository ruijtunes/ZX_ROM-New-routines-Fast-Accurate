# LN: the logarithm through atanh

**Replaces:** LN  
**Manual:** chapter 10 of the *New ZX Spectrum ROM Reference Manual*, below.

## Summary

LN takes about 65,000 T-states instead of 229,000, 72% less, with the same mean error as the 1982 routine. The general power x^y, which is EXP(y · LN x), takes about 157,000 T-states instead of 376,000.

## Result

- The mean error of 1982; 72% less time (229,000 → 65,000 T-states)

## The manual: Chapter 10: LN: the logarithm through atanh


*Kind: improvement.*

### 10.1 What it does

LN takes about 65,000 T-states instead of 229,000, 72% less, with the same mean error as the 1982 routine. The general power x^y, which is EXP(y · LN x), takes about 157,000 T-states instead of 376,000.

### 10.2 How it works

The 1982 routine evaluated a Chebyshev series of 12 terms in t = m − 1, with m the mantissa. The new routine uses the atanh form:

- x = m · 2ᵉ with m in (3/4, 3/2\]. The choice of m is made in Z80 code, with the first bits of the mantissa and not with the calculator: m is greater than 3/4 if the first bit after the leading 1 is set, except for the exact value 3/4, and if it is not, the exponent byte of x is increased by one (m · 2) and e is decreased by one. The constant e · ln 2 is computed with one multiplication.
- z = (m − 1)/(m + 1) lies between −0.143 and 0.2, and ln m = 2 · atanh z = z · P(z²). The subtraction m − 1 is a single exact operation, because the addition of this ROM (Chapter 12) is exact for two numbers this close; the 1982 addition was not, and would have lost the last bit of m. P has degree 4 (5 constants) and was computed with the Remez algorithm; its error is 0.18 of the last bit.
- P is evaluated by the same series literal as in EXP (4 turns, series-04): its five constants follow the literal in the format of STK-DATA without the opcode, with 1 to 4 mantissa bytes, and the last of them is c₀ = 2. The result is z · P(z²) + e · ln 2.

### 10.3 In the ROM

LN keeps its error exit (report A for zero and negative arguments). It takes 86 bytes instead of 112 and uses only calculator memory 0. LN EXP 1 is exactly 1.

The constants of the calculator. The literals stk-zero, stk-one, stk-half, stk-pi/2 and stk-ten (\$A0 to \$A4) take their value from a table in which the five numbers are compressed. In 1982 the routine that found the n-th one (SKIP-CONS) decoded all the constants before it, so stk-one cost 1,255 T-states, stk-half 1,684, stk-pi/2 2,074 and stk-ten 2,498, against 683 for the same number given with stk-data. The new routine keeps the compressed table and adds a table of five offsets (0, 3, 7, 9 and 14: the lengths of the constants, added) that takes the place of SKIP-CONS in the same bytes, so that the constant asked for is decoded directly: each of the five now costs about 830 T-states. Every user of these literals gains: the INT of a negative number is 3.3% faster, ATN 2.4%, ACS 2.7% and ASN 1.9%, and so are the loop that converts the digits of a decimal literal (stk-ten) and the 1 of FOR. The stk-zero is 13 T-states slower, since it was the one that had nothing to skip. LN uses stk-one for its two 1 of m − 1 and m + 1, and the reduction of the angle stk-half, as in 1982.

### 10.4 Results

Table 10.1 — LN and x^y in the 1982 ROM and in the new ROM. Errors in ulp (LN, over 2,000 arguments from 10⁻³⁰ to 10³⁰) or in units of 2⁻³² (LN of 0.5 to 2, absolute; x^y with x from 0.5 to 9 and non-integer y from 0.3 to 3.7, relative; 1,000 pairs; the LN of 0.5 to 2 over 2,000 arguments).

| **Operation**     | **1982 time** | **New time** | **1982 error mean / max** | **New error mean / max** |
|-------------------|---------------|--------------|---------------------------|--------------------------|
| LN, 10⁻³⁰ to 10³⁰ | 228,648       | 64,743       | 0.40 / 1.24               | 0.40 / 1.84              |
| LN, 0.5 to 2      | 227,539       | 62,672       | 0.23 / 1.12               | 0.25 / 1.12              |
| x^y               | 377,276       | 157,649      | 1.93 / 13.8               | 1.79 / 10.9              |

The mean error of LN is that of 1982 (0.40 ulp) and so is its error for all the arguments tested but one: the gain is time. The exception is x = 1.1066, where ln x is only 0.10 and one ulp is very small: the error is 1.84 ulp there (0.84 in 1982), which is 0.12 units of 2⁻³² in absolute terms, as in the row for 0.5 to 2. Figure 9.1 (right) shows the errors of both routines. The error of x^y is dominated by the rounding of the product y · LN x, whatever the accuracy of EXP. Verification: 2,000 arguments with 32 significant bits and seventeen special values (1, 0.5, 2, e, 10, 10⁻³⁸, 10³⁸ and the points around 3/4 and 1.5) were compared with the exact value.

![](images/image27.png)

*Figure 10.1 — LN and x^y in the 1982 ROM and in the new ROM: mean time and mean error (Table 10.1).*

### 10.5 The polynomial and its coefficients

ln m = 2·atanh z = z·P(z²), with z = (m − 1)/(m + 1), is evaluated with w = z² as P(w) = c₀ + w·(c₁ + w·(c₂ + w·(c₃ + w·c₄))); for the exact series P would be 2·(1 + w/3 + w²/5 + w³/7 + …). Table 10.2 gives the five coefficients as the series literal reads them. For m between 3/4 and 3/2 the polynomial alone has a maximum absolute error of 1.7×10⁻¹¹ (0.07 units of 2⁻³²).

Table 10.2 — The polynomial of LN: the coefficients and the bytes after the literal series-04.

| **Term of P(w)**                  | **Coefficient** | **In the ROM** |
|-----------------------------------|-----------------|----------------|
| c₄: w⁴                            | 0.241474151611  | 6E 77 45       |
| c₃: w³                            | 0.285027563572  | AF 11 EF 22    |
| c₂: w²                            | 0.400009900331  | AF 4C CE 19    |
| c₁: w                             | 0.666666616919  | F0 2A AA A9 D5 |
| c₀: 1, here 2 (the constant term) | 2               | 32 00          |

##### Historical note

Both the routine of 1982 and this one reduce the argument and then approximate a small remainder, which is also the structure of the first logarithm algorithms: Briggs (1624) decomposed the argument into factors 1 + q/10ⁱ with tabulated logarithms, and CORDIC, the pseudo-division of Meggitt (1962) and the Intel 8087 (1980) do the same in binary, with factors 1 + 2⁻ᵏ \[27\]. The form used here, ln m = 2·atanh((m − 1)/(m + 1)), is the one that Shirriff considers the probable basis of the first CORDIC logarithm. Appendix F tells the story and checks LN near 1 (Table F.2).

### 10.6 An example: a Geiger counter

A program of the kind that a BASIC programmer of the time would write uses both routines. Each atom of a sample decays after a time t that follows the exponential law, and t = −LN(1 − RND)/λ gives it from a random number. EXP gives the number of decays expected in each of 256 columns of time, N·(e^(−λx) − e^(−λ(x+1))), which line 30 draws in red before the counting starts (the 256 columns span five times 1/λ). The decays are then counted in green, one more pixel each time.

    10 BORDER 0: PAPER 0: INK 7: CLS : RANDOMIZE 1
    20 DIM c(256): LET n=3000: LET l=5/256
    30 FOR x=0 TO 255: PLOT INK 2;x,INT (n*(EXP (-x*l)-EXP (-(x+1)*l))*2): NEXT x
    40 FOR i=1 TO n
    50 LET b=INT (-LN (1-RND)/l)+1
    60 IF b<=256 THEN LET c(b)=c(b)+1: PLOT INK 4;b-1,c(b)*2-2: DRAW INK 4;0,1
    70 IF i/25=INT (i/25) THEN PRINT AT 0,0;INK 7;i;" decays"
    80 NEXT i

With RANDOMIZE 1 both ROMs produce the same random numbers, the same 3,000 decays and the same final picture. The difference is the time: after 2 minutes the 1982 ROM has counted 650 atoms and the new ROM 1,550, and the whole run takes 7.2 minutes in 1982 against 3.6 minutes in the new ROM (Figure 10.2; measured in the emulator at 3.5 MHz, without contention). The columns are noisy because 3,000 atoms are few: a column near the origin has about 58 counts and a noise of about 13%.

![](images/image16.png)

*Figure 10.2 — The Geiger counter with the same program and the same random numbers: in the 1982 ROM after 2 minutes (left, 650 atoms counted), in the new ROM after 2 minutes (centre, 1,550 atoms) and the finished run (right, 3,000 atoms; 7.2 minutes in 1982, 3.6 minutes in the new ROM, and the same picture). Red: the counts expected, drawn with EXP; green: the atoms counted, with their waiting times given by LN.*

## Code

[`ln.asm`](ln.asm) is the part of the ROM source that implements this routine. It depends on the labels of the rest of the ROM source and is meant to be assembled inside it (sjasmplus). The labels are those of the ROM source.

## License

CC BY-NC 4.0 (see the [license](../../licenses/CC-BY-NC-4.0.txt) and the [notice](../../NOTICE.md)).
