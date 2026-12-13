; ===========================================================================
; DOOR.ASM
; Original file date 1991-04-16, ROM range 008FB2-0091C9 (REV01)
; Layout per The Sonic Code Book, Appendix A (Module Map).
; ===========================================================================


; ---- begin _incObj/2A SBZ Small Door.asm
; ---------------------------------------------------------------------------
; Object 2A - small vertical door (SBZ)
; ---------------------------------------------------------------------------

door:	; disasm: AutoDoor
		moveq	#0,d0
		move.b	r_no0(a0),d0
		move.w	ADoor_Index(pc,d0.w),d1
		jmp	ADoor_Index(pc,d1.w)
; ===========================================================================
ADoor_Index:	dc.w ADoor_Main-ADoor_Index
		dc.w ADoor_OpenShut-ADoor_Index
; ===========================================================================

ADoor_Main:	; Routine 0
		addq.b	#2,r_no0(a0)
		move.l	#doorpat,patbase(a0)
		move.w	#make_art_tile(ArtTile_SBZ_Door,2,0),sproffset(a0)
		ori.b	#4,actflg(a0)
		move.b	#8,sprhsize(a0)
		move.b	#4,sprpri(a0)

ADoor_OpenShut:	; Routine 2
		move.w	#$40,d1		; set range for door detection
		clr.b	mstno(a0)	; use "closing" animation
		move.w	(v_player+xposi).w,d0
		add.w	d1,d0
		cmp.w	xposi(a0),d0
		blo.s	ADoor_Animate
		sub.w	d1,d0
		sub.w	d1,d0
		cmp.w	xposi(a0),d0	; is Sonic > $40 pixels from door?
		bhs.s	ADoor_Animate	; close door
		add.w	d1,d0
		cmp.w	xposi(a0),d0	; is Sonic left of the door?
		bhs.s	loc_899A	; if yes, branch
		btst	#0,cddat(a0)
		bne.s	ADoor_Animate
		bra.s	ADoor_Open
; ===========================================================================

loc_899A:
		btst	#0,cddat(a0)
		beq.s	ADoor_Animate

ADoor_Open:
		move.b	#1,mstno(a0)	; use "opening" animation

ADoor_Animate:
		lea	(Ani_ADoor).l,a1
		bsr.w	patchg
		tst.b	patno(a0)	; is the door open?
		bne.s	.remember	; if yes, branch
		move.w	#$11,d1
		move.w	#$20,d2
		move.w	d2,d3
		addq.w	#1,d3
		move.w	xposi(a0),d4
		bsr.w	atariridesub

.remember:
		bra.w	frameoutchk

; ---- end _incObj/2A SBZ Small Door.asm
		include	"_anim/SBZ Small Door.asm"
doorpat:	include	"_maps/SBZ Small Door.asm"	; disasm: Map_ADoor

; ||||||||||||||| S U B R O U T I N E |||||||||||||||||||||||||||||||||||||||


atarichksub:	; disasm: Obj44_SolidWall
		bsr.w	Obj44_SolidWall2
		beq.s	loc_8AA8
		bmi.w	loc_8AC4
		tst.w	d0
		beq.w	loc_8A92
		bmi.s	loc_8A7C
		tst.w	xspeed(a1)
		bmi.s	loc_8A92
		bra.s	loc_8A82
; ===========================================================================

loc_8A7C:
		tst.w	xspeed(a1)
		bpl.s	loc_8A92

loc_8A82:
		sub.w	d0,xposi(a1)
		move.w	#0,mspeed(a1)
		move.w	#0,xspeed(a1)

loc_8A92:
		btst	#1,cddat(a1)
		bne.s	loc_8AB6
		bset	#5,cddat(a1)
		bset	#5,cddat(a0)
		rts
; ===========================================================================

loc_8AA8:
		btst	#5,cddat(a0)
		beq.s	locret_8AC2
		move.w	#id_Run,mstno(a1)

loc_8AB6:
		bclr	#5,cddat(a0)
		bclr	#5,cddat(a1)

locret_8AC2:
		rts
; ===========================================================================

loc_8AC4:
		tst.w	yspeed(a1)
		bpl.s	locret_8AD8
		tst.w	d3
		bpl.s	locret_8AD8
		sub.w	d3,yposi(a1)
	if CB_SolidBounce
		neg.w	yspeed(a1)
	else
		move.w	#0,yspeed(a1)
	endif

locret_8AD8:
		rts
; End of function Obj44_SolidWall


; ||||||||||||||| S U B R O U T I N E |||||||||||||||||||||||||||||||||||||||


Obj44_SolidWall2:
		lea	(v_player).w,a1
		move.w	xposi(a1),d0
		sub.w	xposi(a0),d0
		add.w	d1,d0
		bmi.s	loc_8B48
		move.w	d1,d3
		add.w	d3,d3
		cmp.w	d3,d0
		bhi.s	loc_8B48
		move.b	sprvs(a1),d3
		ext.w	d3
		add.w	d3,d2
		move.w	yposi(a1),d3
		sub.w	yposi(a0),d3
		add.w	d2,d3
		bmi.s	loc_8B48
		move.w	d2,d4
		add.w	d4,d4
		cmp.w	d4,d3
		bhs.s	loc_8B48
		tst.b	(playerflag).w
		bmi.s	loc_8B48
		cmpi.b	#6,(v_player+r_no0).w
		bhs.s	loc_8B48
		tst.w	(editmode).w
		bne.s	loc_8B48
		move.w	d0,d5
		cmp.w	d0,d1
		bhs.s	loc_8B30
		add.w	d1,d1
		sub.w	d1,d0
		move.w	d0,d5
		neg.w	d5

loc_8B30:
		move.w	d3,d1
		cmp.w	d3,d2
		bhs.s	loc_8B3C
		sub.w	d4,d3
		move.w	d3,d1
		neg.w	d1

loc_8B3C:
		cmp.w	d1,d5
		bhi.s	loc_8B44
		moveq	#1,d4
		rts
; ===========================================================================

loc_8B44:
		moveq	#-1,d4
		rts
; ===========================================================================

loc_8B48:
		moveq	#0,d4
		rts
