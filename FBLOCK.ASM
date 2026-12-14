; ===========================================================================
; FBLOCK.ASM
; Original file date 1991-05-13, ROM range 00EE5E-00EF97 (REV01)
; Layout per The Sonic Code Book, Appendix A (Module Map).
; ===========================================================================


; ---- begin _incObj/46 MZ Bricks.asm
; ---------------------------------------------------------------------------
; Object 46 - solid blocks and blocks that fall from the ceiling (MZ)
; ---------------------------------------------------------------------------

fblock:	; disasm: MarbleBrick
		moveq	#0,d0
		move.b	r_no0(a0),d0
		move.w	Brick_Index(pc,d0.w),d1
		jmp	Brick_Index(pc,d1.w)
; ===========================================================================
Brick_Index:	dc.w Brick_Main-Brick_Index
		dc.w Brick_Action-Brick_Index

brick_origY = objoff_30
; ===========================================================================

Brick_Main:	; Routine 0
		addq.b	#2,r_no0(a0)
		move.b	#$F,sprvs(a0)
		move.b	#$F,sprhs(a0)
		move.l	#fblockpat,patbase(a0)
		move.w	#make_art_tile(ArtTile_Level,2,0),sproffset(a0)
		move.b	#4,actflg(a0)
		move.b	#3,sprpri(a0)
		move.b	#$10,sprhsize(a0)
		move.w	yposi(a0),brick_origY(a0)
		move.w	#$5C0,objoff_32(a0)

Brick_Action:	; Routine 2
		tst.b	actflg(a0)
		bpl.s	.chkdel
		moveq	#0,d0
		move.b	userflag(a0),d0 ; get object type
		andi.w	#7,d0		; read only the 1st digit
		add.w	d0,d0
		move.w	Brick_TypeIndex(pc,d0.w),d1
		jsr	Brick_TypeIndex(pc,d1.w)
		move.w	#$1B,d1
		move.w	#$10,d2
		move.w	#$11,d3
		move.w	xposi(a0),d4
		bsr.w	atariridesub

.chkdel:
	if Revision=0
		bsr.w	actionsub
		out_of_range.w	frameout
		rts
	else
		out_of_range.w	frameout
		bra.w	actionsub
	endif
; ===========================================================================
Brick_TypeIndex:dc.w Brick_Type00-Brick_TypeIndex
		dc.w Brick_Type01-Brick_TypeIndex
		dc.w Brick_Type02-Brick_TypeIndex
		dc.w Brick_Type03-Brick_TypeIndex
		dc.w Brick_Type04-Brick_TypeIndex
	if CB_RatchetBrick
		dc.w Brick_Step-Brick_TypeIndex
		dc.w Brick_Type00-Brick_TypeIndex,Brick_Type00-Brick_TypeIndex
; FBLOCK 92-104. Count active updates only, stop at the surviving Y limit.
Brick_Step:
		addq.b	#1,objoff_34(a0)
		andi.b	#$3F,objoff_34(a0)
		bne.s	.wait
		move.w	yposi(a0),d0
		cmp.w	objoff_32(a0),d0
		bhs.s	.wait
		addi.w	#16,d0
		cmp.w	objoff_32(a0),d0
		bls.s	.store
		move.w	objoff_32(a0),d0
.store:
		move.w	d0,yposi(a0)
.wait:
		rts
	endif
; ===========================================================================

Brick_Type00:
		rts
; ===========================================================================

Brick_Type02:
		move.w	(v_player+xposi).w,d0
		sub.w	xposi(a0),d0
		bcc.s	loc_E888
		neg.w	d0

loc_E888:
		cmpi.w	#$90,d0		; is Sonic within $90 pixels of the block?
		bhs.s	Brick_Type01	; if not, resume wobbling
		move.b	#3,userflag(a0)	; if yes, make the block fall

Brick_Type01:
		moveq	#0,d0
		move.b	(sysdirflag+$16).w,d0
		btst	#3,userflag(a0)
		beq.s	loc_E8A8
		neg.w	d0
		addi.w	#$10,d0

loc_E8A8:
		move.w	brick_origY(a0),d1
		sub.w	d0,d1
		move.w	d1,yposi(a0)	; update the block's position to make it wobble
		rts
; ===========================================================================

Brick_Type03:
		bsr.w	speedset2
		addi.w	#$18,yspeed(a0)	; increase falling speed
		bsr.w	emycol_d
		tst.w	d1		; has the block hit the floor?
		bpl.w	locret_E8EE	; if not, branch
		add.w	d1,yposi(a0)
		clr.w	yspeed(a0)	; stop the block falling
		move.w	yposi(a0),brick_origY(a0)
		move.b	#4,userflag(a0)
		move.w	(a1),d0
		andi.w	#$3FF,d0
	if Revision=0
		cmpi.w	#$2E8,d0
	else
		cmpi.w	#$16A,d0
	endif
		bcc.s	locret_E8EE
		move.b	#0,userflag(a0)

locret_E8EE:
		rts
; ===========================================================================

Brick_Type04:
		moveq	#0,d0
		move.b	(sysdirflag+$12).w,d0
		lsr.w	#3,d0
		move.w	brick_origY(a0),d1
		sub.w	d0,d1
		move.w	d1,yposi(a0)	; make the block wobble
		rts

; ---- end _incObj/46 MZ Bricks.asm
fblockpat:	include	"_maps/MZ Bricks.asm"	; disasm: Map_Brick
