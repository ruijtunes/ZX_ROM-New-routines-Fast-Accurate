# The loop of the multiplication

**Replaces:** the loop of 33 steps of MULTIPLY (the 32 bytes of `MUL_LOOP` keep their address)  
**Manual:** chapter 16 of the *New ZX Spectrum ROM Reference Manual*, below.

## Summary

MULTIPLY spends two thirds of its time in one loop of 33 steps, and the multiplication is 40% to 50% of the time of SIN, COS, TAN, ATN, ASN, LN and EXP. The new loop gives the same result bit by bit, takes the same 32 bytes at the same address and makes a floating-point multiplication of two numbers with full mantissas 17.9% faster than in 1982 (5,735 to 4,707 T-states). A multiplication whose first operand has bytes that are zero (10, 1, a whole number such as k/2) is up to 1.8 times faster (Table 16.1).

## Result

- A multiplication of two numbers with full mantissas is 17.9% faster than in 1982 (5,735 → 4,707 T-states), and up to 1.8 times faster when the first operand has bytes that are zero (`10×x`: 5,335 → 2,953).
- `MUL_PH`: the 8 steps of one byte of the multiplier in four turns of two steps (41 bytes), and a byte that is zero is skipped (81 T-states instead of 511): 16 bytes more, 57 in all. The results are the same, bit by bit.

## The manual: chapter 16, The loop of the multiplication

### 16.1 What it does

MULTIPLY spends two thirds of its time in one loop of 33 steps, and the multiplication is 40% to 50% of the time of SIN, COS, TAN, ATN, ASN, LN and EXP. The new loop gives the same result bit by bit, takes the same 32 bytes at the same address and makes a floating-point multiplication of two numbers with full mantissas 17.9% faster than in 1982 (5,735 to 4,707 T-states). A multiplication whose first operand has bytes that are zero (10, 1, a whole number such as k/2) is up to 1.8 times faster (Table 16.1).

### 16.2 How it works

The mantissas have 32 bits. For each bit of the multiplier, from the lowest, the multiplicand is added to the high half of the 64-bit product when the bit is 1, and the product is shifted right by one bit. The bit that falls out goes into the multiplier, which is consumed at the other end, so that after 32 steps the multiplier register holds the low half of the product.

The 1982 loop shifted the whole 32-bit multiplier register at each step (40 T-states of the 115 of an average step). The new loop works one byte at a time: in a group of 8 steps only one byte of the multiplier is consumed and only one byte of the low half is produced, so the 8 steps shift only the accumulator (RRA, 4 T-states). An average step takes about 83 T-states. Nothing else of the low half is needed: the rest of the routine reads only its highest byte, for the rounding and the normalization, so the other three bytes are not kept.

The 8 steps of a byte are done in four turns of two steps. The control of the loop costs 54 T-states for each byte (LD B,4, three DJNZ that jump and the last one) instead of the 106 of eight turns of one step, so that every call of `MUL_PH` saves 52 T-states and every multiplication, which makes four, 208, whatever the numbers; the loop takes 41 bytes. With 4 steps in every turn the saving would be 78 T-states per call, for 54 more bytes, and with 8 steps 106, for 122 more (Chapter 22).

A byte of the multiplier that is zero adds nothing: its 8 steps only shift the accumulator right by 8 bits. `MUL_PH` tests the byte before it starts: ADC A,A gives 2A + carry, which is the byte, RRA puts A and the carry back as they were and keeps the zero flag, and JR NZ goes on to the loop (4 bytes, 20 T-states when the byte is not zero). When it is zero, the four bytes of the accumulator move down one place in 11 instructions and the routine returns: A takes the old L, L takes H, H takes L′, L′ takes H′ and H′ is cleared. A call with a zero byte takes 81 T-states, against the 511 of the loop; a call with a byte that is not zero takes 646 T-states, against 625 of the loop alone.

The first operand is the multiplier and the second the multiplicand, so x*10 gains nothing and 10*x gains three bytes (the mantissa of 10 is \$A0 00 00 00). Whole numbers that BASIC keeps as floats have zero low bytes: k/2, for a whole k below 65,536, has at most 16 significant bits, so its two low bytes are zero, and so do 1, 0.5 and the small constants. In the PCW tests BM3, BM4 and BM8 (k/k*k, k/2*3 and k^2) the first operand of the product is such a number. Swapping the operands to put the one with more zero bytes first would make x*10 35% faster, but it takes 25 bytes, makes every other multiplication 1.1% to 1.3% slower and changes nothing in the PCW programs (Chapter 22).

*Table 16.1 — The multiplication in the 1982 ROM and in this one, by the operands (T-states, mean of 200 pairs in each row, except the first, which is the mean of Table 18.1; the results are the same bytes).*

| **Operands** | **1982 ROM** | **New ROM** | **Faster** |
|---|---|---|---|
| Two numbers with full mantissas | 5,735 | 4,707 | 1.2× |
| x × 10, 10 is the second operand | 5,750 | 4,712 | 1.2× |
| 10 × x, 10 is the first operand | 5,335 | 2,953 | 1.8× |
| 1 × x | 5,330 | 2,948 | 1.8× |
| k × k, k a whole number from 1 to 1000 | 5,394 | 3,253 | 1.7× |
| k/2 × 3, k a whole number from 1 to 1000 | 5,376 | 3,206 | 1.7× |
| a first operand with two zero bytes | 5,504 | 3,573 | 1.5× |

### 16.3 Results

The multiplication takes 4,707 T-states against 5,735 in the 1982 ROM when both mantissas are full (random numbers), and 2,953 when the first operand is 10 (Table 16.1); the division, which has its own loop, is unchanged (7,547 against 7,490). A sine makes about 10 multiplications and a tangent about 16: with full mantissas they would save about 10,300 and 16,400 T-states, and in the functions the multiplications by the constants of the polynomials and by arguments that come from whole numbers gain more. Verification: the 9,830 tests of Chapter 14 give the same error, bit by bit, as the multiplication of 1982, and 16 BASIC lines with products give the same screen, bitmap included; `MUL_PH`, called 30,000 times with random values in A, HL, DE and the alternate registers, 3,000 of them with a zero byte, leaves the same A, C, DE, HL and alternate registers as a loop of one step in every turn; the flags and B at the exit are not the same, and `MUL_LOOP` reads neither.

## Code

[`multiplication_loop.asm`](multiplication_loop.asm) is the part of the ROM source that implements this routine. It depends on the labels of the rest of the ROM source and is meant to be assembled inside it (sjasmplus).

## License

CC BY-NC 4.0 (see the [license](../../licenses/CC-BY-NC-4.0.txt) and the [notice](../../NOTICE.md)).
