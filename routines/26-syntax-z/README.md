# SYNTAX-Z: the test of the syntax in line

**Replaces:** the CALL of SYNTAX-Z (`$2530`) in S-DECIMAL (`$268D`), S-STK-LST (`$274C`) and V-RUN/SYN (`$28EF`); SYNTAX-Z itself is as in 1982  
**Manual:** section 21.8 of the *New ZX Spectrum ROM Reference Manual*, below.

## Summary

SYNTAX-Z (`$2530`) is BIT 7,(IY+$01) and RET: it says whether the interpreter is only checking the syntax of a line or is running it. The scanner and the search for the variables ask it all the time (12 times in every turn of BM2 and 24 in BM4), and every call costs 47 T-states, 27 of them for the call and the return. In the three places that ask most the BIT is now written in the routine itself, and each place gives back, inside itself, the byte that the BIT needs (4 bytes against the 3 of the CALL).

## Result

- 27 T-states less in every call of the three places (47 → 20): 18 of the 24 calls in a turn of BM4.
- No byte more: S-DECIMAL takes the number from the stack with STK-PNTRS (a byte less), S-STK-LST does `LD A,E` once before the test, and a `JP Z` of V-RUN/SYN became a `JR Z`.
- The three changes together make BM2 to BM5 about 0.9% faster and the mean of the eight PCW tests 0.55%. Verified with the 31 BASIC programs, 27 lines with operands of the wrong type and 16 lines with numbers, variables, functions, DEF FN and arrays.

## The manual: section 21.8, SYNTAX-Z: the test of the syntax in line

SYNTAX-Z (\$2530) is two instructions, BIT 7,(IY+\$01) and RET. It says whether the interpreter is only checking the syntax of a line, as it does when the line is typed, or is running it, and the scanner and the search for the variables ask it all the time: 12 times in every turn of BM2 and 24 in BM4. A call costs 47 T-states (CALL 17, BIT 20, RET 10), 27 of which pay for the call and the return. In three places the BIT is now written in the routine itself: S-DECIMAL (\$268D), which reads every number of the program, S-STK-LST (\$274C), through which every operator and every function goes, and V-RUN/SYN (\$28EF), through which every variable goes. In a turn of BM4 they are 18 of the 24 calls: 486 T-states.

The BIT takes 4 bytes and the CALL 3, and a routine of the 1982 ROM cannot grow, because the routines after it would move, so each place gives the byte back inside itself (Table 21.5). The other 27 callers (CHECK-END, LINE-END, IF and the rest) keep the call: they have no byte to give.

*Table 21.5 — The three places where the test of the syntax is in line.*

| **Place** | **Calls in a turn of BM4** | **The byte that pays for the BIT** |
|---|---|---|
| S-DECIMAL (\$268D): every number of the program | 7 | the syntax branch takes the number from the stack with STK-PNTRS (12 bytes in place of 13) |
| S-STK-LST (\$274C): every operator and every function | 6 | both branches began with LD A,E; it is done once, before the test (BIT does not change A) |
| V-RUN/SYN (\$28EF): every variable | 5 | a JP Z of the same routine became a JR Z |

Verification: the 31 BASIC programs of the other sections, 27 lines with operands of the wrong type (a string plus a number, a function of the wrong type, a negation of a string), 16 lines with numbers, variables, functions, DEF FN and arrays, and the numbers of a program give the same result, the same error code and the same position of the error as in the 1982 ROM. The three changes together make BM2 to BM5 about 0.9% faster and the mean of the eight PCW tests 0.55% (26.83 s to 26.68 s).

## Code

This folder's `.asm` is the part of the ROM source that implements the routine. It depends on the labels of the rest of the ROM source and is meant to be assembled inside it (sjasmplus); the labels are those of the standard ROM disassembly.
