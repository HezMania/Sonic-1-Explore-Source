; ===========================================================================
; PEDAL.ASM
; Original file date 1991-03-11, ROM range 01142E-011563 (REV01)
; Layout per The Sonic Code Book, Appendix A (Module Map).
; ===========================================================================


pedal:	; disasm: CirclingPlatform
		moveq	#0,d0
		move.b	r_no0(a0),d0
		move.w	Circ_Index(pc,d0.w),d1
		jsr	Circ_Index(pc,d1.w)
		out_of_range.w	frameout,circ_origX(a0)
		bra.w	actionsub
; ===========================================================================
Circ_Index:	dc.w Circ_Main-Circ_Index
		dc.w Circ_Platform-Circ_Index
		dc.w Circ_Action-Circ_Index

; ===========================================================================

Circ_Main:	; Routine 0
		addq.b	#2,r_no0(a0)
		move.l	#pedalpat,patbase(a0)
		move.w	#make_art_tile(ArtTile_Level,2,0),sproffset(a0)
		move.b	#4,actflg(a0)
		move.b	#4,sprpri(a0)
		move.b	#$18,sprhsize(a0)
		move.w	xposi(a0),circ_origX(a0)
		move.w	yposi(a0),circ_origY(a0)

Circ_Platform:	; Routine 2
	if CB_SolidOrbit
		move.w	xposi(a0),-(sp)
		bsr.w	Circ_Types
		move.w	(sp)+,d4	; previous X for rider carry
		moveq	#$18+$B,d1
		moveq	#8,d2
		moveq	#9,d3
		jmp	(atariridesub).l
	else
		moveq	#0,d1
		move.b	sprhsize(a0),d1
		jsr	(rideonchk).l
		bra.w	Circ_Types
	endif
; ===========================================================================

Circ_Action:	; Routine 4
		moveq	#0,d1
		move.b	sprhsize(a0),d1
		jsr	(ridechk).l
		move.w	xposi(a0),-(sp)
		bsr.w	Circ_Types
		move.w	(sp)+,d2
		jmp	(rideplayset).l
; ===========================================================================

Circ_Types:
		moveq	#0,d0
		move.b	userflag(a0),d0
		andi.w	#$C,d0
		lsr.w	#1,d0
		move.w	.index(pc,d0.w),d1
		jmp	.index(pc,d1.w)
; ===========================================================================
.index:		dc.w .type00-.index
		dc.w .type04-.index
; ===========================================================================

.type00:
		move.b	(sysdirflag+$22).w,d1 ; get rotating value
		subi.b	#$50,d1		; set radius of circle
		ext.w	d1
		move.b	(sysdirflag+$26).w,d2
		subi.b	#$50,d2
		ext.w	d2
		btst	#0,userflag(a0)
		beq.s	.noshift00a
		neg.w	d1
		neg.w	d2

.noshift00a:
		btst	#1,userflag(a0)
		beq.s	.noshift00b
		neg.w	d1
		exg.l	d1,d2

.noshift00b:
		add.w	circ_origX(a0),d1
		move.w	d1,xposi(a0)
		add.w	circ_origY(a0),d2
		move.w	d2,yposi(a0)
		rts
; ===========================================================================

.type04:
		move.b	(sysdirflag+$22).w,d1
		subi.b	#$50,d1
		ext.w	d1
		move.b	(sysdirflag+$26).w,d2
		subi.b	#$50,d2
		ext.w	d2
		btst	#0,userflag(a0)
		beq.s	.noshift04a
		neg.w	d1
		neg.w	d2

.noshift04a:
		btst	#1,userflag(a0)
		beq.s	.noshift04b
		neg.w	d1
		exg.l	d1,d2

.noshift04b:
		neg.w	d1
		add.w	circ_origX(a0),d1
		move.w	d1,xposi(a0)
		add.w	circ_origY(a0),d2
		move.w	d2,yposi(a0)
		rts

; ---- end _incObj/5A SLZ Circling Platform.asm
pedalpat:	include	"_maps/SLZ Circling Platform.asm"	; disasm: Map_Circ
; ---- begin _incObj/5B Staircase.asm
; ---------------------------------------------------------------------------
; Object 5B - blocks that form a staircase (SLZ)
; ---------------------------------------------------------------------------

stair_origX = objoff_30		; original x-axis position
stair_origY = objoff_32		; original y-axis position

stair_parent = objoff_3C	; address of parent object (4 bytes)
