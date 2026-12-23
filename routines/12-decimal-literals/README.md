# Decimal literals: rounded once

**Replaces:** The conversion of the digits of a number (DEC-TO-FP)  
**Manual:** chapter 11 of the *New ZX Spectrum ROM Reference Manual*, below.

*Kind: improvement.*

## 11.1 What it does

DEC-TO-FP converts a decimal literal such as 3.6 or 5.81608357 into the five-byte number of the calculator, when a line is entered and for VAL. A literal of up to 9 digits now always gets the correctly rounded value. For 123.456 the 1982 ROM stores the mantissa \$76E978D6, one bit too high; the new ROM stores \$76E978D5. Literals of more than 9 digits are converted as the integer part plus the fraction divided by a power of ten (the method of the Looking Glass ROM, with two roundings), and the exponent of a literal such as 1E10 is applied by the 1982 routine.

## 11.2 How it works

A literal is correct when its value is the closest number the 32-bit mantissa can hold. Two things are needed: an exact way to read the digits, and a division that rounds correctly.

**Correct division**

The 1982 ROM has a division error: it discards the 33rd and 34th bits of the quotient. As a result, 1/3 is represented as \$2AAAAAAA instead of the correctly rounded \$2AAAAAAB.

Logan and O’Hara identify this as the first of two arithmetic errors in the ROM and describe a one-byte fix: the displacement byte of the JR that enters the division loop must be changed from \$E1 to \$DA \[15\]. This ROM incorporates this correction.

A useful example demonstrating the error is .987654325, equivalent to 987654325/1000000000. Both integers are exactly representable, so the division should produce the correctly rounded result, \$7CD6E9F2. The original 1982 ROM instead produces \$7CD6E9F0.

**Three approaches to converting 123.456**

**1982 ROM**

The integer part is converted exactly. The fractional part is processed one digit at a time: each digit is multiplied by a successive power of one tenth (1/10, 1/100, 1/1000, and so on), and the resulting values are added to the integer part.

The problem is that these fractional factors cannot generally be represented exactly in binary. Each multiplication and addition introduces rounding, allowing errors to accumulate as more digits are processed.

Wearmouth estimates that approximately 40% of entered numbers have an error in the last bit \[7\]. In my own tests, the proportion ranges from 22% to 35%, depending on the number of digits.

**Looking Glass ROM (Wearmouth, 2025)**

Instead of processing each fractional digit separately, the digits after the decimal point are read as a second integer, using the same routine as for the integer part (INT-TO-FP). A new, short routine called DIVISOR calculates 10^f, where f is the number of fractional digits. The calculator then evaluates:

123 + 456/1000

This approach requires just one division and one addition, with two rounding operations in total.

The result is substantially more accurate: approximately 99% of literals containing 1 to 9 digits are converted correctly. In a sample of 399 randomly selected literals with 4 to 9 digits, only one produced a one-bit error: 5.1376. Table 11.3 reports an overall accuracy of 98.8%.

**This ROM**

All the digits are first combined into a single integer:

N = x × 10^f + F

where x is the integer part, F is the fractional part interpreted as an integer, and f is the number of fractional digits.

As long as N remains below 2³² (4,294,967,296), it is represented exactly. The routine then divides N by 10^f in a single operation. The divisor is also represented exactly for values up to 10^13.

This eliminates the intermediate rounding errors of the previous methods. There is only one rounding operation, so the result is the closest value that the floating-point format can represent. In my tests, all literals containing 1 to 9 digits are converted correctly.

If N reaches or exceeds 2³² (typically with literals of around 10 digits or more), it can no longer be represented exactly in the 32-bit integer accumulator. The routine therefore falls back to the method of the Looking Glass ROM: the integer part x and the fraction F are converted separately, as integers, and the result is x + F/10^f, with two roundings. The digit-by-digit method of 1982 is no longer in the ROM.

This fallback has a small cost, because the integer path is tried first and then abandoned. For 11-digit literals with the decimal point at a random place the new ROM takes on average 164,261 T-states, against 164,955 with the Looking Glass method and 177,178 in 1982 (Table 11.1). The cost shows in literals with a long fraction: 0.12345678901 takes 238,977 T-states (239,059 in 1982 and 230,340 with the Looking Glass method), 1.2345678901 takes 220,502 (219,507 and 209,831) and 1.0000000001 takes 191,752 (167,614 and 177,067). An 11-digit integer without a fraction is faster (82,651 against 120,236). In these three cases the result is the closest value, as with the Looking Glass method; in 1982, 0.12345678901 was 2.1 units of the last bit away.

**Summary**

The main improvement over Wearmouth’s method is the elimination of the remaining rounding errors, correcting the last bit in approximately 1% of literals. For literals of up to 9 digits it is also faster than Wearmouth’s method (26% to 31%) and than the 1982 routine (32% to 37%): the constant stk-ten, which every digit uses, costs 830 T-states instead of 2,498, and the addition and the multiplication are faster too (Chapters 10, 12 and 16).

Beyond that limit, the constraint is imposed by the available integer precision, not by the conversion algorithm itself. Whenever a decimal literal can be accumulated exactly in 32 bits, this ROM converts it into the closest floating-point value that the mantissa can represent.

## 11.3 In the ROM

DEC-STO-1 jumps to DEC_FRAC (27 bytes), with DEC_BIG (22 bytes) and DEC_DIV (12 bytes). The digit loop of INT-TO-FP is reused and calculator memory 0 is the only memory used.

## 11.4 Results

Table 11.1 — Time of DEC-TO-FP itself, from its entry to its return (T-states, mean of 200 random literals per row), and share of correctly rounded values (the same 200 literals), with the decimal point at a random place, from before the first digit to before the last. The Looking Glass column is the real lg18v08 ROM.

| **Digits** | **1982 time** | **1982 correct** | **Looking Glass time** | **Looking Glass correct** | **New time** | **New correct** |
|------------|---------------|------------------|------------------------|---------------------------|--------------|-----------------|
| 3          | 53,637        | 78%              | 48,950                 | 98%                       | 33,833       | 100%            |
| 6          | 96,096        | 76%              | 84,608                 | 99%                       | 61,955       | 100%            |
| 9          | 143,403       | 66%              | 130,473                | 99%                       | 96,996       | 100%            |
| 11         | 177,178       | 68%              | 164,955                | 96%                       | 164,261      | 96%             |

Table 11.2 — Mantissas (hexadecimal, as stored) of three numbers, 1982 ROM and new ROM.

| **Number**  | **1982 ROM** | **New ROM** | **Correctly rounded** |
|-------------|--------------|-------------|-----------------------|
| 123.456     | \$76E978D6   | \$76E978D5  | \$76E978D5            |
| 0.987654325 | \$7CD6E9F0   | \$7CD6E9F2  | \$7CD6E9F2            |
| 1/3         | \$2AAAAAAA   | \$2AAAAAAB  | \$2AAAAAAB            |

A visible consequence is that a literal equals the same number computed by a division: PRINT 3.6=36/10 prints 1, where the 1982 ROM printed 0. Section 11.5 compares the three ROMs by set of literals, also for literals with an exponent, which the new ROM converts almost as the Looking Glass ROM does. Verification: 1,000 random literals of 1 to 9 digits were all correctly rounded against the exact value in rational arithmetic (ties away from zero, the convention of the ROM).

## 11.5 Accuracy by set of literals

DEC-TO-FP converts a decimal literal of a BASIC program into the five-byte number of the calculator. The examples in this section were produced by running the routine, unmodified, in a Z80 emulator on the ROM images concerned, and comparing the five bytes with the exact value rounded to nearest (ties away from zero, the convention of the ROM’s own multiplication and division).

Three ROMs are compared: the original 1982 ROM, the Looking Glass lg18v08 ROM by Geoff Wearmouth, whose method for the fraction is described above, and the new ROM. The unit of error below is the ulp: one unit in the last bit of the 32-bit mantissa. The new ROM is correctly rounded for literals of up to 9 digits.

#### Where the errors are

The first table shows the share of literals that come out correctly rounded in each ROM, on four sets of randomly generated literals. Everything that follows concerns the literals that do not.

*Table 11.3 — Share of literals correctly rounded by DEC-TO-FP in the three ROMs (random literals, with the decimal point at a random place).*

| **Literal set**                            | **1982 ROM** | **lg18v08 ROM** | **New ROM** |
|--------------------------------------------|--------------|-----------------|-------------|
| Decimals, 1 to 9 digits (1,000 literals)   | 63.9%        | 98.8%           | 100.0%      |
| Decimals, 10 to 12 digits (200)            | 61.0%        | 91.5%           | 92.0%       |
| With E exponent, \|m\| ≤ 13 (500)          | 71.0%        | 81.8%           | 82.2%       |
| With E exponent, \|m\| from 14 to 38 (289) | 60.6%        | 66.8%           | 66.8%       |

The remaining errors are all of one or two ulp and come from the same thing: **the value is rounded more than once.**

- **Where the rounding is repeated.** In the fraction, the lg18v08 ROM rounds twice: in the division by 10ᶠ and in the addition of the integer part. In the exponent, E-TO-FP multiplies or divides the number by 10, 100, 10⁴, 10⁸, 10¹⁶ and 10³² according to the set bits of \|m\|: each step rounds, 10¹⁶ and 10³² are not exactly representable (10^k is exact only up to k = 13, because 5¹³ fits in 32 bits and 5¹⁴ does not), and the mantissa is already rounded when the exponent acts, so the exponent step is a second rounding at best.

#### Examples

Table 11.4 — Examples of the result of DEC-TO-FP (bytes in hexadecimal).

| **Literal** | **Correct value** | **1982 ROM**             | **lg18v08 ROM**         | **New ROM**             |
|-------------|-------------------|--------------------------|-------------------------|-------------------------|
| 0.1         | 7D 4C CC CC CD    | 7D 4C CC CC CC (−1 ulp)  | correct                 | correct                 |
| 0.3         | 7F 19 99 99 9A    | 7F 19 99 99 99 (−1 ulp)  | correct                 | correct                 |
| 3.6         | 82 66 66 66 66    | correct                  | 82 66 66 66 67 (+1 ulp) | correct                 |
| 5.81608357  | 83 3A 1D 5B 4A    | 83 3A 1D 5B 4B (+1 ulp)  | 83 3A 1D 5B 4B (+1 ulp) | correct                 |
| 6.6036      | 83 53 50 B0 F2    | 83 53 50 B0 F3 (+1 ulp)  | 83 53 50 B0 F3 (+1 ulp) | correct                 |
| 1.33E-5     | 70 5F 23 10 A6    | 70 5F 23 10 A5 (−1 ulp)  | 70 5F 23 10 A7 (+1 ulp) | 70 5F 23 10 A7 (+1 ulp) |
| 83.06E-8    | 6C 5E F6 65 BA    | 6C 5E F6 65 BA (correct) | 6C 5E F6 65 BB (+1 ulp) | 6C 5E F6 65 BB (+1 ulp) |
| 4.0E-23     | 36 41 6D 9A 01    | 36 41 6D 99 FF (−2 ulp)  | 36 41 6D 9A 02 (+1 ulp) | 36 41 6D 9A 02 (+1 ulp) |

The 1982 ROM gets 0.1 wrong by one ulp; the lg18v08 ROM gets it right but still misses, for instance, 3.6 and 1.33E-5.

For 3.6 the lg18v08 ROM computes 3 + 6/10. The division gives 0.6, which is not representable in binary and is rounded; the addition 3 + 0.6 then rounds again, and the result ends one ulp high.

#### An idea that is not in the ROM: the exponent in the same operation

The literals with an exponent still go through E-TO-FP, which applies the exponent bit by bit: the number is divided or multiplied by 10, 100, 10⁴, 10⁸ and so on, one after the other, and every step rounds again (the powers from 10¹⁶ up are not exact in 32 bits either). A literal such as 1.33E-5 is rounded three times, in the division by 10², in the division by 10 and in the division by 10⁴, and it ends one ulp above the exact value, like 83.06E-8 and 4.0E-23 in Table 11.4. The idea is to put the exponent in the same operation as the decimal point. DEC-TO-FP already has the exact integer N and the number f of digits of the fraction, so the literal is N × 10^k with k = e − f, and a single multiplication or division by 10^\|k\| rounds once as long as 10^\|k\| is exact, that is, up to 10¹³. Table 11.5 shows the result of a model of the operations of the ROM (a 32-bit mantissa, rounding to the nearest) with 11,094 random literals of 1 to 9 digits and exponents from −38 to 38, against the exact value rounded to the nearest.

Table 11.5 — Share of the literals with an exponent that come out correctly rounded, by the total power of ten k = e − f: today, and with the exponent in the same operation, with and without the old code for \|k\| above 13 (a model of the ROM).

| **Total power of ten, k = e − f** | **Today** | **Joined, no old code** | **Joined, old code above 13** |
|-----------------------------------|-----------|-------------------------|-------------------------------|
| \|k\| ≤ 13 (4,054 literals)       | 79.2%     | 100%                    | 100%                          |
| k \< −13 (4,034 literals)         | 59.4%     | 70.5%                   | 64.5%                         |
| k \> 13 (3,006 literals)          | 77.5%     | 70.7%                   | 85.7%                         |
| All (11,094 literals)             | 71.5%     | 81.3%                   | 83.2%                         |

How it would be done with the fewest bytes. DIVISOR would count the digits of the fraction in C, instead of building 10ᶠ with the calculator (13 bytes become 10), and DEC_DIV would only call it (11 become 7). DEC_FRAC would leave N on the stack and go on to E-FORMAT with C = −f; E-FORMAT would add C to the exponent it reads, and apply C alone when there is no E; and E-TO-FP would accumulate the power on the stack, as \[x, P, 10^(2^j)\], and apply it once at the end (the loop is 6 bytes shorter, the end 7 longer: 2 bytes more). The path of the integers and DEC_BIG have to set or use C (8 bytes more). The total is about 9 bytes, 7 of them in the stretch between E-FORMAT and NUMERIC, which have fixed addresses and 1 free byte. Keeping the old loop for \|k\| above 13 would add 25 bytes to gain 2 points in all, because without it the literals with k above 13 lose 7 points and those with k below −13 gain 11. PRINT-FP uses E-TO-FP too, and its scaling of the numbers from 10¹³ to 10³⁸ would change (not tested); and a literal with a very negative k could report 6 where it gives a value today. It is not in the ROM for these reasons. **Tested as a prototype in the emulator** (`E-FORMAT`, `E-TO-FP`, `DEC_FRAC`, `DEC_BIG` and `DIVISOR` changed as described): the exact-rounding part fits in the same bytes, because `DEC_DIV` goes away (the stretch before `E-FORMAT` keeps its 19 bytes and `E-TO-FP` takes 47 of its 48), and 100% of 1,055 literals with \|k\| ≤ 13 come out correctly rounded (76.3% today; 79.4% against 70.8% over all 3,000 literals of 1 to 9 digits and exponents from −38 to 38). Two defects stop it: (1) for k < −38 the power 10^\|k\| overflows the float and the literal gives report 6, although 1982 accepts it (107 of the 3,000, for example `6.62607015E-34` and `4.90267E-35`); (2) for k > 13 it falls from 78.6% to 74.0%. A guard that applies the fraction first when the power would overflow needs about 11 bytes next to `E-FORMAT`, and keeping the old loop above 13 needs about 25 more; applying the fraction first and then the exponent always, in two steps, needs no guard but does not help (70.5% over all, 66.5% for k > 13) and is one byte too long. It is not in the ROM.

![](images/ch11_literals.png)

*Figure 11.1 — DEC-TO-FP, the conversion of the decimal literals: share of correctly rounded results and time, by number of digits, with 200 random literals per row (Table 11.1).*

## Code

[`decimal_literals.asm`](decimal_literals.asm) is the part of the ROM source that implements this routine. It depends on the labels of the rest of the ROM source and is meant to be assembled inside it (sjasmplus). The labels are those of the ROM source.

## License

CC BY-NC 4.0 (see the [license](../../licenses/CC-BY-NC-4.0.txt) and the [notice](../../NOTICE.md)).
