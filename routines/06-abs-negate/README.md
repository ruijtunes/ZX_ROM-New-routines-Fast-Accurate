# ABS and NEGATE

**Replaces:** ABS and NEGATE  
**Manual:** chapter 15 of the *New ZX Spectrum ROM Reference Manual*, below.

## Summary

The routines ABS and NEGATE were rewritten in the same 40-byte slot and now take 38 bytes. They give the same results as the 1982 code, apart from the invalid integer −65536 (entry A3 of Appendix B), and their entry addresses did not change. NEGATE is 3.5 times faster on floating-point numbers and 3.3 times on small integers.

## Result

- NEGATE 3.5 times faster on floats; ABS up to 3 times faster on integers

## The manual: Chapter 15: ABS and NEGATE


*Kind: improvement.*

### 15.1 What it does

The routines ABS and NEGATE were rewritten in the same 40-byte slot and now take 38 bytes. They give the same results as the 1982 code, apart from the invalid integer −65536 (entry A3 of Appendix B), and their entry addresses did not change. NEGATE is 3.5 times faster on floating-point numbers and 3.3 times on small integers.

### 15.2 How it works

- A floating-point number is never zero (zero is always the small integer 00 00 00 00 00), so NEGATE does not call TEST-ZERO.
- The sign of a float is bit 7 of the first mantissa byte; one XOR \$80 flips it.
- A small integer is negated as a 24-bit two’s complement number of its three bytes, with no INT-FETCH, INT-STORE, push or pop. Zero stays zero by itself.
- ABS tests the sign and, if it is set, continues into NEGATE. Clearing bit 7 would be enough only for floats: in a small integer the sign byte is \$FF or \$00, so ABS checks the format first.

### 15.3 In the ROM

The routines take 38 bytes, 4 of them free. ABS is a 2-byte jump to its body, which sits after NEGATE so that NEGATE keeps its entry point. B and C are no longer changed; HL and DE are preserved as before. SUBTRACT calls NEGATE, and the calculator literals negate (\$1B) and abs (\$2A) are the unary minus and ABS of BASIC.

### 15.4 Results

Table 15.1 — Time of the routines, called directly (T-states, mean of 40 values), 1982 code and new code.

| **Operation**                       | **1982 ROM** | **New ROM** | **Speed-up** |
|-------------------------------------|--------------|-------------|--------------|
| NEGATE, floating-point number       | 213          | 61          | 3.5×         |
| NEGATE, small integer               | 454          | 137         | 3.3×         |
| ABS, positive integer               | 337          | 111         | 3.0×         |
| ABS, negative integer               | 337          | 131         | 2.6×         |
| ABS, positive floating-point number | 96           | 60          | 1.6×         |
| ABS, negative floating-point number | 96           | 97          | same         |

**VERIFICATION:** all 131,071 small integers, 20,000 random floats and 906 mixed operations through the calculator give the same results as the 1982 code, apart from −65536.
![](images/image32.png)

*Figure 15.1 — NEGATE and ABS in the new ROM as the number of times faster than in the 1982 ROM (Table 15.1).*

## Code

[`abs_negate.asm`](abs_negate.asm) is the part of the ROM source that implements this routine. It depends on the labels of the rest of the ROM source and is meant to be assembled inside it (sjasmplus). The labels are those of the ROM source.

## License

Free to use.
