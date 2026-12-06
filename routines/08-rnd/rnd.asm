; ---------------------------------------------------------------------------
; RND: integer generator
; ZX Spectrum 48K ROM replacement routine -- excerpt of the ROM source
; Replaces: RND (S-RND)
; Free to use. Credit: Dr. Andy Wright (SAM Coupé ROM v3.0); in 2008 he allowed all his SAM Coupé ROMs to be freely redistributed.
; The routine assembles inside the ROM source (sjasmplus); the labels are those of the ROM source.
; ---------------------------------------------------------------------------

;************************************************************************************->
; RND is based on the SAM Coupé ROM v3.0 (Andrew J.A. Wright, 1989-90), source at github.com/simonowen/samrom
; Credit: Dr. Andy Wright (SAM Coupé ROM v3.0); in 2008 he allowed all his SAM Coupé ROMs to be freely redistributed.
; This RND implementation is 70 times faster than the original ZX Spectrum implementation, using only integer operations
; and without the calculator: the number is built by STK-STORE (the idea of leaving the calculator out of the conversion is from sn3j,
; thread "ZX original RND number generator, sped up", Spectrum Computing forum, t=8510)
;***************************************************************************************

; ALGORITHM LCG - Linear Congruential Generator
; X_(n+1)=(aX_n+c) mod m
; m - the "modulus" ; a - the "multiplier"; c - the "increment" are integer constants
; that specify the generator
; X0 is the "seed" or "start value"
; ZX81, ZX Spectrum uses m=2^16+1, a =75, c=0
; SAM uses X_(n+1) = (254 x (X_n + 1) mod 65537)-1 = (254 x X_n + 253) mod 65537
; m=65537 is a Fermat(4) prime 2^16+1
; 254 like 75 is a primitive root modulo 65537 ; c= 253
; Output: (X_n -1)/2^16   in [0,1[
;************************************************************************************
label_25F8:
	CALL	label_2530		; SYNTAX-Z
	JR	z, label_2625		; forward to S-RND-END if checking syntax.
label_25FD:
	LD B,0			; B = 0: the zero of the SBC, and of the last bytes of the number

	LD HL,($5C76)   	; HL = X_n  (current SEED from system variable)
	LD E,$FD		; E = 253 = c
	LD D,L			; DE = L * 256 + 253

	LD A,H			; A = H  (high byte of X_n, saved for 32-bit arithmetic)
	ADD HL,HL		; HL = 2 x X_n (mod 2^16)
	SBC A,B			; A = H - carry (B=0): A:HL now holds 2 x X_n as a 32-bit value
	EX DE,HL
	SBC HL,DE		; carry_out = borrow from low 16-bit subtraction

	CALL	RND_SUB		; A = A - carry_out, C = A, HL = HL - A - carry: since 2^16 = -1 (mod 65537),
				; subtracting A completes the mod 65537 reduction
	JR NC,IMRND1		; if no borrow, result is in [0, 65536], skip adjustment
	INC HL			; result was negative (HL wrapped), add 1: -1 = 65536 (mod 65537)

IMRND1: LD ($5C76),HL		; store X_(n+1) = (254 x X_n + 253) mod 65537 in SEED

; HL as a float, without the calculator: the leading 1 is shifted out and the exponent
; is counted down from $81; STK-STORE puts [exponent, 15 bits, 0, 0] on the stack = HL / 65536
	LD A,$81
RND_NORM:
	DEC A
	JR Z,RND_SH		; HL = 0: A = 0, the number is zero
	ADD HL,HL
	JR NC,RND_NORM		; until the leading 1 is out
RND_SH:	CALL	RND_SHR		; H:L = the 15 bits that follow it
	LD E,H
	LD D,L
	LD C,B			; C = B = 0
	CALL	label_2AB6		; STK-STORE: A, E, D, C, B
;; S-RND-END
label_2625:
	jr	label_2630		; forward to S-PI-END

; ---------------------------------------------------------------------------
; Two groups of instructions of RND, each in a free block of the ROM and called with CALL:
; the CALL takes 3 bytes and the group 4, so each saves one byte in S-RND (47 bytes).
; ---------------------------------------------------------------------------
; at $370E (the free bytes that the mul-by-2 literal left)
RND_SHR:	SRL	H			; H:L = the 15 bits that follow the leading 1, as the first two bytes of the mantissa
	RR	L
	RET

; at $3BC5 (the free bytes of the old COPY)
RND_SUB:	SBC	A,B			; A = A - 0 - carry_out (B = 0): the high byte of the 32-bit result
	LD	C,A
	SBC	HL,BC		; HL = HL - A - carry: 2^16 = -1 (mod 65537) folds the high byte back
	RET
