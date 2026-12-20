# Trigonometric functions: SIN, COS, TAN, ATN, ASN and ACS

**Replaces:** series-xx, the polynomial of SIN/COS and ATN  
**Manual:** chapter 14 of the *New ZX Spectrum ROM Reference Manual* (not published yet).

## Summary

SIN and COS are 2.0 times faster, TAN 2.5 times, ATN 2.8 to 2.9 times, and ASN and ACS 5.7 to 7.7 times faster than in the 1982 ROM, with the same entry points. SIN and COS have an absolute error of about one unit of the last bit for angles up to 100,000 radians (up to 80,000 units in 1982), and near their zeros the relative error stays at 1.3 to 3.6 units whatever the angle (1982: up to 758 million units); ASN and ACS are far more accurate near ±1 (maximum error 2 units instead of 160), SIN and COS give an exact zero at the multiples of π/2, and ATN 1 is exactly π/4. The series generator (also used by EXP and LN) evaluates its polynomial in a Z80 loop that calls multiply and addition directly instead of dispatching five calculator literals in each turn; the functions that use it are 6% to 12% faster.

## Result

- SIN and COS 2.0 times faster, TAN 2.5 times, all accurate to about 1 unit up to 100,000 rad, also near the zeros; ATN 2.8 to 2.9 times; ASN and ACS 5.7 to 7.7 times

## Release 0.2: pi/2 in three parts

In release 0.1 pi/2 was split in two parts (HI of 16 bits and LO). The rounding of k * LO, about 2e-10 at the largest k, was one unit of the last bit of the angle, so near a zero of the sine the relative error still grew with the angle. Release 0.2 splits pi/2 in three parts (HI and MID of 16 bits, LO of 24 bits, 6.08e-11): k * HI and k * MID are exact and the rounding of k * LO is under 1e-13.

| Worst relative error of SIN at 1e-4 to 0.05 from n*pi (units of 2^-32) | n = 10 | n = 1,000 | n = 30,000 |
|---|---|---|---|
| 1982 ROM | 51,662 | 20,309,712 | 758,212,216 |
| release 0.1 (two parts) | 5.1 | 372 | 12,294 |
| release 0.2 (three parts) | 1.3 | 1.5 | 3.6 |

The cost is 5 bytes (the last free ones of the page $3A) and about 7,100 T-states in each SIN and COS (10.7%; 6.2% in TAN). Only SIN, COS and TAN change: 9,804 of the 9,920 calculator cases of the test give the same bytes as in release 0.1.

## Code

[`trigonometry.asm`](trigonometry.asm) is the part of the ROM source that implements this routine. It depends on the labels of the rest of the ROM source and is meant to be assembled inside it (sjasmplus). The labels are those of the ROM source.

## License

CC BY-NC 4.0 (see the [license](../../licenses/CC-BY-NC-4.0.txt) and the [notice](../../NOTICE.md)).

## Pictures

- [`trig_reduction.png`](images/trig_reduction.png): the reduction to the nearest quarter of a turn, with the four identities.
- [`trig_hilo.png`](images/trig_hilo.png): why pi/2 is stored as three numbers, HI, MID and LO.
- [`trig_error_geometry.png`](images/trig_error_geometry.png): why a constant error in the angle becomes a large relative error near a zero of the sine.
- [`trig_error_nPi.png`](images/trig_error_nPi.png): the measured error of SIN against the angle and against the distance to n*pi, 1982 ROM against the new ROM.
- [`trig_series.png`](images/trig_series.png): the polynomial of minimum error against the Taylor series, and how the constants are stored.
