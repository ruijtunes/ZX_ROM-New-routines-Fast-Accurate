# The new addition: ADD2 and ADDFIX

**Replaces:** the addition of two numbers (the part of FULL-ADDN that calls ADDITION)  
**Manual:** chapter 12 of the *New ZX Spectrum ROM Reference Manual* (not published yet).

## Summary

The addition and the subtraction are the most used routines of the calculator: every sum, every difference, every comparison and almost every function calls them. In the new ROM ADDITION works in two ways. Two small integers are added as before, in 16 bits, and the routine ADDFIX_INT repairs the one result that the 1982 code stores badly, −65536 (entry A3 of Appendix B). Everything else, two floating-point numbers or a float and an integer, goes to the new routine ADD2, which is at the address of FULL-ADDN. ADD2 does the sum in the registers of the Z80, in the manner of the Maths Pack of the Amstrad CPC (Section 18.9): it keeps in a guard byte the bits that leave the mantissa when the smaller operand is shifted, forms the sum over 40 bits and rounds it once. Both operations are correctly rounded, and the addition takes 16% less time than in 1982 and the subtraction 23% less. The order of the operands comes out of the same subtraction of the exponents that gives the shift (2 bytes and about 25 T-states fewer than the first version). SUBTRACT is the same code, since x − y is x + (−y). In the source the two routines form the module ADDFIX.

## Result

- Addition and subtraction correctly rounded in 100% of the cases tested (86% and 87% before); the addition 16% and the subtraction 23% faster than in 1982

## Code

[`new_addition.asm`](new_addition.asm) is the part of the ROM source that implements this routine. It depends on the labels of the rest of the ROM source and is meant to be assembled inside it (sjasmplus). The labels are those of the ROM source.

## License

CC BY-NC 4.0 (see the [license](../../licenses/CC-BY-NC-4.0.txt) and the [notice](../../NOTICE.md)).
