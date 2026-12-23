# CIRCLE

**Replaces:** CIRCLE  
**Manual:** chapter 4 of the *New ZX Spectrum ROM Reference Manual*, below.

## Summary

The new ROM replaces the CIRCLE routine with an integer algorithm. The 1982 CIRCLE reduces the operation to an arc of 2π and passes it through the same machinery used by DRAW, with the center and radius on the calculator stack. The new routine needs no floating-point calculation at all, and it is made possible by the 73 bytes that the new arc routine frees (Chapter 3).

## Result

- 16.8 times faster; error never above 0.50 pixel

## The manual: Chapter 4: CIRCLE


*Kind: improvement.*

### 4.1 Overview

The new ROM replaces the CIRCLE routine with an integer algorithm. The 1982 CIRCLE reduces the operation to an arc of 2π and passes it through the same machinery used by DRAW, with the center and radius on the calculator stack. The new routine needs no floating-point calculation at all, and it is made possible by the 73 bytes that the new arc routine frees (Chapter 3).

### 4.2 The integer algorithm

The 1982 CIRCLE reduces the operation to an arc of 2π and passes it through the same machinery used by DRAW, with the center and radius on the calculator stack. It computes the segment count, rotates the radius vector with the calculator, and draws each chord with DRAW-LINE. The reuse is elegant, but a single circle costs between 1.2 and 3.4 million T-states, or roughly 0.35–1.0 s at 3.5 MHz. The replacement is an integer algorithm of the Bresenham family \[4\] with eight-fold symmetry. It traverses one octant using a 16-bit error accumulator in HL, plots the eight symmetric points at each step, and performs no floating-point calculation.

The exact definition of a circle centered at the origin is:

$$x^{2} + y^{2} = r^{2}$$

Solving for $y$ gives $y = \mp \sqrt{r^{2} - x^{2}}$. Because of symmetry, we can mirror the solution $(x,y)$ pairs we get in octant I into the other octants.

![](images/image10.png)![](images/image11.png)

*Figure 4.1 — Symmetry (left) and pixel discretization (right).*

**Walking the octant.** The routine works relative to the center and mirrors every point into the other seven octants. In the figure the walk starts at the top of the circle and moves east or south-east, whichever is closer to the circle, until x = y. The routine of the ROM uses the mirror-image walk: it starts at (x, y) = (r, 0), and at every step y grows by one pixel while x either stays or decreases by one. The walk ends when y exceeds x.

**An error that needs no multiplication.** Let e = x² + y² − r² be the excess of the squared distance of the current point over r². It starts at 0. Both moves change x² + y² by a known amount, so e is updated by additions alone: a step y → y + 1 adds 2y + 1, and a step x → x − 1 adds 1 − 2x (old values in both cases). The squares are never computed.

After each y step the routine asks whether the point has drifted too far outside the circle. Since e ≈ 2r·(ρ − r), where ρ is the distance from the center, the test e \> x is the integer form of “the pixel center is more than about half a pixel outside”, with x standing in for r (inside the octant x lies between 0.71·r and r). If so, x is decreased and e is corrected. One x step per y step is always enough, because the slope in this octant never exceeds 1.

    x := r;  y := 0;  e := 0
    while x >= y
        plot the eight points of (x, y)
        e := e + 2*y + 1;  y := y + 1           { one row up }
        if e > x then                           { more than half a pixel outside }
            e := e + 1 - 2*x;  x := x - 1       { one column in }

**The eight points.** Each step plots the point and its seven mirror images, in the order used by the routine (octants 1, 4, 5, 8, then 2, 3, 6, 7):

    plot (xc + x, yc + y)   octant 1        plot (xc + y, yc + x)   octant 2
    plot (xc - x, yc + y)   octant 4        plot (xc - y, yc + x)   octant 3
    plot (xc - x, yc - y)   octant 5        plot (xc - y, yc - x)   octant 6
    plot (xc + x, yc - y)   octant 8        plot (xc + y, yc - x)   octant 7

**Implementation.** The 16-bit error is kept in HL (for radii up to 255, e does not fit in 8 bits); y is in B, x in C, and the center in D (yc) and E (xc). To avoid recomputing the eight positions, each group of four points is derived from two sums, H = xc + x and L = xc − x, and yc − y is obtained as 2·yc − (yc + y), which needs no extra register. Each step therefore costs only 8- and 16-bit additions and subtractions and one 16-bit comparison. The loop runs about r/√2 times and plots eight points each time, roughly 5.7·r pixels, which agrees with the 246 lit pixels measured below for the average radius.

The routine was tested on 1000 simulated circles with random radii from 2 to 87 pixels and random positions, constrained to remain entirely on screen. Execution was measured in Z80 T-states and the resulting pixels were compared with the ideal circle.

| **Radius (px)** | **Circles** | **T-states 1982** | **T-states new** | **Speed-up** | **Error 1982 (px)** | **Error new (px)** | **\> 1 px 1982** | **\> 1 px new** |
|-----------------|-------------|-------------------|------------------|--------------|---------------------|--------------------|------------------|-----------------|
| 2–15            | 159         | 1,580,605         | 43,999           | 35.9×        | 0.920               | 0.385              | 51%              | 0%              |
| 16–30           | 194         | 2,107,439         | 88,034           | 23.9×        | 1.236               | 0.450              | 89%              | 0%              |
| 31–50           | 239         | 2,513,765         | 139,799          | 18.0×        | 1.321               | 0.462              | 100%             | 0%              |
| 51–70           | 226         | 2,943,747         | 203,379          | 14.5×        | 1.400               | 0.471              | 100%             | 0%              |
| 71–87           | 182         | 3,300,020         | 259,961          | 12.7×        | 1.416               | 0.479              | 100%             | 0%              |
| **All**         | **1000**    | **2,526,840**     | **150,763**      | **16.8×**    | **1.276**           | **0.453**          | **90%**          | **0%**          |

*Table 4.1 — 1000 random circles in the 1982 ROM and the new implementation: mean T-states per circle, speed-up, mean maximum radial error, and fraction of circles with an error above one pixel*

The new CIRCLE is 16.8 times faster on average: 1000 circles take approximately 43 s on a 3.5 MHz machine, compared with 722 s for the 1982 implementation. The advantage increases for smaller circles — about 36× below 15 pixels and 13× for radii of 71 pixels and above — because the original has a large fixed calculator overhead, while the integer implementation has none.

Raster fidelity also improves: the maximum deviation is at most 0.50 pixel for the new routine, compared with an average of 1.28 pixels for the 1982 routine. The two implementations draw exactly the same pixels in only 3% of the tested circles, predominantly the smallest, while using almost identical numbers of lit pixels on average (246 versus 247).

| **Original ROM routine**                                                                   | **New circle routine**                                                                     |
|--------------------------------------------------------------------------------------------|--------------------------------------------------------------------------------------------|
| ![](images/image12.png) | ![](images/image13.png) |

*Figure 4.2 — The new implementation gives a more aesthetically pleasing circle than the one in the original ROM.*

*
*

##### Historical note

The integer walk along one octant, with an error that is updated by additions only, belongs to the family of Bresenham’s algorithm \[4\], developed at IBM in 1962 and published in 1965, which draws lines and circles without multiplications or square roots. The circle drawn by the arc machinery in 1982 is the opposite choice: all the generality of the arcs, at the price of time and of the shape (Appendix F).

![](images/image21.png)

*Figure 4.3 — CIRCLE in the new ROM as the number of times faster than in the 1982 ROM, by radius (1,000 random circles; Table 4.1).*

## Code

[`circle.asm`](circle.asm) is the part of the ROM source that implements this routine. It depends on the labels of the rest of the ROM source and is meant to be assembled inside it (sjasmplus). The labels are those of the ROM source.

## License

Free to use.
