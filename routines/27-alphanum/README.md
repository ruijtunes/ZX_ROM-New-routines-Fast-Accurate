# ALPHANUM: letters and digits

**Replaces:** the code of ALPHANUM (`$2C88`, 5 bytes: CALL NUMERIC, CCF, RET C); ALPHA (`$2C8D`) and NUMERIC (`$2D1B`) are as in 1982  
**Manual:** section 21.9 of the *New ZX Spectrum ROM Reference Manual*, below.

## Summary

ALPHANUM says whether a character is a letter or a digit, and ALPHA, which follows it, whether it is a letter. The interpreter asks about every character of a name (20 times for ALPHANUM and 18 for ALPHA in a turn of BM4). The new ALPHANUM is `CP $3A` and `JP C,ALN3`, 5 bytes as before: a character below the colon goes to `ALN3` (4 bytes), every other one falls into ALPHA.

## Result

- 27 to 42 T-states less in every call of the routine (65 to 120 → 38 to 78), with the same A, carry, BC, DE and HL for the 256 values of A, the two values of the carry and the two entry points.
- 4 bytes more, in a free block of the 1982 code (`$382F`).
- The mean of the eight PCW tests 1.0% faster (BM2 1.8%, BM3 1.7%, BM4 1.4%).

## The manual: section 21.9, ALPHANUM: letters and digits

ALPHANUM (\$2C88) says whether a character is a letter or a digit, and ALPHA (\$2C8D), which follows it, whether it is a letter. The interpreter asks about every character of a name: in a turn of BM4, 20 times for ALPHANUM and 18 for ALPHA. The ALPHANUM of 1982 was CALL NUMERIC, CCF and RET C, and then ALPHA, so the commonest answers, a character that ends a name (an operator, a colon, a space) and a digit, went through NUMERIC and the first tests of ALPHA: 65 to 120 T-states for the routine alone.

The new ALPHANUM is CP \$3A and JP C,ALN3: 5 bytes, as before, and ALPHA stays at its address. A character below the colon goes to ALN3 (CP \$30, CCF, RET: 4 bytes, in a free block at \$382F), which leaves the carry set if the character is a digit and reset if it is below \$30. Every other character falls into ALPHA, which already says what is needed. The results are the same: A, the carry, BC, DE and HL are equal in the two routines for the 256 values of A, the two values of the carry and the two entry points.

*Table 21.6 — The time of ALPHANUM (CALL not included), by the kind of character, in the 1982 ROM and in this one (T-states, mean over the characters of each kind and the two values of the carry, measured in the emulator).*

| **Character** | **1982 ROM** | **This ROM** | **Saved** |
|---|---|---|---|
| below \$30: space, operators, quotes, brackets | 66 | 38 | 28 |
| a digit | 65 | 38 | 27 |
| \$3A to \$40: colon, semicolon, < = > ? @ | 81 | 39 | 42 |
| an upper-case letter | 93 | 51 | 42 |
| \$5B to \$60 | 109 | 67 | 42 |
| a lower-case letter | 120 | 78 | 42 |
| \$7B and above | 120 | 78 | 42 |

The change alone makes BM2 1.8%, BM3 1.7% and BM4 1.4% faster, and the mean of the eight PCW tests 1.0% (26.68 s to 26.42 s). It costs 4 bytes, in a free block of the 1982 code.

## Code

This folder's `.asm` is the part of the ROM source that implements the routine. It depends on the labels of the rest of the ROM source and is meant to be assembled inside it (sjasmplus); the labels are those of the standard ROM disassembly.
