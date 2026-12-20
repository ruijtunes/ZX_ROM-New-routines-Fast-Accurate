# The loop of the multiplication

**Replaces:** The 33-step loop of MULTIPLY ( to )  
**Manual:** chapter 16 of the *New ZX Spectrum ROM Reference Manual*, below.

## Summary

MULTIPLY spends two thirds of its time in one loop of 33 steps, and the multiplication is 40% to 50% of the time of SIN, COS, TAN, ATN, ASN, LN and EXP. The new loop gives the same result bit by bit, takes the same 32 bytes at the same address and makes every floating-point multiplication 15.5% faster (5,735 to 4,844 T-states). The functions that use it are 6% to 9% faster.

## Result

- Multiplication 15.5% faster; the functions 6% to 9%

## The manual: Chapter 16: The loop of the multiplication


*Kind: improvement.*

### 16.1 What it does

MULTIPLY spends two thirds of its time in one loop of 33 steps, and the multiplication is 40% to 50% of the time of SIN, COS, TAN, ATN, ASN, LN and EXP. The new loop gives the same result bit by bit, takes the same 32 bytes at the same address and makes every floating-point multiplication 15.5% faster (5,735 to 4,844 T-states). The functions that use it are 6% to 9% faster.

### 16.2 How it works

The mantissas have 32 bits. For each bit of the multiplier, from the lowest, the multiplicand is added to the high half of the 64-bit product when the bit is 1, and the product is shifted right by one bit. The bit that falls out goes into the multiplier, which is consumed at the other end, so that after 32 steps the multiplier register holds the low half of the product.

The 1982 loop shifted the whole 32-bit multiplier register at each step (40 T-states of the 115 of an average step). The new loop works one byte at a time: in a group of 8 steps only one byte of the multiplier is consumed and only one byte of the low half is produced, so the 8 steps shift only the accumulator (RRA, 4 T-states). An average step takes about 83 T-states. Nothing else of the low half is needed: the rest of the routine reads only its highest byte, for the rounding and the normalization, so the other three bytes are not kept.

### 16.3 In the ROM

The loop is MUL_LOOP, 32 bytes as before, so no entry point of the 1982 ROM moved. It calls MUL_PH, 23 bytes of the free block at the end of the last page, which does the 8 steps of one byte. The preparation of the signs, the fetch of the operands, the normalization and the storage of the result were not changed.

### 16.4 Results

The multiplication takes 4,844 T-states against 5,735 in the 1982 ROM (random full mantissas); the division, which has its own loop, is unchanged (7,547 against 7,490). Verification: the 9,830 tests of Chapter 14 give the same error, bit by bit, as before the change, and 16 BASIC lines with products give the same screen, bitmap included.

## Code

[`multiplication_loop.asm`](multiplication_loop.asm) is the part of the ROM source that implements this routine. It depends on the labels of the rest of the ROM source and is meant to be assembled inside it (sjasmplus). The labels are those of the ROM source.

## License

CC BY-NC 4.0 (see the [license](../../licenses/CC-BY-NC-4.0.txt) and the [notice](../../NOTICE.md)).
