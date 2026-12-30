# NEXT-CHAR: the reading of the program

**Replaces:** the CALL of CH-ADD+1 at `$0020` (RST 20, NEXT-CHAR); GET-CHAR (RST 18) and TEST-CHAR (`$001C`) are as in 1982  
**Manual:** section 18.6 of the *New ZX Spectrum ROM Reference Manual*, below. Version v0.2.4 (not released yet).

## Summary

The interpreter reads every program, command and expression through RST 18 and RST 20, and in 1982 both go through SKIP-OVER for every character. The new NEXT-CHAR decides at once the characters of `$21` or more (letters, digits and signs, almost all of them) and calls SKIP-OVER only for the spaces, the control codes and ENTER. The code is `NCF`, 20 bytes; RST 20 is a JP to it, and no entry point of the 1982 ROM moved.

## Result

- Every PCW benchmark takes 1.1% to 3.4% less with NEXT-CHAR alone; the mean of the eight goes from 28.01 s to 27.43 s (−2.1%).
- 20 bytes in the spare area of the ROM. The same test in GET-CHAR (14 bytes) was measured and gives 0.65% more; it was not adopted.
- Verified against the 1982 routines with 3,000 random sequences in each of RST 18, `TEST-CHAR` and RST 20, and with 31 BASIC programs.

## The manual: section 18.6, NEXT-CHAR: the reading of the program

The interpreter reads a program, a command or an expression through two restarts: GET-CHAR (RST 18), which returns the character at CH-ADD, and NEXT-CHAR (RST 20), which moves CH-ADD to the next character and returns it. In 1982 both end in SKIP-OVER (`\$007D`), which has to decide for each character whether it is one of those that the interpreter does not see: the spaces, the control codes (the colours, with their parameter, and the five bytes of a number after \$0E) and ENTER. Almost every character that is read is a letter, a digit or a sign, with a code of \$21 or more. NEXT-CHAR now decides that at once: it advances CH-ADD, loads the character and, if the code is \$21 or more, returns; if not, it calls SKIP-OVER as before and starts again. The code is `NCF`, 20 bytes in the spare area; RST 20 is now a JP to it, and TEST-CHAR (`\$001C`), CH-ADD+1 (`\$0074`) and SKIP-OVER (`\$007D`) are where they were, so that no entry point of the 1982 ROM moved. The same test in GET-CHAR (`GCF`, 14 bytes) was built and measured: it adds only 0.65% to the mean of the PCW benchmarks (27.43 s to 27.26 s), and RST 18 has room for a jump only, so it was not adopted (Chapter 22).

Verification: GET-CHAR, TEST-CHAR and NEXT-CHAR, called directly with 3,000 random sequences each (spaces, colour codes with their parameters, the number marker, ENTER), leave the same A, flags, BC, DE, HL and CH-ADD, and the same system variables, as the routines of 1982; and 31 BASIC programs, with the editor, the tokenizer typed key by key, arithmetic, graphics, streams and errors, give the same screen, the same program and the same variables in both ROMs. Table 18.3e gives the eight PCW benchmarks in three steps: NEXT-CHAR takes 1.1% to 3.4% off every test, and the two steps of the multiplication 1.9% more in the test of the functions (BM8), the only one that multiplies floating-point numbers in its loop. The differences of a few hundredths of a second in the other tests, in either direction, are those of the jumps that the new layout of the spare area made shorter or longer.

*Table 18.3e — The eight PCW benchmarks (Table 18.10), in seconds, in v0.2.3, with NEXT-CHAR added, and with the multiplication of two steps added (v0.2.4). The programs and the method are those of Section 18.9.4.*

| **Test** | **v0.2.3** | **+ NEXT-CHAR** | **+ two steps (v0.2.4)** | **Saved** | **%** |
|---|---|---|---|---|---|
| BM1 | 3.79 | 3.73 | 3.73 | 0.07 | 1.8% |
| BM2 | 6.53 | 6.31 | 6.32 | 0.21 | 3.3% |
| BM3 | 16.39 | 15.95 | 15.91 | 0.48 | 2.9% |
| BM4 | 15.54 | 15.15 | 15.12 | 0.42 | 2.7% |
| BM5 | 18.50 | 18.03 | 18.00 | 0.51 | 2.8% |
| BM6 | 43.89 | 43.02 | 42.98 | 0.92 | 2.1% |
| BM7 | 63.66 | 62.14 | 62.10 | 1.55 | 2.4% |
| BM8 | 55.76 | 55.13 | 54.09 | 1.68 | 3.0% |
| **Mean of 8** | **28.01** | **27.43** | **27.28** | **0.73** | **2.6%** |

## Code

This folder's `.asm` is the part of the ROM source that implements the routine. It depends on the labels of the rest of the ROM source and is meant to be assembled inside it (sjasmplus); the labels are those of the standard ROM disassembly.
