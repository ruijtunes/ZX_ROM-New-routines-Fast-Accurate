; ---------------------------------------------------------------------------
; SIN, COS, TAN, ATN: Horner generator, in Z80, and minimum-error polynomials
; ZX Spectrum 48K ROM replacement routine -- excerpt of the ROM source
; Replaces: series-xx, the polynomial of SIN, COS and ATN, TAN, ASN and ACS
; Author: ruijtunes (github.com/ruijtunes)   License: CC BY-NC 4.0 (see licenses/CC-BY-NC-4.0.txt)
; The routine assembles inside the ROM source (sjasmplus); the labels are those of the ROM source.
; The entry points of the 1982 ROM are kept.
; ---------------------------------------------------------------------------

; ---- the series generator: the first constant and the copy of w go through the calculator, the loop of the turns does not
label_3449:
	ld	b, a
	call	label_335E
	DEFB	$C0,$02,$38		;;st-mem-0, delete, end-calc
	call	label_33C6
SER_LOOP:
	ld	hl, ($5C68)
	call	label_33C0
	call	SER_PAIR
	call	label_30CA		;; multiply, called directly
	jp	SER_B

; ---- SER_B: the second half of a turn
SER_B:
	call	label_33C6
	call	SER_PAIR
	call	label_3014		;; addition, called directly
	push	hl
	ld	hl, $5C67
	dec	(hl)
	pop	hl
	jp	nz, SER_LOOP
	ret

; ---- SER_PAIR: HL = DE-10 (x) and DE = DE-5 (y), as the dispatch of a binary literal leaves them
SER_PAIR:
	ex	de, hl
	ld	bc, $FFFB
	add	hl, bc
	ld	d, h
	ld	e, l
	add	hl, bc
	ret

; ---- RED: the reduction to the nearest quarter turn
RED:
	call	label_35BF
	ld	a,(hl)
	ld	($5C97),a
	rst	28h
	DEFB	$31
	DEFB	$34,$B0,$22,$F9,$83		; dup, 2/pi in 24 bits (only k depends on it)
	DEFB	$04,$A2,$0F,$27,$C2		; multiply, stk-half, addition, int, st-mem-2: k
	DEFB	$34,$71,$49,$0F			; HI = pi/2 in 16 bits
	DEFB	$04,$03,$E2			; multiply, subtract, get-mem-2
	DEFB	$34,$61,$5A,$A2			; MID = the next 16 bits of pi/2
	DEFB	$04,$03,$E2			; multiply, subtract, get-mem-2: k*MID is exact too
	DEFB	$34,$8F,$05,$A3,$09		; LO = pi/2 - HI - MID = 6.0771e-11, in 24 bits
	DEFB	$04,$03,$38			; multiply, subtract: r ; end-calc
	ld	a,($5C9C)
	and	a
	ld	a,($5C9E)
	ret	z
	rst	08h
	DEFB	$09

; ---- COS, SIN and the series of the polynomial
COSB:	call	RED
	inc	a
	jr	QB
SINB:	call	RED
QB:	and	3
	push	af
	bit	0,a
	jr	nz,ODDQ
	call	SER_S
	jr	DONEQ
ODDQ:	call	SER_C
DONEQ:	pop	af
	bit	1,a
	ret	z
	rst	28h
	DEFB	$1B,$38
	ret
SER_S:	call	label_35BF
	ld	a,($5C97)
	sub	(hl)
	jr	c,SER_S1
	cp	32
	jr	nc,SER_Z
SER_S1:	rst	28h
	DEFB	$31,$31,$04,$84
	DEFB	$5E,$36,$5B
	DEFB	$A4,$D0,$07,$73
	DEFB	$EA,$08,$88,$83,$AF
	DEFB	$EE,$AA,$AA,$AA,$A5
	DEFB	$71,$00,$00
	DEFB	$04,$38
	ret
SER_Z:	rst	28h
	DEFB	$02,$A0,$38
	ret
SER_C:	rst	28h
	DEFB	$31,$04,$85
	DEFB	$5B,$91,$E2
	DEFB	$61,$50,$07
	DEFB	$A7,$B6,$0B,$59
	DEFB	$EC,$2A,$AA,$AA,$9A
	DEFB	$70,$80,$00
	DEFB	$71,$00,$00
	DEFB	$38
	ret

; ---- TAN
TANB:	call	RED
	push	af
	rst	28h
	DEFB	$31,$38
	call	SER_C
	rst	28h
	DEFB	$01,$38
	call	SER_S
	pop	af
	bit	0,a
	jr	nz,TAN_O
	rst	28h
	DEFB	$01,$05,$38
	ret
TAN_O:	rst	28h
	DEFB	$05,$1B,$38
	ret

; ---- ATN and the quarter-turn cases
label_37AA:	jp	COSB
ATN_C3:
	DEFB	$A1,$1B,$01,$05,$A3,$01
	DEFB	$33
	DEFB	(ATN_COM-$) & $FF
label_37B5:	jp	SINB
ATN_C2:
	DEFB	$31,$A1,$03,$01,$A1,$0F,$05
	DEFB	$A3,$A2,$04,$01
	DEFB	$33
	DEFB	(ATN_COM-$) & $FF
TEST5F:
	push	hl
	ld	hl,($5C65)
	ld	bc,$0055
	add	hl,bc
	jp	c,label_1F15
	sbc	hl,sp
	jp	nc,label_1F15
	pop	hl
	ld	c,5
	ret
label_37DA:	jp	TANB
RET_ONLY:
        RET
label_37E2:
	RST	28H
	DEFB	$31,$29,$01,$2A
	DEFB	$31,$34,$EF,$54,$13,$CC,$D0,$03,$36,$00
	DEFB	(ATN_C1-$) & $FF
	DEFB	$31,$34,$F2,$1A,$82,$79,$9A,$03,$37,$00
	DEFB	(ATN_C3-$) & $FF
	DEFB	$33
	DEFB	(ATN_C2-$) & $FF
ATN_C1:
	DEFB	$A0,$01
ATN_COM:
	DEFB	$31,$31,$04,$86
	DEFB	$6C,$41,$19
	DEFB	$6D,$AD,$42
	DEFB	$AD,$62,$1F,$9F
	DEFB	$AE,$92,$3E,$7E
	DEFB	$AE,$4C,$CC,$81
	DEFB	$EF,$AA,$AA,$AA,$44
	DEFB	$31,$00
	DEFB	$04,$0F
	DEFB	$01,$36,$00
	DEFB	(ATN_NEG-$) & $FF
	DEFB	$38
	ret
ATN_NEG:
	DEFB	$1B,$38
	ret
