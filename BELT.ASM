; ===========================================================================
; BELT.ASM
; Original file date 1991-04-14, ROM range 015DF6-015E97 (REV01)
; Layout per The Sonic Code Book, Appendix A (Module Map).
; ===========================================================================

; ---- begin _incObj/68 Conveyor Belt.asm
; ---------------------------------------------------------------------------
; Object 68 - conveyor belts (SBZ)
; ---------------------------------------------------------------------------

belt:	; disasm: Conveyor
		moveq	#0,d0
		move.b	r_no0(a0),d0
		move.w	Conv_Index(pc,d0.w),d1
		jmp	Conv_Index(pc,d1.w)
; ===========================================================================
Conv_Index:	dc.w Conv_Main-Conv_Index
		dc.w Conv_Action-Conv_Index

conv_speed = objoff_36
conv_width = objoff_38
; ===========================================================================

Conv_Main:	; Routine 0
		addq.b	#2,r_no0(a0)
		move.b	#128,conv_width(a0) ; set width to 128 pixels
		move.b	userflag(a0),d1 ; get object type
		andi.b	#$F,d1		; read only the 2nd digit
		beq.s	.typeis0	; if zero, branch
		move.b	#56,conv_width(a0) ; set width to 56 pixels

.typeis0:
		move.b	userflag(a0),d1 ; get object type
		andi.b	#$F0,d1		; read only the 1st digit
		ext.w	d1
		asr.w	#4,d1
		move.w	d1,conv_speed(a0) ; set belt speed

Conv_Action:	; Routine 2
		bsr.s	.movesonic
		out_of_range.s	.delete
		rts

.delete:
		jmp	(frameout).l
; ===========================================================================

.movesonic:
		moveq	#0,d2
		move.b	conv_width(a0),d2
		move.w	d2,d3
		add.w	d3,d3
		lea	(v_player).w,a1
		move.w	xposi(a1),d0
		sub.w	xposi(a0),d0
		add.w	d2,d0
		cmp.w	d3,d0
		bhs.s	.notonconveyor
		move.w	yposi(a1),d1
		sub.w	yposi(a0),d1
		addi.w	#$30,d1
		cmpi.w	#$30,d1
		bhs.s	.notonconveyor
		btst	#1,cddat(a1)
		bne.s	.notonconveyor
		move.w	conv_speed(a0),d0
		add.w	d0,xposi(a1)

.notonconveyor:
		rts

; ---- end _incObj/68 Conveyor Belt.asm
