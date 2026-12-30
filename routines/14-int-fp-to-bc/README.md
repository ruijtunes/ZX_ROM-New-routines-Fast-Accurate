# INT and FP-TO-BC / FP-TO-A

**Replaces:** INT, FP-TO-BC and FP-TO-A  
**Manual:** section 21.2 of the *New ZX Spectrum ROM Reference Manual*, below.


## Summary

INT is now 13 bytes of Z80 code: a zero or a small integer is returned as it is, a positive number goes straight to TRUNCATE, and a negative number goes to `X_NEG`. FP-TO-BC and FP-TO-A call STK-PNTRS and, for a positive float below 32768, compute floor(x+1/2) as (floor(2x)+1)/2 by incrementing the exponent, truncating and halving.

## Result

- The same results as in 1982 (237 values for INT and 906 for FP-TO-BC checked), 3 to 10 times faster.

## The manual: section 21.2, INT and FP-TO-BC

These routines are used by every program and give the same results as in 1982. INT is 13 bytes of Z80 code for a zero, a small integer or a positive number, and uses a short script (`X_NEG`, 10 bytes) for a negative one: with t = truncate(x), INT x = t + sgn(x − t), because x − t is in (−1, 0] and is zero only for a whole number; the 1982 script had ten literals and a jump (14 bytes), this has seven (INT of a negative float takes 7,400 T-states instead of 9,100, and EXP, SIN and COS of a negative argument 2% less). 3,023 negative numbers (whole numbers, halves, powers of 2 and their neighbours, numbers next to an integer, up to 4×10⁹) give the same bytes as the 1982 script. FP-TO-BC and FP-TO-A (used by PLOT, DRAW, CIRCLE, PEEK, POKE, USR and the line numbers) round a positive float below 32768 with floor(x + 1/2) = (floor(2x) + 1) div 2, without the calculator. For negative numbers both are only 1.1 to 1.2 times faster. 237 values for INT and 906 for FP-TO-BC give the same results, flags and stack as the 1982 routines.

## Code

[`int_fp_to_bc.asm`](int_fp_to_bc.asm) is the part of the ROM source that implements this routine. It depends on the labels of the rest of the ROM source and is meant to be assembled inside it (sjasmplus). The labels are those of the ROM source.

## License

Free to use.
