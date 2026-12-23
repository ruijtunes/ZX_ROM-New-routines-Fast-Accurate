# New routines for the ZX Spectrum 48K ROM

Faster and more accurate replacements for routines of the ZX Spectrum 48K ROM: graphics (PLOT, CIRCLE, DRAW arcs), arithmetic (SQR, ABS/NEGATE, integer powers, RND, EXP, LN, SIN/COS/TAN/ATN, the multiplication loop, INT, decimal literals, a new addition, a faster entry of the operators and the functions in expressions, and a tolerant comparison), SCREEN\$ that recognises the UDGs, a faster POINTERS, corrections of errors of the 1982 ROM and a letter-by-letter editor with a tokenizer.

Each folder in [`routines/`](routines/) has the **code** of the routine (an excerpt of the ROM source) and a short **description**. The README of each folder has, below its description, the chapter of the *New ZX Spectrum ROM Reference Manual* that explains the routine (for release 0.2 of the ROM), and [`routines/20-corrections/faults.md`](routines/20-corrections/faults.md) has the complete list of the faults of the 1982 ROM (Appendix B of the manual). The ROM itself, ready to use, is in the [Releases](../../releases).

> Status: all the measurements were made in an emulator of the Z80 with the ROM in place; none was repeated on real hardware. The entry points of the 1982 ROM are kept.

## The routines

| # | Routine | Result |
|---|---|---|
| 01 | [Entering BASIC](routines/01-editor-tokenizer) | Listings can be typed as printed, in any capitalization |
| 02 | [DRAW x,y,angle](routines/02-draw-arc) | 218 bytes instead of 291; no report B on multiples of 2π; 28% less time |
| 03 | [CIRCLE](routines/03-circle) | 16.8 times faster; error never above 0.50 pixel |
| 04 | [PLOT](routines/04-plot) | 21% fewer T-states for the pixel part; 14.5% for the whole routine |
| 05 | [SQR](routines/05-sqr) | 25 times faster; maximum error 0.8 ulp (45 in 1982) |
| 06 | [ABS and NEGATE](routines/06-abs-negate) | NEGATE 3.5 times faster on floats; ABS up to 3 times faster on integers |
| 07 | [Integer powers](routines/07-integer-powers) | 10 to 27 times faster for positive exponents; X^0.5 through SQR; negative bases work |
| 08 | [RND](routines/08-rnd) | 32 times faster; the same numbers as the 1982 ROM |
| 09 | [Multiply by 2](routines/09-mul-by-2) | About 2,400 T-states become about 290 per use |
| 10 | [EXP](routines/10-exp) | Maximum error from 81 ulp to 1.8 ulp; 39% faster |
| 11 | [LN](routines/11-ln) | The mean error of 1982; 72% less time (229,000 → 65,000 T-states) |
| 12 | [Decimal literals](routines/12-decimal-literals) | Literals of up to 9 digits always correctly rounded, 32% to 37% faster |
| 13 | [Trigonometric functions](routines/13-trigonometry) | SIN and COS 2.0 times faster, TAN 2.5 times, all accurate to about 1 unit up to 100,000 rad, also near the zeros; ATN 2.8 to 2.9 times; ASN and ACS 5.7 to 7.7 times |
| 14 | [INT and FP-TO-BC / FP-TO-A](routines/14-int-fp-to-bc) | Same results as in 1982, 3 to 10 times faster |
| 15 | [The loop of the multiplication](routines/15-multiplication-loop) | Multiplication 15.5% faster; the functions 6% to 9% |
| 16 | [The new addition](routines/16-new-addition) | Addition and subtraction correctly rounded in 100% of the cases tested (86% and 87% before); the addition 16% and the subtraction 23% faster than in 1982 |
| 17 | [Tolerant comparison](routines/17-tolerant-comparison) | 40 of 40 test equalities true (26 in 1982); 32 bytes |
| 18 | [SCREEN\$ and the UDGs](routines/18-screen-udg) | UDGs found: 0 of 21 → 21 of 21; the same 75 bytes; 12 bytes in free blocks |
| 19 | [POINTERS: the adjustment of the system pointers](routines/19-pointers) | 39% less time per call (2,118 → 1,298 T-states); 3 bytes fewer |
| 20 | [Corrections](routines/20-corrections) | 30 of the 45 cataloged entries corrected, resolved or not reproducible |
| 21 | [Small changes of the calculator and of BEEP](routines/21-calculator-small-changes) | The dispatch of the literals 0.6% to 2.0% faster in the functions; EXCHANGE 1 byte shorter; exact semitone table; the division always registers the 34th bit |
| 22 | [FASTOP: operators and functions in expressions](routines/22-fastop) | 259 T-states less in every operator and every function of a BASIC expression; 10 bytes in a free block, the same size in the scanner |

Times are T-states at 3.5 MHz measured in the emulator; "ulp" is one unit in the last place of the 32-bit mantissa.

## How to use the code

The `.asm` files are parts of the ROM source, not stand-alone programs: they have to be assembled inside a ROM source with [sjasmplus](https://github.com/z00m128/sjasmplus). Each routine keeps the entry point of the routine it replaces; the labels are those of the ROM source.

```
sjasmplus --lst=zxrom.lst rom.asm
```

## Credits

- Random numbers: sn3j (Germany), whose faster RND that keeps the sequence of 1982 is the idea of this RND (thread “ZX original RND number generator, sped up” on the Spectrum Computing forum, t=8510); Dr. Andy Wright (SAM Coupé ROM v3.0), who in 2008 allowed all his SAM Coupé ROMs to be freely redistributed, for the reduction modulo 65537 of the first version.
- Square root: Júlia Helena Pimenta Ferreira (the progression of sums of consecutive odd numbers, formalized by her teacher Frederico Ferreira as the “Regressão de Júlia”); the Newton-Raphson step is the classic method, as in the Jupiter Ace manual (Steve Vickers) and in the Looking Glass ROM of Geoff Wearmouth.
- Decimal literals: Geoff Wearmouth (author of the Gosh Wonderful ROM, GW03, and of the Looking Glass ROM, LG18): the `DIVISOR` routine (10^f) on which the new conversion relies.
- Editor keys and SCREEN\$ with the UDGs: Andrew Owen (OpenSE BASIC, GPL v2): the key assignments SYMBOL SHIFT + Q, E, W (LOAD, RUN, CODE), the symbols of the digit keys in extended mode and the idea of the UDGs in SCREEN\$; only the behavior was adopted, the code is new.
- Circle: the midpoint (Bresenham-style) circle algorithm.
- Small changes of the calculator and of BEEP: Dániel Nagy (zx-rom-mods, zx82.asm); the ideas only, the code is not copied.
- The original ROM: Sinclair Research (Steve Vickers and John Grant); the annotated disassembly: Dr. Ian Logan and Dr. Frank O'Hara.
- See [NOTICE.md](NOTICE.md) for the third-party material and the position about the original ROM.
