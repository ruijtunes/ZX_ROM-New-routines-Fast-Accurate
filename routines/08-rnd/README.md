# RND: a faster random number generator

**Replaces:** RND (S-RND)  
**Manual:** chapter 8 of the *New ZX Spectrum ROM Reference Manual* (not published yet).

## Summary

RND now uses an integer routine instead of the floating-point calculator. The generator is the one of the SAM Coupé ROM v3.0 by Dr. Andy Wright, who in 2008 allowed all his ROMs to be freely redistributed. It keeps the 16-bit seed in the same system variable (SEED, \$5C76), returns numbers in the same range \[0, 1) and has the same period of 65,536 values. It is 24 times faster and 2 bytes shorter than the 1982 routine.

## Result

- 24 times faster; full period of 65,536

## Code

[`rnd.asm`](rnd.asm) is the part of the ROM source that implements this routine. It depends on the labels of the rest of the ROM source and is meant to be assembled inside it (sjasmplus). The labels are those of the ROM source.

## License

Free to use. Credit: Dr. Andy Wright (SAM Coupé ROM v3.0), who in 2008 allowed all his SAM Coupé ROMs to be freely redistributed; the credit has to be kept.
