; ===========================================================================
; ETC.ASM
; Original file date 1991-05-10, ROM range 0029A0-002DD1 (REV01)
; Layout per The Sonic Code Book, Appendix A (Module Map).
; ===========================================================================


; ---------------------------------------------------------------------------
; Subroutine to wait for VBlank routines to complete
; ---------------------------------------------------------------------------

; ||||||||||||||| S U B R O U T I N E |||||||||||||||||||||||||||||||||||||||


; DelayProgram:
sync:	; disasm: WaitForVBla
		enable_ints		; enable interrupts so vertical interrupts can occur

.wait:
		tst.b	(int_flg).w ; has VBlank routine finished?
		bne.s	.wait		; if not, loop until it has
		rts			; resume normal operation
; End of function WaitForVBla
; ===========================================================================

; ---- begin _incObj/sub RandomNumber.asm
; ---------------------------------------------------------------------------
; Subroutine to generate a pseudo-random number in d0
; ---------------------------------------------------------------------------

; ||||||||||||||| S U B R O U T I N E |||||||||||||||||||||||||||||||||||||||


random:	; disasm: RandomNumber
		move.l	(ranum).w,d1
		bne.s	.scramble	; if d1 is not 0, branch
		move.l	#$2A6D365A,d1	; if d1 is 0, use seed number

.scramble:
		move.l	d1,d0
		asl.l	#2,d1
		add.l	d0,d1
		asl.l	#3,d1
		add.l	d0,d1
		move.w	d1,d0
		swap	d1
		add.w	d1,d0
		move.w	d0,d1
		swap	d1
		move.l	d1,(ranum).w
		rts

; ---- end _incObj/sub RandomNumber.asm
; ---- begin _incObj/sub CalcSine.asm
; ---------------------------------------------------------------------------
; Subroutine calculate a sine

; input:
;	d0 = angle

; output:
;	d0 = sine
;	d1 = cosine
; ---------------------------------------------------------------------------

; ||||||||||||||| S U B R O U T I N E |||||||||||||||||||||||||||||||||||||||


sinset:	; disasm: CalcSine
		andi.w	#$FF,d0
		add.w	d0,d0
		addi.w	#$80,d0
		move.w	Sine_Data(pc,d0.w),d1
		subi.w	#$80,d0
		move.w	Sine_Data(pc,d0.w),d0
		rts
; End of function CalcSine

; ===========================================================================

Sine_Data:	binclude	"misc/sinewave.bin"	; values for a 360° sine wave

; ===========================================================================

; ---- end _incObj/sub CalcSine.asm
	if Revision=0
; ---- begin _incObj/sub CalcSqrt.asm
; ---------------------------------------------------------------------------
; Subroutine calculate a square root (only available in REV00 and unused)

; input:
;	d0 = number

; output:
;	d0 = square root of number
; ---------------------------------------------------------------------------

; ||||||||||||||| S U B R O U T I N E |||||||||||||||||||||||||||||||||||||||


CalcSqrt:
		movem.l	d1-d2,-(sp)
		move.w	d0,d1
		swap	d1
		moveq	#0,d0
		move.w	d0,d1
		moveq	#7,d2

loc_2C80:
		rol.l	#2,d1
		add.w	d0,d0
		addq.w	#1,d0
		sub.w	d0,d1
		bcc.s	loc_2C9A
		add.w	d0,d1
		subq.w	#1,d0
		dbf	d2,loc_2C80
		lsr.w	#1,d0
		movem.l	(sp)+,d1-d2
		rts
; ===========================================================================

loc_2C9A:
		addq.w	#1,d0
		dbf	d2,loc_2C80
		lsr.w	#1,d0
		movem.l	(sp)+,d1-d2
		rts
; End of function CalcSqrt

; ---- end _incObj/sub CalcSqrt.asm
	endif
; ---- begin _incObj/sub CalcAngle.asm
; ---------------------------------------------------------------------------
; Subroutine calculate an angle

; input:
;	d1 = x-axis distance
;	d2 = y-axis distance

; output:
;	d0 = angle
; ---------------------------------------------------------------------------

; ||||||||||||||| S U B R O U T I N E |||||||||||||||||||||||||||||||||||||||


; [ETC.ASM:321] Ｘ，Ｙ共に０か？
;     "Are X and Y both 0?"
;     (annotates: or.w d3,d4 in atan (= CalcAngle))
atan:	; disasm: CalcAngle
		movem.l	d3-d4,-(sp)
		moveq	#0,d3
		moveq	#0,d4
		move.w	d1,d3
		move.w	d2,d4
		or.w	d3,d4
		beq.s	loc_2D04
		move.w	d2,d4
		tst.w	d3
		bpl.w	loc_2CC2
		neg.w	d3

loc_2CC2:
		tst.w	d4
		bpl.w	loc_2CCA
		neg.w	d4

loc_2CCA:
		cmp.w	d3,d4
		bhs.w	loc_2CDC
		lsl.l	#8,d4
		divu.w	d3,d4
		moveq	#0,d0
		move.b	Angle_Data(pc,d4.w),d0
		bra.s	loc_2CE6
; ===========================================================================

loc_2CDC:
		lsl.l	#8,d3
		divu.w	d4,d3
		moveq	#$40,d0
		sub.b	Angle_Data(pc,d3.w),d0

loc_2CE6:
		tst.w	d1
		bpl.w	loc_2CF2
		neg.w	d0
		addi.w	#$80,d0

loc_2CF2:
		tst.w	d2
		bpl.w	loc_2CFE
		neg.w	d0
		addi.w	#$100,d0

loc_2CFE:
		movem.l	(sp)+,d3-d4
		rts
; ===========================================================================

loc_2D04:
		move.w	#$40,d0
		movem.l	(sp)+,d3-d4
		rts
; End of function CalcAngle

; ===========================================================================

Angle_Data:	binclude	"misc/angles.bin"

; ===========================================================================

; ---- end _incObj/sub CalcAngle.asm
