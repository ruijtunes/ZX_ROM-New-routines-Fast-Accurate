# Faults of the 1982 ROM and their status in the new ROM

This is Appendix B of the reference manual, as it is in release 0.2 of the ROM. Each of the 45 entries gives the fault, where it was reported, the correction that was suggested, its status in the new ROM and where the correction lives. The names in the last column are the labels of the ROM source (the full source is not published); the addresses are those of the ROM.

Credit for finding and documenting these faults belongs to the authors of the sources of section B.2, in particular Dr. Ian Logan, Dr. Frank O'Hara, Dr. Steven Vickers, Geoff Wearmouth and Andrew Owen.

## B.1 Summary

This appendix sorts the faults of the original 48K ROM into 45 distinct entries and, for each one, gives the correction that was suggested, the status in this ROM and the address where the correction lives. 28 entries are corrected, resolved or not reproducible in this ROM, and 17 are not corrected (by design, or because they are faults of the manuals, of user code or of the hardware rather than of the ROM). A few doubtful items, and the items that only concern the 128K or the Interface One

## B.2 Sources and abbreviations

| Abbreviation | Source |
|---|---|
| UYS | Dr. Ian Logan, Understanding Your Spectrum (1982), the 12 bugs of its appendix |
| CSRD | Dr. Ian Logan and Dr. Frank O’Hara, The Complete Spectrum ROM Disassembly (1983) |
| SV82 | Steven Vickers, ZX Spectrum BASIC Programming (1982), discrepancies with the ROM |
| PPG | Steven Vickers, The Pitman Pocket Guide to the Sinclair Spectrum (1984) |
| NN | nonowt.com, “Bugs in the ROM” |
| GW | Geoff Wearmouth’s list in gw03 ROM |
| GR | Henk de Groot’s modified ROM, change list (1994) |
| BS | BSrom140, a modified ROM by Slavko Labsky (Busy soft, 1997) |

## B.3 Arithmetic and calculator

| # | Bug | Reported in | Suggested correction | Status | Where in this ROM |
|---|---|---|---|---|---|
| A1 | The “division” error: IF 1/2<>0.5 THEN PRINT “BUG” prints BUG. GW says the name is a misnomer and traces it to DEC-TO-FP, which gives 0.5 a form other than 80 00 00 00 00 | UYS #1, O’Hara (see A5), GW | Switch the multiply and division operations in DEC-TO-FP so that 0.5 gets the form 80 00 00 00 00 (the fix suggested by O’Hara, A5, is a different one) | Fixed. Verified: 1/2=.5 is true | DEC-TO-FP digit loop: the calculator literals are division and addition |
| A2 | INT near −65536: PRINT INT -65536 gives −1, and INT x fails for −65537 < x < −65535 | UYS #2, GW | Logan’s fix: after CP $91 always jump to T-SMALL and skip the code that followed it (26 bytes) | Fixed. Verified: INT -65536 gives -65536 | T-GR-ZERO (CP $91, then a JR); the 26 freed bytes hold the routines of A5 and B5 |
| A3 | An integer addition or subtraction whose result is −65536 is stored as an invalid integer | GR (page 177), BS | Logan (p. 230): when the result is −65536 store the floating-point form 91 80 00 00 00 | Fixed. Verified: -65535-1 gives −65536 | ADD_INT_TAIL: reached from ADDITION, returns through ADD_INT_PUT to ADD_STORE |
| A4 | The MOD.DIV error: calculator literal $32 (RST 28), X MOD Y and X DIV Y, is wrong when X/Y is negative: n-mod-m keeps a value in calculator memory 0, and INT corrupts memory 0 for negative arguments | RT (reported in ZX Computing Monthly by Toni Baker) | Use calculator memory 1 instead of memory 0 | Fixed. Verified on 7 cases (for example −7 MOD 3 = 2 and 7 MOD −3 = −2) | n-mod-m: st-mem-1 ($C1) and get-mem-1 ($E1) replace the memory 0 literals, which are left commented |
| A5 | The DIVISION error as O’Hara explains it: the division routine does not register the 34th bit, because the JR (displacement) goes to DIV-START instead of DIV-34TH, so numbers may not be correctly rounded up | O’Hara (Understanding Your Spectrum), GR (page 185) | Jump to DIV-34TH; the book also suggests comparing with a tolerance instead of using IF X=Y | Fixed. The division always registers the 34th bit. Verified: 1/3 gives $2AAAAAAB and .1 gives $4CCCCCCD, whatever the value of RASP (an earlier version had a switch in bit 0 of RASP; it was removed) | The JR at the end of the division loop goes to DIV-34TH. The 10 bytes of the routine that tested bit 0 of RASP are free |
| A6 | Spaces and color control codes inside the fractional part of a number: the digit loop of the original DEC-TO-FP fetches the next character with NEXT-CHAR (RST $20), which skips them, so 123.4 5 6 or 123.4 <INK 5><PAPER 6>56 are read as one number | GW | Read the fraction with CH-ADD+1, which skips nothing: INT-TO-FP converts the digits and DIVISOR counts them to build the power of ten | Fixed: spaces and color codes between the digits of the fraction are no longer skipped and the line is rejected (the integer part behaves the same way). Verified: PRINT 123.4 5 6, PRINT 123.4 5 and PRINT 123.4 followed by <INK 5><PAPER 6>56 are not accepted, and PRINT 123.456 prints 123.456. Spaces right after the decimal point are still skipped (PRINT 1. 5 prints 1.5) | DEC-TO-FP: DEC-STO-1 jumps to DEC_FRAC, which goes on with INT-TO-FP (NXT-DGT-2) over the fraction digits, then DIVISOR through DEC_DIV; long literals go through DEC_BIG |

## B.4 Printing, screen and keyboard

| # | Bug | Reported in | Suggested correction | Status | Where in this ROM |
|---|---|---|---|---|---|
| B1 | CHR$ 9 (forward space) does not move the print position: the cursor-right routine ends with RET instead of JP PO-STORE | UYS #4 (Logan), GR (page 34), GW | gw03: call PO-ABLE instead of the terminal jump to CL-SET/PO-STORE; Logan: end with JP PO-STORE | Fixed (the position). Verified: PRINT “A”;CHR$ 9;“B” prints A B. The second fault, the recoloring, is E14 (also fixed) | PO-RIGHT: CALL PO-ABLE |
| B2 | CHR$ 8 (backspace) at the top of the screen moves the position off it: the cursor-left routine tests for line 1 instead of line 0, so PRINT AT 0,0;CHR$ 8 goes to AT −1,31 and backspace fails at AT 1,0 | UYS #9 (Dr. O’Hara), GR (page 33), BS, GW | LD A,$19 instead of LD A,$18 (the byte should be $19) | Fixed. Verified: PRINT AT 0,0;CHR$ 8;“A” leaves the A at the top left | PO-BACK-1: LD A,$19 |
| B3 | The SCREEN$ error (“double store”): the routine leaves a duplicate of the string result on the calculator stack, so IF “X”=SCREEN$ (0,0) always prints BUG | UYS #10 (Stephen Kelly and others), GW | Replace the faulty instruction by a RET | Fixed. Verified: SCREEN$ (0,0) after CLS gives a one-character string, with no false match | RET, in place of the faulty instruction |
| B4 | The STR$ error: PRINT-FP leaves an extra zero on the calculator stack for numbers between −1 and 1, so “BUG”+STR$ 0.5 fails | UYS #11 (Tony Stratton), GW | Remove the extra zero from the calculator stack; the space is gained by changing a nearby JP to JR | Fixed. Verified: “BUG”+STR$ 0.5 gives BUG0.5 | the calculator literal delete; the space comes from a JR and a new entry point |
| B5 | The “scroll?” and “Start tape” prompts accept any key and can change the keyboard mode | UYS #5, NN, BF | A new routine, READ_CON, that accepts only a single ASCII key or ENTER | Fixed. Not tested | READ_CON (in the bytes freed in the division), called from the routine of “Start tape” and from the one of “scroll?” |
| B6 | SCROLL writes to ROM when it scrolls all 24 lines | NN #6 (credit P. Giblin) | Do not scroll the full 24 lines | Fixed. Not tested | LD B,$17 (23 lines) |
| B7 | Cursor error: the current line number (E_PPC) is updated through its low byte instead of its high byte | UYS #6 | Update E_PPC_hi instead of E_PPC_lo | Fixed. Not tested | ED-UP: LD HL,$5C4A (E_PPC_hi), then LN-STORE |
| B8 | ED-RIGHT can leave the cursor between a control character and its parameter | GW (credit Andrew Owen) | Skip over the parameter of the control code | Fixed. Not tested | ED_FIX1, entered by a JP in ED-RIGHT |
| B9 | In graphics mode the keys V, W, X, Y and Z give keywords | GW | Do not store a key above “U” in graphics mode | Corrected implicitly (see B.7). K-DECODE still turns V to Z into the tokens $A5 to $A9 in graphics mode, but no token reaches the editor: the symbol gate, which KEY-INPUT calls for every token, swallows these. Verified: in graphics mode V to Z return no character and the mode does not change, and A still gives the graphic $90. | Symbol gate; K-DECODE adds $4F to the letter, so V to Z give the tokens $A5 to $A9 |
| B10 | Pressing ENTER in Graphics or Extended mode does not return to the normal mode | GW | None suggested (“very minor”) | Fixed. The instruction LD (IY+$07),$00 clears the mode when ENTER ends the editor. Verified: MODE ($5C41) is 0 after ENTER in G and in E | MAIN-3 |
| B11 | After a channel other than the screen or the keyboard has been used (for example a peripheral channel), the color statements send their control codes to it, because the screen is not selected at the start of CO-TEMP-1 | PPG, A. Pennell (Master Your ZX Microdrive) | Make CLASS-07 and CLASS-09 select the screen first; the workaround is to put a PRINT; before the color statement | Fixed. Not tested | CLASS-07 and CLASS-09: LD A,$FE and CALL NZ (CHAN-OPEN) |
| B12 | The “K-mode” error: holding a key down in K mode repeats the keyword (NEXT NEXT instead of NEXT N), because K_REPEAT does not subtract $A5 | UYS #8 (Chris Thornton), GW | Thornton: subtract $A5 from the key value when it is above $E5. | Corrected implicitly (see B.7). The K mode no longer exists: a key at the start of a line gives a letter and never a keyword, so T no longer gives RANDOMIZE and a held key repeats a letter, which does no harm. K_REPEAT itself is unchanged (see E16) | K-DECODE (no K path), ED_ENTRY, SET_LMODE, TOKENIZE |
| B13 | The ZX81 “program name” routine is dead code that takes ROM space | UYS #3, GW | Remove it (with REC_EDIT) and re-use the space | Removed. 24 bytes are free: the K_GR_FIX routine that took the space of the name routine was never called and was removed too | 24 bytes: free |
| B14 | The current line cursor error: after 9000 PRINT, 9001 and EDIT, a > appears in the edit line, because OUT-LINE prints the cursor while it sprints the line to the edit buffer | Paul Harrison (UYS), NN (EDIT key bug), BS (empty line N+1, then EDIT) | Do not print the > when bit 4 of FLAGS2 is set | Not reproduced in this ROM. Verified: the edit line has no > after EDIT in three scenarios. The code responsible was not identified | OUT-LINE (it looks as in the original; see also B7) |

## B.5 BASIC commands, line numbers, streams and files

| # | Bug | Reported in | Suggested correction | Status | Where in this ROM |
|---|---|---|---|---|---|
| C1 | Line numbers above 16383: “Statement lost” for RUN, GO TO and GO SUB with a number from 32768 to 61439; LIST 40000 silently becomes LIST 7232; RESTORE with a high number may crash | PPG, GW | A new routine that checks the line number for SAVE LINE, LIST, LLIST, RUN, GO TO, GO SUB and RESTORE | Fixed. Verified: LIST 40000, GO TO 40000 and RESTORE 20000 give B Integer out of range | LINE_ARG (error if the number is above 16383), called from SA-LINE, LIST-5 (LIST and LLIST), RESTORE and GO-TO (RUN and GO SUB reach GO-TO). The AND $3F that caused the wrong line is left in and has no effect |
| C2 | PLOT, POINT, ATTR and SCREEN$ accept negative or invalid coordinates, against the BASIC manual | SV82 | Error B unless 0 ≤ x ≤ 255 and 0 ≤ y ≤ 175 (PLOT, POINT), or 0 ≤ x ≤ 31 and 0 ≤ y ≤ 23 (ATTR, SCREEN$) | Fixed. Verified: PLOT -1,0, PLOT 256,0, POINT(-1,0), ATTR(-1,0) and SCREEN$(-1,0) give B Integer out of range | ARGS_POS, called from POINT-SUB, PLOT and POS_ARGS; POS_ARGS serves ATTR and SCREEN$ (S-SCRN$-S, and S-ATTR-S) |
| C3 | The CLOSE error: CLOSE of a stream that is already closed (for example CLOSE #4) misbehaves; the CLOSE look-up table had no end marker (needed by the MGT interfaces) | UYS #12, CSRD #3, GW | Check the status of the stream and report an error if it is already closed; use a look-up table with a zero end marker | Fixed. Verified: CLOSE #4 gives O Invalid stream | CLOSE_CHK (the jump in CLOSE-2 is patched to use the new table), STREAM_TAB (table with a zero end marker), STREAM_RET and CL-3 |
| C4 | Simple strings are not excluded when saving DATA: LET a$=“dodo”: SAVE “animal” DATA a$() saves something that cannot be loaded back | CSRD #2 | Reject simple strings (first fixed by Ian Logan in the Interface 1 ROM) | Fixed. Verified: gives C Nonsense in BASIC | SAVE_ARR_CHK, called from (SAVE DATA) |
| C5 | INPUT is tied to stream 0 instead of stream 1, so OPEN #1,“S”: INPUT a$ does not give error J | GW | Open stream 1 after clearing the lower screen | Fixed. Verified: OPEN #1,“s” and then INPUT a$ give J Invalid I/O device | INPUT: LD A,$01 and CALL CHAN-OPEN after CLS-LOWER |

## B.6 System: NMI, printer buffer and interrupts

| # | Bug | Reported in | Suggested correction | Status | Where in this ROM |
|---|---|---|---|---|---|
| D1 | The NMI bug: the logic of the original non-maskable interrupt routine is faulty | CSRD #1 (page 2), BS, GW | Change the logic as suggested on page 2: a warm reset by default, with the original NMIADD vector selectable by an odd RASP value | Fixed: the NMI always does the warm reset. The option to use the original NMIADD vector (odd RASP) is not present. Not tested | NMI: a JR to a JP to the warm start |
| D2 | SKIP-CONS writes five bytes into ROM (addresses 0 to 4) | NN #6, BS | Put the unwanted constants where the wanted one will go (remove LD DE,$0000) | Fixed: SKIP-CONS no longer exists (Chapter 10). Not tested | stk-const-xx reaches the constant by a table of offsets; SKIP-CONS is gone (Chapter 10) |
| D4 | An error report locks up if interrupts are disabled (the HALT in MAIN-4 waits for an interrupt) | NN #5, BS, GW | BS: enable interrupts before the report. gw03: keep the HALT, which is its safe resting place, and use the NMI as the way out | Not fixed, only mitigated: the HALT is unchanged and the NMI warm reset (D1) gets out of it | MAIN-4 in MAIN-EXEC, the HALT that waits for the keyboard (not changed) |

## B.7 Corrected implicitly by the new editor

In the 1982 ROM a keyword came from a key: in K mode every letter key gave a keyword, and the keys with SYMBOL SHIFT or in the extended mode gave more of them. Some of the listed errors are faults of that mechanism. In the new ROM a keyword reaches a line only through the tokenizer, which reads the typed text when ENTER is pressed. The keys give characters, and the few key codes that are still tokens go through the symbol gate, which turns them into characters or swallows them. The errors below therefore have no cause left, although no line of code was written to correct them.

| # | Why it no longer applies | How it is solved |
|---|---|---|
| B9 | The graphics mode decodes the letters V to Z as keywords because the 1982 decoding adds $4F to every letter. | The symbol gate swallows these tokens: no character is inserted and the mode does not change. The routine of the gw03 listing that was meant to correct it (K_GR_FIX) was never called and was removed. |
| B12 | The repeat routine K_REPEAT re-inserts the stored key, which in K mode was a keyword (NEXT NEXT instead of NEXT N). | The K mode is gone: a held key repeats a letter. K_REPEAT is unchanged. The only keys that still give a token are SYMBOL SHIFT + Q, E and W, so only these three can still repeat a keyword (E16). |
| E16 | The same fault of K_REPEAT, for the keywords of the SYMBOL SHIFT and extended-mode keys. | In the new editor the SYMBOL SHIFT keys give the symbol printed on them, and so does SYMBOL SHIFT + a digit in extended mode. Only SYMBOL SHIFT + Q, E and W give a keyword (LOAD, RUN and CODE), so only these three keys can still show the fault when they are held down. |

The error of E11 (the Interface One keywords ERASE, MOVE, FORMAT and CAT are accepted as program lines) is not one of these. It was reached before by keys in the extended mode; now these words are typed letter by letter and the tokenizer converts them, but the syntax check of the 48K ROM is the same, so the error is still there.

## B.8 Not corrected

These are known problems that this ROM leaves as they were, mostly for compatibility, or because the fault is in the manual, in user-written code or in the hardware design rather than in the ROM code. D4 above is one more entry of this kind.

| # | Bug | Reported in | Suggested correction | Status | Where in this ROM |
|---|---|---|---|---|---|
| E1 | In SAVE “name” LINE the line number should be optional | SV82 | A one-line change, not applied | Not corrected, for compatibility | — |
| E2 | CLEAR does a RESTORE (page 124 of the manual) | SV82 | None: it seems to be an error of the manual and not of the ROM | Not corrected | — |
| E3 | In the editing keys table, when inputting from the network, RS232 or a microdrive file, code 6 (the comma separator) is inserted in the buffer; it should work like CHR$ 14 | PPG | None; the workaround is to use ’ as the output separator | Not corrected | — |
| E4 | Monopolizing IY: the interrupt routine does INC (IY+$40) and so needs IY = $5C3A at all times; the manual does not warn about it | NN #1, Toni Baker (ZX Computing Monthly) | For user programs, an interrupt routine that does PUSH IY, LD IY,$5C3A, RST $38, POP IY, RET | Not corrected, for compatibility | MASK-INT: the interrupt routine still uses IY |
| E5 | The PR_CC error: system variable 23681 (PR_CC) must not be used; 10 POKE 23681,64 : LLIST uses the top of the screen as the printer buffer | NN #2 (credit Dilwyn Jones, 1983) | None | Not corrected | — |
| E6 | The e-to-fp calculator literal ($3C) does not work: it should multiply the top of the stack by 10 to the power A, but RST 28 does not preserve A | NN #7, Toni Baker (ZX Computing Monthly) | In machine code use end-calc, LD A,xx, CALL E_TO_FP instead of the byte $3C. gw03: give $3C to re-stack (five calculator routines would change, for a gain of two bytes) | Not corrected, but it cannot happen any more: the literal $3C is now the calculator literal mul-by-2 (Chapter 17), so a program that used it as e-to-fp would no longer get a result, but none could ever have worked. The routine E-TO-FP is still there, and DEC-TO-FP calls it directly | Table of the literals, entry $3C; MUL2 |
| E7 | The INKEY$ #0 error: a stream attached to the keyboard almost always returns the null string, because CHAN-K does RES 5,(FLAGS) and cancels the key press | NN #8, Toni Baker (ZX Computing Monthly) | Preserve FLAGS across the CHAN-OPEN call in READ-IN | Not corrected | CHAN-K: unchanged |
| E8 | The COLOUR CONTROLS error: with a non-standard channel selected, color statements such as PAPER 4 give “C Nonsense in BASIC” if the channel output routine returns with the carry set (visible only in machine code) | Toni Baker (ZX Computing Monthly) | Make every channel output routine return with the carry reset, at least for codes $10 to $15 and their parameter | Not corrected (it concerns user-written channels, not the ROM) | — |
| E9 | The FN error: CH_ADD is saved on the machine stack while a user-defined function is evaluated, so a function that moves the BASIC program area (through USR or INKEY$ #X) gives “C Nonsense in BASIC” | Toni Baker (ZX Computing Monthly) | None for the ROM (it would need CH_ADD kept in a variable such as X_PTR); in practice, avoid such functions | Not corrected | — |
| E10 | The USR error: HL’ (which must be $2758 for the RST $28 sequence) is not preserved by the USR routine, so machine code that changes HL’ crashes on return | Toni Baker (ZX Computing Monthly) | None: the machine code must put $2758 back in HL’ before its final RET | Not corrected | — |
| E11 | The SYNTAX CHECK error: ERASE, MOVE, FORMAT and CAT (Interface One keywords) have wrong syntaxes in the 48K ROM: they are accepted as program lines and give an error when run | A. Pennell (Master Your ZX Microdrive), GW (“Fixed the syntax check error”) | None given for the 48K ROM | Not corrected. Verified: ERASE “a”, MOVE “a”,“b”, FORMAT “a” and CAT are stored, and RUN reports O Invalid stream; CAT “a” is rejected | — (keyword codes $D2, $D1, $D0 and $CF) |
| E12 | Channel P (ZX Printer) does not restore the permanent attributes: 10 LPRINT INVERSE 1;“BUG!”: LLIST also lists in inverse | Daniel Nagy | End CHAN-P with a jump to TEMPS: SET 1,(IY+$01) then JR to the JP; this also makes the call redundant | Not corrected: the printer driver is the one of 1982, so the fault is still there | CHAN-P |
| E13 | PLOT, DRAW, CIRCLE and POINT are limited to the upper 22 lines; nothing prevents the use of the lower two | NN | None | Not corrected (a limitation of the design; PLOT and POINT give error B above y = 175) | — |
| E14 | CHR$ 9 recolors the character at the print position (the second fault of B1): MASK_T should be set to $FF and restored | UYS #4 (Logan) | Assign MASK_T with $FF and restore it | Fixed. Verified: after PRINT AT 0,1;CHR$ 9 the attribute of cell (0,1) stays $0F (it was $32, the current colors); the next character still gets its colors, with PAPER 8 the transparency is kept, and P_FLAG and MASK_T have the same values afterwards | PO-RIGHT (it saves MASK_T and P_FLAG, sets MASK_T = $FF and jumps) and PO_RIGHT2 (PO-ABLE, then it restores them) |
| E15 | The LEADING SPACE error: bit 0 of FLAGS is not used consistently, so CLS: FOR I=1 TO 5: PRINT CHR$ 244: NEXT I prints a leading space only on the first line | UYS #7 (Logan) | Set the flag every time CLS is executed, or when a control character $00 to $1F is printed. gw03: not corrected, so that listings appear as in books and magazines | Not corrected. Verified: the first line is POKE and the next four are POKE | — |
| E16 | K_REPEAT re-inserts the stored decoded key without testing whether it is a keyword token, so holding a key that gives a token repeats the keyword (the part of B12 that remains) | UYS #8 (Thornton), see B12 | Subtract $A5 from the repeated value when it is above $E5 (Thornton), or do not repeat tokens | Corrected implicitly, except for three keys (see B.7). The fault needs a key that gives a keyword. The K mode and the keywords of the SYMBOL SHIFT and extended-mode keys are gone: every key now gives a character, and only SYMBOL SHIFT + Q, E and W still give a keyword (LOAD, RUN, CODE). K_REPEAT is unchanged, so holding one of these three keys may still repeat the keyword wrongly. This was not tested: the keyboard scan is not emulated | K-REPEAT: unchanged |
| D3 | COPY and the printer buffer: CLEAR-PRB needlessly clears the buffer and can set the position to its start, giving “Out of screen” (PRINT : COPY : PRINT, or LPRINT “p”; : PRINT) | NN #3 and #4, GW | Set bit 1 of FLAGS while the buffer is cleared, so that the printer position, not the screen position, is updated | Not corrected: the printer driver is the one of 1982, so the fault is still there | CLEAR-PRB (as in 1982) |

## B.9 Miscellaneous

Items whose identity or status is doubtful, the duplicates that were merged, the items that do not concern the 48K ROM, and features that are not bug fixes.

### Doubtful items

SET_LMODE in the listing routines. OUT-CHAR and OUT-LINE call SET_LMODE (which sets bits 3 and 2 of FLAGS) where the original code had a RES 2,(IY+$01). How this interacts with the leading space (E15) and with the listing was not isolated.

Division error (A1 and A5). GW traces the symptom IF 1/2<>0.5 to DEC-TO-FP (A1), while O’Hara traces it to the jump (A5). Both corrections are in this ROM and they were tested apart in the emulator. The A1 correction, the new conversion of the literal, is the one that cures the symptom: .5 is 80 00 00 00 00 even with the division of 1982 put back. The A5 correction, the jump to DIV-34TH, changes the last bit of results such as 1/3 and .1 but has nothing to do with .5. The division always uses the new rounding.

ENTER in Graphics or Extended mode (B10). GW lists it as a bug without saying it was fixed. The mode does return to normal in this ROM: the instruction LD (IY+$07),$00 does it when ENTER ends the editor.

The EDIT key bug (B14). It does not appear in this ROM, but OUT-LINE looks like the original, so the code that prevents it was not identified.

CHR$ 27 (Andrew Owen). The list says that code $20 in PRINT-OUT should be $18 to let codes 24 to 31 reach a printer, and that it only affects the 128K. The code of this ROM at that address was not checked.

