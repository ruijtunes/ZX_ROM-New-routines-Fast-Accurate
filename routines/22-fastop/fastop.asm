; ---------------------------------------------------------------------------
; FASTOP: the operators and the functions of an expression without the entry of 1982
; ZX Spectrum 48K ROM replacement routine -- excerpt of the ROM source
; Replaces: RST 28, fp-calc-2 (the literal that reads the literal from BREG and dispatches it again) and end-calc, in S-STK-LST
; Author: ruijtunes (github.com/ruijtunes)   License: CC BY-NC 4.0 (see licenses/CC-BY-NC-4.0.txt)
; The routine assembles inside the ROM source (sjasmplus); the labels are those of the ROM source.
; The entry points of the 1982 ROM are kept.
; ---------------------------------------------------------------------------

; ---- the call in the scanner (S-STK-LST): the 9 bytes of the call of 1982 are 9 bytes again
	ld	a, e
	and 	$3F			; A = the literal of the operation


; now use the calculator to perform the single operation - operand is on
; the calculator stack.
; Note. although the calculator is performing a single operation most
; functions e.g. TAN are written using other functions and literals and
; these in turn are written using further strings of calculator literals so
; another level of magical recursion joins the juggling act for a while
; as the calculator too is calling itself.
; The 1982 ROM entered the calculator for this (RST 28, the literal fp-calc-2 with BREG = the literal, end-calc). FASTOP does
; the entry and goes to the dispatch of the literal directly (Chapter 18.6): the end-calc that follows the CALL is the literal
; that the dispatch reads when the operation returns, and the return address of the CALL is the one after it.

	call	FASTOP
label_2758:  
	DEFB    $38             ;;end-calc

; ---- FASTOP: the entry of the calculator for the single operation of an expression, without the 1982 entry and the dispatch of
; fp-calc-2 (the scanner calls it with A = the literal, and the CALL is followed by the literal end-calc). 10 bytes.
FASTOP:
	ld	b,a		; B = the literal, as the scanner left it for the 1982 entry: VAL and VAL$ tell themselves apart by it
	call	label_35BF	; STK-PNTRS: HL = STKEND-5, DE = STKEND
	exx
	ex	(sp),hl		; HL' = the address of the end-calc after the CALL; the stack keeps the HL' of the scanner
	push	hl		; as the calculator does after it has read a literal
	jp	label_3380	; FIRST-3D: the dispatch of the calculator, with A = the literal
