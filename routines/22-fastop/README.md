# FASTOP: the operators and the functions of an expression without the entry of 1982

**Replaces:** the way the scanner asks the calculator to apply one operator or one function (`RST 28`, the literal *fp-calc-2*, `end-calc`), in S-STK-LST  
**Manual:** section 18.6 of the *New ZX Spectrum ROM Reference Manual* (not published yet).

## Summary

Once the operands of an operator, or the argument of a function, are on the calculator stack, the scanner of 1982 asked the calculator to apply it with `RST 28`, the literal *fp-calc-2* (which reads the literal from BREG and dispatches it again) and `end-calc`. Besides the operation, each one paid the entry of the calculator, two more dispatches of literals and the exit. FASTOP does the entry in 10 bytes and goes to the dispatch of the calculator with the literal already in A: `CALL STK-PNTRS`, the swap of HL', and a jump to FIRST-3D, so that the operation and the `end-calc` that follows it run as always and the scanner gets back the same registers and the same stack. It takes the place of the nine bytes of the call of 1982, with no change of size, and its 10 bytes are in a free block of the ROM.

VAL and VAL$ tell themselves apart by the literal in B, as in 1982 (the first version of FASTOP left B as it was and VAL gave a wrong result, found by the test), so FASTOP loads B from A.

## Result

- 259 T-states less in every operator and every function of an expression, in programs and in commands: from 1.9% in `LET a=i*2+3` to 3.4% in an expression with five operators, and about 0.5% in programs of 30 results and in the game Moria
- Verified: 119 expressions typed as commands (the operators, the comparisons of numbers and of strings, AND, OR and NOT, concatenation and slices, the functions, VAL, VAL$, STR$, CHR$, LEN, CODE, USR, PEEK, IN, ATTR, POINT, SCREEN$, INKEY$, calls of FN, nested too) give the same variable, the same STKEND and the same error code as the ROM without FASTOP; so do 20 commands with run-time errors, a program of 30 results, the labyrinth of Moria (216 rooms, the same seed) and 85 arcs and circles on the same screen
- Not done: the end of FASTOP (the dispatch of `end-calc`, 268 T-states) is shared by all the literals; a private end would save 358 T-states more, with 34 bytes in all (not built in the ROM)

## Code

[`fastop.asm`](fastop.asm) is the part of the ROM source that implements this routine (the call in the scanner and FASTOP). It depends on the labels of the rest of the ROM source and is meant to be assembled inside it (sjasmplus). The labels are those of the ROM source.

## License

CC BY-NC 4.0 (see the [license](../../licenses/CC-BY-NC-4.0.txt) and the [notice](../../NOTICE.md)).
