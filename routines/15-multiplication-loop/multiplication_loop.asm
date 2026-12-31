; ---------------------------------------------------------------------------
; Multiplication: a loop one byte at a time
; ZX Spectrum 48K ROM replacement routine -- excerpt of the ROM source
; Replaces: The 33-step loop of MULTIPLY
; Author: ruijtunes (github.com/ruijtunes)   License: CC BY-NC 4.0 (see licenses/CC-BY-NC-4.0.txt)
; The labels (label_XXXX) are those of the standard ROM disassembly; the routine
; assembles inside the ROM source (sjasmplus).
; ---------------------------------------------------------------------------

; THE LOOP OF THE MULTIPLICATION, ONE BYTE OF THE MULTIPLIER AT A TIME  (Chapter 16)
;   The registers are as for the old loop: HL, HL' = 0 (the high half of the product), DE, DE' = the multiplicand,
;   A, C, C', B' = the multiplier (the lowest byte in A), the carry is clear. The old loop shifted the four bytes of
;   the multiplier, which received the low half of the product, in every one of the 33 steps. Here only the byte
;   that is being used is shifted (MUL_PH, 8 steps), and the bit that the shift sends out is the next bit of the
;   multiplier. Of the low half of the product the rest of the routine only uses the highest byte, which is the one
;   that the last byte leaves in A and goes to B'; the other three are not needed. (32 bytes, as the old loop.)
MUL_LOOP:
	rra			; bit 0 of the lowest byte to the carry (the carry was clear)
	call	MUL_PH		; the lowest byte
	ld	a, c
	srl	a			; the next byte; its bit 0 to the carry
	call	MUL_PH
	exx
	ld	a, c			; C'
	exx
	srl	a
	call	MUL_PH
	exx
	ld	a, b			; B', the highest byte
	exx
	srl	a
	call	MUL_PH
	exx
	ld	b, a			; B' = the highest byte of the low half of the product
	exx
	jr	MUL_DONE		; (the byte that follows is free)
	DEFB	$FF


; MUL_PH: 8 steps of the multiplication with the byte of the multiplier that is in A (the carry is its bit 0).
; In every step: if the carry is set, the multiplicand is added to the product; the product is shifted right,
; and its lowest bit goes into A, which gives the carry of the next step. At the end A holds the 8 low bits.
; MUL_PH: the 8 steps of a byte of the multiplier, in four turns of two steps. A byte that is zero adds nothing: the accumulator is shifted right by 8 bits at once.
MUL_PH:
	adc	a, a			; A = the byte of the multiplier shifted right and the carry = its bit 0: 2A + carry = the byte, and Z if it is zero
	rra				; A and the carry as they were; Z is kept
	jr	nz, MUL_PHR
	ld	a, l			; a zero byte: the 40 bits H'L'HLA are shifted right by 8 (A = L, L = H, H = L', L' = H', H' = 0)
	ld	l, h
	push	af			; the new A (old L) waits on the stack
	exx
	ld	a, l
	ld	l, h
	ld	h, 0
	exx
	ld	h, a			; H = the old L'
	pop	af
	ret
MUL_PHR:
	ld	b, $04
MUL_PHL:
	jr	nc, MUL_PH1
	add	hl, de
	exx
	adc	hl, de
	exx
MUL_PH1:
	exx
	rr	h
	rr	l
	exx
	rr	h
	rr	l
	rra
	jr	nc, MUL_PH2
	add	hl, de
	exx
	adc	hl, de
	exx
MUL_PH2:
	exx
	rr	h
	rr	l
	exx
	rr	h
	rr	l
	rra
	djnz	MUL_PHL
	ret
