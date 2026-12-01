# INT and FP-TO-BC / FP-TO-A

**Replaces:** INT, FP-TO-BC and FP-TO-A  
**Manual:** section 18.4 of the *New ZX Spectrum ROM Reference Manual* (not published yet).

## Summary

INT is now 13 bytes of Z80 code: a zero or a small integer is returned as it is, a positive number goes straight to TRUNCATE, and a negative number goes to `X_NEG`. FP-TO-BC and FP-TO-A call STK-PNTRS and, for a positive float below 32768, compute floor(x+1/2) as (floor(2x)+1)/2 by incrementing the exponent, truncating and halving.

## Result

- The same results as in 1982 (237 values for INT and 906 for FP-TO-BC checked), 3 to 10 times faster.

## Code

[`int_fp_to_bc.asm`](int_fp_to_bc.asm) is the part of the ROM source that implements this routine. It depends on the labels of the rest of the ROM source and is meant to be assembled inside it (sjasmplus). The labels are those of the ROM source.

## License

Free to use (see the [notice](../../NOTICE.md)).
