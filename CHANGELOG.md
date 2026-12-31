# Changelog

## v0.2.5

- Multiplication: `MUL_PH` skips a byte of the multiplier that is zero (57 bytes in all): 81 T-states for the byte instead of 511. SIN is 5.6% faster, EXP 4% and LN 2.7%; a multiplication of two numbers with full mantissas takes 71 T-states more (1.5%), and one whose first operand has zero bytes (`10*x`, `k*k` with a whole `k`) is up to 1.8 times faster than in 1982.
- ALPHANUM: `CP $3A` / `JP C,ALN3` (`ALN3`, 4 bytes, in a free block): 27 to 42 T-states less in every call.
- SYNTAX-Z in line in S-DECIMAL, S-STK-LST and V-RUN/SYN: 27 T-states less in every call, with no byte more.
- NEXT-CHAR: `NCF` has 17 bytes (3 less): the slow path does not load HL again, which saves 16 T-states for every space or control code.
- Free space: 36 bytes, in 21 blocks of 1 to 3. Six small routines (`SER_Z`, `ADD2_OVF`, `PO_RIGHT2`, `TK_NO`, `EXP_RED_ZERO` and the new `ALN3`) are in free blocks of the 1982 code.
- PCW benchmarks: mean of the eight 26.4 s, of the seven 22.8 s. Creative Computing 26.9 s; Rugg and Feldman, test 8, 48.1 s.
- The manual (142 pages): the names that are keywords (section 2.7), the zero byte in Chapter 16, sections 21.8 and 21.9, the tables and figures measured again. The repository: folders `26-syntax-z` and `27-alphanum`; the charts and the GIFs of `images/comparisons` (the ones that the posts of the forum link to) were made again with this ROM.
- File: ZX48k_HSP.rom, 16,384 bytes, SHA-256 6e5726fa3a8dce3b40a5a32e67e01406572696cb9390319e27fff2c98f3ba0b0.

## v0.2.4

- Multiplication: `MUL_PH` does two steps in every turn of its loop (41 bytes): 208 T-states less in every multiplication, and 1.8% to 2.9% less in the functions. The results are the same, bit by bit.
- NEXT-CHAR: RST 20 is a JP to `NCF` (20 bytes) that decides at once the characters of `$21` or more: 57 T-states less for every letter, digit or sign that the interpreter reads. GET-CHAR and TEST-CHAR are as in 1982.
- The spare area (`$386E` to `$3CFE`) in a new order: it is full, and the ROM has 60 free bytes in 25 blocks.
- The manual: the small improvements of the interpreter and of the calculator are in one chapter (21), the chapter 18 is shorter, the PCW benchmarks have the seven tests and the Z80 machines, the sections *In the ROM* and the Appendix D are gone or shorter, and the character set is the last appendix.

## v0.2.3

- NEXT: one script of the calculator instead of two. `NEXT_ADD` (8 bytes) fetches the limit, the value and the step once, adds, stores the sum and goes on inside NEXT-LOOP, at its `get-mem-2`. Every turn of a FOR loop takes about 1,000 T-states less (an empty loop 14,270 → 13,276, 7.0%; 5.8% to 6.9% in a countdown, a step of 0.1 and a limit n/2). The results are the same, with whole numbers and with decimals. The whole NEXT takes the 47 bytes of 1982 (`$1DAB` to `$1DD9`): REPORT-1 is at `$1DD8` and NEXT-LOOP at `$1DDA`, where they were (FOR calls NEXT-LOOP), and no free byte was used (the address of the value is kept on the stack instead of being read again from MEM).
- LOOK-VARS: `VNO_FAST` (14 bytes, `$3704`) in place of the call of NEXT-ONE skips at once the numbers with a name of one letter (6 bytes). With 26 variables the last one is found 22% faster, `LET z=z+1` 26% faster and `LET z=a+b+c+d` 15%; with the first variables 1.8%. The area of the variables is not changed.
- PCW benchmarks (the eight programs of *Personal Computer World*), mean of the eight: 28.0 s (1982 ROM, same method: 53.8 s; published: 55.6 s). Creative Computing 28.0 s (29.3 s in v0.2.2); Rugg and Feldman, test 8, 52.1 s (52.4 s).
- Free space: 63 bytes in 27 blocks, the largest of 8 (`$188C` to `$1893`).
- Tested against v0.2.2: 45 FOR loops (25 with whole numbers, 20 with decimal limits and steps, negative steps, limits of 16 bits, loops that do not run), the errors 1 and 2 of NEXT, nested loops, a loop left with GO TO, a body that changes the variable, NEXT as a command and a line with NEXT entered; 4 programs with variables of one and of several letters, strings, arrays and FOR variables: the same screen and the same variables at every step. The ROM differs from v0.2.2 in 43 bytes (`$1DBD`–`$1DD7`, `$292C`–`$292D`, `$3704`–`$3711`).
- The manual: chapter 18 measured again with this ROM: two new subsections (the search for the variables, VNO_FAST; NEXT with one script), Tables 18.3c, 18.3d, 18.6 (Creative Computing and Rugg and Feldman) and 18.10 and 18.11 (the PCW benchmarks, 18.9.4), Figures 18.3a and 18.6; the summary of chapter 1, chapter 22 (63 free bytes) and Appendix D (VNO_FAST, NEXT_ADD and the free blocks) updated.
- The repository: folders 23-look-vars and 24-next, the section of the PCW benchmarks in the README, the README of 22-fastop with the new times, and four images of comparisons in images/comparisons (the faster and more accurate panel, ABS and NEGATE, the six programs, the tolerant comparison) that the posts of the forum use.
- File: ZX48k_HSP.rom, 16,384 bytes, SHA-256 26892d9baad033c167d89e78ec188dafce132c90452658ebf71f6fda3fd5c6fd.

## v0.2.2

- EXP: n is x/ln 2 rounded to the nearest integer (INT(x/ln 2 + 1/2)), not truncated towards zero. Then |r| is at most ln 2/2, half of what it was, the polynomial needs 7 turns instead of 9 (series-07, 8 constants, 28 bytes of constants instead of 38) and the subtraction x - n*LN2_HI is still exact (Sterbenz). EXP takes 55 bytes instead of 65. 5,000 random arguments between -85 and 85: largest error 1.07 ulp (v0.2: 1.84; 1982: 80.5), mean 0.29 (v0.2: 0.33); time 80,421 T-states against 87,860 in v0.2 (145,632 in 1982): 8% less than v0.2, 45% less than 1982 (positive arguments 77,000 to 79,000, negative ones 83,000 to 85,000, because INT of a negative number is slower). x^y takes 148,432 T-states instead of 157,649. The limits (EXP 88.02, 88.03, -88.72, -88.73), the 170 values of PRINT EXP n and 27 edge cases are as in v0.2.
- ERR_NR: the report of the last error stays in ERR_NR while the editor waits for the next line, as in the 1982 ROM. The release 0.2 set it to 255 when the editor started. The tokenizer now runs in a new routine, ED_POST (11 bytes at $38FB), that the main loop calls after the editor in place of LINE-SCAN, because the editor has two ways out (the normal one and that of ED-ENTER when ERR_NR holds a report) and only the main loop is after both.
- INT of a negative number: with t = truncate(x), INT x = t + sgn(x - t): 7 literals of the calculator instead of 10 and a jump (X_NEG is 10 bytes instead of 14). INT of a negative float takes 7,400 T-states instead of 9,100; EXP, SIN and COS of a negative argument are 2% faster, TAN 1.3%. 3,023 negative numbers (whole numbers, halves, powers of 2 and their neighbours, numbers next to an integer, up to 4e9) give the same bytes as before.
- Free space: 77 bytes in 27 blocks, the largest of 15 ($3704 to $3712).
- Tested against v0.2: 9 sessions typed letter by letter (errors, INPUT, the Interface One keywords, identifiers that start with a keyword) and 24 commands give the same screen, program and variables; ERR_NR equals that of the 1982 ROM at 16 points where the editor waits.
- The manual: Appendix B (45 entries) was checked against the 1982 ROM, with corrections to A6, B5 to B9, B11, B13, B14, C3 to C5, D1 and D3 (D3 is corrected in v0.2: CLEAR-PRB calls CHAN-P), and the counts are 30 entries corrected, resolved or not reproducible and 15 not corrected; Appendix D (free space and new routines) was recomputed from the ROM.
- File: ZX48k_HSP.rom, 16,384 bytes, SHA-256 82871c2c1ad5cc68601212ee91f5a6133d58c08840db1861408e364d6232b512.

## v0.2

- SIN, COS and TAN: pi/2 is split in three parts instead of two (HI and MID of 16 bits, LO of 24 bits). The relative error near the zeros of the sine no longer grows with the angle: at 1e-4 to 0.05 from n*pi the worst case is 1.3, 1.5 and 3.6 units of the last bit for n = 10, 1,000 and 30,000 (release 0.1: 5.1, 372 and 12,294; 1982: 51,662, 20,309,712 and 758,212,216). The absolute error up to 100,000 radians is at most 1.1 units.
- Cost: 5 bytes and about 7,100 T-states in each SIN and COS (10.7% slower; TAN 6.2%): SIN 21.0 ms, COS 21.0 ms and TAN 35.0 ms at 3.5 MHz.
- The small routines that correct faults of the 1982 ROM (the sum of -65536, CLOSE of a closed stream, SAVE of a simple string, the range of a position, the reading of a key without changing the mode, the letter test of the tokenizer) have names and code of their own, and a block of 8 bytes that nothing called is free now: 61 bytes are free in the ROM, in 25 blocks, the largest of 8.
- Nothing else changes: Moria, the 119 BASIC expressions, the 85 arcs and circles, the cold start and 7,072 sums of short integers give the same results as in v0.1, and so do the 9,920 calculator cases except SIN, COS and TAN in the last bits.
- File: ZX48k_HSP.rom, 16,384 bytes, SHA-256 88916905af9bb2794203a877da56546360c136e52be470df879923ccfaa9f44e.

## v0.1

First public build.
