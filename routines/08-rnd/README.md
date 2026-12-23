# RND: a faster random number generator

**Replaces:** RND (S-RND)  
**Manual:** chapter 8 of the *New ZX Spectrum ROM Reference Manual*, below.

*Kind: improvement.*

## 8.1 What it does

RND now uses an integer routine instead of the floating-point calculator, and it gives the same numbers as the 1982 routine: the same 16-bit seed in the same system variable (SEED, \$5C76), the same range \[0, 1), the same period of 65,536 values and the same sequence, after RANDOMIZE n and after a reset. It is 32 times faster than the 1982 routine (1,460 T-states against 46,996). It fills the 47 bytes of S-RND and uses 20 more, in the block that follows SQR.

## 8.2 How it works

The 1982 ROM uses a Lehmer generator, X → 75·(X + 1) mod 65537 − 1, with all the arithmetic done by the calculator: a constant, a multiplication, the function n-mod-m and the conversion of the result. The modulus 65537 is prime and 75 is a primitive root, so the sequence visits all 65,536 values. The new routine is the same generator in integers.

Y = X + 1 is a number from 1 to 65,536 (17 bits). The product 75·Y has at most 23 bits and is made with additions, by Horner’s rule on the bits of 75 = 1001011: the 24-bit accumulator A:HL is doubled (ADD HL,HL and RLA) and Y is added (ADD HL,DE and ADC A,C) where the bit is 1, which makes six doublings and three additions. No division is needed for the reduction modulo 65537, because 2¹⁶ ≡ −1 (mod 65537): 75·Y = high·2¹⁶ + low ≡ low − high, one 16-bit subtraction. A borrow means that low − high is negative: adding 65537 and taking away 1 (the − 1 of the generator) leaves the wrapped 16-bit result as it is; without a borrow the result is decremented. That is the new seed.

## 8.3 In the ROM

The generator replaces S-RND and ends at S-RND-END, in the same 47 bytes. The multiplication is RND_MUL75, a subroutine of 20 bytes called with CALL, placed after SQR, in the bytes that the exact-square shortcut of SQR used before (Chapter 6). The five-byte number is made by the routines of the ROM: STACK-BC puts the new seed on the calculator stack, RE-STACK brings it to the full form of a floating-point number, and the exponent, lowered by 16, divides it by 65,536. It is the shortest way, and it costs about 740 T-states more than normalizing the 16 bits in HL and storing them with STK-STORE, the idea of sn3j \[25\] that the first version of this ROM used (Table 22.1). The routine changes AF, BC, DE and HL, leaves the new seed in SEED and the new number, as a five-byte float, on the calculator stack. RANDOMIZE and the seed work as before, and the sequence is the one of 1982 for every seed.

## 8.4 Results

Table 8.1 — RND in the 1982 ROM and in the new ROM (T-states, emulator; the function: 5,000 consecutive calls from the seed 0; the statements: a loop of 1,000 executions in a BASIC program).

| **Operation**           | **1982 ROM** | **New ROM** | **Faster** |
|-------------------------|--------------|-------------|------------|
| The function RND        | 46,996       | 1,460       | 32.2×      |
| LET A=RND               | 53,322       | 7,317       | 7.3×       |
| FOR loop with LET A=RND | 68,373       | 21,524      | 3.2×       |

The new RND costs about as much as reading a variable: LET A=I takes 6,799 T-states in this ROM and 7,902 in the 1982 ROM. Verification: for the 65,536 seeds the routine gives the new seed (75·(X + 1) mod 65537) − 1 and the five bytes that the 1982 routine leaves on the stack, and the two ROMs were compared on 1,509 seeds, among them 0, 1, 74, 253, 65,534 and 65,535, with no difference; the recurrence started at 0 visits 65,536 distinct states and returns to 0. The game Moria (Severn Software, 1983) generates the same labyrinth, room by room, in the two ROMs (see below).

#### The first version of this ROM, and why it was dropped

The first version of RND of this ROM used the generator of the SAM Coupé ROM v3.0 by Dr. Andy Wright, who in 2008 allowed all his ROMs to be freely redistributed: the same modulus with the multiplier 254, also a primitive root, which needs no multiplication because 254 = 256 − 2, and the number made without the calculator, by normalizing the 16 bits in HL and storing them with STK-STORE (the idea of sn3j \[25\]). It was smaller and faster than this one: 57 bytes against 67 and 608 T-states against 1,460, 77 times faster than the 1982 routine (Table 8.2). But its sequence was another one: for the seed 0 the first state was 253 instead of 74.

That matters, because a program that calls RND without RANDOMIZE always gets the same numbers: the ROM starts with SEED = 0 (measured in the 1982 ROM from a reset, with three different contents of the RAM), and the program depends on the sequence without knowing it. The example is the game Moria (Severn Software, 1983), written in BASIC. When it starts it generates a labyrinth of 6 × 6 × 6 rooms with 250 random placements of monsters and objects, the stairs, the warps, the Ring and the exit, all with RND and with no RANDOMIZE, so that in the 1982 ROM the first labyrinth after loading the game is always the same: the Ring on floor 3, room (3, 3), and the exit on floor 4, room (6, 2). With the first version of this ROM the Ring was on floor 2, room (2, 1), the exit on floor 6, room (5, 3), and only 17 of the 216 rooms were the same. The same happens to any program that relies on the seed of the start, or on RANDOMIZE n to repeat a sequence. It was a change of behavior, and the first version was replaced by the one of this chapter, which keeps the sequence of 1982 for every seed (the 216 rooms of Moria are the same in the two ROMs, and so is the seed at the end of the generation) and costs 10 more bytes and about 850 more T-states.

Table 8.2 — The three versions of RND (the function alone, T-states in the emulator, 5,000 consecutive calls from the seed 0).

| **Version**                           | **Multiplier** | **Sequence** | **Bytes**    | **T-states** |
|---------------------------------------|----------------|--------------|--------------|--------------|
| 1982 ROM (the calculator)             | 75             | 1982         | 47           | 46,996       |
| First version of this ROM (SAM Coupé) | 254            | different    | 57 (47 + 10) | 608          |
| This ROM                              | 75             | 1982         | 67 (47 + 20) | 1,460        |

#### Historical note

The generator is a multiplicative congruential generator of the kind that D. H. Lehmer proposed in 1949: X → a·X mod m with m prime. Here m = 65537 = 2¹⁶ + 1 is a Fermat prime, which lets the state of 16 bits visit all its values and lets the reduction use 2¹⁶ ≡ −1 (mod 65537); the ZX81 and the Spectrum use a = 75. Appendix F gives the timeline.

[`rnd.asm`](rnd.asm) is the part of the ROM source that implements this routine. It depends on the labels of the rest of the ROM source and is meant to be assembled inside it (sjasmplus). The labels are those of the ROM source.

![](images/ch8_rnd.png)

*Figure 8.1 — RND, LET A=RND and a FOR loop with LET A=RND in the new ROM as the number of times faster than in the 1982 ROM (Table 8.1). The numbers are the same.*

## License

Free to use. Credit: sn3j (Germany), whose faster RND that keeps the sequence of 1982 is the idea of this routine, and Dr. Andy Wright (SAM Coupé ROM v3.0), who in 2008 allowed all his SAM Coupé ROMs to be freely redistributed, for the reduction modulo 65537 with 2^16 = -1 of the first version; the credits have to be kept.
