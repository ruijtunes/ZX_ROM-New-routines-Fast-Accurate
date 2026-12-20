; ---------------------------------------------------------------------------
; The new addition: ADD2
; ZX Spectrum 48K ROM replacement routine -- excerpt of the ROM source
; Replaces: the addition in FULL-ADDN (ADDITION is not called any more for two numbers)
; Author: ruijtunes (github.com/ruijtunes)   License: CC BY-NC 4.0 (see licenses/CC-BY-NC-4.0.txt)
; The routine assembles inside the ROM source (sjasmplus); the labels are those of the ROM source.
; The entry points of the 1982 ROM are kept.
; ---------------------------------------------------------------------------

; ---- ADD2: the sum in the registers
ADD2:	call	label_3293
	exx
	push	hl
	exx
	push	de
	push	ix
	push	hl
	ld	a,(de)
	and	a
	jp	z,ADD2_DONE		; y = 0: the sum is x
	ld	c,a			; C = the exponent of y
	ld	a,(hl)
	and	a
	jp	z,ADD2_Y		; x = 0: the sum is y
	sub	c			; A = the exponent of x - the exponent of y
	jr	nc,ADD2_ORD		; y has the smaller or the same exponent: HL is the larger
	ex	de,hl			; HL = y, the larger
	neg				; A = the difference of the exponents, positive
ADD2_ORD:
	cp	41
	jp	nc,ADD2_BIG
	ld	b,a
	push	de
	push	hl
	pop	ix
	ex	de,hl
	inc	hl
	ld	d,(hl)
	inc	hl
	ld	e,(hl)
	inc	hl
	ld	c,(hl)
	inc	hl
	ld	l,(hl)
	ld	h,c
	ld	a,d
	xor	(ix+1)
	and	$80
	push	af
	set	7,d
	ld	c,0
	xor	a
	ex	af,af'			; A' = 0: what is lost on the right, byte by byte
ADD2_SH8:
	ld	a,b
	sub	8
	jr	c,ADD2_SHB
	ld	b,a
	ex	af,af'
	or	c
	ex	af,af'
	ld	c,l
	ld	l,h
	ld	h,e
	ld	e,d
	ld	d,0
	jr	ADD2_SH8
ADD2_SHB:
	ex	af,af'
	cp	1
	sbc	a,a
	inc	a
	inc	b
	dec	b
	jp	z,ADD2_SHE
ADD2_SHL:
	srl	d
	rr	e
	rr	h
	rr	l
	rr	c
	adc	a,0
	djnz	ADD2_SHL
	jp	ADD2_SHE

; ---- ADD2_CARRY
ADD2_CARRY:
	rr	d
	rr	e
	rr	h
	rr	l
	rr	c
	inc	b
	jp	z,ADD2_OVF
	jp	ADD2_GLUE

; ---- ADD2_SUB
ADD2_SUB:
	xor	a
	sub	c
	ld	c,a
	ld	a,(ix+4)
	sbc	a,l
	ld	l,a
	ld	a,(ix+3)
	sbc	a,h
	ld	h,a
	ld	a,(ix+2)
	sbc	a,e
	ld	e,a
	ld	a,(ix+1)
	set	7,a
	sbc	a,d
	ld	d,a
	jp	ADD2_SUB2

; ---- ADD2_REDO
ADD2_REDO:
	pop	hl			; the smaller becomes the larger
	push	ix
	pop	de
	xor	a			; the exponents are equal: the difference is 0
	jp	ADD2_ORD

; ---- ADD2_ADD
ADD2_ADD:
	ld	a,(ix+4)
	add	a,l
	ld	l,a
	ld	a,(ix+3)
	adc	a,h
	ld	h,a
	ld	a,(ix+2)
	adc	a,e
	ld	e,a
	ld	a,(ix+1)
	set	7,a
	adc	a,d
	ld	d,a
	jp	nc,ADD2_GLUE
	jp	ADD2_CARRY

; ---- ADD2_SHE, ADD2_SHF, ADD2_SUB2
ADD2_SHE:
	and	a
	jr	z,ADD2_SHF
	set	0,c
ADD2_SHF:
	ld	b,(ix+0)
	pop	af
	jp	m,ADD2_SUB
	pop	af
	jp	ADD2_ADD
ADD2_SUB2:
	jp	c,ADD2_REDO
	pop	af
	ld	a,d
	or	e
	or	h
	or	l
	or	c
	jp	z,ADD2_ZERO
	jp	ADD2_GLUE

; ---- ADD2_GLUE
ADD2_GLUE:
	push	de
	exx
	pop	de
	exx
	ld	d,h
	ld	e,l
	pop	hl
	ld	a,(ix+1)
	inc	hl
	ld	(hl),a
	dec	hl
	pop	ix
	ld	(hl),b
	ld	a,c
	and	a
	jp	label_3155

; ---- ADD2_CANCEL
ADD2_CANCEL:
	exx
	xor 	a
ADD2_CANCEL2:
	ld	l, $00
	ld	d, a
	ld	e, l
	exx
	ld	de, $0000
	ret

; ---- ADD2_ZERO, ADD2_Y, ADD2_BIG, ADD2_DONE
ADD2_ZERO:
	ld	hl,$3D00
	jr	ADD2_BIG
ADD2_Y:
	ex	de,hl
ADD2_BIG:
	pop	de
	push	de
	ld	bc,5
	ldir
ADD2_DONE:
	pop	hl
	pop	ix
	pop	de
	exx
	pop	hl
	exx
	ret

; ---- ADD_INT_TAIL and ADD_INT_PUT: the sum of two short integers that is exactly -65536 (20 bytes)
ADD_INT_TAIL:
	jp	nz, label_303C		; overflow: the sum is made as a float
	sbc	a, a			; A = the sign byte of the sum, $00 or $FF
	ld	c, a
	cpl				; A = 0 only for a negative sum ...
	or	d				; ... whose two low bytes ...
	or	e				; ... are zero: that is -65536
	ld	a, c
	jr	nz, ADD_INT_PUT
	dec	hl			; back to the exponent byte
	ld	(hl), $91			; the exponent of 2^16
	inc	hl
	ld	a, $80			; the sign bit, in the first byte of the mantissa
ADD_INT_PUT:
	jp	label_3032		; ADD_STORE

; ---- ADD2_OVF
ADD2_OVF:
	jp	label_31AD
