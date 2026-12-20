# Corrections to the original ROM

**Manual:** chapter 20 of the *New ZX Spectrum ROM Reference Manual*, below.

## Summary

The 1982 ROM contains a number of known errors, cataloged in several published lists and ROM projects. The new ROM corrects those that can be corrected without breaking compatibility. Appendix B lists 45 distinct entries and gives, for each one, the correction that was suggested, its status in the new ROM and the address where it lives. Of these, 28 are corrected, resolved or not reproducible, and 17 are not corrected, by design or because they are faults of the manuals, of user code or of the hardware rather than of the ROM.

The complete list, with the 45 entries, their sources, the correction that was suggested, the status and where each correction lives, is in [`faults.md`](faults.md) (Appendix B of the manual).

## Result

- 28 of the 45 cataloged entries corrected, resolved or not reproducible

## The manual: Chapter 20: Corrections to the original ROM


*Kind: corrections.*

### 20.1 Overview

The 1982 ROM contains a number of known errors, cataloged in several published lists and ROM projects. The new ROM corrects those that can be corrected without breaking compatibility. Appendix B lists 45 distinct entries and gives, for each one, the correction that was suggested, its status in the new ROM and the address where it lives. Of these, 28 are corrected, resolved or not reproducible, and 17 are not corrected, by design or because they are faults of the manuals, of user code or of the hardware rather than of the ROM.

### 20.2 What is corrected

| **Area**                                        | **Examples of corrected errors**                                                                                                                                                                                                                                                                                                                                                                                                               |
|-------------------------------------------------|------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------|
| Arithmetic and calculator                       | `INT -65536` gives −65536 and not −1; `1/2=.5` is true; an integer sum of −65536 is stored correctly; `MOD` and `DIV` give the right result when X/Y is negative; the division routine registers the 34th bit; spaces and color codes inside the fractional part of a number are no longer skipped                                                                                                                                             |
| Printing, screen and keyboard                   | `CHR$ 9` moves the print position and `CHR$ 8` at the top of the screen does not leave it; `SCREEN$` and `STR$` leave no extra value on the calculator stack; the “scroll?” and “Start tape” prompts accept only a single ASCII key or ENTER; the full 24-line scroll no longer writes to ROM; the keys V to Z in graphics mode no longer give keywords; the color statements select the screen first after a peripheral channel has been used |
| BASIC commands, line numbers, streams and files | `LIST`, `GO TO` and `RESTORE` with a number above 16383 give report B; `PLOT`, `POINT`, `ATTR` and `SCREEN$` with negative or invalid coordinates give report B; `CLOSE #4` gives report O; `SAVE "x" DATA a$()` gives report C; `OPEN #1,"s"` followed by `INPUT a$` gives report J                                                                                                                                                           |
| System                                          | The NMI always does the warm reset; the five bytes are no longer written into ROM (the routine that wrote them, SKIP-CONS, no longer exists)                                                                                                                                                                                                                                                                                                   |

Each of these was checked in the emulator where the entry in Appendix B says *Verified*; the entries marked *Not tested* need hardware, such as a printer, or a longer test.

The frequency of BEEP (one byte). BEEP computes the tone period for the routine BEEPER as 437500/f − 30.125, but BEEPER takes 236 + 8 × HL T-states per cycle, and the constant that matches that time is 29.5, as in OpenSE BASIC. With 30.125 every note is a little sharp, and the error grows with the pitch. The byte of the constant changed from \$71 to \$6C, with no cost in space or time. Measured in the emulator for 260 pitches from −60 to 69.5, the largest error falls from 7.5 to 4.2 cents between 1 and 2 kHz, from 27.3 to 15.5 between 4 and 8 kHz and from 41.3 to 26.3 above 8 kHz; at 4,186 Hz it goes from +16.9 to +0.25 cents. What remains is the rounding of the tone period to a whole number, which BEEPER cannot avoid. The interpolation between semitones for fractional pitches (up to 2.8 cents) and the duration limit of 10 seconds are not changed.

### 20.3 What is not corrected

The 17 entries that are not corrected are listed in the Not corrected table of Appendix B. They include the faults that concern user-written channels or machine code (the FN, USR and COLOUR CONTROLS errors), the limitation of the PLOT and DRAW commands to the upper 22 lines, and the leading space on the first line, which is kept so that listings appear as in books and magazines. One of them concerns the new editor: the routine that repeats a held key, K_REPEAT, still re-inserts the stored key without testing whether it is a keyword. In the new ROM only SYMBOL SHIFT + Q, E and W, which give the keywords LOAD, RUN and CODE, can still produce a keyword that way, so the effect is much smaller than in the original ROM (entry E16).

### 20.4 Corrected implicitly

Three entries of Appendix B (B9, B12 and most of E16) are errors of the keyword keys of the old editor: the graphics-mode keys V to Z that gave keywords, and the repetition of a keyword when a key is held down in K mode. The new editor has no K mode and no key gives a keyword any more, apart from the three keywords LOAD, RUN and CODE on SYMBOL SHIFT + Q, E and W. No code was written for these errors; they no longer have a cause. Appendix B explains each one in the section Corrected implicitly by the new editor.

### 20.5 How the corrections are listed

The corrections come from the lists named in the table of sources at the start of Appendix B. Where two lists describe the same error it appears once, and the doubtful items and the items that concern only the 128K or the Interface One are collected at the end of the appendix.

## License

Free to use.
