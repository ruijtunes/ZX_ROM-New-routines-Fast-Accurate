# POINTERS: the adjustment of the system pointers

**Replaces:** POINTERS (called by MAKE-ROOM and RECLAIM)  
**Manual:** chapter 21 of the *New ZX Spectrum ROM Reference Manual* (not published yet).

## Summary

POINTERS is the routine that MAKE-ROOM and RECLAIM call to correct the system pointers (the fourteen variables from VARS to STKEND, which hold addresses in RAM) after a block of memory has been opened or closed: every pointer that lies above the address of the change moves by the size of the block. It runs for every assignment of a string, for every variable or array that is created, for every line that is inserted into or deleted from the program and for the workspace of every string expression, so it is among the routines that BASIC programs call most. The new routine does the same work in 39% less time (1,298 T-states on average against 2,118) and in 3 bytes fewer (42 against 45), with the same entry point and the same registers on exit. The string operations of BASIC run 8% to 11% faster.

## Result

- 39% less time per call (2,118 → 1,298 T-states); 3 bytes fewer

## Code

[`pointers.asm`](pointers.asm) is the part of the ROM source that implements this routine. It depends on the labels of the rest of the ROM source and is meant to be assembled inside it (sjasmplus). The labels are those of the ROM source.

## License

CC BY-NC 4.0 (see the [license](../../licenses/CC-BY-NC-4.0.txt) and the [notice](../../NOTICE.md)).
