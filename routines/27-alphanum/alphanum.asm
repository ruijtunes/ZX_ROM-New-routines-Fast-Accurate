; ---------------------------------------------------------------------------
; ALPHANUM: letters and digits
; ZX Spectrum 48K ROM replacement routine -- excerpt of the ROM source
; Replaces: the code of ALPHANUM ($2C88)
; Author: ruijtunes (github.com/ruijtunes)   License: CC BY-NC 4.0 (see licenses/CC-BY-NC-4.0.txt)
; The routine assembles inside the ROM source (sjasmplus); the labels are those of the ROM source.
; ---------------------------------------------------------------------------

; ALPHANUM: 5 bytes at $2C88, as before. ALPHA ($2C8D) follows it and is as in 1982.
label_2C88:
	cp	$3A			; ALPHANUM: below the colon it is a digit or a character below the digits: ALN3 decides
	jp	c, ALN3		; (the others fall into ALPHA, which is the next routine: 5 bytes in all)

; ALPHA (as in 1982), where the other characters fall:
label_2C8D:
	cp 	$41
	ccf
	ret	nc
	cp 	$5B
	ret	c
	cp 	$61
	ccf
	ret	nc
	cp 	$7B
	ret

; ALN3: 4 bytes, in the free block of $382F. For a character below $3A: carry set if it is a digit, reset if it is below $30.
ALN3:	cp	$30
	ccf
	ret
