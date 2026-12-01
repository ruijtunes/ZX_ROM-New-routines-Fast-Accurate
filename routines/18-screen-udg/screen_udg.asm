; ---------------------------------------------------------------------------
; SCREEN$ recognises the UDGs
; ZX Spectrum 48K ROM replacement routine -- excerpt of the ROM source
; Replaces: the end of the search of SCREEN$ (S-SCRN$-S)
; Author: ruijtunes (github.com/ruijtunes)   License: CC BY-NC 4.0 (see LICENSE)
; The routine assembles inside the ROM source (sjasmplus); the labels are those of the ROM source.
; The entry points of the 1982 ROM are kept.
; ---------------------------------------------------------------------------

; ---- the changed lines of the search (the jump to SCRN_UDG)
	djnz	label_254F
	dec	c
	jp	z, SCRN_UDG
	ld	c, b

; ---- SCRN_UDG
SCRN_UDG:
	ld	hl, ($5C7B)
	jp	SCRN_UDG2

; ---- SCRN_UDG2
SCRN_UDG2:
	ld	bc, $1526
	jp	label_254F
