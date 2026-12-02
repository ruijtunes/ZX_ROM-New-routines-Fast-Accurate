# Decimal literals: rounded once

**Replaces:** The conversion of the digits of a number (DEC-TO-FP)  
**Manual:** chapter 11 of the *New ZX Spectrum ROM Reference Manual* (not published yet).

## Summary

DEC-TO-FP converts a decimal literal such as 3.6 or 5.81608357 into the five-byte number of the calculator, when a line is entered and for VAL. A literal of up to 9 digits now always gets the correctly rounded value. For 123.456 the 1982 ROM stores the mantissa \$76E978D6, one bit too high; the new ROM stores \$76E978D5. Literals of more than 9 digits are converted as the integer part plus the fraction divided by a power of ten (the method of the Looking Glass ROM, with two roundings), and the exponent of a literal such as 1E10 is applied by the 1982 routine.

## Result

- Literals of up to 9 digits always correctly rounded, 12% to 14% faster

## Code

[`decimal_literals.asm`](decimal_literals.asm) is the part of the ROM source that implements this routine. It depends on the labels of the rest of the ROM source and is meant to be assembled inside it (sjasmplus). The labels are those of the ROM source.

## License

CC BY-NC 4.0 (see the [license](../../licenses/CC-BY-NC-4.0.txt) and the [notice](../../NOTICE.md)).
