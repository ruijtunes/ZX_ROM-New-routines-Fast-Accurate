# The new addition: ADD2

**Replaces:** the addition of two numbers (the part of FULL-ADDN that calls ADDITION)  
**Manual:** chapter 12 of the *New ZX Spectrum ROM Reference Manual*, below.

## Summary

The addition and the subtraction are the most used routines of the calculator: every sum, every difference, every comparison and almost every function calls them. In the new ROM ADDITION works in two ways. Two small integers are added as before, in 16 bits, and the routine ADD_INT_TAIL repairs the one result that the 1982 code stores badly, −65536 (entry A3 of Appendix B). Everything else, two floating-point numbers or a float and an integer, goes to the new routine ADD2, which is at the address of FULL-ADDN. ADD2 does the sum in the registers of the Z80, in the manner of the Maths Pack of the Amstrad CPC (Section 18.9): it keeps in a guard byte the bits that leave the mantissa when the smaller operand is shifted, forms the sum over 40 bits and rounds it once. Both operations are correctly rounded, and the addition takes 16% less time than in 1982 and the subtraction 23% less. The order of the operands comes out of the same subtraction of the exponents that gives the shift (2 bytes and about 25 T-states fewer than the first version). SUBTRACT is the same code, since x − y is x + (−y). In the source the two routines form the module ADD2.

## Result

- Addition and subtraction correctly rounded in 100% of the cases tested (86% and 87% before); the addition 16% and the subtraction 23% faster than in 1982

## The manual: Chapter 12: The new addition: ADD2


*Kind: improvement.*

### 12.1 What it does

The addition and the subtraction are the most used routines of the calculator: every sum, every difference, every comparison and almost every function calls them. In the new ROM ADDITION works in two ways. Two small integers are added as before, in 16 bits, and the routine ADD_INT_TAIL repairs the one result that the 1982 code stores badly, −65536 (entry A3 of Appendix B). Everything else, two floating-point numbers or a float and an integer, goes to the new routine ADD2, which is at the address of FULL-ADDN. ADD2 does the sum in the registers of the Z80, in the manner of the Maths Pack of the Amstrad CPC (Section 18.9): it keeps in a guard byte the bits that leave the mantissa when the smaller operand is shifted, forms the sum over 40 bits and rounds it once. Both operations are correctly rounded, and the addition takes 16% less time than in 1982 and the subtraction 23% less. SUBTRACT is the same code, since x − y is x + (−y). In the source the two routines form the module ADD2.

### 12.2 The problem

The 1982 routine (PREP-ADD, FETCH-TWO, SHIFT-FP and FULL-ADDN) negates in memory the mantissa of a negative operand, loads both into registers with a general routine, shifts the smaller one a bit at a time and adds the two as numbers of 32 bits in two’s complement. If the shifted number has 32 significant bits, one bit is lost per place shifted. A subtraction of two numbers whose exponents differ by one has an error of up to 1 ulp of the larger one, which can be thousands of ulp of a small result, and two different numbers close to each other could become equal. In 2,600 pairs (900 general ones, 900 that nearly cancel and 800 that are powers of two against a number just below, in both orders) the 1982 arithmetic gave the correctly rounded result in 86.0% of the additions and 86.6% of the subtractions. The routine is also slow: a sum takes about 2,369 T-states, and x − x, which is what a comparison of two equal numbers does, takes more than 5,500 because the normalization looks for the first 1 bit one place at a time.

In the small-integer form the 1982 code has a flaw of its own: an integer sum or difference whose result is exactly −65536 is stored as the small integer 00 FF 00 00 00, which is not a valid number, because the other routines (printing, conversion to floating point) read it as a negative zero.

### 12.3 How it works

#### 12.3.1 The sum of two floating-point numbers

ADD2 handles first the cases that need no arithmetic: if y is zero the sum is x, and if x is zero it is y. Then it takes as the larger number the one with the larger exponent, and the difference of the exponents comes out of the same subtraction that decides which one it is (with equal exponents the first number stays where it is, and the two exchanged by ADD2_REDO, when the difference of the mantissas is negative, enter again with the difference 0); a difference of 41 places or more gives the larger number, since the other cannot change it.

The numbers are not negated, as they were in 1982: the sum is done in sign and magnitude. The mantissa of the smaller number is loaded into the registers D, E, H and L and shifted right by the difference of the exponents, first by whole bytes and then by bits. What leaves the 32 bits goes into a guard byte (register C), and a 1 that leaves the guard byte stays in its bit 0 as a sticky bit. The mantissa of the larger number, read from the calculator stack with IX, is then added to it, or subtracted from it if the signs are different. A negative difference, which can happen only when the exponents are equal, is not negated: the operation is done again with the two numbers exchanged. If the 40 bits of a difference are all zero the result is stored as zero at once, without the 33 shifts that NORMALISE would make to find that out.

#### 12.3.2 The end of the routine of 1982

The 40 bits, the exponent, the sign and the guard byte go to the end of the routine of 1982 (TEST-NORM, NORMALISE, the rounding and the storing), which is not changed, except that NORMALISE shifts 33 places and takes the guard byte with ADD A,A. The rounding is therefore to the nearest, with ties away from zero, and the numbers that are too small or too large behave as in 1982: a sum that is too large gives report 6, Number too big. The routine ADD2_GLUE puts the 40 bits into the registers that TEST-NORM expects.

#### 12.3.3 Small integers and the result −65536

ADDITION tests the first bytes of the two numbers: if both are zero they are small integers and the sum is done in 16 bits, with the carries that tell whether it overflows. The jump at the end of that code now goes to ADD_INT_TAIL (20 bytes). If the sum overflowed it goes on to ADDN-OFLW, and from there to ADD2 with the numbers as floats; if it did not, it is checked against −65536, which is stored as the float 91 80 00 00 00; every other result goes to ADD_STORE unchanged.

#### 12.3.4 Entry and exit

FULL-ADDN keeps its address and its interface: HL points to x and DE to y at the entry, and x + y is left in the place of x; HL and DE come back as they were (DE = x + 5), and so do HL′, IX, IY and the stack. A, B and C are not preserved, as in 1982, and neither is DE′. Two registers differ from the 1982 routine (measured in both ROMs, with floats, small integers and zero): AF′ was left alone by the 1982 routine and is not preserved now, while BC′ was not preserved in 1982 and is now. Machine code that keeps something in AF′ across a floating-point calculation would find it changed.

### 12.4 In the ROM

The routine does not fit in one block of free bytes, so ADD2 is in nine pieces. In the source each piece is in the place where it is in the ROM (ADD2 where FULL-ADDN was, ADD2_SUB where PREP-ADD was, and the others in free bytes, like RED and FUZZ_SUB), each with its own title, and the header of the module ADD2, after FULL-ADDN, describes the order of the pieces. The pieces are joined by jumps, which cost about 10 T-states each. SHIFT-FP is not used by the addition any more, only by PRINT-FP.

Table 12.1 — The pieces of the addition (286 bytes in all).

| **Piece**                              | **What it does**                                                                                           |
|----------------------------------------|------------------------------------------------------------------------------------------------------------|
| ADD2, in FULL-ADDN                     | the zero operands, the order of the operands, the load and the shift of the smaller one (104 bytes)        |
| ADD2_SHE and ADD2_SUB2                 | the sticky bit, the sign and the choice of sum or difference; the borrow and the zero test (31 bytes)      |
| ADD2_ADD                               | the sum of the mantissas (28 bytes)                                                                        |
| ADD2_CARRY                             | the carry out of the sum (17 bytes)                                                                        |
| ADD2_SUB                               | the difference of the mantissas (28 bytes)                                                                 |
| ADD2_REDO                              | a negative difference: the two numbers are exchanged (8 bytes)                                             |
| ADD2_GLUE                              | the 40 bits to the registers of TEST-NORM (21 bytes)                                                       |
| ADD2_ZERO, ADD2_Y, ADD2_BIG, ADD2_DONE | the results that are zero or one of the numbers, and the exit (21 bytes)                                   |
| ADD2_OVF                               | report 6, Number too big (3 bytes)                                                                         |
| ADD_INT_TAIL and ADD_INT_PUT           | the sum of two small integers that is exactly −65536 (20 bytes); the jump from ADDITION to it is (3 bytes) |
| The cancel block of SHIFT-FP           | moved from: SHIFT-FP with the guard byte is longer than that of 1982 (11 bytes)                            |
| SHIFT-FP                               | with the guard byte; only PRINT-FP uses it (32 bytes)                                                      |
| The normalization                      | 33 shifts instead of 32; ADD A,A instead of RLCA                                                           |

### 12.5 Results

Table 12.2 — Addition and subtraction in the 1982 ROM and in the new ROM. The times are the mean of random pairs, the same in both ROMs.

| **Measure**                                                                | **1982 ROM** | **New ROM**  |
|----------------------------------------------------------------------------|--------------|--------------|
| Additions correctly rounded (2,600 pairs)                                  | 86.0%        | 100%         |
| Subtractions correctly rounded (2,600 pairs)                               | 86.6%        | 100%         |
| Pairs of different numbers made equal by the subtraction (580 close pairs) | 8            | 0            |
| Time of an addition (T-states)                                             | 2,369        | 1,992 (−16%) |
| Time of a subtraction (T-states)                                           | 2,608        | 2,009 (−23%) |

Table 12.3 — The operations that use the addition, in the 1982 ROM and in the new ROM (T-states, mean of 200 pairs in each row; the comparisons are those of the tolerant comparison of Chapter 13 in the new ROM).

| **Operation**                                     | **1982 ROM** | **New ROM** | **Time** |
|---------------------------------------------------|--------------|-------------|----------|
| x − x, an exact zero                              | 5,515        | 1,703       | 69% less |
| Comparison of two different floats                | 3,852        | 3,076       | 20% less |
| Comparison of two equal floats                    | 6,331        | 2,605       | 59% less |
| Comparison of two floats that differ by a few ulp | 5,837        | 5,766       | 1% less  |
| Comparison of a float and a small integer         | 4,382        | 3,427       | 22% less |
| Comparison of two small integers                  | 2,258        | 2,027       | 10% less |

The addition takes 16% less time than in 1982 and the subtraction 23% less (Table 12.2). The comparison of two floats takes less time than in 1982 even though it is now tolerant, and the comparison of two equal numbers, which in 1982 did the whole subtraction, takes 59% less (Table 12.3). The functions that add and subtract many times (SIN, COS, TAN, ATN, ASN, ACS, LN, EXP and the power) spend part of their time here, and their times, in Chapters 9 to 11, 14 and 18, include the gain. The BASIC programs of Table 18.3 take 11% to 88% less time than in 1982, of which the addition is only a part. Multiplication and division do not use it.

**VERIFICATION.** The 2,600 pairs of Table 12.2 were compared with exact arithmetic rounded to a 32-bit mantissa (ties away from zero): 100% equal in the addition and in the subtraction, with zero operands and the extreme exponents included.
![](images/image29.png)

*Figure 12.1 — Addition and subtraction in the 1982 ROM and in the new ROM: share of correctly rounded results and time of one operation (Table 12.2).*

![](images/image30.png)

*Figure 12.2 — The operations that use the addition, in the new ROM as the number of times faster than in the 1982 ROM (Table 12.3).*

## Code

[`new_addition.asm`](new_addition.asm) is the part of the ROM source that implements this routine. It depends on the labels of the rest of the ROM source and is meant to be assembled inside it (sjasmplus). The labels are those of the ROM source.

## License

CC BY-NC 4.0 (see the [license](../../licenses/CC-BY-NC-4.0.txt) and the [notice](../../NOTICE.md)).
