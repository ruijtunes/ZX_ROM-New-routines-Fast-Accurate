# Entering BASIC: the new editor

**Replaces:** The K mode of the keyboard decoding (keyword tables) and the keyword-from-key path of the editor  
**Manual:** chapter 2 of the *New ZX Spectrum ROM Reference Manual*, below.

## Summary

The new ROM has a single editor, and the old keyword mode (K) is gone. Keywords are typed letter by letter, the way BASIC is printed: PRINT, print or Print, in L or C mode.

Compared with the original ROM, listings from books and magazines can be typed as they appear, you no longer have to remember which key holds which keyword or which mode you are in, and the cursor starts every line in L instead of K.

## Result

- Listings can be typed as printed, in any capitalization

## The manual: Chapter 2: Entering BASIC: the new editor


*Kind: new capability.*

### 2.1 Overview

The new ROM has a single editor, and the old keyword mode (K) is gone. Keywords are typed letter by letter, the way BASIC is printed: PRINT, print or Print, in L or C mode.

Compared with the original ROM, listings from books and magazines can be typed as they appear, you no longer have to remember which key holds which keyword or which mode you are in, and the cursor starts every line in L instead of K.

When you press ENTER a tokenizer converts every keyword in the line in one pass, whatever the capitalization. It is careful about what it touches: text inside quotes, text after REM, numbers, and longer words such as printer, print_out or print\$ stay exactly as typed (the syntax check that follows accepts printer and refuses the other two, as it did in 1982), and so does anything typed as the answer to an INPUT. It is also forgiving. The space in two-word keywords is optional (GOTO becomes GO TO), FN accepts a one-letter name with no space (fna(2) is read as FN a(2)), and the spaces around each new token are removed so the line lists exactly as it does in the original ROM.

VAL and VAL\$ tokenize their strings too, so `VAL "sqr 16"` gives 4.

![](images/image2.png)

### 2.2 Symbols on SYMBOL SHIFT

SYMBOL SHIFT with a letter key gives the characters that the 1982 keyboard cannot print in L or C mode:

| **Keys**               | **Result**                                                                                    |
|------------------------|-----------------------------------------------------------------------------------------------|
| SYMBOL SHIFT + Y, U    | `[` and `]`                                                                                   |
| SYMBOL SHIFT + A, S, D | `~`, the vertical bar and the backslash                                                       |
| SYMBOL SHIFT + F, G    | `{` and `}`                                                                                   |
| SYMBOL SHIFT + I       | © (the only key that gives it)                                                                |
| SYMBOL SHIFT + Q, E, W | the keywords LOAD, RUN and CODE (Q gives LOAD, E gives RUN, W gives CODE), as in OpenSE BASIC |

The operators `<=`, `>=` and `<>` have no key of their own: they are typed with the characters `<` (SYMBOL SHIFT + R), `=` (SYMBOL SHIFT + L) and `>` (SYMBOL SHIFT + T), and the tokenizer turns them into their tokens at ENTER, because the three tokens are in the token table. The other SYMBOL SHIFT keys give the same characters as in the original ROM. None of these keys changes the mode: the graphics mode is entered only with CAPS SHIFT + 9.

### 2.3 Modes

The cursor letter shows the mode.

| **Mode**          | **How to enter it**                                        | **What it does**                                                                                                                                                                                                                                                                                                                                                                                                                                                                                |
|-------------------|------------------------------------------------------------|-------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------|
| **L** (lowercase) | The default, and the mode you return to                    | Letters are typed in lowercase.                                                                                                                                                                                                                                                                                                                                                                                                                                                                 |
| **C** (capitals)  | CAPS SHIFT + 2 (CAPS LOCK); press it again to go back to L | Letters are typed in capitals. Since the tokenizer ignores case, keywords work in both L and C.                                                                                                                                                                                                                                                                                                                                                                                                 |
| **E** (extended)  | CAPS SHIFT and SYMBOL SHIFT together                       | Letters give the same as in L. The digit keys give the color codes: PAPER 0 to 7 on the digits 0 to 7, BRIGHT 0 and 1 on 8 and 9, INK 0 to 7 with CAPS SHIFT and FLASH 0 and 1 with CAPS SHIFT + 8 and + 9. SYMBOL SHIFT with a digit gives the character printed on the key (`_ ! @ # $ % & ' ( )`), the same as in L mode and as in OpenSE BASIC (in the original ROM it gave ten keywords that the editor does not use). The mode ends when a character is inserted, as in the original ROM. |
| **G** (graphics)  | CAPS SHIFT + 9; the same keys leave it                     | Keys 1 to 8 give the block graphics (with CAPS SHIFT the inverse ones) and keys A to U the user-defined graphics. The keys V to Z give nothing in the editor: no character is inserted and the mode does not change (the original ROM gave RND, INKEY\$, PI, FN and POINT). INKEY\$ is not changed.                                                                                                                                                                                             |
| **K**             | —                                                          | No longer exists.                                                                                                                                                                                                                                                                                                                                                                                                                                                                               |

### 2.4 What was kept and what changed

The editor itself is the original ROM editor. Cursor movement, DELETE, EDIT, line editing, the INPUT handling and the screen redraw run the same EDITOR routine as before. The new code is a thin wrapper around it, in two parts. ED_ENTRY clears any pending mode change, forces L mode and jumps to the original EDITOR; the report of the last error is left as it is (see ERR_NR in 2.6). When the editor returns, the main loop calls ED_POST in place of LINE-SCAN: it runs the new tokenizer once, over the edit line, before the syntax check, and goes on to LINE-SCAN. INPUT does not go through ED_POST: its line is left exactly as typed.

Only the way keywords get into the line has changed. In the original ROM each keyword came from one key, through the K mode and the keyword tables in the keyboard decoding. Now the keyword is plain letters in the line, and one routine turns the letters into tokens when ENTER is pressed.

### 2.5 How the tokenizer works

The tokenizer makes a single pass over the line and has no table of its own: it looks the words up in the ROM’s own token table. Letters are compared in either case.

- A word becomes a token only if it starts where a word can start (not inside a string, not after REM, not inside a number, including its invisible 5-byte form, and not inside an identifier) and its letters are all there.
- A space inside a table word (GO TO, OPEN \#) is optional in the text, so GOTO works, and FN and DEF FN accept a one-letter function name (FNa(3), FNa\$(3)).
- A word must not be followed by a letter, `_` or `$`, so printer, print_out and print\$ are not PRINT, while print1 and print: are.
- If a word fails the test the search goes on with the next word of the table (IN is skipped for INK and INPUT, AT for ATN). If nothing fits, the whole identifier is skipped, which also keeps variable names intact.
- The spaces around a new token are deleted (all those before it, and one after it when the word ends in a letter, because LIST adds its own), so a typed line lists exactly like a line entered with keyword keys.
- VAL and VAL\$ run the same routine over their string, through a second small entry point called VALTOK, and leave the spaces alone.

### 2.6 Other changes

- The keyboard decoding lost its K path: in E mode the letters now give the same as in L mode, so E only produces the color codes on the digit keys (PAPER, INK, BRIGHT and FLASH). INVERSE stays on CAPS SHIFT + 3 and + 4, as in the original ROM. The keyword tables are gone from the keyboard decoding, which frees ROM space for other uses.
- The table that turns SYMBOL SHIFT letter keys into symbols now gives © on (SYMBOL SHIFT + I). SYMBOL SHIFT + E and + W gave no character. They gave the tokens `<=`, `>=` and `<>` for a time and now give LOAD, RUN and CODE, which saves typing the three most used commands.
- The previous letter-by-letter tokenizer gave up on lines such as `FNa(2)`, and after the first failure the keys typed afterwards were appended to the broken line; the new one accepts them.
- The symbol gate (the routine that decides what a keyword from a key press becomes) has 8 pairs: AND, OR, AT, STOP, NOT, STEP, TO and THEN become the characters of the keys. A token that is not in the table (LOAD, RUN, CODE) passes through, and in graphics mode a token is swallowed: nothing is inserted and the mode does not change. It takes 28 bytes.
- **ERR_NR.** As in the 1982 ROM, the report of the last error stays in ERR_NR (23610) while the editor waits for the next line, until ENTER is pressed, and LINE-SCAN sets it to 255. The tokenizer is not inside ED_ENTRY but in ED_POST ($38FB, 11 bytes), which MAIN-EXEC calls after the editor in place of the call of LINE-SCAN ($12B4) and which goes on to LINE-SCAN. The reason is that the editor has two ways out, which meet at the instruction after the call of ED_ENTRY: the normal one and that of ED-ENTER ($1026) when ERR_NR holds a report, which skips whatever follows a CALL EDITOR. INPUT does not need ED_POST: its line stays as it was typed.
- Credit: the idea of typing the keywords letter by letter and tokenizing the line at ENTER, with a thin wrapper around the original editor, comes from the Looking Glass ROM and the Gosh Wonderful ROM, both by Geoff Wearmouth (the wrapper ED_ENTRY and the TOKENIZE routine of this ROM are written anew). The assignment of SYMBOL SHIFT + Q, E and W (LOAD, RUN, CODE) and the symbols of the digit keys in extended mode follow OpenSE BASIC by Andrew Owen (Source Solutions, GPL v2). Only the behavior was adopted.

### 2.7 Names that are keywords

Because the tokenizer works on whole words, some names that the 1982 ROM accepts cannot be typed in this editor. In the 1982 ROM a keyword came only from its key, so the letters of PRINT typed in L mode were never converted, and LET print out=5 made a variable called printout (the spaces of a name are ignored). Here a name that is a keyword (to, if), a keyword followed by digits (print2, if1) or a keyword as a separate word (print out, a print) is converted when ENTER is pressed, and the syntax check refuses the line, as it would refuse LET to=5 typed with the keyword key. This affects typing only: a program that is loaded from tape, or is already in memory, uses its names as the 1982 ROM does.

| **Typed after LET** | **The editor** | **Why** |
|---|---|---|
| printout, printer, aprint, a1print, myif, tomato, stepper, fnord | kept as typed | the keyword is inside a longer word |
| to, if, if1, print2, ink2 | refused | a keyword, alone or followed by digits |
| print out, a print | refused | a keyword as a separate word |
| print\$, print_out, pt\$ | refused | the tokenizer leaves them as typed, but they are not valid names in 1982 either |
| p rint, pri ntout, t o, a1 p rint | kept as typed | every keyword is split with a space |
| pri nt out, a1 print | refused | out and print are still whole words |

- The way round is a space inside the keyword, because the spaces of a name are ignored. p rint o ut reads the same variable as the print out of a program typed on the 1982 ROM or loaded from tape (LET print out=5 and PRINT printout give 5 on the 1982 ROM, and the same program gives 5 here, and so does PRINT p rint o ut), and pri ntout is the same variable as printout. Every word that is a keyword has to be split: pri nt out fails because out is a keyword on its own.

- The rule could not be made softer without cost. A keyword followed by a digit is the same pattern in print2 and in to10, and only the context tells them apart. If the tokenizer took every word followed by a digit for a name, print2 and if1 would be accepted, but goto10, to10, step2, print1 and list10 would stop working and sin1 would silently become a variable; it was tried and left out (Chapter 22). The Gosh Wonderful ROM of Geoff Wearmouth, which also takes keywords letter by letter, documents the same consequence (keywords should not be used as variable names), and OpenSE BASIC keeps such names only in Insert mode, with a lowercase letter in the name, where just uppercase keywords are converted.

## Code

[`editor_tokenizer.asm`](editor_tokenizer.asm) is the part of the ROM source that implements this routine. It depends on the labels of the rest of the ROM source and is meant to be assembled inside it (sjasmplus). The labels are those of the ROM source.

## License

Free to use. Credit: Andrew Owen (OpenSE BASIC, GPL v2) for the key assignments SYMBOL SHIFT + Q, E, W and the symbols of the digit keys in extended mode (the behavior only; the code is new).
