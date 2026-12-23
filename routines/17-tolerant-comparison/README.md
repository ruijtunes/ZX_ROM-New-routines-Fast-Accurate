# Tolerant comparison of numbers

**Replaces:** the subtraction in the numeric comparisons  
**Manual:** chapter 13 of the *New ZX Spectrum ROM Reference Manual*, below.

## Summary

Two numbers that differ by a few ulp now compare as equal. The exact addition of Chapter 12 removed some equalities that held in 1982 by accident (1/49\*49=1 became false), and the roundings of the functions leave others false (SIN(PI/6)=0.5, TAN(PI/4)=1). With the tolerant comparison 40 of 40 test equalities are true, against 26 in the 1982 ROM.

## Result

- 40 of 40 test equalities true (26 in 1982); 32 bytes

## The manual: Chapter 13: Tolerant comparison of numbers


*Kind: improvement.*

### 13.1 What it does

Two numbers that differ by a few ulp now compare as equal. The exact addition of Chapter 12 removed some equalities that held in 1982 by accident (1/49\*49=1 became false), and the roundings of the functions leave others false (SIN(PI/6)=0.5, TAN(PI/4)=1). With the tolerant comparison 40 of 40 test equalities are true, against 26 in the 1982 ROM.

### 13.2 How it works

The comparison operators of BASIC (=, \<\>, \<, \>, \<=, \>=) subtract the two numbers (NU-OR-STR calls SUBTRACT). The new routine FUZZ_SUB subtracts and then looks at the result:

- If the result is a float whose exponent byte is at most 30 below that of the larger operand, the difference is smaller than about 2⁻³⁰ of the larger one and the result becomes an exact zero (through FP-0/1).
- If the larger operand is 2³⁰ or more, or both are small integers, the subtraction is exact and is not changed.

The tolerance is relative and about 4 ulp: 1+1E-9=1 is true and 1+2E-9=1 is false. Because the addition is faster than in 1982, the comparison costs less than it did: two different floats take 3,076 T-states instead of 3,852 (20% less), two equal floats 2,605 instead of 6,331, a float and a small integer 3,427 instead of 4,382, and two small integers 2,027 instead of 2,258; only two floats that differ by a few ulp take about as long as before (5,766 and 5,837).

### 13.3 In the ROM

Table 13.1 — The pieces of the tolerant comparison (32 bytes).

| **Piece**                                                                           | **Bytes**     |
|-------------------------------------------------------------------------------------|---------------|
| the call in NU-OR-STR (CALL SUBTRACT became CALL FUZZ_SUB)                          | 3 (same size) |
| FUZZ_SUB, up to the comparison with \$9F, and a jump                                | 19            |
| FUZZ_2: the guard of the large numbers, the subtraction of the exponents and a jump | 8             |
| FUZZ_3: the comparison with 30 and the call of FP-0/1                               | 5             |

### 13.4 Results

Table 13.2 — The 40 test equalities in the 1982 ROM and in the new ROM (F = false, T = true).

| **Equality**                                                      | **1982 ROM** | **New ROM** |
|-------------------------------------------------------------------|--------------|-------------|
| 0.1+0.2=0.3, 0.1\*3=0.3, 0.7+0.1=0.8                              | F            | T           |
| SQR 2\*SQR 2=2, 10^2=100, 3^4=81, 10^(−2)=0.01                    | F            | T           |
| 0.3+0.6=0.9, 0.1\*0.1=0.01, EXP(LN 5)=5                           | F            | T           |
| 1/49\*49=1                                                        | T            | T           |
| SIN(PI/6)=0.5, COS(PI/3)=0.5, (SIN 1)^2+(COS 1)^2=1               | T            | T           |
| TAN(PI/4)=1, TAN(ATN 0.5)=0.5, SIN(ASN 0.5)=0.5, COS(ACS 0.5)=0.5 | F            | T           |
| Number of true equalities, of 40                                  | 26           | 40          |

**VERIFICATION:** 12,990 comparisons were checked against the rule above with no mismatch; 480 calls of MUL, DIV, SIN, COS, TAN, ATN, ASN, ACS, LN, EXP, SQR and the power give the same result as before the change. The loops FOR and NEXT, strings and the comparison with 0 are not changed (Chapter 22).
![](images/image31.png)

*Figure 13.1 — The 40 test equalities of Table 13.2: how many come out true in the 1982 ROM and in the new ROM.*

## Code

[`tolerant_comparison.asm`](tolerant_comparison.asm) is the part of the ROM source that implements this routine. It depends on the labels of the rest of the ROM source and is meant to be assembled inside it (sjasmplus). The labels are those of the ROM source.

## License

CC BY-NC 4.0 (see the [license](../../licenses/CC-BY-NC-4.0.txt) and the [notice](../../NOTICE.md)).
