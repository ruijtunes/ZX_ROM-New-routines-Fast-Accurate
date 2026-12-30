# The loop of the multiplication

**Replaces:** the loop of 33 steps of MULTIPLY (the 32 bytes of `MUL_LOOP` keep their address)  
**Manual:** chapter 16 of the *New ZX Spectrum ROM Reference Manual*, below.

## Summary

MULTIPLY spends two thirds of its time in one loop of 33 steps, and the multiplication is 40% to 50% of the time of SIN, COS, TAN, ATN, ASN, LN and EXP. The new loop gives the same result bit by bit, takes the same 32 bytes at the same address and makes every floating-point multiplication 19.2% faster than in 1982 (5,735 to 4,636 T-states): 15.5% because it works a byte at a time (4,844 T-states, v0.2.2) and 4.3% more because every turn of its inner loop does two steps (v0.2.4). The functions that use it are 6% to 9% faster with the first change and 2% to 3% faster again with the second.

## Result

- Multiplication 19.2% faster than in 1982 (5,735 → 4,636 T-states): 15.5% from the byte-at-a-time loop (v0.2.2) and 4.3% from the two steps in every turn (v0.2.4, not released yet).
- The functions that use it: 6% to 9% faster with the first change and 2% to 3% more with the second.
- `MUL_PH`: 41 bytes (23 before); the results are the same, bit by bit.

## The manual: Chapter 16: The loop of the multiplication

*Kind: improvement.*

### 16.1 What it does

MULTIPLY spends two thirds of its time in one loop of 33 steps, and the multiplication is 40% to 50% of the time of SIN, COS, TAN, ATN, ASN, LN and EXP. The new loop gives the same result bit by bit, takes the same 32 bytes at the same address and makes every floating-point multiplication 19.2% faster than in 1982 (5,735 to 4,636 T-states): 15.5% because it works a byte at a time (4,844 T-states, v0.2.2) and 4.3% more because every turn of its inner loop does two steps (v0.2.4). The functions that use it are 6% to 9% faster with the first change and 2% to 3% faster again with the second.

### 16.2 How it works

The mantissas have 32 bits. For each bit of the multiplier, from the lowest, the multiplicand is added to the high half of the 64-bit product when the bit is 1, and the product is shifted right by one bit. The bit that falls out goes into the multiplier, which is consumed at the other end, so that after 32 steps the multiplier register holds the low half of the product.

The 1982 loop shifted the whole 32-bit multiplier register at each step (40 T-states of the 115 of an average step). The new loop works one byte at a time: in a group of 8 steps only one byte of the multiplier is consumed and only one byte of the low half is produced, so the 8 steps shift only the accumulator (RRA, 4 T-states). An average step takes about 83 T-states. Nothing else of the low half is needed: the rest of the routine reads only its highest byte, for the rounding and the normalization, so the other three bytes are not kept.

### 16.3 In the ROM

The loop is `MUL_LOOP`, 32 bytes as before, so no entry point of the 1982 ROM moved. It calls `MUL_PH`, 41 bytes in the spare area of the ROM (23 in v0.2.2), which does the 8 steps of one byte in four turns of two steps. The preparation of the signs, the fetch of the operands, the normalization and the storage of the result were not changed.

### 16.4 Results

The multiplication takes 4,636 T-states against 5,735 in the 1982 ROM (random full mantissas; 4,844 in v0.2.2); the division, which has its own loop, is unchanged (7,547 against 7,490). Verification: the 9,830 tests of Chapter 14 give the same error, bit by bit, as before the first change, and 16 BASIC lines with products give the same screen, bitmap included.

### 16.5 Two steps in every turn of the loop (v0.2.4)

`MUL_PH` does the 8 steps of one byte of the multiplier with a loop of 8 turns, and the loop itself costs 106 T-states in every call: LD B,8 (7), seven DJNZ that jump (13 each) and the last one, that does not (8). The multiplication calls `MUL_PH` four times, once for every byte of the multiplier. In v0.2.4 the body of the step is written twice inside the loop, so that the loop has 4 turns: LD B,4 (7), three DJNZ (13 each) and the last (8) cost 54. The instructions of the steps are the same and are executed in the same order, so that the saving is 52 T-states in every call and 208 in every multiplication, whatever the numbers. The cost is 18 bytes (41 instead of 23). With 4 steps in every turn the saving would be 78 T-states per call, for 54 more bytes, and with 8 steps 106, for 122 more; they are not in the ROM (Chapter 22).

Verification: `MUL_PH`, called 20,000 times with random values in A, HL, DE, the alternate registers and the flags, leaves the same registers and the same flags as the loop of eight steps; and the operations of Table 16.1, with 100 to 300 random arguments each, give the same result, bit by bit, in both ROMs. In the multiplication the saving is the 208 T-states of the four calls. In a function it is 52 T-states for every call of `MUL_PH` (a sine makes 39 calls: 2,030 T-states) and, besides, about 100 T-states that come from the new layout of the spare area (Appendix D): the jumps between the pieces of ADD2 and of other routines were removed or shortened, which makes the addition 10 T-states and the subtraction 13 shorter. In the decimal literals the saving of 3 digits (48 T-states) is not from the multiplication: it is the faster NEXT-CHAR (Section 18.6), which reads the digits.

*Table 16.1 — Time of the operations with the multiplication of eight steps (v0.2.3) and with the loop of two steps and the new layout of the spare area (v0.2.4), in T-states. Mean of 100 to 300 random arguments of the kind that the captions of Chapters 7, 9, 10, 11 and 14 say; the arguments are the same in both ROMs, and the results are the same, bit by bit, in all of them.*

| **Operation** | **v0.2.3** | **v0.2.4** | **Saved** | **%** |
|---|---|---|---|---|
| **Multiplication** | **4,838** | **4,630** | **208** | **4.3%** |
| x^n, n = 1 to 8 | 15,049 | 14,548 | 501 | 3.3% |
| x^n, n = 9 to 64 | 38,019 | 36,627 | 1,392 | 3.7% |
| EXP, 2 to 10 | 78,008 | 75,824 | 2,184 | 2.8% |
| LN, 10⁻³⁰ to 10³⁰ | 64,248 | 62,712 | 1,536 | 2.4% |
| x^y | 147,790 | 143,908 | 3,882 | 2.6% |
| SIN, \|x\| ≤ 10 | 73,214 | 71,078 | 2,136 | 2.9% |
| COS, \|x\| ≤ 10 | 73,241 | 71,110 | 2,131 | 2.9% |
| TAN, \|x\| ≤ 10 | 120,936 | 117,508 | 3,428 | 2.8% |
| ATN, \|x\| ≤ 1 | 72,392 | 70,507 | 1,886 | 2.6% |
| ASN, \|x\| ≤ 1 | 104,602 | 102,535 | 2,068 | 2.0% |
| ACS, \|x\| ≤ 1 | 109,204 | 107,107 | 2,097 | 1.9% |
| Decimal literal, 9 digits | 96,984 | 95,671 | 1,313 | 1.4% |
| Addition | 1,867 | 1,856 | 10 | 0.6% |
| Subtraction | 2,070 | 2,057 | 13 | 0.6% |
| SQR | 15,374 | 15,361 | 13 | 0.1% |
| Division | 7,506 | 7,506 | 0 | 0.0% |

The times of the new ROM in Tables 7.1, 9.1, 10.1, 11.1, 14.1 and 18.1 are those that were measured before, minus the saving of this table for the same kind of argument (the arguments of the earlier samples were not kept), and the speed-ups are calculated again. The exceptions are the rows of ASN and ACS near ±1 in Table 14.1, whose times were not those of any release: they are measured with the ROM of this manual. Table 18.3b gives the new ROM again, measured on new samples.

## Code

[`multiplication_loop.asm`](multiplication_loop.asm) is the part of the ROM source that implements this routine. It depends on the labels of the rest of the ROM source and is meant to be assembled inside it (sjasmplus).

## License

CC BY-NC 4.0 (see the [license](../../licenses/CC-BY-NC-4.0.txt) and the [notice](../../NOTICE.md)).
