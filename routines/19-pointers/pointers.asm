; ---------------------------------------------------------------------------
; POINTERS: the adjustment of the system pointers
; ZX Spectrum 48K ROM replacement routine -- excerpt of the ROM source
; Replaces: POINTERS (called by MAKE-ROOM and RECLAIM)
; Author: ruijtunes (github.com/ruijtunes)   License: CC BY-NC 4.0 (see licenses/CC-BY-NC-4.0.txt)
; The routine assembles inside the ROM source (sjasmplus); the labels are those of the ROM source.
; The entry points of the 1982 ROM are kept.
; ---------------------------------------------------------------------------

; ---- POINTERS
label_1664:
	push	af
	ex	de, hl
	ld	hl, ($5C65)
	push	hl
	ld	hl, $5C4B
label_166B:
	ld	a, e
	sub	(hl)
	inc	hl
	ld	a, d
	sbc	a, (hl)
	jr	nc, label_167F
	dec	hl
	ld	a, (hl)
	add	a, c
	ld	(hl), a
	inc	hl
	ld	a, (hl)
	adc	a, b
	ld	(hl), a
label_167F:
	inc	hl
	ld	a, l
	cp	$67
	jr	nz, label_166B
	pop	hl
	pop	af
	and	a
	sbc	hl, de
	ld	b, h
	ld	c, l
	inc	bc
	add	hl, de
	ex	de, hl
	ret
