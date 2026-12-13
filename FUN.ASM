; ===========================================================================
; FUN.ASM
; Original file date 1991-03-14, ROM range 011BD0-011D0F (REV01)
; Layout per The Sonic Code Book, Appendix A (Module Map).
; ===========================================================================


; ---- begin _incObj/5D Fan.asm
; ---------------------------------------------------------------------------
; Object 5D - fans (SLZ)
; ---------------------------------------------------------------------------

fun:	; disasm: Fan
		moveq	#0,d0
		move.b	r_no0(a0),d0
		move.w	Fan_Index(pc,d0.w),d1
		jmp	Fan_Index(pc,d1.w)
; ===========================================================================
Fan_Index:	dc.w Fan_Main-Fan_Index
		dc.w Fan_Delay-Fan_Index

fan_time = objoff_30		; time between switching on/off
fan_switch = objoff_32		; on/off switch
; ===========================================================================

Fan_Main:	; Routine 0
		addq.b	#2,r_no0(a0)
		move.l	#funpat,patbase(a0)
		move.w	#make_art_tile(ArtTile_SLZ_Fan,2,0),sproffset(a0)
		ori.b	#4,actflg(a0)
		move.b	#$10,sprhsize(a0)
		move.b	#4,sprpri(a0)

Fan_Delay:	; Routine 2
		btst	#1,userflag(a0) ; is object type 02/03 (always on)?
		bne.s	.blow		; if yes, branch
		subq.w	#1,fan_time(a0)	; subtract 1 from time delay
		bpl.s	.blow		; if time remains, branch
		move.w	#120,fan_time(a0) ; set delay to 2 seconds
		bchg	#0,fan_switch(a0) ; switch fan on/off
		beq.s	.blow		; if fan is off, branch
		move.w	#180,fan_time(a0) ; set delay to 3 seconds

.blow:
		tst.b	fan_switch(a0)	; is fan switched on?
		bne.w	.chkdel		; if not, branch
		lea	(v_player).w,a1
		move.w	xposi(a1),d0
		sub.w	xposi(a0),d0
		btst	#0,cddat(a0)	; is fan facing right?
		bne.s	.chksonic	; if yes, branch
		neg.w	d0

.chksonic:
		addi.w	#$50,d0
	if CB_FanRange
		cmpi.w	#$A0,d0
	else
		cmpi.w	#$F0,d0		; is Sonic more than $A0 pixels from the fan?
	endif
		bhs.s	.animate	; if yes, branch
		move.w	yposi(a1),d1
	if CB_FanRange
		addi.w	#$10,d1
	else
		addi.w	#$60,d1
	endif
		sub.w	yposi(a0),d1
		bcs.s	.animate	; branch if Sonic is too low
	if CB_FanRange
		cmpi.w	#$20,d1
	else
		cmpi.w	#$70,d1
	endif
		bhs.s	.animate	; branch if Sonic is too high
		subi.w	#$50,d0		; is Sonic more than $50 pixels from the fan?
		bcc.s	.faraway	; if yes, branch
		not.w	d0
		add.w	d0,d0

.faraway:
		addi.w	#$60,d0
		btst	#0,cddat(a0)	; is fan facing right?
		bne.s	.right		; if yes, branch
		neg.w	d0

.right:
		neg.b	d0
		asr.w	#4,d0
		btst	#0,userflag(a0)
		beq.s	.movesonic
		neg.w	d0

.movesonic:
		add.w	d0,xposi(a1)	; push Sonic away from the fan

.animate:
		subq.b	#1,pattim(a0)
		bpl.s	.chkdel
		move.b	#0,pattim(a0)
		addq.b	#1,patcnt(a0)
		cmpi.b	#3,patcnt(a0)
		blo.s	.noreset
		move.b	#0,patcnt(a0) ; reset after 4 frames

.noreset:
		moveq	#0,d0
		btst	#0,userflag(a0)
		beq.s	.noflip
		moveq	#2,d0

.noflip:
		add.b	patcnt(a0),d0
		move.b	d0,patno(a0)

.chkdel:
		bsr.w	actionsub
		out_of_range.w	frameout
		rts

; ---- end _incObj/5D Fan.asm
funpat:	include	"_maps/Fan.asm"	; disasm: Map_Fan
; ---- begin _incObj/5E Seesaw.asm
; ---------------------------------------------------------------------------
; Object 5E - seesaws (SLZ)
; ---------------------------------------------------------------------------

see_origX = objoff_30		; original x-axis position
see_origY = objoff_34		; original y-axis position
see_speed = objoff_38		; speed of collision
see_frame = objoff_3A		; 
see_parent = objoff_3C		; RAM address of parent object
