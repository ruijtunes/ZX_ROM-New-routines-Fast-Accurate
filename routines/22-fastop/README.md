# FASTOP: the operators and the functions of an expression without the entry of 1982

**Replaces:** the way the scanner asks the calculator to apply one operator or one function (`RST 28`, the literal *fp-calc-2*, `end-calc`), in S-STK-LST  
**Manual:** section 21.4 of the *New ZX Spectrum ROM Reference Manual*, below.


## Summary

Once the operands of an operator, or the argument of a function, are on the calculator stack, the scanner of 1982 asked the calculator to apply it with `RST 28`, the literal *fp-calc-2* (which reads the literal from BREG and dispatches it again) and `end-calc`. Besides the operation, each one paid the entry of the calculator, two more dispatches of literals and the exit. FASTOP does the entry in 10 bytes and goes to the dispatch of the calculator with the literal already in A: `CALL STK-PNTRS`, the swap of HL', and a jump to FIRST-3D, so that the operation and the `end-calc` that follows it run as always and the scanner gets back the same registers and the same stack. It takes the place of the nine bytes of the call of 1982, with no change of size, and its 10 bytes are in a free block of the ROM.

## Result

- 259 T-states less in every operator and every function of an expression, in programs and in commands: from 1.9% in `LET a=i*2+3` to 3.4% in an expression with five operators, and about 0.5% in programs of 30 results and in the game Moria
- Verified: 119 expressions typed as commands (the operators, the comparisons of numbers and of strings, AND, OR and NOT, concatenation and slices, the functions, VAL, VAL$, STR$, CHR$, LEN, CODE, USR, PEEK, IN, ATTR, POINT, SCREEN$, INKEY$, calls of FN, nested too) give the same variable, the same STKEND and the same error code as the ROM without FASTOP; so do 20 commands with run-time errors, a program of 30 results, the labyrinth of Moria (216 rooms, the same seed) and 85 arcs and circles on the same screen
- Not done: the end of FASTOP (the dispatch of `end-calc`, 268 T-states) is shared by all the literals; a private end would save 358 T-states more, with 34 bytes in all (not built in the ROM)

## The manual: section 21.4, The scanning of expressions: FASTOP

The interpreter reads every expression with the routine SCANNING, and SCANNING asks INDEXER about each element: is it one of the characters or functions of a short table (the quote, the bracket, the point, +, FN, RND, PI, INKEY\$, BIN, SCREEN\$, ATTR and POINT), and, after an operand, is it one of the 13 operators. INDEXER walks a table pair by pair at 44 T-states a pair. What the scanner asks for most (the variables, the digits and the end of an expression: a colon, a closing bracket, a carriage return or THEN) is not in the tables, so INDEXER read all of the table to say so: 550 to 594 T-states for each answer. In the programs that were profiled, INDEXER took from 4% to 18% of the time.

Before each of the two calls a short routine decides, with a few comparisons of ranges, whether the code can be in the table: `FAST_SF` for the functions and `FAST_OP` for the operators. If it cannot, the answer of INDEXER is given at once (HL at the end marker of the table, A = 0, carry reset): 47 to 126 T-states. If it may be in the table, INDEXER is called as before, so that a code found in the table costs 47 to 90 T-states more than it did. `FAST_SF` takes 42 bytes and `FAST_OP` 36, in the spare area (the jump to INDEXER of `FAST_OP` is the one of `FAST_SF`); INDEXER and the tables are the same.

Verification: the 256 codes were asked of INDEXER and of the new routines, and HL, A, BC, DE and the flags carry and zero are the same in all of them (the flag H differs: the end marker is cleared with XOR A and not with AND A, and nothing reads that flag). 61 lines with valid expressions, syntax errors and run-time errors give the same result, the same error code and the same position of the error. Entering a line gains only 1.2%, because the time of ENTER is spent mostly elsewhere. The cost is 80 bytes and no address of the 1982 ROM changed.

#### FASTOP: the operators and the functions without the entry of 1982

Once the operands of an operator or the argument of a function are on the calculator stack, the scanner in 1982 asked the calculator to apply it with RST 28, the literal fp-calc-2 (which reads the literal from BREG and dispatches it again) and end-calc. Besides the operation, each one paid the entry of the calculator, two more dispatches of literals and the exit: 618 T-states in an addition of small integers, which takes 519 by itself. FASTOP does the entry in 10 bytes and goes to the dispatch of the calculator with the literal already in A: CALL STK-PNTRS, the swap of HL', and a jump to the address FIRST-3D (the dispatch of the literals), so that the operation and the end-calc that follows it run as always and the scanner gets back the same registers and the same stack. It takes the place of the nine bytes of the call of 1982 in the scanner, with no change of size, and its 10 bytes are in the spare area.

It saves 259 T-states in every operator and every function of an expression, in the programs and in the commands: from 1.9% in LET a=i*2+3 to 3.4% in an expression with five operators, and about 0.5% in the programs of 30 results and of Moria. The routines that read B must receive it: VAL and VAL\$ tell themselves apart by the literal in B, as in 1982, and the comparisons read the literal from A, where the dispatch leaves it doubled. Verification: 119 expressions typed as commands (the 13 operators, the six comparisons of numbers and of strings, AND, OR and NOT with numbers and strings, concatenation and slices, the 17 functions, VAL, VAL\$, STR\$, CHR\$, LEN, CODE, USR, PEEK, IN, ATTR, POINT, SCREEN\$, INKEY\$ and calls of FN, nested too) give the same variable, the same STKEND and the same error code as the call of 1982; so do 20 commands with run-time errors (division by zero, LN 0, SQR of a negative number, overflow, VAL of an incomplete expression) and the programs of 30 results, of Moria (the 216 rooms of 1982 and the same seed) and of 85 arcs and circles, with the same screen. FASTOP does not shorten the exit (the dispatch of end-calc, 268 T-states more, is shared by all the literals): a private end would save 358 T-states more, with 34 bytes in all (Table 22.1).

## Code

[`fastop.asm`](fastop.asm) is the part of the ROM source that implements this routine (the call in the scanner and FASTOP). It depends on the labels of the rest of the ROM source and is meant to be assembled inside it (sjasmplus). The labels are those of the ROM source.

## License

CC BY-NC 4.0 (see the [license](../../licenses/CC-BY-NC-4.0.txt) and the [notice](../../NOTICE.md)).
