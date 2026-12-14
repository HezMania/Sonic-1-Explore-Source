; ===========================================================================
; IMO.ASM
; Original file date 1991-05-14, ROM range 01709C-0175D9 (REV01)
; Layout per The Sonic Code Book, Appendix A (Module Map).
; ===========================================================================


; ---- begin _incObj/78 Caterkiller.asm
; ---------------------------------------------------------------------------
; Object 78 - Caterkiller enemy (MZ, SBZ)
; ---------------------------------------------------------------------------

imo:	; disasm: Caterkiller
	if CB_SineCater
; Remove only our previous offset. Leave the timer and segment queue intact.
		move.b	objoff_29(a0),d0
		ext.w	d0
		sub.w	d0,yposi(a0)
		clr.b	objoff_29(a0)
	endif
		moveq	#0,d0
		move.b	r_no0(a0),d0
		move.w	Cat_Index(pc,d0.w),d1
		jmp	Cat_Index(pc,d1.w)
; ===========================================================================
Cat_Index:	dc.w Cat_Main-Cat_Index
		dc.w Cat_Head-Cat_Index
		dc.w Cat_BodySeg1-Cat_Index
		dc.w Cat_BodySeg2-Cat_Index
		dc.w Cat_BodySeg1-Cat_Index
		dc.w Cat_Delete-Cat_Index
		dc.w loc_16CC0-Cat_Index

cat_parent = objoff_3C		; address of parent object
; ===========================================================================

locret_16950:
		rts
; ===========================================================================

Cat_Main:	; Routine 0
		move.b	#7,sprvs(a0)
		move.b	#8,sprhs(a0)
		jsr	(ObjectFall).l
		jsr	(emycol_d).l
		tst.w	d1
		bpl.s	locret_16950
		add.w	d1,yposi(a0)
		clr.w	yspeed(a0)
		addq.b	#2,r_no0(a0)
		move.l	#imopat,patbase(a0)
		move.w	#make_art_tile(ArtTile_SBZ_Caterkiller,1,0),sproffset(a0)
		cmpi.b	#id_SBZ,(stageno).w ; if level is SBZ, branch
		beq.s	.isscrapbrain
		move.w	#make_art_tile(ArtTile_MZ_SYZ_Caterkiller,1,0),sproffset(a0) ; MZ/SYZ specific code

.isscrapbrain:
		andi.b	#3,actflg(a0)
		ori.b	#4,actflg(a0)
		move.b	actflg(a0),cddat(a0)
		move.b	#4,sprpri(a0)
		move.b	#8,sprhsize(a0)
		move.b	#$B,colino(a0)
		move.w	xposi(a0),d2
		moveq	#$C,d5
		btst	#0,cddat(a0)
		beq.s	.noflip
		neg.w	d5

.noflip:
		move.b	#4,d6
		moveq	#0,d3
		moveq	#4,d4
		movea.l	a0,a2
		moveq	#2,d1

Cat_Loop:
		jsr	(actwkchk2).l
	if Revision=0
		bne.s	.fail
	else
		bne.w	Cat_ChkGone
	endif
		_move.b	#imo_act,actno(a1) ; load body segment object
		move.b	d6,r_no0(a1) ; goto Cat_BodySeg1 or Cat_BodySeg2 next
		addq.b	#2,d6		; alternate between the two
		move.l	patbase(a0),patbase(a1)
		move.w	sproffset(a0),sproffset(a1)
		move.b	#5,sprpri(a1)
		move.b	#8,sprhsize(a1)
		move.b	#$CB,colino(a1)
		add.w	d5,d2
		move.w	d2,xposi(a1)
		move.w	yposi(a0),yposi(a1)
		move.b	cddat(a0),cddat(a1)
		move.b	cddat(a0),actflg(a1)
		move.b	#8,patno(a1)
		move.l	a2,cat_parent(a1)
		move.b	d4,cat_parent(a1)
		addq.b	#4,d4
		movea.l	a1,a2

.fail:
		dbf	d1,Cat_Loop	; repeat sequence 2 more times

		move.b	#7,objoff_2A(a0)
		clr.b	cat_parent(a0)

Cat_Head:	; Routine 2
		tst.b	cddat(a0)
		bmi.w	loc_16C96
		moveq	#0,d0
		move.b	r_no1(a0),d0
		move.w	Cat_Index2(pc,d0.w),d1
		jsr	Cat_Index2(pc,d1.w)
		move.b	objoff_2B(a0),d1
		bpl.s	.display
		lea	(Ani_Cat).l,a1
		move.b	direc(a0),d0
		andi.w	#$7F,d0
		addq.b	#4,direc(a0)
		move.b	(a1,d0.w),d0
		bpl.s	.animate
		bclr	#7,objoff_2B(a0)
		bra.s	.display

.animate:
		andi.b	#$10,d1
		add.b	d1,d0
		move.b	d0,patno(a0)

.display:
		out_of_range.w	Cat_ChkGone
	if CB_SineCater
		jmp	(CBCaterBob).l
	else
		jmp	(actionsub).l
	endif

Cat_ChkGone:
		lea	(flagworkcnt).w,a2
		moveq	#0,d0
		move.b	cdsts(a0),d0
		beq.s	.delete
		bclr	#7,2(a2,d0.w)

.delete:
		move.b	#$A,r_no0(a0)	; goto Cat_Delete next
		rts
; ===========================================================================

Cat_Delete:	; Routine $A
		jmp	(frameout).l
; ===========================================================================
Cat_Index2:	dc.w .wait-Cat_Index2
		dc.w loc_16B02-Cat_Index2
; ===========================================================================

.wait:
		subq.b	#1,objoff_2A(a0)
		bmi.s	.move
		rts
; ===========================================================================

.move:
		addq.b	#2,r_no1(a0)
		move.b	#$10,objoff_2A(a0)
		move.w	#-$C0,xspeed(a0)
		move.w	#$40,mspeed(a0)
		bchg	#4,objoff_2B(a0)
		bne.s	loc_16AFC
		clr.w	xspeed(a0)
		neg.w	mspeed(a0)

loc_16AFC:
		bset	#7,objoff_2B(a0)

loc_16B02:
		subq.b	#1,objoff_2A(a0)
		bmi.s	.loc_16B5E
	if Revision=0
		move.l	xposi(a0),-(sp)
		move.l	xposi(a0),d2
	else
		tst.w	xspeed(a0)
		beq.s	.notmoving
		move.l	xposi(a0),d2
		move.l	d2,d3
	endif
		move.w	xspeed(a0),d0
		btst	#0,cddat(a0)
		beq.s	.noflip
		neg.w	d0

.noflip:
		ext.l	d0
		asl.l	#8,d0
		add.l	d0,d2
		move.l	d2,xposi(a0)
	if Revision=0
		jsr	(emycol_d).l
		move.l	(sp)+,d2
		cmpi.w	#-8,d1
		blt.s	.loc_16B70
		cmpi.w	#$C,d1
		bge.s	.loc_16B70
		add.w	d1,yposi(a0)
		swap	d2
		cmp.w	xposi(a0),d2
		beq.s	.notmoving
	else
		swap	d3
		cmp.w	xposi(a0),d3
		beq.s	.notmoving
		jsr	(emycol_d).l
		cmpi.w	#-8,d1
		blt.s	.loc_16B70
		cmpi.w	#$C,d1
		bge.s	.loc_16B70
		add.w	d1,yposi(a0)
	endif
		moveq	#0,d0
		move.b	cat_parent(a0),d0
		addq.b	#1,cat_parent(a0)
		andi.b	#$F,cat_parent(a0)
		move.b	d1,objoff_2C(a0,d0.w)

.notmoving:
		rts
; ===========================================================================

.loc_16B5E:
		subq.b	#2,r_no1(a0)
		move.b	#7,objoff_2A(a0)
	if Revision=0
		move.w	#0,xspeed(a0)
	else
		clr.w	xspeed(a0)
		clr.w	mspeed(a0)
	endif
		rts
; ===========================================================================

.loc_16B70:
	if Revision=0
		move.l	d2,xposi(a0)
		bchg	#0,cddat(a0)
		move.b	cddat(a0),actflg(a0)
		moveq	#0,d0
		move.b	cat_parent(a0),d0
		move.b	#$80,objoff_2C(a0,d0.w)
	else
		moveq	#0,d0
		move.b	cat_parent(a0),d0
		move.b	#$80,objoff_2C(a0,d0.w)
		neg.w	xposi+2(a0)
		beq.s	.loc_1730A
		btst	#0,cddat(a0)
		beq.s	.loc_1730A
		subq.w	#1,xposi(a0)
		addq.b	#1,cat_parent(a0)
		moveq	#0,d0
		move.b	cat_parent(a0),d0
		clr.b	objoff_2C(a0,d0.w)
.loc_1730A:
		bchg	#0,cddat(a0)
		move.b	cddat(a0),actflg(a0)
	endif
		addq.b	#1,cat_parent(a0)
		andi.b	#$F,cat_parent(a0)
		rts
; ===========================================================================

Cat_BodySeg2:	; Routine 6
		movea.l	cat_parent(a0),a1
		move.b	objoff_2B(a1),objoff_2B(a0)
		bpl.s	Cat_BodySeg1
		lea	(Ani_Cat).l,a1
		move.b	direc(a0),d0
		andi.w	#$7F,d0
		addq.b	#4,direc(a0)
		tst.b	4(a1,d0.w)
		bpl.s	Cat_AniBody
		addq.b	#4,direc(a0)

Cat_AniBody:
		move.b	(a1,d0.w),d0
		addq.b	#8,d0
		move.b	d0,patno(a0)

Cat_BodySeg1:	; Routine 4, 8
		movea.l	cat_parent(a0),a1
		tst.b	cddat(a0)
		bmi.w	loc_16C90
		move.b	objoff_2B(a1),objoff_2B(a0)
		move.b	r_no1(a1),r_no1(a0)
		beq.w	loc_16C64
		move.w	mspeed(a1),mspeed(a0)
		move.w	xspeed(a1),d0
	if Revision=0
		add.w	mspeed(a1),d0
	else
		add.w	mspeed(a0),d0
	endif
		move.w	d0,xspeed(a0)
		move.l	xposi(a0),d2
		move.l	d2,d3
		move.w	xspeed(a0),d0
		btst	#0,cddat(a0)
		beq.s	loc_16C0C
		neg.w	d0

loc_16C0C:
		ext.l	d0
		asl.l	#8,d0
		add.l	d0,d2
		move.l	d2,xposi(a0)
		swap	d3
		cmp.w	xposi(a0),d3
		beq.s	loc_16C64
		moveq	#0,d0
		move.b	cat_parent(a0),d0
		move.b	objoff_2C(a1,d0.w),d1
		cmpi.b	#$80,d1
		bne.s	loc_16C50
	if Revision=0
		swap	d3
		move.l	d3,xposi(a0)
		move.b	d1,objoff_2C(a0,d0.w)
	else
		move.b	d1,objoff_2C(a0,d0.w)
		neg.w	xposi+2(a0)
		beq.s	locj_173E4
		btst	#0,cddat(a0)
		beq.s	locj_173E4
		cmpi.w	#-$C0,xspeed(a0)
		bne.s	locj_173E4
		subq.w	#1,xposi(a0)
		addq.b	#1,cat_parent(a0)
		moveq	#0,d0
		move.b	cat_parent(a0),d0
		clr.b	objoff_2C(a0,d0.w)
locj_173E4:
	endif
		bchg	#0,cddat(a0)
		move.b	cddat(a0),actflg(a0)
		addq.b	#1,cat_parent(a0)
		andi.b	#$F,cat_parent(a0)
		bra.s	loc_16C64
; ===========================================================================

loc_16C50:
		ext.w	d1
		add.w	d1,yposi(a0)
		addq.b	#1,cat_parent(a0)
		andi.b	#$F,cat_parent(a0)
		move.b	d1,objoff_2C(a0,d0.w)

loc_16C64:
		cmpi.b	#$C,r_no0(a1)
		beq.s	loc_16C90

		; Each sub-object deletes itself when it detects that its
		; parent is going to delete itself. This mostly works, but
		; does cause the sub-object to linger for one frame longer
		; than it should, which is why rolling into a Caterkiller
		; at high speed causes Sonic to be hurt.

		; Has the head been destroyed?
		_cmpi.b	#yarare_act,actno(a1)
		beq.s	.delete
		; Is the parent going to delete itself?
		cmpi.b	#$A,r_no0(a1)
		bne.s	.display

	if FixBugs
		; Delete the parent.
		jsr	(frameout2).l ; Don't mind this misnomer.
	endif

.delete:
		; Mark self for deletion.
		move.b	#$A,r_no0(a0)

	if FixBugs
		; Do not queue self for display, since it will be deleted by
		; its child later.
		rts
	endif

.display:
	if CB_SineCater
		jmp	(CBCaterBob).l
	else
		jmp	(actionsub).l
	endif

; ===========================================================================
Cat_FragSpeed:	dc.w -$200, -$180, $180, $200
; ===========================================================================

loc_16C90:
		bset	#7,cddat(a1)

loc_16C96:
		moveq	#0,d0
		move.b	r_no0(a0),d0
		move.w	Cat_FragSpeed-2(pc,d0.w),d0
		btst	#0,cddat(a0)
		beq.s	loc_16CAA
		neg.w	d0

loc_16CAA:
		move.w	d0,xspeed(a0)
		move.w	#-$400,yspeed(a0)
		move.b	#$C,r_no0(a0)
		andi.b	#$F8,patno(a0)

loc_16CC0:	; Routine $C
		jsr	(ObjectFall).l
		tst.w	yspeed(a0)
		bmi.s	loc_16CE0
		jsr	(emycol_d).l
		tst.w	d1
		bpl.s	loc_16CE0
		add.w	d1,yposi(a0)
		move.w	#-$400,yspeed(a0)

loc_16CE0:
		tst.b	actflg(a0)
		bpl.w	Cat_ChkGone
	if CB_SineCater
		jmp	(CBCaterBob).l
	else
		jmp	(actionsub).l
	endif

; ---- end _incObj/78 Caterkiller.asm
		include	"_anim/Caterkiller.asm"
imopat:	include	"_maps/Caterkiller.asm"	; disasm: Map_Cat
