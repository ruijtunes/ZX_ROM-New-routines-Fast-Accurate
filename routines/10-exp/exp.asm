; ---------------------------------------------------------------------------
; EXP: an accurate reduction and a polynomial loop
; ZX Spectrum 48K ROM replacement routine -- excerpt of the ROM source
; Replaces: EXP
; Author: ruijtunes (github.com/ruijtunes)   License: CC BY-NC 4.0 (see licenses/CC-BY-NC-4.0.txt)
; The routine assembles inside the ROM source (sjasmplus); the labels are those of the ROM source.
; The entry points of the 1982 ROM are kept.
; ---------------------------------------------------------------------------

; ---- the EXP literal
label_36C4:
	call	EXP_REDUCE
	rst     28h
	DEFB	$E0	;;get-mem-0
	DEFB	$87	;;series-07: 8 constants, 7 turns; r is between -ln 2/2 and ln 2/2
	DEFB	$24,$50		; a6
	DEFB	$67,$36,$C9		; a5
	DEFB	$6A,$08,$89		; a4
	DEFB	$EC,$2A,$AA,$44,$A3	; a3
	DEFB	$EE,$2A,$AA,$AA,$2D	; a2
	DEFB	$F0,$00,$00,$00,$1E	; a1
	DEFB	$F1,$00,$00,$00,$00	; a0 = 1
	DEFB	$40,$B0,$00,$01	; 1, as a small integer
	DEFB    $E3	;;get-mem-3
	DEFB    $38	;;end-calc
        call    label_2DD5
        jp      nz,EXP_NEGT
        jr      c,label_3703
        add     a,(hl)
        jr      nc,label_370C
label_3703:
	rst	08h
	DEFB    $05
label_370C:
	ld	(hl), a
	ret

; ---- EXP_NEGT and EXP_NZ
EXP_NEGT:
	jr	c,EXP_NZ
	sub	(hl)
	jr	nc,EXP_NZ
	neg
	ld	(hl),a
	ret
EXP_NZ:	xor	a
	jp	label_350B
ASN_REST:
	RST	28H
	DEFB	$0F	;;addition
	DEFB	$05	;;division
	DEFB	$24	;;atn
	DEFB	$3C	;;mul-by-2
	DEFB	$38	;;end-calc
	RET

; ---- EXP_REDUCE
EXP_REDUCE:
	rst	28h
	DEFB	$31	;;duplicate
	DEFB	$34,$F1,$38,$AA,$3B,$29	;;stk-data
	DEFB	$04	;;multiply
	DEFB	$A2	;;stk-half
	DEFB	$0F	;;addition
	DEFB	$27	;;int          n = INT(x/ln 2 + 1/2): rounded to the nearest
	DEFB	$C3	;;st-mem-3
	DEFB	$38	;;end-calc
	call	label_2DD5
	jr	nc,EXP_RED_OK
	jr	nz,EXP_RED_ZERO
	rst	08h
	DEFB	$05
EXP_RED_ZERO:
	pop	af
	jp	EXP_NZ
EXP_RED_OK:
	rst	28h
	DEFB	$E3	;;get-mem-3
	DEFB	$34,$B0,$31,$72,$17	;;stk-data LN2_HI (24 bits: 3 mantissa bytes)
	DEFB	$04	;;multiply
	DEFB	$03	;;subtract
	DEFB	$E3	;;get-mem-3
	DEFB	$34,$D8,$77,$D1,$CF,$78	;;stk-data
	DEFB	$04	;;multiply
	DEFB	$03	;;subtract
	DEFB	$C0	;;st-mem-0
	DEFB	$02	;;delete
	DEFB	$38	;;end-calc
	ret
