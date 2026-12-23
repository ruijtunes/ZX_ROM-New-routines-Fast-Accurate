# PLOT: a lookup table for the pixel mask

**Replaces:** PLOT-SUB  
**Manual:** chapter 5 of the *New ZX Spectrum ROM Reference Manual*, below.

## Summary

PLOT-SUB, the routine that sets one pixel, is used by PLOT and by DRAW-LINE, so it runs once for every pixel of every point, line, arc and circle segment drawn through it. The new ROM replaces the loop that builds the pixel mask by an eight-entry lookup table, which the space freed by the new arc routine pays for (Chapter 3).

## Result

- 21% fewer T-states for the pixel part; 14.5% for the whole routine

## The manual: Chapter 5: PLOT: a lookup table for the pixel mask


*Kind: improvement.*

### 5.1 Overview

PLOT-SUB, the routine that sets one pixel, is used by PLOT and by DRAW-LINE, so it runs once for every pixel of every point, line, arc and circle segment drawn through it. The new ROM replaces the loop that builds the pixel mask by an eight-entry lookup table, which the space freed by the new arc routine pays for (Chapter 3).

### 5.2 The lookup table

PLOT-SUB is called by PLOT and by DRAW-LINE, so it executes once for every pixel plotted by a line or arc segment. In the 1982 routine, the required bit mask is obtained by repeatedly rotating a mask with RRCA, up to eight times. At 17 T-states per rotation, the cost depends on the pixel’s position within its byte. The available ROM space allows this loop to be replaced by an eight-entry lookup table, Mask_tab, aligned on a 256-byte boundary. The low byte returned by PIXEL-ADD can then serve directly as the table index: LD B,high Mask_tab / LD C,A / LD A,(BC). The table costs eight bytes.

PLOT-SUB was timed from entry to return for 5000 random pixels in both ROMs, with every case checked to ensure that exactly the requested pixel was set. In all 5000 cases the result was correct. The optimized portion, up to the call to PO-ATTR, averages 344 T-states in the 1982 implementation (285–404 depending on pixel position) and a constant 272 T-states in the new implementation: a 21% reduction. The attribute update adds the same 154 T-states in both versions, reducing the saving for the complete routine from 21% to 14.5% (498 to 426 T-states). The new implementation also removes the position-dependent timing variation: every pixel takes the same number of T-states.

| **Pixel position**         | **1982 ROM** | **New routine**    |
|----------------------------|--------------|--------------------|
| x mod 8 = 0                | 285          | 272                |
| x mod 8 = 1                | 302          | 272                |
| x mod 8 = 2                | 319          | 272                |
| x mod 8 = 3                | 336          | 272                |
| x mod 8 = 4                | 353          | 272                |
| x mod 8 = 5                | 370          | 272                |
| x mod 8 = 6                | 387          | 272                |
| x mod 8 = 7                | 404          | 272                |
| **Pixel part, mean**       | **344.1**    | **272.0 (−20.9%)** |
| Attribute update (PO-ATTR) | 154          | 154                |
| **Whole PLOT-SUB, mean**   | **498.1**    | **426.0 (−14.5%)** |

*Table 5.1 — PLOT-SUB T-states from entry to return, measured over 5000 random pixels and grouped by pixel position within the byte (x mod 8).*

All measurements in this section were performed with circles constrained to the visible screen and default screen attributes.

![](images/image22.png)

*Figure 5.1 — The pixel routine of PLOT: in the 1982 ROM its time grows with the position of the pixel in its byte, in the new ROM it is the same at every position (5,000 random pixels; Table 5.1).*

## Code

[`plot_sub.asm`](plot_sub.asm) is the part of the ROM source that implements this routine. It depends on the labels of the rest of the ROM source and is meant to be assembled inside it (sjasmplus). The labels are those of the ROM source.

## License

Free to use.
