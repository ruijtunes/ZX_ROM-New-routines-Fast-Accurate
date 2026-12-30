# NEXT: one script of the calculator instead of two

**Replaces:** the addition of the step in NEXT and the CALL of NEXT-LOOP that followed it, in every turn of a FOR loop (`$1DAB` to `$1DD9`)  
**Manual:** section 18.6 of the *New ZX Spectrum ROM Reference Manual*, below.

## Summary

In 1982 every turn of a FOR loop ran two scripts of the calculator: NEXT added the step, and NEXT-LOOP, called after it, fetched the limit and the new value again and compared them. The new NEXT calls `NEXT_ADD` (8 bytes), which fetches the limit, the value and the step once, adds, stores the sum and goes on inside NEXT-LOOP, at its `get-mem-2`. NEXT-LOOP is not changed (FOR calls it too), and the results are the same.

## Result

- About 1,000 T-states less in every turn of a FOR loop: 7.0% of an empty loop (14,270 → 13,276), 5.8% to 6.9% in the loops with decimals, a countdown and a limit n/2.
- The whole NEXT, with `NEXT_ADD`, takes the 47 bytes of the NEXT of 1982 (`$1DAB` to `$1DD9`); REPORT-1 is still at `$1DD8` and NEXT-LOOP at `$1DDA`. No free byte was used.
- PCW benchmark 1 (an empty loop of 1000 turns): 4.08 s → 3.79 s in v0.2.3.
- v0.2.4 (not released yet): 233 to 255 T-states less again in every turn (610 in the nested loops), because the program is read faster ([NEXT-CHAR](../25-next-char)).

## The manual: section 18.6, NEXT: one script of the calculator instead of two

In 1982 every turn of a FOR loop ran two scripts of the calculator. NEXT added the step to the variable (get-mem-0, get-mem-2, addition, st-mem-0, delete) and then called NEXT-LOOP, which fetched the limit and the new value again and compared them (get-mem-1, get-mem-0, get-mem-2, less-0, jump-true, exchange, subtract, greater-0, jump-true). Every entry into the calculator has a cost of its own (RST 28, the dispatch of each literal, end-calc), and the second script repeated two of the fetches of the first. NEXT now calls `NEXT_ADD` (8 bytes), a script that fetches the limit, the value and the step once, adds, stores the sum and goes on inside NEXT-LOOP, at its get-mem-2, with the limit and the new value on the stack, as NEXT-LOOP would have found them (the literal jump goes to the label `NEXT_LOOP_S2`). NEXT-LOOP is the same as before and FOR still calls it, to test the first iteration; its AND A / RET and SCF / RET return to the CALL of NEXT. The address of the value is kept on the stack, in place of being read again from MEM after the test: that is the byte that makes the whole NEXT, with `NEXT_ADD`, take 47 bytes, as many as the NEXT of 1982 (`\$1DAB` to `\$1DD9`), and no address changed. The sum is the same and it is rounded in the same way, so the loops with decimal limits and steps are as exact as before.

Verification: 25 loops with whole numbers and 20 with decimal limits and steps (negative steps, limits of 16 bits, loops that do not run at all), the two errors of NEXT (1, NEXT without FOR, and 2, Variable not found), nested loops, a loop that is left with GO TO, a body that changes the variable, NEXT typed as a command and a line with NEXT entered, give the same screen and the same variables as the NEXT of before. Table 18.3d gives the time of one turn of five loops and Figure 18.3a shows it: the saving, about 1,000 T-states, is the same whatever the loop, so that it is 7% of an empty loop and less of a loop with a body; in the nested loops it includes the shorter search for the variables of the inner statement. The five programs are: (1) 10 FOR k=1 TO 1000, 20 NEXT k; (2) 10 FOR k=1000 TO 1 STEP -1, 20 NEXT k; (3) 10 FOR k=0 TO 99.95 STEP .1, 20 NEXT k; (4) 5 LET n=2000, 10 FOR k=1 TO n/2, 20 NEXT k; (5) 10 LET s=0, 20 FOR j=1 TO 30, 30 FOR k=1 TO 30, 40 LET s=s+1, 50 NEXT k, 60 NEXT j (900 turns of the inner loop). In v0.2.4 every turn takes 233 to 255 T-states less again in the four simple loops (1.6% to 1.8%) and 610 in the nested loops (2.5%): the reading of the program (NEXT-CHAR).

*Table 18.3d — The time of one turn of five FOR loops (T-states: the time of the program divided by the number of turns; measured in the emulator). v0.2.2 runs two scripts of the calculator in every turn of NEXT, v0.2.3 one, and v0.2.4 reads the program with NEXT-CHAR (below).*

| **Loop** | **1982 ROM** | **v0.2.2** | **v0.2.3** | **v0.2.4** | **Saved by v0.2.3** | **Saved by v0.2.4** |
|---|---|---|---|---|---|---|
| empty loop, FOR k=1 TO 1000 | 15,115 | 14,270 | 13,276 | 13,043 | 7.0% | 1.8% |
| countdown, FOR k=1000 TO 1 STEP -1 | 15,327 | 14,506 | 13,512 | 13,278 | 6.9% | 1.7% |
| step of 0.1, FOR k=0 TO 99.95 STEP .1 | 18,673 | 17,122 | 16,128 | 15,873 | 5.8% | 1.6% |
| limit n/2, FOR k=1 TO n/2 (n=2000) | 17,145 | 16,215 | 15,095 | 14,848 | 6.9% | 1.6% |
| two nested loops of 30, LET s=s+1 inside | 27,992 | 25,159 | 24,030 | 23,420 | 4.5% | 2.5% |

![Figure 18.3a — The time of one turn of the five loops of Table 18.3d in the four ROMs.](images/ch18_next.png)

*Figure 18.3a — The time of one turn of the five loops of Table 18.3d in the four ROMs.*

## Code

This folder's `.asm` is the part of the ROM source that implements the routine. It depends on the labels of the rest of the ROM source and is meant to be assembled inside it (sjasmplus); the labels are those of the standard ROM disassembly.
