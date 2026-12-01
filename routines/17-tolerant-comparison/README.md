# Tolerant comparison of numbers

**Replaces:** the subtraction in the numeric comparisons  
**Manual:** chapter 13 of the *New ZX Spectrum ROM Reference Manual* (not published yet).

## Summary

Two numbers that differ by a few ulp now compare as equal. The exact addition of Chapter 12 removed some equalities that held in 1982 by accident (1/49\*49=1 became false), and the roundings of the functions leave others false (SIN(PI/6)=0.5, TAN(PI/4)=1). With the tolerant comparison 40 of 40 test equalities are true, against 26 in the 1982 ROM.

## Result

- 40 of 40 test equalities true (26 in 1982); 32 bytes

## Code

[`tolerant_comparison.asm`](tolerant_comparison.asm) is the part of the ROM source that implements this routine. It depends on the labels of the rest of the ROM source and is meant to be assembled inside it (sjasmplus). The labels are those of the ROM source.

## License

CC BY-NC 4.0 (see the [license](../../licenses/CC-BY-NC-4.0.txt) and the [notice](../../NOTICE.md)).
