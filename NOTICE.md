# Notice

## What is published

The new routines written for this project, with a short description of each, and chapters 3 (DRAW), 6 (SQR), 7 (integer powers), 8 (RND) and 11 (decimal literals) of the reference manual. The compiled ROM is published in the Releases. The full ROM source, the other chapters of the reference manual and the test scripts are not published.

## The original ROM and its descendants

The ZX Spectrum 48K ROM is the work of Sinclair Research (Steve Vickers and John Grant); the standard annotated disassembly is by Dr. Ian Logan and Dr. Frank O'Hara. The faults of the 1982 ROM that this project corrects were found and documented by Dr. Ian Logan, Dr. Frank O'Hara, Dr. Steven Vickers, Geoff Wearmouth, Andrew Owen and others (Appendix B of the reference manual lists them one by one). The Gosh Wonderful ROM (GW03) and the Looking Glass ROM (LG18) of Geoff Wearmouth were the inspiration for the editor in which the keywords are typed letter by letter, and his lists of faults were used. This repository does not contain any of those ROMs or their disassemblies. The excerpts refer to the routines and labels of the ROM by name and address, so that they can be assembled inside a ROM source that the user already has. Comments of the original disassembly were removed from the excerpts; if one remains by mistake, please open an issue and it will be removed.

## Third-party material

- **Editor keys and SCREEN\$ with the UDGs:** the key assignments SYMBOL SHIFT + Q, E, W (LOAD, RUN, CODE), the symbols of the digit keys in extended mode and the idea of the UDGs in SCREEN\$ follow Andrew Owen (OpenSE BASIC, GPL v2). Only the behavior was adopted (no OpenSE code is included); the code in this repository is new.
- **RND:** the idea of a faster RND that keeps the sequence of 1982 is sn3j’s (Germany), thread “ZX original RND number generator, sped up” on the Spectrum Computing forum (t=8510). The reduction modulo 65537 with 2^16 = -1 of the first version is by Dr. Andy Wright (SAM Coupé ROM v3.0), whose ROMs may be freely redistributed (2008). The credits have to be kept.
- **Decimal literals:** the `DIVISOR` routine (builds 10^f by multiplying by ten once per fractional digit), called by the new code, is by Geoff Wearmouth (author of the Gosh Wonderful ROM, GW03, and of the Looking Glass ROM, LG18).
- **SQR:** Júlia Helena Pimenta Ferreira (the progression of sums of consecutive odd numbers, formalized by her teacher Frederico Ferreira as the “Regressão de Júlia”); the Newton-Raphson step is the classic method, as in the Jupiter Ace manual (Steve Vickers) and in the Looking Glass ROM of Geoff Wearmouth.
- **Small changes of the calculator and of BEEP:** Dániel Nagy (zx-rom-mods, zx82.asm, github.com/nagydani/zx-rom-mods); the ideas only, the code is not copied.
- **CIRCLE and DRAW arcs:** classical algorithms (midpoint circle, incremental rotation of a vector); the references are in the manual (not published yet).

## Licenses

The routines marked `License: CC BY-NC 4.0` in their files are the ones developed for this project (the arcs of DRAW, the square root, the integer powers, the polynomials and the new algorithms of EXP, LN, SIN, COS and ATN, the decimal literals, the multiplication loop, the new addition, the tolerant comparison and POINTERS). Any commercial use of them (including the inclusion in a product that is sold) needs the written permission of the author. The text of the license is in [`licenses/CC-BY-NC-4.0.txt`](licenses/CC-BY-NC-4.0.txt). The other routines, and the ones marked *Free to use*, have no license: they are free to use, keeping the credits above.

## No warranty

The routines come as they are, without warranty of any kind. They were tested in an emulator only.
