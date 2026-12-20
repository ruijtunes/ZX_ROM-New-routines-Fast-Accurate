; ---------------------------------------------------------------------------
; Small changes of the calculator and of BEEP
; ZX Spectrum 48K ROM replacement routine -- excerpt of the ROM source
; Replaces: EXCHANGE, STR-&-NO, the semitone table of BEEP, the dispatch of the calculator and the end of the loop of the division
; Author: ruijtunes (github.com/ruijtunes)   Free to use
; The routine assembles inside the ROM source (sjasmplus); the labels are those of the ROM source.
; The entry points of the 1982 ROM are kept.
; ---------------------------------------------------------------------------
; The dispatch of the literals does not load BC (BREG and STKEND_hi) any more: that was 20 T-states for each literal.
; The routine of the comparisons takes the literal from A (RRCA: A is twice the literal there) instead of from B,
; and END_CALC gives B and C back once, at the end of the block, so that the machine code that calls the calculator finds B as it left it.

; ---- the comparisons: the literal is taken from A
label_353B:
	rrca
	sub 	$08
	bit	2, a
	jr	nz, label_3543

; ---- end-calc: the jump to END_CALC
label_369B:
	jp	END_CALC

; ---- END_CALC
END_CALC:
	pop	af
	exx
	ex	(sp), hl
	exx
	ld	bc, ($5C66)
	ret

; ---- EXCHANGE
label_343C:
	ld	b, $05
label_343E:
	ld	a, (de)
	ld	c, a
	ld	a, (hl)
	ld	(de), a
	ld	(hl), c
	inc	hl
	inc	de
	djnz	label_343E
	ret

; ---- STR-&-NO
label_352D:
	ex	de, hl
	call	label_34E9
	ex	de, hl
	ret	nc
	dec	de
	xor 	a
	ld	(de), a
	dec	de
	ld	(de), a
	inc	de
	inc	de

; ---- the semitone table of BEEP
label_046E:
	DEFB $89, $02, $D0, $12, $86
	DEFB $89, $0A, $97, $60, $74
	DEFB $89, $12, $D5, $17, $1D
	DEFB $89, $1B, $90, $41, $01
	DEFB $89, $24, $D0, $53, $C9
	DEFB $89, $2E, $9D, $36, $B0
	DEFB $89, $38, $FF, $49, $3E
	DEFB $89, $43, $FF, $6A, $72
	DEFB $89, $4F, $A7, $00, $55
	DEFB $89, $5C, $00, $00, $00
	DEFB $89, $69, $14, $F6, $23
	DEFB $89, $76, $F1, $10, $04

; ---- the offsets of the constants and SCONS_B
label_33F7:
	DEFB	$00, $03, $07, $09, $0E
SCONS_B:
	call	label_33C8
	exx
	pop	hl
	exx
	ret

; ---- DIVISION: the end of the loop. The jump goes to DIV-34TH: the 33rd and the 34th bits of the quotient are registered
label_31FA:
	inc	b
	jp	m, label_31D2
	push	af
	jr	z, label_31DB		;; DIV-34TH (in 1982 this JR went to DIV-START)

