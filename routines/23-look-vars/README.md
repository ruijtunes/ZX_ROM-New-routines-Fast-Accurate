# LOOK-VARS: the numbers with a name of one letter without NEXT-ONE

**Replaces:** the call of NEXT-ONE that LOOK-VARS makes for every record that is not the variable that it looks for (V-NEXT, `$292B`)  
**Manual:** section 21.5 of the *New ZX Spectrum ROM Reference Manual*, below.


## Summary

Every use of a variable in a BASIC program searches the area of the variables record by record, and for each record that is not the wanted one LOOK-VARS asks NEXT-ONE how long it is. A number with a name of one letter has always 6 bytes, and NEXT-ONE needs about 230 T-states to say so. The new `VNO_FAST` (14 bytes) answers it at once for these records and passes every other record to NEXT-ONE.

## Result

- A statement that uses the last of 26 variables costs 31.6% less than in 1982 (15,055 → 10,291 T-states), and `LET z=z+1` 34.1% less; the search alone saves about 230 T-states for every number with a name of one letter that it skips.
- 14 bytes; the call in LOOK-VARS is the same size, only its address changes. The area of the variables is not changed.

## The manual: section 21.5, The search for the variables: VNO_FAST

Every use of a variable in a program looks for it in the area of the variables, one record after another from the first, and for each record that is not the one that is wanted LOOK-VARS asks NEXT-ONE how long the record is. NEXT-ONE is a general routine (it measures the lines of the program, the strings, the arrays, the numbers with long names) and, for the commonest record, a number with a name of one letter, which always has 6 bytes (the name and the five of the value), it takes about 230 T-states. A program with 26 variables pays up to 25 times that to reach the last one. LOOK-VARS now calls `VNO_FAST` (14 bytes) in the place of NEXT-ONE. `VNO_FAST` looks at the first byte of the record: if its three upper bits are 011, a number with a name of one letter, it returns at once the address of the next record, 6 bytes on; any other record goes to NEXT-ONE as before, with a jump, so that the return is to LOOK-VARS. The variable that is found is the same, and the area of the variables does not change.

Verification: four programs (variables of one and of several letters, strings, arrays, FOR variables, the 26 letters, variables that are created and replaced after CLEAR, names that begin with the same letter) leave the same area of variables and the same screen as the search of 1982, at every step. Table 21.2 gives the cost of one statement alone, that is, the time of the loop with the statement minus the time of the empty loop. Every statement is 22.2% faster than in 1982, with two variables, because the program is read faster (Sections 21.7 to 21.9) and the operators are dispatched faster (Section 21.4); the search adds to that the farther the variable is: the last of 26 costs 31.6% less than in 1982, and LET z=z+1 34.1% less.

*Table 21.2 — The cost of a statement that uses variables, with 2 and with 26 variables defined, in the 1982 ROM and in this one (T-states: the time of 1000 iterations of FOR i=1 TO 1000 with the statement, minus the same loop empty, divided by 1000; measured in the emulator). The 26 variables are LET a=0 to LET z=25, in this order; the two variables are LET a=1: LET b=2.*

| **Statement** | **1982 ROM** | **This ROM** | **Saved** |
|---|---|---|---|
| LET b=a, 2 variables | 7,978 | 6,207 | 22.2% |
| LET b=a, 26 variables (a is the first) | 7,978 | 6,207 | 22.2% |
| LET b=z, 26 variables (z is the last) | 15,055 | 10,291 | 31.6% |
| LET z=z+1, 26 variables | 24,976 | 16,447 | 34.1% |
| LET z=a+b+c+d, 26 variables | 28,392 | 20,040 | 29.4% |

## Code

This folder's `.asm` is the part of the ROM source that implements the routine. It depends on the labels of the rest of the ROM source and is meant to be assembled inside it (sjasmplus); the labels are those of the standard ROM disassembly.
