# Changelog

## v0.2.2

- ERR_NR: the report of the last error stays in ERR_NR while the editor waits for the next line, as in the 1982 ROM. The release 0.2 set it to 255 when the editor started. The tokenizer now runs in a new routine, ED_POST (11 bytes at $38FB), that the main loop calls after the editor in place of LINE-SCAN, because the editor has two ways out (the normal one and that of ED-ENTER when ERR_NR holds a report) and only the main loop is after both.
- 18 bytes differ from v0.2 ($12B5-$12B6 and $38F8-$3907); every other address is the same. 2 more bytes are free: 63 bytes are free in the ROM, in 26 blocks, the largest of 8.
- Tested against v0.2 with 9 sessions typed letter by letter (errors, INPUT, the Interface One keywords, identifiers that start with a keyword) and 24 commands: the same screen, program and variables in all of them; ERR_NR equals that of the 1982 ROM at 16 points where the editor waits.
- The manual: Appendix B (45 entries) was checked against the 1982 ROM, with corrections to A6, B5 to B9, B11, B13, B14, C3 to C5, D1 and D3 (D3 is corrected in v0.2: CLEAR-PRB calls CHAN-P), and the counts are 30 entries corrected, resolved or not reproducible and 15 not corrected; Appendix D (free space and new routines) was recomputed from the ROM.
- File: ZX48k_HSP.rom, 16,384 bytes, SHA-256 a4815b123a4f20e14157c3917d93de11d89a50b08e16d0214a2813945b11f772.

## v0.2

- SIN, COS and TAN: pi/2 is split in three parts instead of two (HI and MID of 16 bits, LO of 24 bits). The relative error near the zeros of the sine no longer grows with the angle: at 1e-4 to 0.05 from n*pi the worst case is 1.3, 1.5 and 3.6 units of the last bit for n = 10, 1,000 and 30,000 (release 0.1: 5.1, 372 and 12,294; 1982: 51,662, 20,309,712 and 758,212,216). The absolute error up to 100,000 radians is at most 1.1 units.
- Cost: 5 bytes and about 7,100 T-states in each SIN and COS (10.7% slower; TAN 6.2%): SIN 21.0 ms, COS 21.0 ms and TAN 35.0 ms at 3.5 MHz.
- The small routines that correct faults of the 1982 ROM (the sum of -65536, CLOSE of a closed stream, SAVE of a simple string, the range of a position, the reading of a key without changing the mode, the letter test of the tokenizer) have names and code of their own, and a block of 8 bytes that nothing called is free now: 61 bytes are free in the ROM, in 25 blocks, the largest of 8.
- Nothing else changes: Moria, the 119 BASIC expressions, the 85 arcs and circles, the cold start and 7,072 sums of short integers give the same results as in v0.1, and so do the 9,920 calculator cases except SIN, COS and TAN in the last bits.
- File: ZX48k_HSP.rom, 16,384 bytes, SHA-256 88916905af9bb2794203a877da56546360c136e52be470df879923ccfaa9f44e.

## v0.1

First public build.
