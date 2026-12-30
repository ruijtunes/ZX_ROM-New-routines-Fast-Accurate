# FASTOP: the operators and the functions of an expression without the entry of 1982

**Replaces:** the way the scanner asks the calculator to apply one operator or one function (`RST 28`, the literal *fp-calc-2*, `end-calc`), in S-STK-LST  
**Manual:** section 18.6 of the *New ZX Spectrum ROM Reference Manual*, below.

## Summary

Once the operands of an operator, or the argument of a function, are on the calculator stack, the scanner of 1982 asked the calculator to apply it with `RST 28`, the literal *fp-calc-2* (which reads the literal from BREG and dispatches it again) and `end-calc`. Besides the operation, each one paid the entry of the calculator, two more dispatches of literals and the exit. FASTOP does the entry in 10 bytes and goes to the dispatch of the calculator with the literal already in A: `CALL STK-PNTRS`, the swap of HL', and a jump to FIRST-3D, so that the operation and the `end-calc` that follows it run as always and the scanner gets back the same registers and the same stack. It takes the place of the nine bytes of the call of 1982, with no change of size, and its 10 bytes are in a free block of the ROM.

VAL and VAL$ tell themselves apart by the literal in B, as in 1982 (the first version of FASTOP left B as it was and VAL gave a wrong result, found by the test), so FASTOP loads B from A.

## Result

- 259 T-states less in every operator and every function of an expression, in programs and in commands: from 1.9% in `LET a=i*2+3` to 3.4% in an expression with five operators, and about 0.5% in programs of 30 results and in the game Moria
- Verified: 119 expressions typed as commands (the operators, the comparisons of numbers and of strings, AND, OR and NOT, concatenation and slices, the functions, VAL, VAL$, STR$, CHR$, LEN, CODE, USR, PEEK, IN, ATTR, POINT, SCREEN$, INKEY$, calls of FN, nested too) give the same variable, the same STKEND and the same error code as the ROM without FASTOP; so do 20 commands with run-time errors, a program of 30 results, the labyrinth of Moria (216 rooms, the same seed) and 85 arcs and circles on the same screen
- Not done: the end of FASTOP (the dispatch of `end-calc`, 268 T-states) is shared by all the literals; a private end would save 358 T-states more, with 34 bytes in all (not built in the ROM)

## The manual: Section 18.6 The scanning of expressions


The interpreter reads every expression with the routine SCANNING, and SCANNING asks INDEXER about each element: is it one of the characters or functions of a short table (the quote, the bracket, the point, +, FN, RND, PI, INKEY\$, BIN, SCREEN\$, ATTR and POINT), and, after an operand, is it one of the 13 operators. INDEXER walks a table pair by pair at 44 T-states a pair. What the scanner asks for most (the variables, the digits and the end of an expression: a colon, a closing bracket, a carriage return or THEN) is not in the tables, so INDEXER read all of the table to say so: 550 to 594 T-states for each answer. In the programs that were profiled, INDEXER took from 4% to 18% of the time.

Before each of the two calls a short routine decides, with a few comparisons of ranges, whether the code can be in the table: FAST_SF for the functions and FAST_OP for the operators. If it cannot, the answer of INDEXER is given at once (HL at the end marker of the table, A = 0, carry reset): 47 to 126 T-states. If it may be in the table, INDEXER is called as before, so that a code found in the table costs 47 to 90 T-states more than it did. FAST_SF takes 43 bytes and FAST_OP 37, in the page \$3C; INDEXER and the tables are the same.

Table 18.3 — Six BASIC programs in the 1982 ROM and in the new ROM. Times in T-states, measured in the emulator.

| **Program**                                   | **1982 ROM** | **New ROM** | **Faster** |
|-----------------------------------------------|--------------|-------------|------------|
| FOR loop with LET a=i\*2+3, 300 times         | 9,370,454    | 8,167,646   | 1.1×       |
| IF and GO TO, a counter, 300 times            | 8,772,981    | 7,162,554   | 1.2×       |
| Arrays and strings, 200 times                 | 15,691,854   | 13,766,577  | 1.1×       |
| GO SUB with SIN and INT, 100 times            | 20,274,878   | 12,148,650  | 1.7×       |
| Expressions with several operators, 100 times | 84,797,620   | 10,192,936  | 8.3×       |
| String handling, 150 times                    | 14,242,491   | 12,491,280  | 1.1×       |

The results of the programs are the same, and so are all the answers of the two tables: the 256 codes were asked of INDEXER and of the new routines, and HL, A, BC, DE and the flags carry and zero are the same in all of them (the flag H differs: the end marker is cleared with XOR A and not with AND A, and nothing reads that flag). 61 lines with valid expressions, syntax errors and run-time errors give the same result, the same error code and the same position of the error. Entering a line gains only 1.2%, because the time of ENTER is spent mostly elsewhere. The cost is 80 bytes of free space, and no address of the 1982 ROM changed.

Table 18.3 compares the two ROMs and so includes every change: the shortcut of the scanner, the multiplication, the addition, the integer powers and SQR. The shortcut alone saved 3% to 14% of these programs when it was added. The results of five of the six programs are the same in both ROMs; in the one with SQR and i^2 they differ in the last bits, because the new SQR and the integer power are more exact. Table 18.3 was measured before `VNO_FAST` and the new NEXT (v0.2.3), described below, which shorten every turn of a FOR loop by about 1,000 T-states and the search for the variables that are not among the first.

##### FASTOP: the operators and the functions without the entry of 1982

Once the operands of an operator or the argument of a function are on the calculator stack, the scanner in 1982 asked the calculator to apply it with RST 28, the literal fp-calc-2 (which reads the literal from BREG and dispatches it again) and end-calc. Besides the operation, each one paid the entry of the calculator, two more dispatches of literals and the exit: 618 T-states in an addition of small integers, which takes 519 by itself. FASTOP does the entry in 10 bytes and goes to the dispatch of the calculator with the literal already in A: CALL STK-PNTRS, the swap of HL', and a jump to the address FIRST-3D (the dispatch of the literals), so that the operation and the end-calc that follows it run as always and the scanner gets back the same registers and the same stack. It takes the place of the nine bytes of the call of 1982 in the scanner, with no change of size, and its 10 bytes are in the free block of the page \$3B.

It saves 259 T-states in every operator and every function of an expression, in the programs and in the commands: from 1.9% in LET a=i\*2+3 to 3.4% in an expression with five operators, and about 0.5% in the programs of 30 results and of Moria (Table 18.3a). The routines that read B must receive it: VAL and VAL\$ tell themselves apart by the literal in B, as in 1982 (the first version of FASTOP left B as it was and VAL gave a wrong result, found by the test), and the comparisons read the literal from A, where the dispatch leaves it doubled. Verification: 119 expressions typed as commands (the 13 operators, the six comparisons of numbers and of strings, AND, OR and NOT with numbers and strings, concatenation and slices, the 17 functions, VAL, VAL\$, STR\$, CHR\$, LEN, CODE, USR, PEEK, IN, ATTR, POINT, SCREEN\$, INKEY\$ and calls of FN, nested too) give the same variable, the same STKEND and the same error code as the ROM without FASTOP; so do 20 commands with run-time errors (division by zero, LN 0, SQR of a negative number, overflow, VAL of an incomplete expression) and the programs of 30 results, of Moria (the 216 rooms of 1982 and the same seed) and of 85 arcs and circles, with the same screen. FASTOP does not shorten the exit (the dispatch of end-calc, 268 T-states more, is shared by all the literals): a private end would save 358 T-states more, with 34 bytes in all (Table 22.1).

Table 18.3a — FOR loops of 300 iterations, before and after FASTOP. T-states per iteration, measured in the emulator.

| **Statement in the loop**                 | **Before FASTOP** | **With FASTOP** | **Saved** |
|-------------------------------------------|-------------------|-----------------|-----------|
| LET a=i\*2+3 (2 operators)                | 27,836            | 27,318          | 1.9%      |
| LET a=(i+1)\*(i-1)/(i+2) (5 operators)    | 48,620            | 47,325          | 2.7%      |
| LET a=(i\>5) AND (i\<200) (3 operators)   | 35,360            | 34,583          | 2.2%      |
| LET a=ABS i+SGN i-INT (i/3) (5 operators) | 46,043            | 44,489          | 3.4%      |
| LET a\$=c\$+d\$ and LET b=c\$\<d\$        | 47,871            | 47,353          | 1.1%      |
| LET a=SIN i (1 function)                  | 87,332            | 87,073          | 0.3%      |

##### The times of the tables, measured again on the final ROM

The times of the routines in the tables of the chapters were measured again with the final ROM (the ROM with the RND of 1982, without the shortcut of SQR, with the pages compacted, with FASTOP, with `VNO_FAST` and with the new NEXT: v0.2.3), in the same emulator, with new samples of random arguments of the kind that each caption says. Table 18.3b gives the new ROM against Table 18.1. The differences are those of the samples (the largest, 9% for x^n with n from 1 to 8, comes from the exponents that were drawn: the cost of x^n grows with the number of bits of n), and no routine of the tables changed since they were measured, except those that this chapter and Chapter 8 already say (RND, the exact squares of SQR, FASTOP); `VNO_FAST` and the new NEXT are not used by the routines of the tables, which are timed from the entry in the calculator to the return, so that the times of Table 18.3b are those of the measurement before them. The 1982 ROM, measured in the same way, gives again the times of the tables within 1% to 3%, the Creative Computing benchmark (4:28 and the error 0.000669, the same as in Table 18.6) and, for the new ROM, 28.0 s and the error 0.0002866 (v0.2.2: 29.3 s); the test of Rugg and Feldman gives 52.1 s against 225 s (v0.2.2: 52.4 s). The times of the BASIC programs of Table 18.3 and of the operations of BASIC of Table 21.1 depend on the exact program that was measured, which is not described; the figures changed in them are the ones that FASTOP changes. They were measured before `VNO_FAST` and the new NEXT; the programs of Tables 18.3c, 18.3d and 18.10, and the benchmarks of Table 18.6, are given in full.

Table 18.3b — Times of Table 18.1 for the new ROM, measured again with the final ROM (T-states, mean over a new sample of random arguments of the same kind).

| **Operation**     | **Table 18.1** | **Measured again** | **Difference** |
|-------------------|----------------|--------------------|----------------|
| Addition          | 1,992          | 1,894              | −4.9%          |
| Multiplication    | 4,844          | 4,825              | −0.4%          |
| Division          | 7,547          | 7,492              | −0.7%          |
| SQR               | 15,216         | 15,002             | −1.4%          |
| x^n, n = 1 to 8   | 14,153         | 12,860             | −9.1%          |
| RND               | 1,460          | 1,460              | 0.0%           |
| EXP, 2 to 10      | 78,502         | 78,529             | +0.0%          |
| LN, 10⁻³⁰ to 10³⁰ | 65,005         | 65,016             | 0.0%           |
| x^y               | 148,432        | 148,677            | +0.2%          |
| SIN, \|x\| ≤ 10   | 73,583         | 73,599             | +0.0%          |
| COS, \|x\| ≤ 10   | 73,586         | 73,557             | −0.0%          |
| TAN, \|x\| ≤ 10   | 122,527        | 121,341            | −1.0%          |
| ATN, \|x\| ≤ 1    | 72,644         | 73,066             | +0.6%          |
| ASN, \|x\| ≤ 1    | 105,732        | 107,248            | +1.4%          |
| ACS, \|x\| ≤ 1    | 108,499        | 109,214            | +0.7%          |

![](images/ch22_fastop.png)

*Figure 18.3 — The time that FASTOP saves in six statements of a FOR loop of 300 iterations (Table 18.3a).*

## Code

[`fastop.asm`](fastop.asm) is the part of the ROM source that implements this routine (the call in the scanner and FASTOP). It depends on the labels of the rest of the ROM source and is meant to be assembled inside it (sjasmplus). The labels are those of the ROM source.

## License

CC BY-NC 4.0 (see the [license](../../licenses/CC-BY-NC-4.0.txt) and the [notice](../../NOTICE.md)).
