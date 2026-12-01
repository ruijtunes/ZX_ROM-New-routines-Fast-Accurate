# LN: the logarithm through atanh

**Replaces:** LN  
**Manual:** chapter 10 of the *New ZX Spectrum ROM Reference Manual* (not published yet).

## Summary

LN takes about 71,000 T-states instead of 229,000, 69% less, with the accuracy of the 1982 routine. The general power x^y, which is EXP(y · LN x), takes about 174,000 T-states instead of 376,000.

## Result

- The accuracy of 1982; 69% less time (229,000 → 71,000 T-states)

## Code

[`ln.asm`](ln.asm) is the part of the ROM source that implements this routine. It depends on the labels of the rest of the ROM source and is meant to be assembled inside it (sjasmplus). The labels are those of the ROM source.

## License

CC BY-NC 4.0 (see the [license](../../licenses/CC-BY-NC-4.0.txt) and the [notice](../../NOTICE.md)).
