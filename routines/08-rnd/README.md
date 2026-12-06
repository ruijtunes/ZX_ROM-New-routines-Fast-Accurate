# RND: a faster random number generator

**Replaces:** RND (S-RND)  
**Manual:** chapter 8 of the *New ZX Spectrum ROM Reference Manual*, below. Chapters 3, 6, 7, 8 and 11 are published; the other chapters are not published yet.

*Kind: improvement.*

## 8.1 What it does

RND now uses an integer routine instead of the floating-point calculator. The generator is the one of the SAM Coupé ROM v3.0 by Dr. Andy Wright, who in 2008 allowed all his ROMs to be freely redistributed. It keeps the 16-bit seed in the same system variable (SEED, \$5C76), returns numbers in the same range \[0, 1) and has the same period of 65,536 values. It is 70 times faster than the 1982 routine. It fills the 47 bytes of S-RND and uses 10 more, in two free blocks of the ROM.

## 8.2 How it works

The 1982 ROM uses a Lehmer generator, X → 75·(X + 1) mod 65537 − 1, with all the arithmetic done by the calculator. The modulus 65537 is prime and 75 is a primitive root, so the sequence visits all 65,536 values. The new routine keeps the modulus and uses the multiplier 254, also a primitive root, so the period is the same.

No multiplication or division is needed, because 254 = 256 − 2 and 2¹⁶ ≡ −1 (mod 65537). Multiplying by 256 only moves a byte; subtracting 2X (ADD HL,HL) gives 254·X + 253 as a 32-bit value; the part above 16 bits is folded back with one subtraction, which replaces the division of the modular reduction.

## 8.3 In the ROM

The generator replaces S-RND and ends at S-RND-END. The five-byte number is not built by the calculator: the 16 bits are normalized in HL (each shift to the left counts the exponent down from \$81, the leading 1 is shifted out, and zero ends the loop with the exponent 0) and STK-STORE puts the exponent, the 15 bits and two zero bytes on the calculator stack. That saves about 1,100 T-states against STACK-BC and RE-STACK, and it is the idea of sn3j, the author of the faster RND of the Spectrum Computing forum \[25\], of keeping the calculator out of the conversion. Two groups of instructions of S-RND are in free blocks of the ROM and are called with CALL: RND_SHR (SRL H, RR L, RET) at \$370E and RND_SUB (SBC A,B, LD C,A, SBC HL,BC, RET) at \$3BC5. Each saves one byte in S-RND, which is how the routine fits in its 47 bytes. It changes AF, BC, DE and HL, leaves the new seed in SEED and the new number, as a five-byte float, on the calculator stack. RANDOMIZE and the seed work as before. The sequence after RANDOMIZE n is not the one of the 1982 ROM, because the multiplier is different (for seed 0 the first state is 253 instead of 74).

## 8.4 Results

Table 8.1 — RND in the 1982 ROM and in the new ROM (T-states, emulator, 5,000 consecutive calls).

| **Operation**           | **1982 ROM** | **New ROM** | **Faster** |
|-------------------------|--------------|-------------|------------|
| The function RND        | 47,069       | 675         | 69.7×      |
| LET A=RND               | 52,735       | 6,388       | 8.3×       |
| FOR loop with LET A=RND | 66,330       | 19,286      | 3.4×       |

The new RND costs less than reading a variable: LET A=I takes 7,343 T-states. Verification: for 300 random seeds the routine gives (254·(X + 1) mod 65537) − 1, and the recurrence started at 0 visits 65,536 distinct states.

## Code

[`rnd.asm`](rnd.asm) is the part of the ROM source that implements this routine. It depends on the labels of the rest of the ROM source and is meant to be assembled inside it (sjasmplus). The labels are those of the ROM source.

## License

Free to use. Credit: Dr. Andy Wright (SAM Coupé ROM v3.0), who in 2008 allowed all his SAM Coupé ROMs to be freely redistributed; the credit has to be kept.
