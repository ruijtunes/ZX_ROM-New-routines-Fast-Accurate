# PLOT: a lookup table for the pixel mask

**Replaces:** PLOT-SUB  
**Manual:** chapter 5 of the *New ZX Spectrum ROM Reference Manual* (not published yet).

## Summary

PLOT-SUB, the routine that sets one pixel, is used by PLOT and by DRAW-LINE, so it runs once for every pixel of every point, line, arc and circle segment drawn through it. The new ROM replaces the loop that builds the pixel mask by an eight-entry lookup table, which the space freed by the new arc routine pays for (Chapter 3).

## Result

- 21% fewer T-states for the pixel part; 14.5% for the whole routine

## Code

[`plot_sub.asm`](plot_sub.asm) is the part of the ROM source that implements this routine. It depends on the labels of the rest of the ROM source and is meant to be assembled inside it (sjasmplus). The labels are those of the ROM source.

## License

Free to use (see the [notice](../../NOTICE.md)).
