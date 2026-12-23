# A new calculator literal: multiply by 2

**Replaces:** The pair `duplicate`, `addition` (`$31 $0F`) used wherever a value is doubled  
**Manual:** chapter 17 of the *New ZX Spectrum ROM Reference Manual*, below.

## Summary

The calculator has a new literal, \$3C, that multiplies the number on top of the stack by 2. It replaces the pair duplicate, addition (bytes \$31 \$0F), which costs about 2,400 T-states because ADDITION aligns, adds, normalizes and rounds for something that needs none of this. The new literal costs about 290.

## Result

- About 2,400 T-states become about 290 per use

## The manual: Chapter 17: A new calculator literal: multiply by 2


*Kind: improvement.*

### 17.1 What it does

The calculator has a new literal, \$3C, that multiplies the number on top of the stack by 2. It replaces the pair duplicate, addition (bytes \$31 \$0F), which costs about 2,400 T-states because ADDITION aligns, adds, normalizes and rounds for something that needs none of this. The new literal costs about 290.

### 17.2 How it works

2x has the mantissa of x and an exponent one larger. The routine MUL2 calls RE-STACK (a small integer becomes a float), returns if the exponent byte is 0 (2 × 0 = 0), and otherwise increments the exponent; if it wraps from \$FF to \$00 it gives report 6, Number too big.

### 17.3 In the ROM

The table of literals has no free slot, but the literal \$3C, e-to-fp, never worked (it expects the exponent in A, which RST 28 does not preserve) and nothing used it. Its entry now points to MUL2 (10 bytes); E-TO-FP is still called directly by DEC-TO-FP. The literal is used where the ROM doubles a value: the reduction of the angle, ASN, the constant 2 of LN and the angle-reduction option of the DRAW arc. Doubling a small integer gives a float with the same value.

### 17.4 Results

Table 17.1 — Net time of doubling a floating-point number (T-states, without the 418 T-states of entering the calculator).

| **Method**                 | **T-states** |
|----------------------------|--------------|
| duplicate, addition (1982) | 2,404        |
| mul-by-2 (new)             | 288          |

**VERIFICATION:** twelve operands (floats, small integers, zero, 65535 and extreme values) give the same value as duplicate, addition and leave the stack in the same state.
![](images/image33.png)

*Figure 17.1 — The net time of doubling a floating-point number: duplicate and addition (1982) and the new literal mul-by-2 (Table 17.1).*

## Code

[`mul_by_2.asm`](mul_by_2.asm) is the part of the ROM source that implements this routine. It depends on the labels of the rest of the ROM source and is meant to be assembled inside it (sjasmplus). The labels are those of the ROM source.

## License

Free to use.
