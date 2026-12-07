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
	DEFB	$89	;;series-09
	DEFB	$5E,$27,$0E
	DEFB	$61,$52,$8E
	DEFB	$A4,$50,$5E,$B1
	DEFB	$A7,$36,$07,$C9
	DEFB	$AA,$08,$88,$12
	DEFB	$EC,$2A,$AA,$AE,$79
	DEFB	$EE,$2A,$AA,$AB,$A5
	DEFB	$EF,$7F,$FF,$FF,$FC
	DEFB	$F0,$7F,$FF,$FF,$FE
	DEFB	$40,$B0,$00,$01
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

; ---- EXP_NEGT (11 bytes) and EXP_NZ (4 bytes, in the free bytes at $002B)
EXP_NEGT:
	jp	c,EXP_NZ
	sub	(hl)
	jp	nc,EXP_NZ
	neg
	ld	(hl),a
	ret
; at $002B:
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
	DEFB	$3A	;;truncate
	DEFB	$C3	;;st-mem-3
	DEFB	$38	;;end-calc
	call	label_2DD5
	jr	nc,EXP_RED_OK
	jr	nz,EXP_RED_ZERO
	rst	08h
	DEFB	$05
EXP_RED_ZERO:
	pop	af
	xor	a
	jp	label_350B
EXP_RED_OK:
	rst	28h
	DEFB	$E3	;;get-mem-3
	DEFB	$34,$F0,$31,$72,$17,$00	;;stk-data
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
