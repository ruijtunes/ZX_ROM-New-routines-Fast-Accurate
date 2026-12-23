# POINTERS: the adjustment of the system pointers

**Replaces:** POINTERS (called by MAKE-ROOM and RECLAIM)  
**Manual:** chapter 21 of the *New ZX Spectrum ROM Reference Manual*, below.

## Summary

POINTERS is the routine that MAKE-ROOM and RECLAIM call to correct the system pointers (the fourteen variables from VARS to STKEND, which hold addresses in RAM) after a block of memory has been opened or closed: every pointer that lies above the address of the change moves by the size of the block. It runs for every assignment of a string, for every variable or array that is created, for every line that is inserted into or deleted from the program and for the workspace of every string expression, so it is among the routines that BASIC programs call most. The new routine does the same work in 39% less time (1,298 T-states on average against 2,118) and in 3 bytes fewer (42 against 45), with the same entry point and the same registers on exit. The string operations of BASIC run 8% to 11% faster.

## Result

- 39% less time per call (2,118 → 1,298 T-states); 3 bytes fewer

## The manual: Chapter 21: POINTERS: the adjustment of the system pointers


*Kind: improvement.*

### 21.1 What it does

POINTERS is the routine that MAKE-ROOM and RECLAIM call to correct the system pointers (the fourteen variables from VARS to STKEND, which hold addresses in RAM) after a block of memory has been opened or closed: every pointer that lies above the address of the change moves by the size of the block. It runs for every assignment of a string, for every variable or array that is created, for every line that is inserted into or deleted from the program and for the workspace of every string expression, so it is among the routines that BASIC programs call most. The new routine does the same work in 39% less time (1,298 T-states on average against 2,118) and in 3 bytes fewer (42 against 45), with the same entry point and the same registers on exit. The string operations of BASIC run 8% to 11% faster.

### 21.2 How it works

The routine receives in HL the address where the block was opened or closed and in BC the number of bytes (negative if it was closed). It adds BC to every pointer of the table that lies strictly above HL (a pointer equal to HL does not move), and it returns HL as it was, DE with the old STKEND and BC with the number of bytes from the address to the old STKEND plus one, which is what MAKE-ROOM and RECLAIM need for the block move.

- The routine of 1982, for each pointer. It read the pointer into DE, swapped HL with the address that it kept on the stack (EX (SP),HL), compared them with SBC HL,DE and ADD HL,DE, swapped them back and, if the pointer moved, added BC through DE and HL with two more swaps: 122 to 183 T-states for each of the 14 pointers, 2,118 per call on average.
- The new routine, for each pointer. The address stays in DE and the pointer is compared where it is, in memory: LD A,E, SUB (HL), INC HL, LD A,D and SBC A,(HL) leave the carry set if the pointer is above the address, and not if it is equal, which is the condition of 1982. If it is above, BC is added to the two bytes in memory (LD A,(HL), ADD A,C, LD (HL),A, INC HL, LD A,(HL), ADC A,B, LD (HL),A): the pointer never goes into a register pair. A pointer that does not move costs about 70 T-states and one that moves about 110.
- The loop ends when L reaches \$67, since the table ends at \$5C66, and the old STKEND is read before the loop and kept on the stack, so that the end of the routine is that of 1982 and its callers see the same registers. Nothing else of MAKE-ROOM and RECLAIM changed: the move of the block (LDIR or LDDR, 21 T-states per byte) is the larger part of their time when much memory lies above the address.

### 21.3 In the ROM

POINTERS keeps its entry point and the registers on exit. It takes 42 bytes instead of 45, and the bytes that are left are free, before the dummy line number LINE-ZERO that follows it, which stays where it was. MAKE-ROOM and RECLAIM call it as before.

### 21.4 Results

Table 21.1 — POINTERS in the 1982 ROM and in the new ROM: mean time of one call for three positions of the address of the change, and time of four operations of BASIC (T-states per operation, without the loop around it).

| **Case**                                         | **1982 POINTERS** | **New POINTERS** |
|--------------------------------------------------|-------------------|------------------|
| The address below all the pointers (the 14 move) | 2,678             | 1,693            |
| The address in the middle (7 move)               | 2,251             | 1,392            |
| The address above all the pointers (none moves)  | 1,824             | 1,091            |
| Mean of 3,000 calls with random pointers         | 2,118             | 1,298            |
| LET b\$=a\$+c\$, two strings of 26 characters    | 32,035            | 29,316           |
| LET b\$=a\$                                      | 15,194            | 13,556           |
| LET b\$=a\$(5 TO 20)                             | 19,583            | 17,945           |
| LET b\$=a\$+"x"                                  | 24,507            | 21,787           |

**VERIFICATION:** 3,000 calls with random pointers (some equal to the address) and with the address below, among and above the pointers, with BC positive and negative, give the same HL, DE, BC, A and fourteen pointers in the two routines. Three BASIC programs (strings with concatenation, slices, STR\$ and VAL; lines inserted and deleted, with variables and arrays; FOR loops, GOSUB and many variables) leave the same RAM after RUN, except for 5 or 6 bytes of the unused bottom of the machine stack. Nothing was tested on hardware.
![](images/image34.png)

*Figure 21.1 — POINTERS in the new ROM as the number of times faster than in the 1982 ROM, for the routine and for four statements of BASIC (Table 21.1).*

## Code

[`pointers.asm`](pointers.asm) is the part of the ROM source that implements this routine. It depends on the labels of the rest of the ROM source and is meant to be assembled inside it (sjasmplus). The labels are those of the ROM source.

## License

CC BY-NC 4.0 (see the [license](../../licenses/CC-BY-NC-4.0.txt) and the [notice](../../NOTICE.md)).
