; ---------------------------------------------------------------------------
; RND: integer generator with the sequence of the 1982 ROM
; ZX Spectrum 48K ROM replacement routine -- excerpt of the ROM source
; Replaces: RND (S-RND)
; Free to use. Credit: sn3j (Germany) for the idea of a faster RND that keeps the sequence of 1982; Dr. Andy Wright (SAM Coupe ROM v3.0)
; for the reduction modulo 65537 (2^16 = -1) of the first version; in 2008 he allowed all his SAM Coupe ROMs to be freely redistributed.
; The routine assembles inside the ROM source (sjasmplus); the labels are those of the ROM source.
; RND_MUL75 sits after SQR in the ROM (20 bytes).
; ---------------------------------------------------------------------------

;************************************************************************************->
; RND: the generator of the 1982 ROM and of the ZX81, with the same numbers in the same sequence, but without the calculator.
;***************************************************************************************
;->->->->->->->->->->->->->->->->->->->->->->->->->->->->->->->->->->->->->->->->->->->->->->
; ALGORITHM LCG - Linear Congruential Generator
; X_(n+1)=(aX_n+c) mod m
; m - the "modulus" ; a - the "multiplier"; c - the "increment" are integer constants
; that specify the generator
; X0 is the "seed" or "start value"
; ZX81, ZX Spectrum uses m=2^16+1, a =75, c=0 on Y = X + 1:  X_(n+1) = (75 * (X_n + 1) mod 65537) - 1
; m=65537 is a Fermat(4) prime 2^16+1 and 75 is a primitive root modulo 65537
; Output: X_(n+1)/2^16   in [0,1[
; The calculator did it all (stk-data, multiply, n-mod-m, ...) in 47,069 T-states. Here the product 75 * Y (24 bits) is made with Z80 additions
; (RND_MUL75, 20 bytes, in the place of the exact-square shortcut that SQR had), and the reduction uses 2^16 = -1 (mod 65537):
; 75 * Y = high * 2^16 + low = low - high (mod 65537). The result is stacked by STACK-BC and RE-STACK, and its exponent is lowered by 16.
; The new SEED and the five bytes of the number are the same as those of the 1982 routine, for every seed.
; (An earlier version of this ROM used the multiplier 254 of the SAM Coupe ROM 3.0 (Andrew J.A. Wright, https://github.com/simonowen/samrom)
; and left the calculator out of the conversion as well, following the idea of sn3j (Germany), thread "ZX original RND number generator,
; sped up", Spectrum Computing forum: 608 T-states in 57 bytes. But its sequence was another one, and a program that calls RND without
; RANDOMIZE, like the game Moria, gets another dungeon: it was dropped for the sequence of 1982.)
;************************************************************************************
; S-RND 
label_25F8:
	CALL	label_2530      ; routine SYNTAX-Z
	JR	z, label_2625   ; forward to S-RND-END if checking syntax.
	LD	HL,($5C76)	; HL = X_n (the SEED)
	LD	DE,1
	ADD	HL,DE		; HL = X_n + 1 (low 16 bits), carry = 1 if X_n + 1 = 65536
	LD	A,0
	RLA			; A:HL = Y = X_n + 1, in [1, 65536]
	LD	C,A		; C = the high byte of Y (0 or 1)
	LD	D,H
	LD	E,L		; DE = the low 16 bits of Y
	CALL	RND_MUL75	; A:HL = 75 * Y, E = A, carry = 0
	LD	D,0		; DE = the high byte
	SBC	HL,DE		; HL = low - high (2^16 = -1 mod 65537), carry = borrow
	JR	C,IMRND1	; a borrow: HL (wrapped) = (75 Y mod 65537) - 1 already
	DEC	HL		; no borrow: (75 Y mod 65537) - 1
IMRND1:	LD	($5C76),HL	; X_(n+1) = (75 * (X_n + 1) mod 65537) - 1 is the new SEED
	LD	C,L
	LD	B,H		; BC = X_(n+1)
	CALL	label_2D2B	; STACK-BC: X_(n+1) in the small integer form
	CALL	label_3297	; RE-STACK: in full f.p. form (HL -> the exponent byte)
	LD	A,(HL)
	SUB	$10		; exponent - 16: X_(n+1) / 65536
	JR	C,label_2625	; the number is zero: it stays zero
	LD	(HL),A
;; S-RND-END
label_2625:
	jr	label_2630   ; forward to S-PI-END

; ---------------------------------------------------------------
;   RND_MUL75 (for S-RND): A:HL = 75 * Y, with Y = A:HL = C:DE on entry (Y in [1, 65536]).
;   Horner on the bits of 75 = 1001011: P = Y, and for the bits 0 0 1 0 1 1 that follow the first one: P = 2P, and P = P + Y when the bit is 1.
;   ADD HL,HL / RLA doubles the 24 bits, ADD HL,DE / ADC A,C adds Y.  On return E = A (the high byte) and the carry is 0 (75 * 65536 < 2^24).
RND_MUL75:
         ADD HL,HL         ; 2Y
         RLA
         ADD HL,HL         ; 4Y
         RLA
         ADD HL,HL         ; 8Y
         RLA
         ADD HL,DE         ; 9Y
         ADC A,C
         ADD HL,HL         ; 18Y
         RLA
         ADD HL,HL         ; 36Y
         RLA
         ADD HL,DE         ; 37Y
         ADC A,C
         ADD HL,HL         ; 74Y
         RLA
         ADD HL,DE         ; 75Y
         ADC A,C
         LD E,A
         RET
         ASSERT $ == $38D8 ; the 20 bytes of the old exact-square shortcut: the table of the symbol gate follows where it was
