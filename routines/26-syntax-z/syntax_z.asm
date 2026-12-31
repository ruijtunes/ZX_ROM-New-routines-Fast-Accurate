; ---------------------------------------------------------------------------
; SYNTAX-Z: the test of the syntax in line
; ZX Spectrum 48K ROM replacement routine -- excerpt of the ROM source
; Replaces: the CALL of SYNTAX-Z ($2530) in S-DECIMAL ($268D), S-STK-LST ($274C) and V-RUN/SYN ($28EF)
; Author: ruijtunes (github.com/ruijtunes)   License: CC BY-NC 4.0 (see licenses/CC-BY-NC-4.0.txt)
; The routine assembles inside the ROM source (sjasmplus); the labels are those of the ROM source.
; ---------------------------------------------------------------------------

; The routine SYNTAX-Z (label_2530) is as in 1982: BIT 7,(IY+$01) / RET. In three places the BIT is written in line.

; ---- S-DECIMAL: every number of the program
label_268D:

	bit	7, (iy + $01)	; SYNTAX-Z inline: S-DECIMAL is entered for every number of the program (the routine costs 47 T-states, this 20)
	jr	nz, label_26B5

; this route is taken when checking syntax.

	call	label_2C9B

	rst	18h
	ld	bc, $0006
	call	label_1655
	inc	hl
	ld	(hl), $0E
	inc	hl
	ex	de, hl
	push	de			; the destination
	call	label_35BF		; STK-PNTRS: HL = STKEND - 5, DE = STKEND (a byte less than LD HL,(STKEND) / LD C,5 / AND A / SBC HL,BC; the carry does not matter now)
	ld	($5C65), hl
	pop	de
	ld	c, $05
	ldir
	ex	de, hl
	dec	hl
	call	label_0077
	jr	label_26C3

; ---

; ---- S-STK-LST: every operator and every function
label_274C:
	push	de
	ld	a, e			; both branches begin with LD A,E: once, before the test (BIT does not change A)
	bit	7, (iy + $01)	; SYNTAX-Z inline: reached for every operator of every expression
	jr	z, label_275B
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

; ---- V-RUN/SYN: every variable (and, in the same routine, a JP Z that became a JR Z)
label_28EF:
	ld	b, c
	bit	7, (iy + $01)	; SYNTAX-Z inline: LOOK-VARS passes here for every variable of the program
	jr	nz, label_28FD
	ld	a, c
	and 	$E0
	set	7, a
	ld	c, a
	; ...
	jr	z, label_28EF
