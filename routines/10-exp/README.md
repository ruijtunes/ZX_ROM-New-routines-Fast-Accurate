# EXP: an accurate reduction and a faster polynomial

**Replaces:** EXP  
**Manual:** chapter 9 of the *New ZX Spectrum ROM Reference Manual* (not published yet).

## Summary

EXP is 31% faster (about 145,000 T-states become about 100,000) and its maximum error is 1.2 ulp for every argument tested, of either sign, against 75 ulp. The error of the 1982 routine grew with the size of the argument.

## Result

- Maximum error from 75 ulp to 1.2 ulp; 31% faster

## Code

[`exp.asm`](exp.asm) is the part of the ROM source that implements this routine. It depends on the labels of the rest of the ROM source and is meant to be assembled inside it (sjasmplus). The labels are those of the ROM source.

## License

CC BY-NC 4.0 (see the [license](../../licenses/CC-BY-NC-4.0.txt) and the [notice](../../NOTICE.md)).
