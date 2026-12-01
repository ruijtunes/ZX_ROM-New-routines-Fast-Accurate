# A new calculator literal: multiply by 2

**Replaces:** The pair `duplicate`, `addition` (`$31 $0F`) used wherever a value is doubled  
**Manual:** chapter 17 of the *New ZX Spectrum ROM Reference Manual* (not published yet).

## Summary

The calculator has a new literal, \$3C, that multiplies the number on top of the stack by 2. It replaces the pair duplicate, addition (bytes \$31 \$0F), which costs about 2,400 T-states because ADDITION aligns, adds, normalizes and rounds for something that needs none of this. The new literal costs about 290.

## Result

- About 2,400 T-states become about 290 per use

## Code

[`mul_by_2.asm`](mul_by_2.asm) is the part of the ROM source that implements this routine. It depends on the labels of the rest of the ROM source and is meant to be assembled inside it (sjasmplus). The labels are those of the ROM source.

## License

Free to use (see the [notice](../../NOTICE.md)).
