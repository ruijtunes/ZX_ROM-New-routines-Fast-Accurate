# The loop of the multiplication

**Replaces:** The 33-step loop of MULTIPLY ( to )  
**Manual:** chapter 16 of the *New ZX Spectrum ROM Reference Manual* (not published yet).

## Summary

MULTIPLY spends two thirds of its time in one loop of 33 steps, and the multiplication is 40% to 50% of the time of SIN, COS, TAN, ATN, ASN, LN and EXP. The new loop gives the same result bit by bit, takes the same 32 bytes at the same address and makes every floating-point multiplication 15.5% faster (5,735 to 4,844 T-states). The functions that use it are 6% to 9% faster.

## Result

- Multiplication 15.5% faster; the functions 6% to 9%

## Code

[`multiplication_loop.asm`](multiplication_loop.asm) is the part of the ROM source that implements this routine. It depends on the labels of the rest of the ROM source and is meant to be assembled inside it (sjasmplus). The labels are those of the ROM source.

## License

CC BY-NC 4.0 (see the [license](../../licenses/CC-BY-NC-4.0.txt) and the [notice](../../NOTICE.md)).
