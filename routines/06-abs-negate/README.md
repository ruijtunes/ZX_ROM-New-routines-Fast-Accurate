# ABS and NEGATE

**Replaces:** ABS and NEGATE  
**Manual:** chapter 15 of the *New ZX Spectrum ROM Reference Manual* (not published yet).

## Summary

The routines ABS and NEGATE were rewritten in the same 40-byte slot and now take 38 bytes. They give the same results as the 1982 code, apart from the invalid integer −65536 (entry A3 of Appendix B), and their entry addresses did not change. NEGATE is 3.5 times faster on floating-point numbers and 3.3 times on small integers.

## Result

- NEGATE 3.5 times faster on floats; ABS up to 3 times faster on integers

## Code

[`abs_negate.asm`](abs_negate.asm) is the part of the ROM source that implements this routine. It depends on the labels of the rest of the ROM source and is meant to be assembled inside it (sjasmplus). The labels are those of the ROM source.

## License

Free to use (see the [notice](../../NOTICE.md)).
