# DRAW x,y,angle: circular arcs

**Replaces:** the arc routine of DRAW  
**Manual:** chapter 3 of the *New ZX Spectrum ROM Reference Manual*, below.

KIND: IMPROVEMENT, WITH ONE NEW OPTION.

## 3.1 Overview

The new ROM replaces the routine behind the three-parameter form DRAW x,y,angle, which draws a circular arc from the current graphics position to the point offset by (dx, dy) while turning through a signed angle A. The original 1982 routine is an exceptional piece of engineering for its time. Given only the chord between the start and end points and a signed sweep angle, it reconstructs the required circular geometry, shares its implementation with CIRCLE, and preserves the command’s exact endpoint behavior. The cost of that generality is substantial: the routine occupies 291 bytes of ROM and relies on the software floating-point calculator for a square root and several trigonometric evaluations on each invocation. The new implementation performs the same externally visible operation in 218 bytes, freeing 73 bytes that pay for the faster CIRCLE and PLOT routines (Chapters 4 and 5).

### 3.1.1 What is new for the programmer

- **Multiples of 2π draw a straight line.** The 1982 routine raised report B, “Integer out of range”, on 21 of the first 60 multiples of 2π; the new routine draws the straight line for all 60 (see *Multiples of 2π*).
- **Optional angle reduction.** Setting bit 6 of FLAGS2 makes DRAW replace the angle by its remainder modulo 2π: `POKE 23658,PEEK 23658+64` turns it on and `POKE 23658,PEEK 23658-64` turns it off. It is off by default, so existing programs behave exactly as before (see *Angle reduction*).
- **Fewer arcs miss the ideal circle by more than a pixel: 4.2% of 800 random arcs, against 12.0% for the 1982 routine, and the arcs take 28% less time (see Choosing the number of segments).**

## 3.2 What the command must guarantee

DRAW x,y draws a straight line to the point offset by (dx,dy); DRAW x,y,angle draws the circular arc between the same endpoints while turning through $A$ radians \[1\]. Programs can chain several DRAW operations to construct closed shapes — rounded rectangles, gears, dials and other outlines — so an endpoint error that is barely visible in one arc can become obvious when many arcs are joined. The destination pixel must be exact within the constraints of the machine.

**Fitting the available space**

The replacement has to fit between the existing circle code and DRAW-LINE, whose address is referenced elsewhere in the ROM and therefore cannot move. The 1982 arc code occupies 291 bytes. The new implementation occupies 218 bytes. Those 218 bytes include both the multiple-of-2π guard and the optional angle-reduction mechanism described under Sweeps beyond one turn.

## 3.3 Locating the center without a square root

The first design decision concerns the circle center. The 1982 routine does not need to form the center explicitly; it scales and rotates the chord to obtain an initial step vector. The new implementation takes a different route and reconstructs the center directly. The construction costs only one half-angle coefficient and no square root. In return, it produces the radius vector from the center to the start point — precisely the vector needed by the incremental rotation described in the next section and, through its components, a convenient measure of the radius for the segment count.

### 3.3.1 The problem in one picture

Let the start point be $P_{0}$, let the chord vector be ($dx$, $dy$), and let $P_{1}$ = $P_{0}$ + ($dx$, $dy$) be the endpoint. The routine sweeps a signed angle A about an unknown center $C$. A textbook construction would bisect the chord and then move along its perpendicular bisector by a distance derived from the radius using Pythagoras. That requires a square root and, because the radius is not known, an additional division — both costly operations here. Figure 3.1 uses a more convenient construction based on the half-angle $\frac{A}{2}$ at the center.

<img src="images/image3.png" width="459">

*Figure 3.1 — Geometry used to locate the center. The chord d = (dx,dy) subtends the signed angle A at C; M is its midpoint, CM is perpendicular to the chord, and \|CM\| is expressed directly through the half-angle coefficient.*$\text{|d|·k k = ½·cot(A/2)}$

### 3.3.2 A purely 2D derivation

Using only plane Euclidean geometry. Let the start point be $P_{0} = (0,0)$ and let the chord vector be $d$ = ($dx$, $dy$), and $P_{1}$ = $P_{0} + \ d$. Let $C$ = ($C_{x}$, $C_{y}$) be the unknown center and let $M$ be the midpoint of the chord $P_{0}P_{1}$.

$$M\text{ = }\left( \frac{dx}{2}\text{, }\frac{dy}{2} \right)$$

For any chord of a circle, the radius drawn to the chord’s midpoint is perpendicular to the chord, and it bisects the central angle A. So $CM$ is perpendicular to $P_{0}P_{1}$, and the angle $P_{0}CM$ equals $\frac{A}{2}$.

Consider the right triangle $C{MP}_{0}$, the two legs adjacent to that half-angle are the half-chord ${MP}_{0}$ = $\frac{|d|}{2}$ and the segment $CM$ itself, giving

$$\cos\left( \frac{A}{2} \right) = \ \frac{CM}{CP_{0}}$$

$$\sin\left( \frac{A}{2} \right) = \ \frac{MP_{0}}{CP_{0}}$$

Dividing the two equations eliminates the unknown radius $CP_{0}$ entirely:

$$\frac{\cos\left( \frac{A}{2} \right)}{\sin\left( \frac{A}{2} \right)} = \ \frac{CM}{MP_{0}}$$

$$CM\text{ = }{MP}_{0}\text{·}\cot\left( \frac{A}{2} \right)$$

Since ${MP}_{0}$ is half the chord length:

$$CM\text{ = }\frac{|d|}{2}\cot\left( \frac{A}{2} \right)\text{ }$$

Define the single half-angle coefficient:

$$k\text{=}\frac{1}{2} \bullet \cot\frac{A}{2}$$

$$CM\text{ = }|d|\text{·}k\text{,}$$

The important simplification is that the length $|d|$ does not actually have to be calculated.

The chord vector is $d$ = ($dx$, $dy$). A perpendicular vector with the same magnitude is:

$$\text{n = (-}dy\text{, }dx\text{)}$$

because:

$$|n|\text{ = }\sqrt{{- dy}^{2}\text{ + }{dx}^{2}}\text{= }|d|$$

Consequently, the vector from M to C can be written directly as the perpendicular vector scaled by $k$:

$$CM\  = \ ( - dy \cdot k,\ dx \cdot k)$$

No normalization is required. The factor $|d|$ that would normally appear when constructing a unit perpendicular vector is exactly canceled by the $|d|$ present in $CM$.

Finally:

$$C\  = \ M\  + \ CM$$

Substituting $M$ and $CM$:

$$C\  = \ \left( \frac{d\text{x}}{2},\ \frac{dy}{2} \right)\  + \ \left( \text{-}dy\text{·}k,\ dx\text{·}k \right)$$

Therefore:

$$C_{x}\text{ = }\frac{d\text{x}}{2}\text{ - }dy\text{·}k$$

$$C_{y}\text{ = }\frac{dy}{2}\text{ + }dx\text{·}k$$

**Why this construction is useful**

The cancellation of $|d|$ is the key observation. The geometry therefore maps directly onto a low-cost implementation: the center is calculated from the chord components and one half-angle coefficient, without a square root and without explicitly calculating the radius.

Only one division and one evaluation each of SIN and COS, both at the single argument $\frac{A}{2}$, are needed to obtain the center. Crucially, that cost is paid once per arc, not once per segment. The vector from the center to the start point, $\text{R₀ = -C}$, is the vector rotated incrementally.

## 3.4 Tracing the arc

Incremental rotation instead of repeated trigonometry.

### 3.4.1 The recurrence

Once the center is known, the circular path is approximated by N straight segments. N must be large enough that the polygon is visually indistinguishable from the circle, but not so large that the extra work exceeds what the pixel grid can reveal. A straightforward implementation could evaluate SIN and COS at every point on the arc. The new routine instead evaluates them once for the fixed per-segment angle δ and reuses the resulting pair throughout the loop

$$\text{Rx’ = Rx·cosδ - Ry·sinδ Ry’ = Rx·sinδ + Ry·cosδ}$$

Starting from the radius vector $R₀$ obtained as described above, each recurrence advances the vector by exactly one segment angle. After $N$ applications, the accumulated rotation is $A$ by construction. Figure 3.2 shows the resulting polygon for a representative value of $N$: every radius vector $R₀$…$R_{N}$ is obtained from its predecessor by the same fixed rotation, with no new absolute-angle trigonometry $R₀\ \text{= -C.}$

<img src="images/image4.png" width="323">

*Figure 3.2 — Incremental rotation. The radius vector advances by the same fixed angle δ at every step; cos δ and sin δ are evaluated once and reused for all N segments.*

### 3.4.2 The 1982 routine

The original Sinclair DRAW x,y,angle routine already uses incremental rotation. It derives an initial segment vector from the complete chord ($dx$, $dy$), using a scale factor and an initial rotation to orient the vector correctly. That vector is then rotated by the same fixed angle at every iteration. No explicit circle center or radius is required.

The first chord is scaled by $W = \frac{\sin\left( \frac{A}{2N} \right)}{\sin\left( \frac{A}{2} \right)}$ and rotated through $\frac{\left( A - \frac{A}{N} \right)}{2}$.

The resulting chord vector is then rotated by $\frac{A}{N}$ at every step.

The new implementation takes a different route. It first reconstructs the circle center from the chord and swept angle and then forms the radius vector from the center to the start point:

R₀ = P₀ − C

The same fixed-angle recurrence is then applied to this radius vector.

## 3.5 Choosing the number of segments

The number of segments N determines the angular increment used by the rotation recurrence:

$$\delta = \frac{A}{N}$$

Increasing N produces a finer polygonal approximation but also increases the number of operations in the tracing loop. The useful value of N is therefore determined jointly by computational cost and by the resolution of the 256×176 display.

The 1982 routine \[2\] chooses N from both the circle size and the sweep. It forms

$$Z = \left| \frac{|X| + |Y|}{\sin\left( \frac{A}{2} \right)} \right|$$

a conservative over-estimate of the diameter, and uses

$$N_{1982} = 4 \cdot INT\left( \frac{INT\left( |A|\sqrt{Z} + \frac{1}{2} \right)}{8} \right) + 4 \leq 252$$

**The new N**

For a chosen sagitta $s$,

<img src="images/image5.png" width="337">

*Figure 3.3 — sagitta* $\mathbf{s}\mathbf{=}\left| \mathbf{MT} \right|$

$$s = R\left( 1\, - \,\cos\left( \frac{\delta}{2} \right) \right) \approx \frac{R\delta^{2}}{8}$$

The segment count follows the familiar relationship N$= |A|\sqrt{\frac{R}{8s}}$.

Consider the large circle in Figure 3.4, with R = 76 pixels and a sweep of 5.4 rad. The 1982 routine uses 40 segments, giving a sagitta of 0.17 pixel. A deliberately coarse 22-segment polygon has a sagitta of 0.57 pixel and is visibly flat at its worst point.

<img src="images/image6.png" width="481">

*Figure 3.4 — The same arc (radius 76 pixels, sweep 5.4 rad) drawn by the 1982 ROM (left) and by a deliberately coarse polygon (right). Panel titles give the segment count, sagitta and maximum distance of any lit pixel from the ideal circle. The bottom row enlarges the 18×18-pixel region marked in the top row, where the coarse polygon deviates most strongly.*

Its largest pixel error is 1.32 pixels, compared with 1.02 pixels for the 1982 routine. The measurements suggest that a sagitta of roughly one tenth of a pixel keeps almost all arcs within one pixel of the ideal circle, whereas a sagitta near half a pixel does not. That becomes the practical precision budget.

**Practical implementation.**

N$= |A|\sqrt{\frac{R}{8s}}$

The exact radius is not available without a square root, but the new construction provides the radius vector $R_{0}$ = ($R_{x0}$, $R_{y0}$) from the center to the start point. The quantity

$$R' = \left| R_{x0} \right| + \left| R_{y0} \right|$$

lies between $R$ and $\sqrt{2}$· $R$ and has mean value $\frac{4R}{\pi}$ $\approx 1.27\ R$ for uniformly distributed directions. Thus, using $R \approx \frac{R'}{1.27}$ and $s = 0.1$ pixel, the ideal segment-density law becomes $\frac{N}{A} \approx 0.99\ \sqrt{R'}$.

On the 256×176 display, a circle drawn entirely on screen has $R \leq 87$ pixels, giving $R^{'} \leq 125$; larger circles are only partially visible. The useful operating range begins at approximately $R^{'} = 10$, since for smaller values pixel quantization dominates the geometric approximation error.

Over the practical range $10 \leq R^{'} \leq 125$, the square-root term is closely approximated by the simple affine expression $c + R^{'}/16$ requiring only a shift and an addition. The approximation slightly overestimates the smallest circles and gradually converges towards $\sqrt{R^{'}}$for larger radii, remaining within about 16% throughout the useful range.

<img src="images/image7.png" width="325">

*Figure 3.5 — R′ vs 3 + R′/16*

| **R′ (px)** | **Ideal** | **3 + R′/16** | **Error** |
|-------------|-----------|---------------|-----------|
| 10          | 3.13      | 3.62          | +16%      |
| 20          | 4.43      | 4.25          | −4%       |
| 40          | 6.27      | 5.50          | −12%      |
| 60          | 7.67      | 6.75          | −12%      |
| 80          | 8.86      | 8.00          | −10%      |
| 100         | 9.91      | 9.25          | −7%       |
| 125         | 11.08     | 10.81         | −2%       |

*Table 3.1 — Segments per radian required by the ideal law for a sagitta of 0.1 pixel (0.99·√R′), and by the straight line 3 + R′/16, with the error of each. R′ from 10 to 125 covers the circles that fit on the screen.*

We therefore use the following approximation for the required segment count:

$$N = 4 + ROUND\text{ }\left( \mid A \mid \text{ }\left( c + R^{'}/16 \right) \right)$$

The additive term of 4 establishes a sensible minimum segment count, preventing small arcs from collapsing into overly coarse approximations consisting of only one or two chords.

**The constant c = 3 was chosen experimentally, on 300 random arcs with radii from 8 to 85 pixels and sweeps from 0.4 to 5.6 radians, rendered and compared with the ideal circle: it gives the fewest arcs beyond one pixel at an acceptable cost in time.**

Combining the geometric approximation, the linearized square-root term, and the empirically determined constant yields the final expression:

$$N = 4 + \mathrm{ROUND}\left( |A| \cdot \frac{R' + \ 48}{16} \right)$$

With c = 3 selected, the final routine was evaluated again on 800 new random arcs using a different random seed. The fraction of arcs more than one pixel from the ideal circle falls from 12.0% for the 1982 routine to 4.2% for the new routine, with an improvement in every radius class. The mean maximum error changes only modestly, from 0.835 to 0.806 pixel; the principal gain is therefore in the tail — the worst arcs — rather than in the typical case.

| **Radius (px)** | **Arcs** | **\> 1 px 1982** | **\> 1 px new** | **Mean 1982** | **Mean new** | **P95 1982** | **P95 new** |
|-----------------|----------|------------------|-----------------|---------------|--------------|--------------|-------------|
| \< 25           | 175      | 5.7%             | 0.6%            | 0.731         | 0.699        | 1.01         | 0.94        |
| 25–50           | 267      | 8.2%             | 3.4%            | 0.830         | 0.806        | 1.03         | 0.98        |
| 50–70           | 209      | 17.7%            | 9.1%            | 0.881         | 0.854        | 1.06         | 1.04        |
| ≥ 70            | 149      | 18.1%            | 3.4%            | 0.900         | 0.867        | 1.06         | 1.00        |
| **All**         | **800**  | **12.0%**        | **4.2%**        | **0.835**     | **0.806**    | **1.05**     | **1.00**    |

*Table 3.2 — The 1982 routine and the new routine over 800 new random arcs: share of arcs more than 1 px from the ideal circle, and mean and 95th percentile of the largest radial error of each arc, by radius of the circle.*

| **Swept angle \|A\|** | **Arcs** | **1982 ROM** | **New routine** |
|-----------------------|----------|--------------|-----------------|
| 0.1 to 1 rad          | 10       | 1.00         | 0.60            |
| 1 to 2 rad            | 10       | 1.00         | 0.65            |
| 2 to 4 rad            | 10       | 1.00         | 0.74            |
| 4 to 6 rad            | 10       | 1.00         | 0.79            |
| **All**               | **40**   | **1.00**     | **0.71**        |

*Table 3.3 — Time relative to the 1982 routine (= 1.00), by swept angle.*

Over the timing grid (40 arcs) the new routine takes 28% less time than the 1982 implementation, and less for every sweep: the improved segment law asks for more chords at the long sweeps, but the faster multiplication and arc tangent more than pay for them (Chapters 14 and 16).

The linear law therefore emerges as the preferred solution, delivering near-optimal visual fidelity while preserving the speed, compactness and characteristic behavior of the original 1982 routine.

## 3.6 Closed-loop rasterization

The recurrence described above is exact in real-number arithmetic, but every generated point must eventually become an integer pixel displacement for DRAW-LINE. A naive implementation rounds each segment independently and then draws it. Because the rounding error of one segment is unrelated to the next, these errors can accumulate rather than cancel. Over many segments, the final cursor can therefore drift away from the requested endpoint — especially for short chords swept through large angles, where the geometry is fine relative to the coarseness of the pixel grid.

<img src="images/image8.png" width="470">

*Figure 3.6 — Endpoint drift caused by independent per-step rounding. The test arc uses chord (8,3), a 320° sweep and 20 segments. The dashed curve is the ideal floating-point path; the closed-loop implementation reaches the requested destination exactly.*

The original ROM DRAW routine already contains the essential mechanism: each successive polyline segment begins at the graphics cursor’s actual rasterized position, read through COORDS, rather than at an independently accumulated ideal position. Any rounding error introduced by one segment is therefore absorbed into the starting point of the next. The new arc routine adopts the same discipline while making the two positions explicit. At each step, the ideal point is advanced in floating point, the actual cursor is read from COORDS, and only the difference between those positions is passed to DRAW-LINE, which performs the final pixel rounding.

Concretely, the ideal point is not recomputed from a stored center plus the current rotated vector; it is accumulated directly, by adding the vector’s step-to-step difference:

$$\text{ideal’ = ideal + (R’ - R)}$$

This update is mathematically equivalent to maintaining ideal = center + R at every step, but it has an important implementation advantage: the center no longer needs to be stored. It cancels from the step-to-step difference, allowing the running ideal point to remain entirely on the calculator stack. The ordinary-arc implementation is therefore complete. The next section turns to the exceptional case of multi-turn sweeps, where the one-byte segment count and the command’s unrestricted angle meet the limits of the arithmetic.

## 3.7 Sweeps beyond one turn

The sections above considered ordinary sweeps. DRAW, however, accepts an arbitrary angle, and very large angles expose a different set of limits. The segment count is stored in a byte, while the 1982 routine does not reduce the supplied angle modulo 2π. The polygon can therefore wind around the same circle many times.

In May 1983 Ian Logan, co-author of the standard annotated ROM disassembly, explained in Popular Computing Weekly \[3\] why a command such as PLOT 50,50: DRAW 50,50,9999 produces a striking pattern rather than an ordinary arc (*Figure 3.7*, top row). His diagnosis was that the angle is not reduced modulo 2π and that the segment count saturates at 252. The first segment is therefore far too long, while the remaining 251 segments continue trying to reach the destination.

<img src="images/image9.png" width="523">

*Figure 3.7 — Logan’s four examples (columns: Fig. 1, DRAW 50,50,9999 from (50,50); Fig. 2, X = 80, Y = 80, A = 9999; Fig. 3, X = 50, Y = 50, A = 720; Fig. 4, X = 0.045, Y = 0, A = 126π + 1/1024; the last three from (75,35), as in his program). The red cross marks the start point.*

Top: 1982 ROM. Middle: new routine with angle reduction disabled; it produces the same exact pixels as the 1982 ROM. Bottom: new routine with reduction enabled; the angle is replaced by its signed remainder modulo 2π (see *Angle reduction* below), producing the ordinary arcs suggested by Logan’s corrected input.

### 3.7.1 Saturation

For ordinary arcs, the cap of 252 is rarely relevant; it is reached systematically in Logan’s large-angle examples. The new routine uses the same limit. Logan’s four examples are reproduced pixel for pixel (Jaccard similarity 1.000). Small circles with very large angles also matched in all 12 tested cases. Alternative caps of 64 and 128 were tested but produced different patterns — thin rings or nearly filled discs — with low similarity (0.01–0.60) and no useful visual advantage. The value 252 was therefore retained for drop-in behavioral compatibility.

### 3.7.2 Angle reduction

Reducing the angle modulo 2π is mathematically valid for the geometric circle defined by DRAW: the endpoint is fixed, and the circle center and radius depend on A through cot(A/2), which is 2π-periodic. This is the substance of Logan’s observation \[3\]. The present implementation exposes the same idea as an optional run-time feature: A is replaced by A − 2π·TRUNC(A/2π), preserving the sign of the supplied angle.

The reduction changes the path, not merely its numerical representation. A sweep of 7 rad comprises one complete turn plus a further 0.72 rad; the original ROM draws the complete multi-turn path, whereas the remainder draws only the final 0.72-rad arc. In Logan’s A = 9999 example, the remainder is about 2.45 rad (140°), producing an ordinary arc instead of the characteristic ring. The extra turns of any sweep greater than 2π are likewise discarded. For that reason the option is disabled by default: it is a useful compatibility extension, not a silent change to DRAW semantics.

The reduction is selected at run time by bit 6 of FLAGS2, the system variable at 23658 (\$5C6A). The arc setup tests BIT 6 and, when set, replaces the angle by its signed remainder modulo 2π. Because Sinclair BASIC AND and OR are logical rather than bitwise operators, the flag is enabled by adding 64 to FLAGS2 and disabled by subtracting 64. It is clear after NEW and at power-on, where the RAM test initializes the system variable to \$02.

The following BASIC program draws the same arc without and with the reduction, side by side:

    10 CLS : PLOT 50,50: DRAW 50,50,9999
    20 POKE 23658,PEEK 23658+64
    30 PLOT 150,50: DRAW 50,50,9999: POKE 23658,PEEK 23658-64

### 3.7.3 Multiples of 2π

The new DRAW routine keeps a straight-line test: immediately after $\sin\left( \frac{A}{2} \right)$  is computed, its magnitude is tested, and when it is below 2⁻¹⁴ the trigonometric results are discarded and the straight chord is drawn. This covers A = 0, and also every very small angle: the radius would then be more than 16,000 times the chord, so the arc cannot be told from a straight line on the screen, and drawing it takes about three times longer.

The failure of the 1982 routine can be reproduced on real hardware with the following three-line BASIC test. Each iteration draws from (128,88) to (148,98); using an angle of A = $2k\pi$. Since each angle is an integer multiple of a full revolution, the geometrically correct result is always the straight line between the two endpoints.

    10 CLS : LET n=0
    20 LET n=n+1: PRINT AT 0,0;"k=";n;" ": PLOT 128,88: DRAW 20,10,2*PI*n
    30 IF n<60 THEN GO TO 20

On the original ROM, this program fails in 21 of the first 60 iterations (k = 9, 11, 18, 19, 21, 22, 23, 31, 36, 37, 38, 39, 42, 44, 46, 49, 51, 53, 55, 57 and 59). Instead of drawing the line, the ROM raises Report B, “Integer out of range”. The value of k remains visible on screen, and execution can be resumed with GO TO 20, without resetting n. The replacement routine completes all 60 iterations and terminates normally.

## 3.8 Differences from the 1982 routine

Table 3.4 summarizes the deliberate differences between the 1982 and new implementations for large and special angles.

| **Aspect**               | **1982 ROM**                                                                      | **New routine**                      |
|--------------------------|-----------------------------------------------------------------------------------|--------------------------------------|
| Number of segments       | 4·INT(\|A\|·SQR Z/8) + 4                                                          | 4 + ROUND(\|A\|·(R′ + 48)/16)        |
| Range                    | 4 to 252, multiples of 4                                                          | 4 to 252 (never above 255)           |
| Angle reduced modulo 2π  | No                                                                                | Optional: bit 6 of FLAGS2            |
| A = 0 or A = 2πk exactly | Straight line when sin(G/2) = 0 exactly; tested 21 of the first 60 multiples fail | Straight line for all 60 (tolerance) |

*Table 3.4 — Behavior of the two routines for large and special angles.*

*  
*

![](images/ch3_arcs.png)

*Figure 3.8 — Arcs of DRAW in the 1982 ROM and in the new ROM: the share of arcs more than 1 pixel off the ideal circle (800 random arcs, by radius) and the time of the routine with the 1982 routine as 100% (40 random arcs, by swept angle). Tables 3.2 and 3.3.*

## Code

[`draw_arc.asm`](draw_arc.asm) is the part of the ROM source that implements this routine. It depends on the labels of the rest of the ROM source and is meant to be assembled inside it (sjasmplus). The labels are those of the ROM source.

## License

CC BY-NC 4.0 (see the [license](../../licenses/CC-BY-NC-4.0.txt) and the [notice](../../NOTICE.md)).
