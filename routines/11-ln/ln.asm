; ---------------------------------------------------------------------------
; LN: through atanh and a short polynomial
; ZX Spectrum 48K ROM replacement routine -- excerpt of the ROM source
; Replaces: LN
; Author: ruijtunes (github.com/ruijtunes)   License: CC BY-NC 4.0 (see licenses/CC-BY-NC-4.0.txt)
; The routine assembles inside the ROM source (sjasmplus); the labels are those of the ROM source.
; The entry points of the 1982 ROM are kept.
; ---------------------------------------------------------------------------

; ---- the LN literal
label_3713:
	RST     28H
        DEFB    $3D	;;re-stack
        DEFB    $31	;;duplicate
        DEFB    $37	;;greater-0
        DEFB    $00	;;jump-true
        DEFB    $04	;;to
        DEFB    $38	;;end-calc
label_371A:  RST     08H
        DEFB    $09
label_371C:
        DEFB    $38	;;end-calc
        LD      D,(HL)
        LD      (HL),$80
        PUSH    HL
        INC     HL
        LD      A,(HL)
        CP      $40
        JR      C,LN_LE
        JR      NZ,LN_GT
        INC     HL
        LD      A,(HL)
        INC     HL
        OR      (HL)
        INC     HL
        OR      (HL)
        JR      NZ,LN_GT
LN_LE:  POP     HL
        INC     (HL)
        DEC     D
        JR      LN_E
LN_GT:  POP     HL
LN_E:   LD      A,D
        CALL    label_2D28
        RST     28H
        DEFB    $34,$38,$00	;;stk-data
        DEFB    $03	;;subtract
        DEFB    $34,$F0,$31,$72,$17,$F8	;;stk-data
        DEFB    $04	;;multiply
        DEFB    $01	;;exchange
        DEFB    $31	;;duplicate
        DEFB    $A1	;;stk-one
        DEFB    $03	;;subtract
        DEFB    $01	;;exchange
        DEFB    $A1	;;stk-one
        DEFB    $0F	;;addition
        DEFB    $05	;;division
        DEFB    $31	;;duplicate
        DEFB    $31	;;duplicate
        DEFB    $04	;;multiply
        DEFB    $84	;;series-04
	DEFB	$6E,$77,$45
	DEFB	$AF,$11,$EF,$22
	DEFB	$AF,$4C,$CE,$19
	DEFB	$F0,$2A,$AA,$A9,$D5
	DEFB	$32,$00
        DEFB    $04	;;multiply
        DEFB    $0F	;;addition
        DEFB    $38	;;end-calc
        RET
