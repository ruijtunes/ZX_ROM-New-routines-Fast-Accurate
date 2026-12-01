# Trigonometric functions: SIN, COS, TAN, ATN, ASN and ACS

**Replaces:** series-xx, the polynomial of SIN/COS and ATN  
**Manual:** chapter 14 of the *New ZX Spectrum ROM Reference Manual* (not published yet).

## Summary

SIN and COS are 2.0 and 2.1 times faster, TAN 2.4 times, ATN 2.5 to 2.6 times, and ASN and ACS 4.6 to 5.3 times faster than in the 1982 ROM, with the same entry points. SIN, COS and TAN are also accurate to one unit of the last bit for angles up to 100,000 radians (up to 80,000 units in 1982), even close to their zeros; ASN and ACS are far more accurate near ±1 (maximum error 2 units instead of 160), SIN and COS give an exact zero at the multiples of π/2, and ATN 1 is exactly π/4.

## Result

- SIN and COS 2.0 and 2.1 times faster, TAN 2.4 times, all accurate to 1 unit up to 100,000 rad; ATN 2.3 times; ASN and ACS 4 to 5 times

## Code

[`trigonometry.asm`](trigonometry.asm) is the part of the ROM source that implements this routine. It depends on the labels of the rest of the ROM source and is meant to be assembled inside it (sjasmplus). The labels are those of the ROM source.

## License

CC BY-NC 4.0 (see the [license](../../licenses/CC-BY-NC-4.0.txt) and the [notice](../../NOTICE.md)).
