; ===========================================================================
; YUKA.ASM
; Original file date 1991-02-14, ROM range 00B542-00BA27 (REV01)
; Layout per The Sonic Code Book, Appendix A (Module Map).
; ===========================================================================


; ---- begin _incObj/2F MZ Large Grassy Platforms.asm
; ---------------------------------------------------------------------------
; Object 2F - large grass-covered platforms (MZ)
; ---------------------------------------------------------------------------

yuka:	; disasm: LargeGrass
		moveq	#0,d0
		move.b	r_no0(a0),d0
		move.w	LGrass_Index(pc,d0.w),d1
		jmp	LGrass_Index(pc,d1.w)
; ===========================================================================
LGrass_Index:	dc.w LGrass_Main-LGrass_Index
		dc.w LGrass_Action-LGrass_Index

lgrass_origX = objoff_2A
lgrass_origY = objoff_2C

LGrass_Data:	dc.w LGrass_Data1-LGrass_Data 	; collision angle data
		dc.b 0,	$40			; frame number, platform width
		dc.w LGrass_Data3-LGrass_Data
		dc.b 1,	$40
		dc.w LGrass_Data2-LGrass_Data
		dc.b 2,	$20
; ===========================================================================

LGrass_Main:	; Routine 0
		addq.b	#2,r_no0(a0)
		move.l	#Map_LGrass,patbase(a0)
		move.w	#make_art_tile(ArtTile_Level,2,1),sproffset(a0)
		move.b	#4,actflg(a0)
		move.b	#5,sprpri(a0)
		move.w	yposi(a0),lgrass_origY(a0)
		move.w	xposi(a0),lgrass_origX(a0)
		moveq	#0,d0
		move.b	userflag(a0),d0
		lsr.w	#2,d0
		andi.w	#$1C,d0
		lea	LGrass_Data(pc,d0.w),a1
		move.w	(a1)+,d0
		lea	LGrass_Data(pc,d0.w),a2
		move.l	a2,objoff_30(a0)
		move.b	(a1)+,patno(a0)
		move.b	(a1),sprhsize(a0)
		andi.b	#$F,userflag(a0)
		move.b	#$40,sprvs(a0)
		bset	#4,actflg(a0)

LGrass_Action:	; Routine 2
		bsr.w	LGrass_Types
		tst.b	obSolid(a0)
		beq.s	LGrass_Solid
		moveq	#0,d1
		move.b	sprhsize(a0),d1
		addi.w	#$B,d1
		bsr.w	ridechk
		btst	#3,cddat(a1)
		bne.w	LGrass_Slope
		clr.b	obSolid(a0)
		bra.s	LGrass_Display
; ===========================================================================

LGrass_Slope:
		moveq	#0,d1
		move.b	sprhsize(a0),d1
		addi.w	#$B,d1
		movea.l	objoff_30(a0),a2
		move.w	xposi(a0),d2
		bsr.w	rideplayset_t
		bra.s	LGrass_Display
; ===========================================================================

LGrass_Solid:
		moveq	#0,d1
		move.b	sprhsize(a0),d1
		addi.w	#$B,d1
		move.w	#$20,d2
		cmpi.b	#2,patno(a0)
		bne.s	loc_AF8E
		move.w	#$30,d2

loc_AF8E:
		movea.l	objoff_30(a0),a2
		bsr.w	atariridechk_t

LGrass_Display:
	if FixBugs=0
		; This has been moved to prevent a display-after-free bug.
		bsr.w	actionsub
	endif
		bra.w	LGrass_ChkDel

; ||||||||||||||| S U B R O U T I N E |||||||||||||||||||||||||||||||||||||||


LGrass_Types:
		moveq	#0,d0
		move.b	userflag(a0),d0
		andi.w	#7,d0
		add.w	d0,d0
		move.w	LGrass_TypeIndex(pc,d0.w),d1
		jmp	LGrass_TypeIndex(pc,d1.w)
; End of function LGrass_Types

; ===========================================================================
LGrass_TypeIndex:dc.w LGrass_Type00-LGrass_TypeIndex
		dc.w LGrass_Type01-LGrass_TypeIndex
		dc.w LGrass_Type02-LGrass_TypeIndex
		dc.w LGrass_Type03-LGrass_TypeIndex
		dc.w LGrass_Type04-LGrass_TypeIndex
		dc.w LGrass_Type05-LGrass_TypeIndex
; ===========================================================================

LGrass_Type00:
		rts		; type 00 platform doesn't move
; ===========================================================================

LGrass_Type01:
		move.b	(sysdirflag+2).w,d0
		move.w	#$20,d1
		bra.s	LGrass_Move
; ===========================================================================

LGrass_Type02:
		move.b	(sysdirflag+6).w,d0
		move.w	#$30,d1
		bra.s	LGrass_Move
; ===========================================================================

LGrass_Type03:
		move.b	(sysdirflag+$A).w,d0
		move.w	#$40,d1
		bra.s	LGrass_Move
; ===========================================================================

LGrass_Type04:
		move.b	(sysdirflag+$E).w,d0
		move.w	#$60,d1

LGrass_Move:
		btst	#3,userflag(a0)
		beq.s	loc_AFF2
		neg.w	d0
		add.w	d1,d0

loc_AFF2:
		move.w	lgrass_origY(a0),d1
		sub.w	d0,d1
		move.w	d1,yposi(a0)	; update position on y-axis
		rts
; ===========================================================================

LGrass_Type05:
		move.b	objoff_34(a0),d0
		tst.b	obSolid(a0)
		bne.s	loc_B010
		subq.b	#2,d0
		bcc.s	loc_B01C
		moveq	#0,d0
		bra.s	loc_B01C
; ===========================================================================

loc_B010:
		addq.b	#4,d0
		cmpi.b	#$40,d0
		blo.s	loc_B01C
		move.b	#$40,d0

loc_B01C:
		move.b	d0,objoff_34(a0)
		jsr	(sinset).l
		lsr.w	#4,d0
		move.w	d0,d1
		add.w	lgrass_origY(a0),d0
		move.w	d0,yposi(a0)
		cmpi.b	#$20,objoff_34(a0)
		bne.s	loc_B07A
		tst.b	objoff_35(a0)
		bne.s	loc_B07A
		move.b	#1,objoff_35(a0)
		bsr.w	actwkchk2
		bne.s	loc_B07A
		_move.b	#yfire_act,actno(a1) ; load sitting flame object
		move.w	xposi(a0),xposi(a1)
		move.w	lgrass_origY(a0),lgrass_origY(a1)
		addq.w	#8,lgrass_origY(a1)
		subq.w	#3,lgrass_origY(a1)
		subi.w	#$40,xposi(a1)
		move.l	objoff_30(a0),objoff_30(a1)
		move.l	a0,objoff_38(a1)
		movea.l	a0,a2
		bsr.s	sub_B09C

loc_B07A:
		moveq	#0,d2
		lea	objoff_36(a0),a2
		move.b	(a2)+,d2
		subq.b	#1,d2
		bcs.s	locret_B09A

loc_B086:
		moveq	#0,d0
		move.b	(a2)+,d0
		lsl.w	#object_size_bits,d0
		addi.w	#playerwk&$FFFF,d0
		movea.w	d0,a1
		move.w	d1,objoff_3C(a1)
		dbf	d2,loc_B086

locret_B09A:
		rts

; ||||||||||||||| S U B R O U T I N E |||||||||||||||||||||||||||||||||||||||


sub_B09C:
		lea	objoff_36(a2),a2
		moveq	#0,d0
		move.b	(a2),d0
		addq.b	#1,(a2)
		lea	1(a2,d0.w),a2
		move.w	a1,d0
		subi.w	#playerwk&$FFFF,d0
		lsr.w	#object_size_bits,d0
		andi.w	#$7F,d0
		move.b	d0,(a2)
		rts
; End of function sub_B09C

; ===========================================================================

LGrass_ChkDel:
		tst.b	objoff_35(a0)
		beq.s	loc_B0C6
		tst.b	actflg(a0)
		bpl.s	LGrass_DelFlames

loc_B0C6:
		out_of_range.w	frameout,lgrass_origX(a0)
	if FixBugs
		; This has been moved to prevent a display-after-free bug.
		bra.w	actionsub
	else
		rts
	endif
; ===========================================================================

LGrass_DelFlames:
		moveq	#0,d2

loc_B0E8:
		lea	objoff_36(a0),a2
		move.b	(a2),d2
		clr.b	(a2)+
		subq.b	#1,d2
		bcs.s	locret_B116

loc_B0F4:
		moveq	#0,d0
		move.b	(a2),d0
		clr.b	(a2)+
		lsl.w	#object_size_bits,d0
		addi.w	#playerwk&$FFFF,d0
		movea.w	d0,a1
		bsr.w	frameout2
		dbf	d2,loc_B0F4
		move.b	#0,objoff_35(a0)
		move.b	#0,objoff_34(a0)

locret_B116:
	if FixBugs
		; This has been moved to prevent a display-after-free bug.
		bra.w	actionsub
	else
		rts
	endif
; ===========================================================================
; ---------------------------------------------------------------------------
; Collision data for large moving platforms (MZ)
; ---------------------------------------------------------------------------
LGrass_Data1:	binclude	"misc/mz_pfm1.bin"
		even
LGrass_Data2:	binclude	"misc/mz_pfm2.bin"
		even
LGrass_Data3:	binclude	"misc/mz_pfm3.bin"
		even

; ---- end _incObj/2F MZ Large Grassy Platforms.asm
; ---- begin _incObj/35 Burning Grass.asm
; ---------------------------------------------------------------------------
; Object 35 - fireball that sits on the floor (MZ)
; (appears when you walk on sinking platforms)
; ---------------------------------------------------------------------------

yfire:	; disasm: GrassFire
		moveq	#0,d0
		move.b	r_no0(a0),d0
		move.w	GFire_Index(pc,d0.w),d1
		jmp	GFire_Index(pc,d1.w)
; ===========================================================================
GFire_Index:	dc.w GFire_Main-GFire_Index
		dc.w loc_B238-GFire_Index
		dc.w GFire_Move-GFire_Index

gfire_origX = objoff_2A
; ===========================================================================

GFire_Main:	; Routine 0
		addq.b	#2,r_no0(a0)
		move.l	#firepat,patbase(a0)
		move.w	#make_art_tile(ArtTile_MZ_Fireball,0,0),sproffset(a0)
		move.w	xposi(a0),gfire_origX(a0)
		move.b	#4,actflg(a0)
		move.b	#1,sprpri(a0)
		move.b	#$8B,colino(a0)
		move.b	#8,sprhsize(a0)
		move.w	#sfx_Burning,d0
		jsr	(soundset).l	 ; play burning sound
		tst.b	userflag(a0)
		beq.s	loc_B238
		addq.b	#2,r_no0(a0)
		bra.w	GFire_Move
; ===========================================================================

loc_B238:	; Routine 2
		movea.l	objoff_30(a0),a1
		move.w	xposi(a0),d1
		sub.w	gfire_origX(a0),d1
		addi.w	#$C,d1
		move.w	d1,d0
		lsr.w	#1,d0
		move.b	(a1,d0.w),d0
		neg.w	d0
		add.w	objoff_2C(a0),d0
		move.w	d0,d2
		add.w	objoff_3C(a0),d0
		move.w	d0,yposi(a0)
		cmpi.w	#$84,d1
		bhs.s	loc_B2B0
	if CB_GrassFire
		addi.l	#$40000,xposi(a0)
	else
		addi.l	#$10000,xposi(a0)
	endif
		cmpi.w	#$80,d1
		bhs.s	loc_B2B0
		move.l	xposi(a0),d0
		addi.l	#$80000,d0
		andi.l	#$FFFFF,d0
		bne.s	loc_B2B0
		bsr.w	actwkchk2
		bne.s	loc_B2B0
		_move.b	#yfire_act,actno(a1)
		move.w	xposi(a0),xposi(a1)
		move.w	d2,objoff_2C(a1)
		move.w	objoff_3C(a0),objoff_3C(a1)
		move.b	#1,userflag(a1)
		movea.l	objoff_38(a0),a2
		bsr.w	sub_B09C

loc_B2B0:
		bra.s	GFire_Animate
; ===========================================================================

GFire_Move:	; Routine 4
		move.w	objoff_2C(a0),d0
		add.w	objoff_3C(a0),d0
		move.w	d0,yposi(a0)

GFire_Animate:
		lea	(Ani_GFire).l,a1
		bsr.w	patchg
		bra.w	actionsub

; ---- end _incObj/35 Burning Grass.asm
		include	"_anim/Burning Grass.asm"
Map_LGrass:	include	"_maps/MZ Large Grassy Platforms.asm"
firepat:	include	"_maps/Fireballs.asm"	; disasm: Map_Fire
