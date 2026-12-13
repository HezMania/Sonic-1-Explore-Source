; ===========================================================================
; DAI.ASM
; Original file date 1991-04-25, ROM range 010484-010733 (REV01)
; Layout per The Sonic Code Book, Appendix A (Module Map).
; ===========================================================================


; ---- begin _incObj/52 Moving Blocks.asm
; ---------------------------------------------------------------------------
; Object 52 - moving platform blocks (MZ, LZ, SBZ)
; ---------------------------------------------------------------------------

dai:	; disasm: MovingBlock
		moveq	#0,d0
		move.b	r_no0(a0),d0
		move.w	MBlock_Index(pc,d0.w),d1
		jmp	MBlock_Index(pc,d1.w)
; ===========================================================================
MBlock_Index:	dc.w MBlock_Main-MBlock_Index
		dc.w MBlock_Platform-MBlock_Index
		dc.w MBlock_StandOn-MBlock_Index

mblock_origX = objoff_30
mblock_origY = objoff_32

MBlock_Var:	dc.b $10, 0		; object width, frame number
		dc.b $20, 1
		dc.b $20, 2
		dc.b $40, 3
		dc.b $30, 4
; ===========================================================================

MBlock_Main:	; Routine 0
		addq.b	#2,r_no0(a0)
		move.l	#daipat,patbase(a0)
		move.w	#make_art_tile(ArtTile_MZ_Block,2,0),sproffset(a0)
		cmpi.b	#id_LZ,(stageno).w ; check if level is LZ
		bne.s	loc_FE44
		move.l	#udaipat,patbase(a0) ; LZ specific code
		move.w	#make_art_tile(ArtTile_LZ_Moving_Block,2,0),sproffset(a0)
		move.b	#7,sprvs(a0)

loc_FE44:
		cmpi.b	#id_SBZ,(stageno).w ; check if level is SBZ
		bne.s	loc_FE60
		move.w	#make_art_tile(ArtTile_SBZ_Moving_Block_Short,1,0),sproffset(a0) ; SBZ specific code (object 5228)
		cmpi.b	#$28,userflag(a0) ; is object 5228 ?
		beq.s	loc_FE60	; if yes, branch
		move.w	#make_art_tile(ArtTile_SBZ_Moving_Block_Long,2,0),sproffset(a0) ; SBZ specific code (object 523x)

loc_FE60:
		move.b	#4,actflg(a0)
		moveq	#0,d0
		move.b	userflag(a0),d0
		lsr.w	#3,d0
		andi.w	#$1E,d0
		lea	MBlock_Var(pc,d0.w),a2
		move.b	(a2)+,sprhsize(a0)
		move.b	(a2)+,patno(a0)
		move.b	#4,sprpri(a0)
		move.w	xposi(a0),mblock_origX(a0)
		move.w	yposi(a0),mblock_origY(a0)
		andi.b	#$F,userflag(a0)

MBlock_Platform: ; Routine 2
		bsr.w	MBlock_Move
		moveq	#0,d1
		move.b	sprhsize(a0),d1
		jsr	(rideonchk).l
		bra.s	MBlock_ChkDel
; ===========================================================================

MBlock_StandOn:	; Routine 4
		moveq	#0,d1
		move.b	sprhsize(a0),d1
		jsr	(ridechk).l
	if FixBugs
		; MBlock_Move manipulates the stack pointer, potentially
		; resulting in a crash. To avoid this, don't store data on
		; the stack. We can use object scratch RAM instead.
		move.w	xposi(a0),objoff_38(a0)
	else
		move.w	xposi(a0),-(sp)
	endif
		bsr.w	MBlock_Move
	if FixBugs
		move.w	objoff_38(a0),d2
	else
		move.w	(sp)+,d2
	endif
		jsr	(rideplayset).l

MBlock_ChkDel:
		out_of_range.w	frameout,mblock_origX(a0)
		bra.w	actionsub
; ===========================================================================

MBlock_Move:
		moveq	#0,d0
		move.b	userflag(a0),d0
		andi.w	#$F,d0
		add.w	d0,d0
		move.w	MBlock_TypeIndex(pc,d0.w),d1
		jmp	MBlock_TypeIndex(pc,d1.w)
; ===========================================================================
MBlock_TypeIndex:dc.w MBlock_Type00-MBlock_TypeIndex, MBlock_Type01-MBlock_TypeIndex
		dc.w MBlock_Type02-MBlock_TypeIndex, MBlock_Type03-MBlock_TypeIndex
		dc.w MBlock_Type02-MBlock_TypeIndex, MBlock_Type05-MBlock_TypeIndex
		dc.w MBlock_Type06-MBlock_TypeIndex, MBlock_Type07-MBlock_TypeIndex
		dc.w MBlock_Type08-MBlock_TypeIndex, MBlock_Type02-MBlock_TypeIndex
		dc.w MBlock_Type0A-MBlock_TypeIndex
; ===========================================================================

MBlock_Type00:
		rts
; ===========================================================================

MBlock_Type01:
		move.b	(sysdirflag+$E).w,d0
		move.w	#$60,d1
		btst	#0,cddat(a0)
		beq.s	loc_FF26
		neg.w	d0
		add.w	d1,d0

loc_FF26:
		move.w	mblock_origX(a0),d1
		sub.w	d0,d1
		move.w	d1,xposi(a0)
		rts
; ===========================================================================

MBlock_Type02:
		cmpi.b	#4,r_no0(a0) ; is Sonic standing on the platform?
		bne.s	MBlock_02_Wait
		addq.b	#1,userflag(a0) ; if yes, add 1 to type

MBlock_02_Wait:
		rts
; ===========================================================================

MBlock_Type03:
		moveq	#0,d3
		move.b	sprhsize(a0),d3
		bsr.w	emycol_r
		tst.w	d1		; has the platform hit a wall?
		bmi.s	MBlock_03_End	; if yes, branch
		addq.w	#1,xposi(a0)	; move platform to the right
		move.w	xposi(a0),mblock_origX(a0)
		rts
; ===========================================================================

MBlock_03_End:
		clr.b	userflag(a0)	; change to type 00 (non-moving type)
		rts
; ===========================================================================

MBlock_Type05:
		moveq	#0,d3
		move.b	sprhsize(a0),d3
		bsr.w	emycol_r
		tst.w	d1		; has the platform hit a wall?
		bmi.s	MBlock_05_End	; if yes, branch
		addq.w	#1,xposi(a0)	; move platform to the right
		move.w	xposi(a0),mblock_origX(a0)
		rts
; ===========================================================================

MBlock_05_End:
		addq.b	#1,userflag(a0) ; change to type 06 (falling)
		rts
; ===========================================================================

MBlock_Type06:
		bsr.w	speedset2
		addi.w	#$18,yspeed(a0)	; make the platform fall
		bsr.w	emycol_d
		tst.w	d1		; has platform hit the floor?
		bpl.w	locret_FFA0	; if not, branch
		add.w	d1,yposi(a0)
		clr.w	yspeed(a0)	; stop platform falling
		clr.b	userflag(a0)	; change to type 00 (non-moving)

locret_FFA0:
		rts
; ===========================================================================

MBlock_Type07:
		tst.b	(switchflag+2).w	; has switch number 02 been pressed?
		beq.s	MBlock_07_ChkDel
		subq.b	#3,userflag(a0) ; if yes, change object type to 04

MBlock_07_ChkDel:
		; This line, combined with the coordinate being pushed to
		; the stack in MBlock_StandOn, can be disasterous.
		addq.l	#4,sp

		out_of_range.w	frameout,mblock_origX(a0)
		rts
; ===========================================================================

MBlock_Type08:
		move.b	(sysdirflag+$1E).w,d0
		move.w	#$80,d1
		btst	#0,cddat(a0)
		beq.s	loc_FFE2
		neg.w	d0
		add.w	d1,d0

loc_FFE2:
		move.w	mblock_origY(a0),d1
		sub.w	d0,d1
		move.w	d1,yposi(a0)
		rts
; ===========================================================================

MBlock_Type0A:
		moveq	#0,d3
		move.b	sprhsize(a0),d3
		add.w	d3,d3
		moveq	#8,d1
		btst	#0,cddat(a0)
		beq.s	loc_10004
		neg.w	d1
		neg.w	d3

loc_10004:
		tst.w	objoff_36(a0)		; is platform set to move back?
		bne.s	MBlock_0A_Back	; if yes, branch
		move.w	xposi(a0),d0
		sub.w	mblock_origX(a0),d0
		cmp.w	d3,d0
		beq.s	MBlock_0A_Wait
		add.w	d1,xposi(a0)	; move platform
		move.w	#300,objoff_34(a0)	; set time delay to 5 seconds
		rts
; ===========================================================================

MBlock_0A_Wait:
		subq.w	#1,objoff_34(a0)	; subtract 1 from time delay
		bne.s	locret_1002E	; if time remains, branch
		move.w	#1,objoff_36(a0)	; set platform to move back to its original position

locret_1002E:
		rts
; ===========================================================================

MBlock_0A_Back:
		move.w	xposi(a0),d0
		sub.w	mblock_origX(a0),d0
		beq.s	MBlock_0A_Reset
		sub.w	d1,xposi(a0)	; return platform to its original position
		rts
; ===========================================================================

MBlock_0A_Reset:
		clr.w	objoff_36(a0)
		subq.b	#1,userflag(a0)
		rts

; ---- end _incObj/52 Moving Blocks.asm
daipat:	include	"_maps/Moving Blocks (MZ and SBZ).asm"	; disasm: Map_MBlock
udaipat:	include	"_maps/Moving Blocks (LZ).asm"	; disasm: Map_MBlockLZ
