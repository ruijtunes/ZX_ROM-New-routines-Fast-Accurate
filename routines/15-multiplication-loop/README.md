# The loop of the multiplication

**Replaces:** the loop of 33 steps of MULTIPLY (the 32 bytes of `MUL_LOOP` keep their address)  
**Manual:** chapter 16 of the *New ZX Spectrum ROM Reference Manual*, below.

## Summary

MULTIPLY spends two thirds of its time in one loop of 33 steps, and the multiplication is 40% to 50% of the time of SIN, COS, TAN, ATN, ASN, LN and EXP. The new loop gives the same result bit by bit, takes the same 32 bytes at the same address and makes every floating-point multiplication 19.2% faster than in 1982 (5,735 to 4,636 T-states).

## Result

- Multiplication 19.2% faster than in 1982 (5,735 → 4,636 T-states); a sine makes about 10 multiplications and saves about 10,700 T-states.
- `MUL_PH`, the 8 steps of one byte of the multiplier in four turns of two steps: 41 bytes. The results are the same, bit by bit.

## The manual: chapter 16, The loop of the multiplication

### 16.1 What it does

MULTIPLY spends two thirds of its time in one loop of 33 steps, and the multiplication is 40% to 50% of the time of SIN, COS, TAN, ATN, ASN, LN and EXP. The new loop gives the same result bit by bit, takes the same 32 bytes at the same address and makes every floating-point multiplication 19.2% faster than in 1982 (5,735 to 4,636 T-states).

### 16.2 How it works

The mantissas have 32 bits. For each bit of the multiplier, from the lowest, the multiplicand is added to the high half of the 64-bit product when the bit is 1, and the product is shifted right by one bit. The bit that falls out goes into the multiplier, which is consumed at the other end, so that after 32 steps the multiplier register holds the low half of the product.

The 1982 loop shifted the whole 32-bit multiplier register at each step (40 T-states of the 115 of an average step). The new loop works one byte at a time: in a group of 8 steps only one byte of the multiplier is consumed and only one byte of the low half is produced, so the 8 steps shift only the accumulator (RRA, 4 T-states). An average step takes about 83 T-states. Nothing else of the low half is needed: the rest of the routine reads only its highest byte, for the rounding and the normalization, so the other three bytes are not kept.

The 8 steps of a byte are done in four turns of two steps. The control of the loop costs 54 T-states for each byte (LD B,4, three DJNZ that jump and the last one) instead of the 106 of eight turns of one step, so that every call of `MUL_PH` saves 52 T-states and every multiplication, which makes four, 208, whatever the numbers; the routine takes 41 bytes. With 4 steps in every turn the saving would be 78 T-states per call, for 54 more bytes, and with 8 steps 106, for 122 more (Chapter 22).

### 16.3 Results

The multiplication takes 4,636 T-states against 5,735 in the 1982 ROM (random full mantissas); the division, which has its own loop, is unchanged (7,547 against 7,490). A sine makes about 10 multiplications and a tangent about 16, so that they save about 10,700 and 17,300 T-states. Verification: the 9,830 tests of Chapter 14 give the same error, bit by bit, as the multiplication of 1982, and 16 BASIC lines with products give the same screen, bitmap included; `MUL_PH`, called 20,000 times with random values in A, HL, DE, the alternate registers and the flags, leaves the same registers and the same flags as a loop of one step in every turn.

## Code

[`multiplication_loop.asm`](multiplication_loop.asm) is the part of the ROM source that implements this routine. It depends on the labels of the rest of the ROM source and is meant to be assembled inside it (sjasmplus).

## License

CC BY-NC 4.0 (see the [license](../../licenses/CC-BY-NC-4.0.txt) and the [notice](../../NOTICE.md)).
