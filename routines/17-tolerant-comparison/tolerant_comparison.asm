; ---------------------------------------------------------------------------
; Tolerant comparison of numbers
; ZX Spectrum 48K ROM replacement routine -- excerpt of the ROM source
; Replaces: the CALL SUBTRACT of the numeric comparisons
; Author: ruijtunes (github.com/ruijtunes)   License: CC BY-NC 4.0 (see licenses/CC-BY-NC-4.0.txt)
; The routine assembles inside the ROM source (sjasmplus); the labels are those of the ROM source.
; The entry points of the 1982 ROM are kept.
; ---------------------------------------------------------------------------

; ---- the call in the comparison (it was CALL SUBTRACT)
	rrca
	push	af
	call	FUZZ_SUB
	jr	label_358C

; ---- FUZZ_SUB, FUZZ_1
FUZZ_SUB:
	ld	a, (de)
	cp	(hl)
	jr	nc, FUZZ_1
	ld	a, (hl)
FUZZ_1:
	push	af
	call	label_300F
	pop	bc
	ld	a, (hl)
	and 	a
	ret	z
	ld	a, b
	cp	$9F
	jp	FUZZ_2

; ---- FUZZ_2
FUZZ_2:
	ret	nc
	sub	(hl)
	ret	c
	cp	30
	jp	FUZZ_3

; ---- FUZZ_3
FUZZ_3:
	ret	c
	and 	a
	jp	label_350B
