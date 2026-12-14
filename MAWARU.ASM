; ===========================================================================
; MAWARU.ASM
; Original file date 1991-04-07, ROM range 015802-015C49 (REV01)
; Layout per The Sonic Code Book, Appendix A (Module Map).
; ===========================================================================
; ---------------------------------------------------------------------------
; Translated developer comments from the original MAWARU.ASM
; (The Sonic Code Book, Appendices N/O). Line numbers are the original file's.
; Comments tied to a known label are placed inline above that label instead.
; ---------------------------------------------------------------------------
; [MAWARU.ASM:66 / 70] 左側 / *右側
;     "Left side” / “Right side"
;     (annotates: moveq #14,d1 / moveq #7,d1)


; End of function ObjHitWallLeft

; ===========================================================================

; ---- begin _incObj/66 Rotating Junction.asm
; ---------------------------------------------------------------------------
; Object 66 - rotating disc junction that grabs Sonic (SBZ)
; ---------------------------------------------------------------------------

mawaru:	; disasm: Junction
		moveq	#0,d0
		move.b	r_no0(a0),d0
		move.w	Jun_Index(pc,d0.w),d1
		jmp	Jun_Index(pc,d1.w)
; ===========================================================================
Jun_Index:	dc.w Jun_Main-Jun_Index
		dc.w Jun_Action-Jun_Index
		dc.w Jun_Display-Jun_Index
		dc.w Jun_Release-Jun_Index

jun_frame = objoff_34		; current frame
jun_reverse = objoff_36		; flag set when switch is pressed
jun_switch = objoff_38		; which switch will reverse the disc
; ===========================================================================

Jun_Main:	; Routine 0
		addq.b	#2,r_no0(a0)
	if CB_JunctionCenter
		moveq	#2,d1			; rim first, then the optional center
	else
		move.w	#1,d1
	endif
		movea.l	a0,a1
		bra.s	.makeitem
; ===========================================================================

.repeat:
		bsr.w	actwkchk
	if CB_JunctionCenter
		bne.s	.ready			; no free slot, keep the working junction
	else
		bne.s	.fail
	endif
		_move.b	#mawaru_act,actno(a1)
		addq.b	#4,r_no0(a1) ; goto Jun_Display next
		move.w	xposi(a0),xposi(a1)
		move.w	yposi(a0),yposi(a1)
	if CB_JunctionCenter
		tst.w	d1
		bne.s	.rim
; The extra frame is documented. Its use as a fixed rear layer is inferred.
; Use the rim's display and culling path. Only the moving gap handles Sonic.
		move.b	#5,sprpri(a1)
		move.b	#$11,patno(a1)		; mawarusp17
		bra.s	.makeitem

.rim:
	endif
		move.b	#3,sprpri(a1)
		move.b	#$10,patno(a1) ; use large circular sprite

.makeitem:
		move.l	#mawarupat,patbase(a1)
		move.w	#make_art_tile(ArtTile_SBZ_Junction,2,0),sproffset(a1)
		ori.b	#4,actflg(a1)
		move.b	#$38,sprhsize(a1)

.fail:
		dbf	d1,.repeat

.ready:
		move.b	#$30,sprhsize(a0)
		move.b	#4,sprpri(a0)
		move.w	#$3C,objoff_30(a0)
		move.b	#1,jun_frame(a0)
		move.b	userflag(a0),jun_switch(a0)

Jun_Action:	; Routine 2
		bsr.w	Jun_ChkSwitch
		tst.b	actflg(a0)
		bpl.w	Jun_Display
		move.w	#$30,d1
		move.w	d1,d2
		move.w	d2,d3
		addq.w	#1,d3
		move.w	xposi(a0),d4
		bsr.w	atariridesub
		btst	#5,cddat(a0)	; is Sonic pushing the disc?
		beq.w	Jun_Display	; if not, branch

		lea	(v_player).w,a1
		moveq	#$E,d1
		move.w	xposi(a1),d0
		cmp.w	xposi(a0),d0	; is Sonic to the left of the disc?
		blo.s	.isleft		; if yes, branch
		moveq	#7,d1		

.isleft:
		cmp.b	patno(a0),d1	; is the gap next to Sonic?
		bne.s	Jun_Display	; if not, branch

		move.b	d1,objoff_32(a0)
		addq.b	#4,r_no0(a0) ; goto Jun_Release next
		move.b	#1,(playerflag).w ; lock controls
		move.b	#id_Roll,mstno(a1) ; make Sonic use "rolling" animation
		move.w	#$800,mspeed(a1)
		move.w	#0,xspeed(a1)
		move.w	#0,yspeed(a1)
		bclr	#5,cddat(a0)
		bclr	#5,cddat(a1)
		bset	#1,cddat(a1)
		move.w	xposi(a1),d2
		move.w	yposi(a1),d3
		bsr.w	Jun_ChgPos
		add.w	d2,xposi(a1)
		add.w	d3,yposi(a1)
		asr.w	xposi(a1)
		asr.w	yposi(a1)

Jun_Display:	; Routine 4
		bra.w	frameoutchk
; ===========================================================================

Jun_Release:	; Routine 6
		move.b	patno(a0),d0
		cmpi.b	#4,d0		; is gap pointing down?
		beq.s	.release	; if yes, branch
		cmpi.b	#7,d0		; is gap pointing right?
		bne.s	.dontrelease	; if not, branch

.release:
		cmp.b	objoff_32(a0),d0
		beq.s	.dontrelease
		lea	(v_player).w,a1
		move.w	#0,xspeed(a1)
		move.w	#$800,yspeed(a1)
		cmpi.b	#4,d0
		beq.s	.isdown
		move.w	#$800,xspeed(a1)
		move.w	#$800,yspeed(a1)

.isdown:
		clr.b	(playerflag).w	; unlock controls
		subq.b	#4,r_no0(a0)

.dontrelease:
		bsr.s	Jun_ChkSwitch
		bsr.s	Jun_ChgPos
		bra.w	frameoutchk

; ||||||||||||||| S U B R O U T I N E |||||||||||||||||||||||||||||||||||||||


Jun_ChkSwitch:
		lea	(switchflag).w,a2
		moveq	#0,d0
		move.b	jun_switch(a0),d0
		btst	#0,(a2,d0.w)	; is switch pressed?
		beq.s	.unpressed	; if not, branch

		tst.b	jun_reverse(a0)	; has switch previously been pressed?
		bne.s	.animate	; if yes, branch
		neg.b	jun_frame(a0)
		move.b	#1,jun_reverse(a0) ; set to "previously pressed"
		bra.s	.animate
; ===========================================================================

.unpressed:
		clr.b	jun_reverse(a0)	; set to "not yet pressed"

.animate:
		subq.b	#1,pattim(a0) ; decrement frame timer
		bpl.s	.nochange	; if time remains, branch
	if CB_FastJunction
		move.b	#1,pattim(a0)
	else
		move.b	#7,pattim(a0)
	endif
		move.b	jun_frame(a0),d1
		move.b	patno(a0),d0
		add.b	d1,d0
		andi.b	#$F,d0
		move.b	d0,patno(a0)	; update frame

.nochange:
		rts
; End of function Jun_ChkSwitch


; ||||||||||||||| S U B R O U T I N E |||||||||||||||||||||||||||||||||||||||


Jun_ChgPos:
		lea	(v_player).w,a1
		moveq	#0,d0
		move.b	patno(a0),d0
		add.w	d0,d0
		lea	.data(pc,d0.w),a2
		move.b	(a2)+,d0
		ext.w	d0
		add.w	xposi(a0),d0
		move.w	d0,xposi(a1)
		move.b	(a2)+,d0
		ext.w	d0
		add.w	yposi(a0),d0
		move.w	d0,yposi(a1)
		rts


.data:		dc.b -$20,    0, -$1E,   $E ; disc x-pos, Sonic x-pos, disc y-pos, Sonic y-pos
		dc.b -$18,  $18,  -$E,  $1E
		dc.b    0,  $20,   $E,  $1E
		dc.b  $18,  $18,  $1E,   $E
		dc.b  $20,    0,  $1E,  -$E
		dc.b  $18, -$18,   $E, -$1E
		dc.b    0, -$20,  -$E, -$1E
		dc.b -$18, -$18, -$1E,  -$E

; ---- end _incObj/66 Rotating Junction.asm
mawarupat:	include	"_maps/Rotating Junction.asm"	; disasm: Map_Jun
