# SCREEN\$ recognises the UDGs

**Replaces:** the end of S-SCRN\$-S (the search of SCREEN\$)  
**Manual:** chapter 19 of the *New ZX Spectrum ROM Reference Manual*, below.

## Summary

SCREEN\$ (x,y) gives the character that is printed at line x and column y. It knew only the 96 characters of the character set (codes 32 to 127), in normal and in inverse video: a user-defined graphic (UDG, codes 144 to 164) printed on the screen gave the empty string. The new SCREEN\$ looks at the 21 UDGs too, when no character matches, and gives CHR\$ 144 to CHR\$ 164, in normal or in inverse video. The idea is that of OpenSE BASIC \[23\]. Everything else is as before: if nothing matches the result is the empty string, the mosaics (codes 128 to 143) are not recognized, and a position outside the screen gives report B (Chapter 20). With the UDGs that the machine has when it is switched on (the shapes of the letters A to U) SCREEN\$ still gives the letter, because the characters are searched first, as in 1982.

## Result

- UDGs found: 0 of 21 → 21 of 21; the same 75 bytes; 12 bytes in free blocks

## The manual: Chapter 19: SCREEN\$ recognises the UDGs


*Kind: improvement.*

### 19.1 What it does

SCREEN\$ (x,y) gives the character that is printed at line x and column y. It knew only the 96 characters of the character set (codes 32 to 127), in normal and in inverse video: a user-defined graphic (UDG, codes 144 to 164) printed on the screen gave the empty string. The new SCREEN\$ looks at the 21 UDGs too, when no character matches, and gives CHR\$ 144 to CHR\$ 164, in normal or in inverse video. The idea is that of OpenSE BASIC \[23\]. Everything else is as before: if nothing matches the result is the empty string, the mosaics (codes 128 to 143) are not recognized, and a position outside the screen gives report B (Chapter 20). With the UDGs that the machine has when it is switched on (the shapes of the letters A to U) SCREEN\$ still gives the letter, because the characters are searched first, as in 1982.

### 19.2 How it works

The routine of 1982 (S-SCRN\$-S) forms the address of the screen cell and compares its eight bytes with the eight bytes of each character in turn, first as they are and then inverted (each byte exclusive-or \$FF). The loop goes round 96 times, with the pointer to the glyphs in HL (CHARS + \$0100) and the count in B. The new routine adds a second pass:

- Two passes. If the 96 characters have been tried and none matched, the same loop is entered again with the pointer to the UDGs (the system variable UDG, \$5C7B) and a count of 21. Which pass is running is kept in register C, which the loop saves and restores with B at every turn: C = 1 for the characters and C = 38 for the UDGs.
- The code. When a glyph matches, the code is \$7F − B + C, where B is what is left of the count. For the characters B = 96 − index and C = 1, which gives 32 + index, as before; for the UDGs B = 21 − index and C = 38, which gives 144 + index.

### 19.3 In the ROM

Table 19.1 — The pieces of the new SCREEN\$ (75 + 12 bytes).

| **Piece**                                                                                                             | **Bytes** |
|-----------------------------------------------------------------------------------------------------------------------|-----------|
| The loop of SCREEN\$ (S-SCRN\$-S, with the entry shorter by 3 bytes, the code with C and the test of the second pass) | 75        |
| SCRN_UDG: the pointer to the UDGs                                                                                     | 6         |
| SCRN_UDG2: the count of the UDGs and the offset of the code, and back to the loop                                     | 6         |

### 19.4 Results

Table 19.2 — SCREEN\$ in the previous ROM and in the new ROM. The times are T-states of one call, without the loop and the assignment around it.

| **Case**                                              | **Previous ROM**       | **New ROM**                 |
|-------------------------------------------------------|------------------------|-----------------------------|
| Characters 32 to 127 (96 cells)                       | 96 found               | 96 found                    |
| The same characters in inverse video (96 cells)       | 96 found               | 96 found                    |
| The 21 UDGs, redefined with different shapes          | 0 found (empty string) | 21 found (codes 144 to 164) |
| The 21 UDGs in inverse video                          | 0 found (empty string) | 21 found (codes 144 to 164) |
| The blank cell and the solid cell (CHR\$ 128 and 143) | 32 and 32              | 32 and 32                   |
| A cell that matches nothing                           | empty string           | empty string                |
| Time of a call that finds a character (A)             | 10,006                 | 9,984                       |
| Time of a call that finds nothing                     | 13,367                 | 16,236                      |
| Time of a call that finds the 17th UDG                | 13,367 (nothing)       | 18,633                      |

**VERIFICATION:** the 96 characters in normal and in inverse video (192 cells) give the same codes as the previous ROM; the 21 UDGs, redefined with different shapes, in normal and in inverse video (42 cells), are found by the new ROM and were not found by the previous one; the 16 mosaics give the same results (the blank and the solid cell are the space and its inverse); and a cell with pixels that match nothing gives the empty string. The bytes of the ROM that changed are those of SCREEN\$ and of the two pieces. Nothing was tested on hardware.

## Code

[`screen_udg.asm`](screen_udg.asm) is the part of the ROM source that implements this routine. It depends on the labels of the rest of the ROM source and is meant to be assembled inside it (sjasmplus). The labels are those of the ROM source.

## License

Free to use. Credit: Andrew Owen (OpenSE BASIC, GPL v2) for the idea of the UDGs in SCREEN\$ (the code is new).
