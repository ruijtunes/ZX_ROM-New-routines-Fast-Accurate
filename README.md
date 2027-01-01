# New routines for the ZX Spectrum 48K ROM

Faster and more accurate replacements for routines of the ZX Spectrum 48K ROM: graphics (PLOT, CIRCLE, DRAW arcs), arithmetic (SQR, ABS/NEGATE, integer powers, RND, EXP, LN, SIN/COS/TAN/ATN, the multiplication loop, INT, decimal literals, a new addition, a faster entry of the operators and the functions in expressions, a faster NEXT and a faster search for the variables, and a tolerant comparison), SCREEN\$ that recognises the UDGs, a faster POINTERS, corrections of errors of the 1982 ROM and a letter-by-letter editor with a tokenizer.

Each folder in [`routines/`](routines/) has the **code** of the routine (an excerpt of the ROM source) and a short **description**. The README of each folder has, below its description, the chapter of the *New ZX Spectrum ROM Reference Manual* that explains the routine (for release 0.2.5 of the ROM), and [`routines/20-corrections/faults.md`](routines/20-corrections/faults.md) has the complete list of the faults of the 1982 ROM (Appendix B of the manual). The ROM itself, ready to use, is in the [Releases](../../releases).

The whole manual, 142 pages, is in this repository: [**New ZX Spectrum 48K ROM Reference Manual (PDF)**](ZX_Spectrum_48K_New_ROM_Reference_Manual.pdf).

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
| 10 | [EXP](routines/10-exp) | Maximum error from 81 ulp to 1.1 ulp; 48% faster |
| 11 | [LN](routines/11-ln) | The mean error of 1982; 73% less time (229,000 → 61,800 T-states) |
| 12 | [Decimal literals](routines/12-decimal-literals) | Literals of up to 9 digits always correctly rounded, 35% to 38% faster |
| 13 | [Trigonometric functions](routines/13-trigonometry) | SIN 2.1 times faster, COS 2.2, TAN 2.6 times, all accurate to about 1 unit up to 100,000 rad, also near the zeros; ATN 2.8 to 3.0 times; ASN and ACS 4.7 to 5.9 times |
| 14 | [INT and FP-TO-BC / FP-TO-A](routines/14-int-fp-to-bc) | Same results as in 1982, 3 to 10 times faster |
| 15 | [The loop of the multiplication](routines/15-multiplication-loop) | Multiplication 17.9% faster with full mantissas (5,735 → 4,707 T-states), up to 1.8 times faster when the first operand has zero bytes |
| 16 | [The new addition](routines/16-new-addition) | Addition and subtraction correctly rounded in 100% of the cases tested (86% and 87% before); the addition 16% and the subtraction 23% faster than in 1982 |
| 17 | [Tolerant comparison](routines/17-tolerant-comparison) | 40 of 40 test equalities true (26 in 1982); 32 bytes |
| 18 | [SCREEN\$ and the UDGs](routines/18-screen-udg) | UDGs found: 0 of 21 → 21 of 21; the same 75 bytes; 12 bytes in free blocks |
| 19 | [POINTERS: the adjustment of the system pointers](routines/19-pointers) | 39% less time per call (2,118 → 1,298 T-states); 3 bytes fewer |
| 20 | [Corrections](routines/20-corrections) | 30 of the 45 cataloged entries corrected, resolved or not reproducible |
| 21 | [Small changes of the calculator and of BEEP](routines/21-calculator-small-changes) | The dispatch of the literals 0.6% to 2.0% faster in the functions; EXCHANGE 1 byte shorter; exact semitone table; the division always registers the 34th bit |
| 22 | [FASTOP: operators and functions in expressions](routines/22-fastop) | 259 T-states less in every operator and every function of a BASIC expression; 10 bytes in a free block, the same size in the scanner |
| 23 | [LOOK-VARS: the variables of one letter](routines/23-look-vars) | A statement with the last of 26 variables costs 32% less than in 1982, and `LET z=z+1` 34% less; 14 bytes in a free block |
| 24 | [NEXT: one script of the calculator](routines/24-next) | About 1,000 T-states less in every turn of a FOR loop; the loops are 14% to 18% shorter than in 1982; the same 47 bytes as the NEXT of 1982 |
| 25 | [NEXT-CHAR: the reading of the program](routines/25-next-char) | A letter, a digit or a sign is read in 73 T-states instead of 130; 17 bytes |
| 26 | [SYNTAX-Z: the test of the syntax in line](routines/26-syntax-z) | 27 T-states less in every call of the three places that ask most; no byte more |
| 27 | [ALPHANUM: letters and digits](routines/27-alphanum) | 27 to 42 T-states less in every call; 4 bytes, in a free block |

Times are T-states at 3.5 MHz measured in the emulator; "ulp" is one unit in the last place of the 32-bit mantissa.

## The PCW benchmarks

The eight BASIC programs that *Personal Computer World* ran on every computer it reviewed, run on this ROM (in the emulator) and set beside the published times of the machines of the time. The mean of the eight, in seconds (lower is better), and the mean of the seven tests that every machine ran (benchmarks 1 to 7):

| Machine | Mean of 8 | Mean of 1 to 7 |
|---|---|---|
| Hewlett-Packard Integral PC | 12.0 | 10.5 |
| Acorn BBC Micro B | 14.3 | 9.3 |
| Sinclair ZX80 | 14.6* | 14.6 |
| ACT Apricot | 16.7 | 14.2 |
| Memotech MTX-500 | 19.3 | 15.6 |
| **ZX48K HSP (this ROM)** | **26.4** | **22.8** |
| Atari 800XL | 25.7* | 25.7 |
| Commodore 64 | 33.1 | 20.8 |
| Sinclair ZX81, fast mode | 42.8 | 25.8 |
| Spectrum 48K, ROM of 1982 | 55.6 | 29.4 |
| Casio CFX-9850G calculator | 65.3 | 58.1 |
| HP 39g+ calculator | 71.7 | 70.3 |

\* No result for benchmark 8 (the ZX80 has no floating point; the Atari was not tested), so its mean is of seven tests: on those seven this ROM has 22.8 s and the Atari 25.7 s, and the Atari is placed behind it. The times of the ROM are from an emulator without the contention of the ULA: with the 1982 ROM the same method gives a mean 3.2% below the published one. The programs, the times of each test and the comparison are in section 18.6.4 of the manual.

![The mean of the eight PCW benchmarks](images/manual/ch18_pcw.png)

### The seven tests, the Z80 machines and the Atari

The seven tests that every machine ran, with the processor of each one. This ROM, with a Z80 at 3.5 MHz, has 22.8 s: 1.13 times faster than the Atari 800XL (25.7 s, 6502) on the mean, and 1.29 times faster than the Spectrum of 1982 (29.4 s) on the same processor. The ZX80 and the Memotech MTX-500 (a Z80A at 4 MHz) are faster than this ROM on these seven tests.

| Machine | Processor | BM1 | BM2 | BM3 | BM4 | BM5 | BM6 | BM7 | Mean 7 |
|---|---|---|---|---|---|---|---|---|---|
| Acorn BBC Micro B | 6502, 2 MHz | 0.8 | 3.1 | 8.1 | 8.7 | 9.0 | 13.9 | 21.2 | 9.3 |
| Hewlett-Packard Integral PC | 68000, 8 MHz | 1.9 | 3.5 | 6.9 | 7.1 | 8.8 | 18.3 | 27.3 | 10.5 |
| ACT Apricot | 8086, 5 MHz | 1.6 | 5.2 | 10.6 | 11.0 | 12.4 | 22.9 | 35.4 | 14.2 |
| Sinclair ZX80* | Z80A, 3.5 MHz | 1.5 | 4.7 | 9.2 | 9.0 | 12.7 | 25.9 | 39.2 | 14.6 |
| Memotech MTX-500 | Z80A, 4 MHz | 1.6 | 4.8 | 11.3 | 11.0 | 13.2 | 23.9 | 43.3 | 15.6 |
| Commodore 64 | 6510, 1 MHz | 1.2 | 9.3 | 17.6 | 19.5 | 21.0 | 29.5 | 47.5 | 20.8 |
| **ZX48K HSP (this ROM)** | **Z80A, 3.5 MHz** | **3.7** | **6.1** | **15.1** | **14.4** | **17.3** | **42.0** | **60.7** | **22.8** |
| Atari 800XL* | 6502, 2 MHz | 2.2 | 7.3 | 19.7 | 24.1 | 26.3 | 40.3 | 60.1 | 25.7 |
| Sinclair ZX81, fast mode | Z80A, 3.5 MHz | 4.5 | 6.9 | 16.4 | 15.8 | 18.6 | 49.7 | 68.5 | 25.8 |
| Spectrum 48K, ROM of 1982 | Z80A, 3.5 MHz | 4.4 | 8.2 | 20.0 | 19.2 | 23.1 | 53.4 | 77.6 | 29.4 |
| Casio CFX-9850G calculator | — | 4.4 | 19.9 | 57.6 | 60.7 | 66.3 | 91.4 | 106.4 | 58.1 |
| HP 39g+ calculator | — | 1.5 | 18.0 | 38.6 | 37.2 | 45.7 | 58.4 | 292.7 | 70.3 |

![The mean of the seven tests: the Z80 machines and the Atari](images/manual/ch18_pcw_seven.png)

## How to use the code

The `.asm` files are parts of the ROM source, not stand-alone programs: they have to be assembled inside a ROM source with [sjasmplus](https://github.com/z00m128/sjasmplus). Each routine keeps the entry point of the routine it replaces; the labels are those of the ROM source.

```
sjasmplus --lst=zxrom.lst rom.asm
```

## Credits

- Random numbers: sn3j (Germany), whose faster RND that keeps the sequence of 1982 is the idea of this RND (thread “ZX original RND number generator, sped up” on the Spectrum Computing forum, t=8510); Dr. Andy Wright (SAM Coupé ROM v3.0), who in 2008 allowed all his SAM Coupé ROMs to be freely redistributed, for the reduction modulo 65537.
- Square root: Júlia Helena Pimenta Ferreira (the progression of sums of consecutive odd numbers, formalized by her teacher Frederico Ferreira as the “Regressão de Júlia”); the Newton-Raphson step is the classic method, as in the Jupiter Ace manual (Steve Vickers) and in the Looking Glass ROM of Geoff Wearmouth.
- Decimal literals: Geoff Wearmouth (author of the Gosh Wonderful ROM, GW03, and of the Looking Glass ROM, LG18): the `DIVISOR` routine (10^f) on which the new conversion relies.
- Editor keys and SCREEN\$ with the UDGs: Andrew Owen (OpenSE BASIC, GPL v2): the key assignments SYMBOL SHIFT + Q, E, W (LOAD, RUN, CODE), the symbols of the digit keys in extended mode and the idea of the UDGs in SCREEN\$; only the behavior was adopted, the code is new.
- Circle: the midpoint (Bresenham-style) circle algorithm.
- Small changes of the calculator and of BEEP: Dániel Nagy (zx-rom-mods, zx82.asm); the ideas only, the code is not copied.
- The original ROM: Sinclair Research (Steve Vickers and John Grant); the annotated disassembly: Dr. Ian Logan and Dr. Frank O'Hara.
- See [NOTICE.md](NOTICE.md) for the third-party material and the position about the original ROM.
