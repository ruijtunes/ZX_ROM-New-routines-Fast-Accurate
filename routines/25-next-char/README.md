# NEXT-CHAR: the reading of the program

**Replaces:** the CALL of CH-ADD+1 at `$0020` (RST 20, NEXT-CHAR); GET-CHAR (RST 18) and TEST-CHAR (`$001C`) are as in 1982  
**Manual:** section 21.7 of the *New ZX Spectrum ROM Reference Manual*, below.


## Summary

The interpreter reads every program, command and expression through RST 18 and RST 20, and in 1982 both go through SKIP-OVER for every character. The new NEXT-CHAR decides at once the characters of `$21` or more (letters, digits and signs, almost all of them) and calls SKIP-OVER only for the spaces, the control codes and ENTER. The code is `NCF`, 17 bytes; RST 20 is a JP to it, and no entry point of the 1982 ROM moved.

## Result

- NEXT-CHAR takes 73 T-states for a letter, a digit or a sign instead of 130 (57 less), 88 less when there is a space or a colour code to skip and 243 less for the hidden bytes of a number.
- 17 bytes. A faster GET-CHAR in the same way (14 bytes) would add 0.65% to the mean of the PCW benchmarks and was not adopted.
- Verified against the 1982 routines with 3,000 random sequences in each of RST 18, `TEST-CHAR` and RST 20, and with 14,080 texts that begin with each of the 256 characters (42,240 calls), and with 31 BASIC programs.

## The manual: section 21.7, Reading the program: NEXT-CHAR

The interpreter reads a program, a command or an expression through two restarts: GET-CHAR (RST 18), which returns the character at CH-ADD, and NEXT-CHAR (RST 20), which moves CH-ADD to the next character and returns it. In 1982 both end in SKIP-OVER (`\$007D`), which has to decide for each character whether it is one of those that the interpreter does not see: the spaces, the control codes (the colours, with their parameter, and the five bytes of a number after \$0E) and ENTER. Almost every character that is read is a letter, a digit or a sign, with a code of \$21 or more. NEXT-CHAR now decides that at once: it advances CH-ADD, loads the character and, if the code is \$21 or more, returns; if not, it calls SKIP-OVER as before and starts again (when SKIP-OVER returns with the carry set HL is already CH-ADD, so it is not loaded again). The code is `NCF`, 17 bytes; RST 20 is now a JP to it, and GET-CHAR (`\$0018`), TEST-CHAR (`\$001C`), CH-ADD+1 (`\$0074`) and SKIP-OVER (`\$007D`) are where they were, so that no entry point of the 1982 ROM moved. The same test in GET-CHAR (14 bytes) would add only 0.65% to the mean of the PCW benchmarks, and RST 18 has room for a jump only, so it is not in the ROM (Chapter 22).

Verification: GET-CHAR, TEST-CHAR and NEXT-CHAR, called directly with 3,000 random sequences each (spaces, colour codes with their parameters, the number marker, ENTER) and with 14,080 texts that begin with each of the 256 characters and go on with every kind of control code (42,240 calls), leave the same A, flags, BC, DE, HL and CH-ADD, and the same system variables, as the routines of 1982; and 31 BASIC programs, with the editor, the tokenizer typed key by key, arithmetic, graphics, streams and errors, give the same screen, the same program and the same variables in both ROMs. Table 21.4 gives the time of NEXT-CHAR: it saves 57 T-states for every letter, digit or sign that is read, and a BASIC program reads thousands of them.

*Table 21.4 — The time of NEXT-CHAR (RST 20), from the call to the return with the next character, in the 1982 ROM and in this one (T-states, measured in the emulator). GET-CHAR is the same in both.*

| **Case** | **1982 ROM** | **This ROM** | **Saved** |
|---|---|---|---|
| NEXT-CHAR, the next character is a letter, digit or sign | 130 | 73 | 57 |
| NEXT-CHAR, the next character is a space and then a letter | 294 | 206 | 88 |
| NEXT-CHAR, the next character is a colour code (INK n) and then a letter | 343 | 255 | 88 |
| NEXT-CHAR, the next character is the five hidden bytes of a number and then a sign | 1,018 | 775 | 243 |
| GET-CHAR, a letter | 69 | 69 | same |

## Code

This folder's `.asm` is the part of the ROM source that implements the routine. It depends on the labels of the rest of the ROM source and is meant to be assembled inside it (sjasmplus); the labels are those of the standard ROM disassembly.
