; ---------------------------------------------------------------------------
; NEXT: one script of the calculator instead of two
; ZX Spectrum 48K ROM replacement routine -- excerpt of the ROM source
; Replaces: the addition of the step of NEXT and the CALL of NEXT-LOOP that followed it ($1DAB to $1DD9)
; Author: ruijtunes (github.com/ruijtunes)   License: CC BY-NC 4.0 (see licenses/CC-BY-NC-4.0.txt)
; The routine assembles inside the ROM source (sjasmplus); the labels are those of the ROM source.
; The entry points of the 1982 ROM are kept: NEXT $1DAB, REPORT-1 $1DD8, NEXT-LOOP $1DDA (FOR calls it).
; ---------------------------------------------------------------------------

;; NEXT
label_1DAB:
	bit	1, (iy + $37)
	jp	nz, label_1C2E

	; now test if found variable is a simple variable uninitialised by a FOR.

	ld	hl, ($5C4D)
	bit	7, (hl)
	jr	z, label_1DD8

	inc	hl
	ld	($5C68), hl

	push	hl			; the address of the value, kept on the stack: it saves the LD HL,($5C68) that the old code had after the loop test
	call	NEXT_ADD		; v := v+s and the test of NEXT-LOOP, in ONE script of the calculator
	pop	hl			; (POP does not touch the carry)
	ret	c			; return if no more iterations possible.

	ld	de, $000F
	add	hl, de
	ld	e, (hl)
	inc	hl
	ld	d, (hl)
	inc	hl
	ld	h, (hl)
	ex	de, hl
	jp	label_1E73

; ---

; NEXT_ADD: the addition of the step and the test of the limit in ONE script of the calculator.
; The 1982 NEXT ran two: one to add the step (get-mem-0, get-mem-2, addition, st-mem-0, delete) and, with a CALL, NEXT-LOOP, which
; fetched the limit and the new value again.  Here the limit, the value and the step are fetched once, the sum is stored, and
; the script goes on INSIDE NEXT-LOOP, at its get-mem-2, with l and v+s on the stack, as NEXT-LOOP would have them.  NEXT-LOOP ends in
; AND A / RET or SCF / RET, which return to the CALL of NEXT, exactly as before.  The results are the same, for floating point too.
; The whole NEXT (this routine and REPORT-1 included) takes the 47 bytes of the 1982 one, from $1DAB to $1DD9, and REPORT-1 is at $1DD8, where it was.
NEXT_ADD:
	rst	28h
	DEFB	$E1			;;get-mem-1		l.
	DEFB	$E0			;;get-mem-0		l,v.
	DEFB	$E2			;;get-mem-2		l,v,s.
	DEFB	$0F			;;addition		l,v+s.
	DEFB	$C0			;;st-mem-0		l,v+s.
	DEFB	$33			;;jump			to NEXT_LOOP_S2.
	DEFB	NEXT_LOOP_S2 - $


	ASSERT $ == $1DD8
;; REPORT-1  (at $1DD8, as in 1982: NEXT_ADD is in front of it)
label_1DD8:
	rst	08h
	DEFB	$00			; Error Report: NEXT without FOR

	ASSERT $ == $1DDA		; NEXT-LOOP stays where it was (FOR calls it)

; -----------------
; Perform NEXT loop
; -----------------
; This routine is called from the FOR command to test for an initial
; iteration and from the NEXT command to test for all subsequent iterations.
; the system variable MEM addresses the variable's contents which, in the
; latter case, have had the step, possibly negative, added to the value.

;; NEXT-LOOP

label_1DDA:
	rst	28h
	
	DEFB    $E1             ;;get-mem-1        l.
        DEFB    $E0             ;;get-mem-0        l,v.
NEXT_LOOP_S2:
        DEFB    $E2             ;;get-mem-2        l,v,s.
        DEFB    $36             ;;less-0           l,v,(1/0) negative step ?
        DEFB    $00             ;;jump-true        l,v.(1/0)

        DEFB    $02             ;;to L1DE2, NEXT-1 if step negative

        DEFB    $01             ;;exchange         v,l.

;; NEXT-1
label_1DE2:
	DEFB    $03             ;;subtract         l-v OR v-l.
        DEFB    $37             ;;greater-0        (1/0)
        DEFB    $00             ;;jump-true        .

        DEFB    $04             ;;to L1DE9, NEXT-2 if no more iterations.

        DEFB    $38             ;;end-calc         .

        and     a               ; clear carry flag signalling another loop.
        ret                     ; return

; ---

;; NEXT-2
label_1DE9:  DEFB    $38             ;;end-calc         .

        SCF                     ; set carry flag signalling looping exhausted.
	ret
