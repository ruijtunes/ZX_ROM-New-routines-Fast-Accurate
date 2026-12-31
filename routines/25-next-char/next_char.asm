; ---------------------------------------------------------------------------
; NEXT-CHAR: the reading of the program
; ZX Spectrum 48K ROM replacement routine -- excerpt of the ROM source
; Replaces: the CALL of CH-ADD+1 at $0020 (RST 20). GET-CHAR ($0018), TEST-CHAR ($001C), CH-ADD+1 ($0074) and SKIP-OVER ($007D) are as in 1982.
; Author: ruijtunes (github.com/ruijtunes)   License: CC BY-NC 4.0 (see licenses/CC-BY-NC-4.0.txt)
; The routine assembles inside the ROM source (sjasmplus); the labels are those of the ROM source.
; ---------------------------------------------------------------------------

; RST 20: three bytes, a JP in place of the CALL of CH-ADD+1; the JR that followed it stays where it was
label_0020:
	jp	NCF		; NEXT-CHAR: the same as CALL CH-ADD+1 and the test, but a normal character is decided in NCF
	jr	label_001C ; TEST_CHAR (not reached from NEXT-CHAR; the two bytes stay where they were)

; NCF: NEXT-CHAR (RST 20) with the test for a normal character inline (GET-CHAR is as in 1982).
; 17 bytes, in the spare area. Almost every character that the interpreter reads is a letter, a digit or a sign (code $21 or more):
; that is decided here at once, without the CALL to SKIP-OVER ($007D) that the routine of 1982 made for every character.
; The spaces, the control codes (the colours, with their parameter, and the five bytes of a number after $0E) and ENTER go
; through SKIP-OVER as before, so the results (A, HL, the flags and CH-ADD) are the same.
NCF:	ld	hl, ($5C5D)
NCL:	inc	hl
	ld	($5C5D), hl
	ld	a, (hl)
	cp	$21
	ret	nc
	call	label_007D
	ret	nc				; carry set: HL is already CH-ADD (SKIP-OVER leaves it so), no need to load it again
	jr	NCL
