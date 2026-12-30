# LOOK-VARS: the numbers with a name of one letter without NEXT-ONE

**Replaces:** the call of NEXT-ONE that LOOK-VARS makes for every record that is not the variable that it looks for (V-NEXT, `$292B`)  
**Manual:** section 18.6 of the *New ZX Spectrum ROM Reference Manual*, below.

## Summary

Every use of a variable in a BASIC program searches the area of the variables record by record, and for each record that is not the wanted one LOOK-VARS asks NEXT-ONE how long it is. A number with a name of one letter has always 6 bytes, and NEXT-ONE needs about 230 T-states to say so. The new `VNO_FAST` (14 bytes) answers it at once for these records and passes every other record to NEXT-ONE.

## Result

- The last of 26 variables is found 22% faster (`LET b=z`: 13,953 → 10,834 T-states), `LET z=z+1` with 26 variables 26% faster, `LET z=a+b+c+d` 15%; with the first variables the gain is 1.8%.
- 14 bytes in the free block of `$3704`; the call in LOOK-VARS is the same size, only its address changes. The area of the variables is not changed.
- v0.2.4 (not released yet): the same statements take 2% to 4% less again, because the program is read faster ([NEXT-CHAR](../25-next-char)).

## The manual: section 18.6, The search for the variables: VNO_FAST

Every use of a variable in a program looks for it in the area of the variables, one record after another from the first, and for each record that is not the one that is wanted LOOK-VARS asks NEXT-ONE how long the record is. NEXT-ONE is a general routine (it measures the lines of the program, the strings, the arrays, the numbers with long names) and, for the commonest record, a number with a name of one letter, which always has 6 bytes (the name and the five of the value), it takes about 230 T-states. A program with 26 variables pays up to 25 times that to reach the last one. LOOK-VARS now calls `VNO_FAST` (14 bytes, in the page \$37) in the place of NEXT-ONE. `VNO_FAST` looks at the first byte of the record: if its three upper bits are 011, a number with a name of one letter, it returns at once the address of the next record, 6 bytes on; any other record goes to NEXT-ONE as before, with a jump, so that the return is to LOOK-VARS. The variable that is found is the same, and the area of the variables does not change.

Verification: four programs (variables of one and of several letters, strings, arrays, FOR variables, the 26 letters, variables that are created and replaced after CLEAR, names that begin with the same letter) leave the same area of variables and the same screen as the ROM without `VNO_FAST`, at every step. Table 18.3c gives the cost of one statement alone, that is, the time of the loop with the statement minus the time of the empty loop. When the variables are the first ones the gain is small; the last of 26 costs 22% less, and LET z=z+1 26% less. The column of the 1982 ROM is there for reference. The column of v0.2.4 adds the faster reading of the program (NEXT-CHAR, below) and the new layout of the spare area: 2% to 4% less again.

*Table 18.3c — The cost of a statement that uses variables, with 2 and with 26 variables defined (T-states: the time of 1000 iterations of FOR i=1 TO 1000 with the statement, minus the same loop empty, divided by 1000; measured in the emulator). The 26 variables are LET a=0 to LET z=25, in this order; the two variables are LET a=1: LET b=2. v0.2.2 searches with NEXT-ONE, v0.2.3 with `VNO_FAST`, and v0.2.4 also reads the program with NEXT-CHAR (below). The last two columns are the saving of v0.2.3 against v0.2.2 and of v0.2.4 against v0.2.3.*

| **Statement** | **1982 ROM** | **v0.2.2** | **v0.2.3** | **v0.2.4** | **Saved by v0.2.3** | **Saved by v0.2.4** |
|---|---|---|---|---|---|---|
| LET b=a, 2 variables | 7,978 | 6,876 | 6,750 | 6,475 | 1.8% | 4.1% |
| LET b=a, 26 variables (a is the first) | 7,978 | 6,876 | 6,750 | 6,475 | 1.8% | 4.1% |
| LET b=z, 26 variables (z is the last) | 15,055 | 13,953 | 10,834 | 10,559 | 22.4% | 2.5% |
| LET z=z+1, 26 variables | 24,976 | 23,142 | 17,156 | 16,796 | 25.9% | 2.1% |
| LET z=a+b+c+d, 26 variables | 28,392 | 25,094 | 21,345 | 20,764 | 14.9% | 2.7% |

## Code

This folder's `.asm` is the part of the ROM source that implements the routine. It depends on the labels of the rest of the ROM source and is meant to be assembled inside it (sjasmplus); the labels are those of the standard ROM disassembly.
