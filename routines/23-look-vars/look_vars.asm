; ---------------------------------------------------------------------------
; LOOK-VARS: the numbers with a name of one letter are skipped without NEXT-ONE
; ZX Spectrum 48K ROM replacement routine -- excerpt of the ROM source
; Replaces: the CALL of NEXT-ONE ($19B8) in V-NEXT of LOOK-VARS ($292B)
; Author: ruijtunes (github.com/ruijtunes)   License: CC BY-NC 4.0 (see licenses/CC-BY-NC-4.0.txt)
; The routine assembles inside the ROM source (sjasmplus); the labels are those of the ROM source.
; The entry points of the 1982 ROM are kept.
; ---------------------------------------------------------------------------

; V-NEXT in LOOK-VARS ($292A): the only change is the address of the call.
label_292A:
	push	bc
	call	VNO_FAST		; it was CALL label_19B8 (NEXT-ONE)
	ex	de, hl			; DE = the next record
	pop	bc
	jr	label_2900		; V-EACH

; ---- VNO_FAST: the entry of NEXT-ONE for LOOK-VARS (14 bytes, in the free block $3704 to $3712).
; A variable with a number and a name of one letter (011xxxxx) has always 6 bytes (the name and the 5 of the value),
; so it is skipped here, with the return that LOOK-VARS expects (DE = the next record).
; The other records go to NEXT-ONE, as before; the jump is a tail call: the return is to LOOK-VARS.
; LOOK-VARS only wants DE and swaps it with HL, so HL and BC need not be the ones that NEXT-ONE leaves.
VNO_FAST:
	ld	a, (hl)
	and	$E0
	cp	$60
	jp	nz, label_19B8
	ld	de, $0006
	add	hl, de
	ex	de, hl
	ret
	DS	$3713-$,$FF		; free: 1 byte
