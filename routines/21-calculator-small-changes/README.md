# Small changes of the calculator and of BEEP

**Replaces:** EXCHANGE, STR-&-NO, the semitone table of BEEP, the dispatch of the calculator and the end of the loop of the division  
**Manual:** these five changes are not in a chapter of the manual; this page is their description.

*Kind: improvement.*

## 21.1 The dispatch of the calculator: BC is not loaded for each literal

In the 1982 ROM the dispatch of every calculator literal loads BC with BREG and the high byte of STKEND (`LD BC,(BREG)`, 20 T-states). Nothing needs it for each literal: the only routine that read B was the one of the comparisons, and it now takes the literal from A (`RRCA`, because A holds twice the literal at that point). The only thing that has to stay is the guarantee that **B has the same value when the calculator returns**: ROM code relies on it (FOR does `LD C,$0A` and `LDIR` with B = 0) and so does machine code that loops with `DJNZ` around `RST 28`. END_CALC, the routine of the literal `end-calc`, gives B and C back with one `LD BC,(BREG)`. As `end-calc` has no room for it, it is a jump to END_CALC, which is in free bytes.

| What was measured | Result |
|---|---|
| Comparisons through `fp-calc-2` with B = the literal (150) | identical results |
| Single literals and a script, with the calculator memory not zero (594) | identical results |
| 11 functions (EXP, LN, x^y, SIN, COS, TAN, ATN, ASN, ACS, SQR, INT) | identical results; 0.6% to 2.0% fewer T-states |
| 9 BASIC programs (comparisons of numbers and strings, AND and OR, FOR, DEF FN, arrays, strings, lines inserted and deleted) | the RAM after RUN and LIST is identical |

The cost is 4 bytes of free space. A first version that left B undefined broke FOR; that is why END_CALC exists.

## 21.2 EXCHANGE: one byte shorter and 4 T-states faster

The loop swapped DE and HL at each byte and once more at the end. The new loop goes through C and does not need either; HL and DE come out five bytes further, so DE is STKEND as it must be. One byte is freed.

## 21.3 STR-&-NO: INC DE, INC DE instead of PUSH DE, POP DE

The two instructions that restore DE are faster than saving and restoring it on the machine stack (42 T-states instead of 51 for a string AND a false condition). The routine has the same size.

## 21.4 The semitone table of BEEP

Eight of the twelve values of the table of the 1982 ROM were up to 1.5 units of the last bit of the mantissa away from the value they stand for. The table now has the values 440 × 2^((n−9)/12) rounded to the nearest. The pitch and the duration that BEEPER receives for BEEP 1,n with n from −60 to 69 are the same as before (the error is far below what the integer period of BEEPER can show), so nothing is heard; the table is only right.

## 21.5 DIVISION: the 34th bit is always registered

The division routine of 1982 discards the 33rd and the 34th bits of the quotient, because the JR at the end of its loop goes to DIV-START instead of DIV-34TH. As a result 1/3 is \$2AAAAAAA instead of the correctly rounded \$2AAAAAAB, and .1 ends in \$4CCCCCCC instead of \$4CCCCCCD. Logan and O'Hara describe the repair: the JR has to go to DIV-34TH. An earlier version of this ROM went through a small routine of 10 bytes that tested bit 0 of RASP, so that a program could choose the old behavior. That switch is gone: the JR goes straight to DIV-34TH. The 10 bytes are free and each division is 30 T-states faster.

| What was measured | Result |
|---|---|
| 1/3 and .1, with RASP even or odd | \$2AAAAAAB and \$4CCCCCCD in both cases |
| 150 comparisons, 594 literals and 11 functions against the previous version of the ROM | identical results |
| 9 BASIC programs | the RAM after RUN and LIST is identical |

The error `1/2 <> 0.5` that SkoolKid linked in the forum is not this one. It comes from the conversion of the literal .5 (it was 7F 7F FF FF FF in 1982) and is cured by the new conversion (see [decimal literals](../12-decimal-literals/)): .5 is exact even with the division of 1982 put back.

## Credits

The three ideas (EXCHANGE, STR-&-NO, the table) are also in the ROM source `zx82.asm` of Dániel Nagy ([zx-rom-mods](https://github.com/nagydani/zx-rom-mods)). No code was copied: the changes are two or three instructions and the table values were computed independently (they are equal to those of `zx82.asm`).

## Code

[`small_changes.asm`](small_changes.asm) is the part of the ROM source that implements these changes. It depends on the labels of the rest of the ROM source and is meant to be assembled inside it (sjasmplus). The labels are those of the ROM source.

## License

Free to use.
