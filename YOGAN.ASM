; ===========================================================================
; YOGAN.ASM
; Original file date 1991-04-28, ROM range 00F410-00FCA5 (REV01)
; Layout per The Sonic Code Book, Appendix A (Module Map).
; ===========================================================================


; ---- begin _incObj/4C & 4D Lava Geyser Maker.asm
; ---------------------------------------------------------------------------
; Object 4C - lava geyser / lavafall producer (MZ)
; ---------------------------------------------------------------------------

myogan:	; disasm: GeyserMaker
		moveq	#0,d0
		move.b	r_no0(a0),d0
		move.w	GMake_Index(pc,d0.w),d1
	if FixBugs
		; Deletion has been changed to eliminate potential
		; double-delete and display-and-delete bugs.
		jmp	GMake_Index(pc,d1.w)
	else
		jsr	GMake_Index(pc,d1.w)
		bra.w	Geyser_ChkDel
	endif
; ===========================================================================
GMake_Index:	dc.w GMake_Main-GMake_Index
		dc.w GMake_Wait-GMake_Index
		dc.w GMake_ChkType-GMake_Index
		dc.w GMake_MakeLava-GMake_Index
		dc.w GMake_Display-GMake_Index
		dc.w GMake_Delete-GMake_Index

gmake_time = objoff_34		; time delay (2 bytes)
gmake_timer = objoff_32		; current time remaining (2 bytes)
gmake_parent = objoff_3C		; address of parent object
; ===========================================================================

GMake_Main:	; Routine 0
		addq.b	#2,r_no0(a0)
		move.l	#yoganpat,patbase(a0)
		move.w	#make_art_tile(ArtTile_MZ_Lava,3,1),sproffset(a0)
		move.b	#4,actflg(a0)
		move.b	#1,sprpri(a0)
		move.b	#$38,sprhsize(a0)
		move.w	#120,gmake_time(a0) ; set time delay to 2 seconds

GMake_Wait:	; Routine 2
		subq.w	#1,gmake_timer(a0) ; decrement timer
		bpl.s	.cancel		; if time remains, branch

		move.w	gmake_time(a0),gmake_timer(a0) ; reset timer
		move.w	(v_player+yposi).w,d0
		move.w	yposi(a0),d1
		cmp.w	d1,d0
		bhs.s	.cancel
		subi.w	#$170,d1
		cmp.w	d1,d0
		blo.s	.cancel
		addq.b	#2,r_no0(a0) ; if Sonic is within range, goto GMake_ChkType

.cancel:
	if FixBugs
		; Deletion has been changed to eliminate potential
		; double-delete and display-and-delete bugs.
		out_of_range.w	frameout
	endif
		rts
; ===========================================================================

GMake_MakeLava:	; Routine 6
		addq.b	#2,r_no0(a0)
		bsr.w	actwkchk2
		bne.s	.fail
		_move.b	#yogan_act,actno(a1) ; load lavafall object
		move.w	xposi(a0),xposi(a1)
		move.w	yposi(a0),yposi(a1)
		move.b	userflag(a0),userflag(a1)
		move.l	a0,gmake_parent(a1)

.fail:
		move.b	#1,mstno(a0)
		tst.b	userflag(a0)	; is object type 0 (geyser) ?
		beq.s	.isgeyser	; if yes, branch
		move.b	#4,mstno(a0)
		bra.s	GMake_Display
; ===========================================================================

.isgeyser:
		movea.l	gmake_parent(a0),a1 ; get parent object address
		bset	#1,cddat(a1)
		move.w	#-$580,yspeed(a1)
		bra.s	GMake_Display
; ===========================================================================

GMake_ChkType:	; Routine 4
		tst.b	userflag(a0)	; is object type 00 (geyser) ?
		beq.s	GMake_Display	; if yes, branch
		addq.b	#2,r_no0(a0)
	if FixBugs
		; Deletion has been changed to eliminate potential
		; double-delete and display-and-delete bugs.
		out_of_range.w	frameout
	endif
		rts
; ===========================================================================

GMake_Display:	; Routine 8
	if FixBugs
		; Deletion has been changed to eliminate potential
		; double-delete and display-and-delete bugs.
		out_of_range.w	frameout
	endif
		lea	(Ani_Geyser).l,a1
		bsr.w	patchg
		bsr.w	actionsub
		rts
; ===========================================================================

GMake_Delete:	; Routine $A
		move.b	#0,mstno(a0)
		move.b	#2,r_no0(a0)
		tst.b	userflag(a0)
		beq.w	frameout
	if FixBugs
		; Deletion has been changed to eliminate potential
		; double-delete and display-and-delete bugs.
		out_of_range.w	frameout
	endif
		rts


; ---------------------------------------------------------------------------
; Object 4D - lava geyser / lavafall (MZ)
; ---------------------------------------------------------------------------

yogan:	; disasm: LavaGeyser
		moveq	#0,d0
		move.b	r_no0(a0),d0
		move.w	Geyser_Index(pc,d0.w),d1
	if FixBugs
		; The call to DisplaySprite has been moved to prevent a
		; display-and-delete bug.
		jmp	Geyser_Index(pc,d1.w)
	else
		jsr	Geyser_Index(pc,d1.w)
		bra.w	actionsub
	endif
; ===========================================================================
Geyser_Index:	dc.w Geyser_Main-Geyser_Index
		dc.w Geyser_Action-Geyser_Index
		dc.w loc_EFFC-Geyser_Index
		dc.w Geyser_Delete-Geyser_Index

Geyser_Speeds:	dc.w $FB00, 0
; ===========================================================================

Geyser_Main:	; Routine 0
		addq.b	#2,r_no0(a0)
		move.w	yposi(a0),objoff_30(a0)
		tst.b	userflag(a0)
		beq.s	.isgeyser
		subi.w	#$250,yposi(a0)

.isgeyser:
		moveq	#0,d0
		move.b	userflag(a0),d0
		add.w	d0,d0
		move.w	Geyser_Speeds(pc,d0.w),yspeed(a0)
		movea.l	a0,a1
		moveq	#1,d1
		bsr.s	.makelava
		bra.s	.activate
; ===========================================================================

.loop:
		bsr.w	actwkchk2
		bne.s	.fail

.makelava:
		_move.b	#yogan_act,actno(a1)
		move.l	#yoganpat,patbase(a1)
		move.w	#make_art_tile(ArtTile_MZ_Lava,3,0),sproffset(a1)
		move.b	#4,actflg(a1)
		move.b	#$20,sprhsize(a1)
		move.w	xposi(a0),xposi(a1)
		move.w	yposi(a0),yposi(a1)
		move.b	userflag(a0),userflag(a1)
		move.b	#1,sprpri(a1)
		move.b	#5,mstno(a1)
		tst.b	userflag(a0)
		beq.s	.fail
		move.b	#2,mstno(a1)

.fail:
		dbf	d1,.loop
		rts
; ===========================================================================

.activate:
		addi.w	#$60,yposi(a1)
		move.w	objoff_30(a0),objoff_30(a1)
		addi.w	#$60,objoff_30(a1)
		move.b	#$93,colino(a1)
		move.b	#$80,sprvs(a1)
		bset	#4,actflg(a1)
		addq.b	#4,r_no0(a1)
		move.l	a0,objoff_3C(a1)
		tst.b	userflag(a0)
		beq.s	.sound
		moveq	#0,d1
		bsr.w	.loop
		addq.b	#2,r_no0(a1)
		bset	#4,sproffset(a1)
		addi.w	#$100,yposi(a1)
		move.b	#0,sprpri(a1)
		move.w	objoff_30(a0),objoff_30(a1)
		move.l	objoff_3C(a0),objoff_3C(a1)
		move.b	#0,userflag(a0)

.sound:
		move.w	#sfx_Burning,d0
		jsr	(soundset).l	; play flame sound

Geyser_Action:	; Routine 2
		moveq	#0,d0
		move.b	userflag(a0),d0
		add.w	d0,d0
		move.w	Geyser_Types(pc,d0.w),d1
		jsr	Geyser_Types(pc,d1.w)
		bsr.w	speedset2
		lea	(Ani_Geyser).l,a1
		bsr.w	patchg

Geyser_ChkDel:
		out_of_range.w	frameout
	if FixBugs
		; Moved to prevent a delete-and-display bug.
		bra.w	actionsub
	else
		rts
	endif
; ===========================================================================
Geyser_Types:	dc.w Geyser_Type00-Geyser_Types
		dc.w Geyser_Type01-Geyser_Types
; ===========================================================================

Geyser_Type00:
		addi.w	#$18,yspeed(a0)	; increase object's falling speed
		move.w	objoff_30(a0),d0
		cmp.w	yposi(a0),d0
		bhs.s	locret_EFDA
		addq.b	#4,r_no0(a0)
		movea.l	objoff_3C(a0),a1
		move.b	#3,mstno(a1)

locret_EFDA:
		rts
; ===========================================================================

Geyser_Type01:
		addi.w	#$18,yspeed(a0)	; increase object's falling speed
		move.w	objoff_30(a0),d0
		cmp.w	yposi(a0),d0
		bhs.s	locret_EFFA
		addq.b	#4,r_no0(a0)
		movea.l	objoff_3C(a0),a1
		move.b	#1,mstno(a1)

locret_EFFA:
		rts
; ===========================================================================

loc_EFFC:	; Routine 4
		movea.l	objoff_3C(a0),a1
		cmpi.b	#6,r_no0(a1)
		beq.w	Geyser_Delete
		move.w	yposi(a1),d0
		addi.w	#$60,d0
		move.w	d0,yposi(a0)
		sub.w	objoff_30(a0),d0
		neg.w	d0
		moveq	#8,d1
		cmpi.w	#$40,d0
		bge.s	loc_F026
		moveq	#$B,d1

loc_F026:
		cmpi.w	#$80,d0
		ble.s	loc_F02E
		moveq	#$E,d1

loc_F02E:
		subq.b	#1,pattim(a0)
		bpl.s	loc_F04C
		move.b	#7,pattim(a0)
		addq.b	#1,patcnt(a0)
		cmpi.b	#2,patcnt(a0)
		blo.s	loc_F04C
		move.b	#0,patcnt(a0)

loc_F04C:
		move.b	patcnt(a0),d0
		add.b	d1,d0
		move.b	d0,patno(a0)
		bra.w	Geyser_ChkDel
; ===========================================================================

Geyser_Delete:	; Routine 6
		bra.w	frameout

; ---- end _incObj/4C & 4D Lava Geyser Maker.asm
; ---- begin _incObj/4E Wall of Lava.asm
; ---------------------------------------------------------------------------
; Object 4E - advancing wall of lava (MZ)
; ---------------------------------------------------------------------------

yogan2:	; disasm: LavaWall
		moveq	#0,d0
		move.b	r_no0(a0),d0
		move.w	LWall_Index(pc,d0.w),d1
		jmp	LWall_Index(pc,d1.w)
; ===========================================================================
LWall_Index:	dc.w LWall_Main-LWall_Index
		dc.w LWall_Solid-LWall_Index
		dc.w LWall_Action-LWall_Index
		dc.w LWall_Move-LWall_Index
		dc.w LWall_Delete-LWall_Index

lwall_flag = objoff_36		; flag to start wall moving
; ===========================================================================

LWall_Main:	; Routine 0
		addq.b	#4,r_no0(a0)
		movea.l	a0,a1
		moveq	#1,d1
		bra.s	.make
; ===========================================================================

.loop:
		bsr.w	actwkchk2
		bne.s	.fail

.make:
		_move.b	#yogan2_act,actno(a1)	; load object
		move.l	#yogan2pat,patbase(a1)
		move.w	#make_art_tile(ArtTile_MZ_Lava,3,0),sproffset(a1)
		move.b	#4,actflg(a1)
		move.b	#$50,sprhsize(a1)
		move.w	xposi(a0),xposi(a1)
		move.w	yposi(a0),yposi(a1)
		move.b	#1,sprpri(a1)
		move.b	#0,mstno(a1)
		move.b	#$94,colino(a1)
		move.l	a0,objoff_3C(a1)

.fail:
		dbf	d1,.loop	; repeat sequence once

		addq.b	#6,r_no0(a1)
		move.b	#4,patno(a1)

LWall_Action:	; Routine 4
		move.w	(v_player+xposi).w,d0
		sub.w	xposi(a0),d0
		bcc.s	.rangechk
		neg.w	d0

.rangechk:
	if CB_LavaWall
		cmpi.w	#$E0,d0
	else
		cmpi.w	#$C0,d0		; is Sonic within $C0 pixels (x-axis)?
	endif
		bhs.s	.movewall	; if not, branch
		move.w	(v_player+yposi).w,d0
		sub.w	yposi(a0),d0
		bcc.s	.rangechk2
		neg.w	d0

.rangechk2:
		cmpi.w	#$60,d0		; is Sonic within $60 pixels (y-axis)?
		bhs.s	.movewall	; if not, branch
		move.b	#1,lwall_flag(a0) ; set object to move
		bra.s	LWall_Solid
; ===========================================================================

.movewall:
		tst.b	lwall_flag(a0)	; is object set to move?
		beq.s	LWall_Solid	; if not, branch
		move.w	#$180,xspeed(a0) ; set object speed
		subq.b	#2,r_no0(a0)

LWall_Solid:	; Routine 2
		move.w	#$2B,d1
		move.w	#$18,d2
		move.w	d2,d3
		addq.w	#1,d3
		move.w	xposi(a0),d4
		move.b	r_no0(a0),d0
		move.w	d0,-(sp)
		bsr.w	atariridesub
		move.w	(sp)+,d0
		move.b	d0,r_no0(a0)
		cmpi.w	#$6A0,xposi(a0)	; has object reached $6A0 on the x-axis?
		bne.s	.animate	; if not, branch
		clr.w	xspeed(a0)	; stop object moving
		clr.b	lwall_flag(a0)

.animate:
		lea	(Ani_LWall).l,a1
		bsr.w	patchg
		cmpi.b	#4,(v_player+r_no0).w
		bhs.s	.rangechk
		bsr.w	speedset2

.rangechk:
		bsr.w	actionsub
		tst.b	lwall_flag(a0)	; is wall already moving?
		bne.s	.moving		; if yes, branch
		out_of_range.s	.chkgone

.moving:
		rts
; ===========================================================================

.chkgone:
		lea	(flagworkcnt).w,a2
		moveq	#0,d0
		move.b	cdsts(a0),d0
		bclr	#7,2(a2,d0.w)
		move.b	#8,r_no0(a0)
		rts
; ===========================================================================

LWall_Move:	; Routine 6
		movea.l	objoff_3C(a0),a1
		cmpi.b	#8,r_no0(a1)
		beq.s	LWall_Delete
		move.w	xposi(a1),xposi(a0)	; move rest of lava wall
		subi.w	#$80,xposi(a0)
		bra.w	actionsub
; ===========================================================================

LWall_Delete:	; Routine 8
		bra.w	frameout

; ---- end _incObj/4E Wall of Lava.asm
; ---- begin _incObj/54 Lava Tag.asm
; ---------------------------------------------------------------------------
; Object 54 - invisible lava tag (MZ)
; ---------------------------------------------------------------------------

yoganc:	; disasm: LavaTag
		moveq	#0,d0
		move.b	r_no0(a0),d0
		move.w	LTag_Index(pc,d0.w),d1
		jmp	LTag_Index(pc,d1.w)
; ===========================================================================
LTag_Index:	dc.w LTag_Main-LTag_Index
		dc.w LTag_ChkDel-LTag_Index

LTag_ColTypes:	dc.b $96, $94, $95
		even
; ===========================================================================

LTag_Main:	; Routine 0
		addq.b	#2,r_no0(a0)
		moveq	#0,d0
		move.b	userflag(a0),d0
		move.b	LTag_ColTypes(pc,d0.w),colino(a0)
		move.l	#yogancpat,patbase(a0)
	if CB_LavaMarkers
		move.b	d0,patno(a0)
		move.w	#make_art_tile(ArtTile_Monitor,0,1),sproffset(a0)
		move.b	#1,sprpri(a0)
		move.b	#$7F,sprhsize(a0)
	endif
		move.b	#$84,actflg(a0)

LTag_ChkDel:	; Routine 2
		move.w	xposi(a0),d0
		andi.w	#$FF80,d0
		move.w	(scra_h_posit).w,d1
		subi.w	#$80,d1
		andi.w	#$FF80,d1
		sub.w	d1,d0
		bmi.w	frameout
		cmpi.w	#$280,d0
		bhi.w	frameout
	if CB_LavaMarkers
		bset	#7,actflg(a0)
		tst.w	(editmode).w
		bne.w	actionsub
	endif
		rts

; ---- end _incObj/54 Lava Tag.asm
yogancpat:	include	"_maps/Lava Tag.asm"	; disasm: Map_LTag
		include	"_anim/Lava Geyser.asm"
		include	"_anim/Wall of Lava.asm"
yoganpat:	include	"_maps/Lava Geyser.asm"	; disasm: Map_Geyser
yogan2pat:	include	"_maps/Wall of Lava.asm"	; disasm: Map_LWall
