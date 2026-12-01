# CIRCLE

**Replaces:** CIRCLE  
**Manual:** chapter 4 of the *New ZX Spectrum ROM Reference Manual* (not published yet).

## Summary

The new ROM replaces the CIRCLE routine with an integer algorithm. The 1982 CIRCLE reduces the operation to an arc of 2π and passes it through the same machinery used by DRAW, with the center and radius on the calculator stack. The new routine needs no floating-point calculation at all, and it is made possible by the 73 bytes that the new arc routine frees (Chapter 3).

## Result

- 16.8 times faster; error never above 0.50 pixel

## Code

[`circle.asm`](circle.asm) is the part of the ROM source that implements this routine. It depends on the labels of the rest of the ROM source and is meant to be assembled inside it (sjasmplus). The labels are those of the ROM source.

## License

Free to use (see the [notice](../../NOTICE.md)).
