; ===========================================================================
; FISH.ASM
; Original file date 1991-03-29, ROM range 00B1AA-00B32D (REV01)
; Layout per The Sonic Code Book, Appendix A (Module Map).
; ===========================================================================


; ---- begin _incObj/2B Chopper.asm
; ---------------------------------------------------------------------------
; Object 2B - Chopper enemy (GHZ)
; ---------------------------------------------------------------------------

fish:	; disasm: Chopper
		moveq	#0,d0
		move.b	r_no0(a0),d0
		move.w	Chop_Index(pc,d0.w),d1
		jsr	Chop_Index(pc,d1.w)
		bra.w	frameoutchk
; ===========================================================================
Chop_Index:	dc.w Chop_Main-Chop_Index
		dc.w Chop_ChgSpeed-Chop_Index

chop_origY = objoff_30
; ===========================================================================

Chop_Main:	; Routine 0
		addq.b	#2,r_no0(a0)
		move.l	#fishpat,patbase(a0)
		move.w	#make_art_tile(ArtTile_Chopper,0,0),sproffset(a0)
		move.b	#4,actflg(a0)
		move.b	#4,sprpri(a0)
		move.b	#9,colino(a0)
		move.b	#$10,sprhsize(a0)
		move.w	#-$700,yspeed(a0) ; set vertical speed
		move.w	yposi(a0),chop_origY(a0) ; save original position

Chop_ChgSpeed:	; Routine 2
		lea	(Ani_Chop).l,a1
		bsr.w	patchg
		bsr.w	speedset2
		addi.w	#$18,yspeed(a0)	; reduce speed
		move.w	chop_origY(a0),d0
		cmp.w	yposi(a0),d0	; has Chopper returned to its original position?
		bhs.s	.chganimation	; if not, branch
		move.w	d0,yposi(a0)
		move.w	#-$700,yspeed(a0) ; set vertical speed

.chganimation:
		move.b	#1,mstno(a0)	; use fast animation
		subi.w	#$C0,d0
		cmp.w	yposi(a0),d0
		bhs.s	.nochg
		move.b	#0,mstno(a0)	; use slow animation
		tst.w	yspeed(a0)	; is Chopper at its highest point?
		bmi.s	.nochg		; if not, branch
		move.b	#2,mstno(a0)	; use stationary animation

.nochg:
		rts

; ---- end _incObj/2B Chopper.asm
		include	"_anim/Chopper.asm"
fishpat:	include	"_maps/Chopper.asm"	; disasm: Map_Chop
; ---- begin _incObj/2C Jaws.asm
; ---------------------------------------------------------------------------
; Object 2C - Jaws enemy (LZ)
; ---------------------------------------------------------------------------

fish2:	; disasm: Jaws
		moveq	#0,d0
		move.b	r_no0(a0),d0
		move.w	Jaws_Index(pc,d0.w),d1
		jmp	Jaws_Index(pc,d1.w)
; ===========================================================================
Jaws_Index:	dc.w Jaws_Main-Jaws_Index
		dc.w Jaws_Turn-Jaws_Index

jaws_timecount = objoff_30
jaws_timedelay = objoff_32
; ===========================================================================

Jaws_Main:	; Routine 0
		addq.b	#2,r_no0(a0)
		move.l	#fish2pat,patbase(a0)
		move.w	#make_art_tile(ArtTile_Jaws,1,0),sproffset(a0)
		ori.b	#4,actflg(a0)
		move.b	#$A,colino(a0)
		move.b	#4,sprpri(a0)
		move.b	#$10,sprhsize(a0)
		moveq	#0,d0
		move.b	userflag(a0),d0 ; load object subtype number
		lsl.w	#6,d0		; multiply d0 by 64
		subq.w	#1,d0
		move.w	d0,jaws_timecount(a0) ; set turn delay time
		move.w	d0,jaws_timedelay(a0)
		move.w	#-$40,xspeed(a0) ; move Jaws to the left
		btst	#0,cddat(a0)	; is Jaws facing left?
		beq.s	Jaws_Turn	; if yes, branch
		neg.w	xspeed(a0)	; move Jaws to the right

Jaws_Turn:	; Routine 2
		subq.w	#1,jaws_timecount(a0) ; subtract 1 from turn delay time
		bpl.s	.animate	; if time remains, branch
		move.w	jaws_timedelay(a0),jaws_timecount(a0) ; reset turn delay time
		neg.w	xspeed(a0)	; change speed direction
		bchg	#0,cddat(a0)	; change Jaws facing direction
		move.b	#1,obPrevAni(a0) ; reset animation

.animate:
		lea	(Ani_Jaws).l,a1
		bsr.w	patchg
		bsr.w	speedset2
		bra.w	frameoutchk

; ---- end _incObj/2C Jaws.asm
		include	"_anim/Jaws.asm"
fish2pat:	include	"_maps/Jaws.asm"	; disasm: Map_Jaws
