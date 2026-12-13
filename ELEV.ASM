; ===========================================================================
; ELEV.ASM
; Original file date 1991-03-11, ROM range 0111A6-01142D (REV01)
; Layout per The Sonic Code Book, Appendix A (Module Map).
; ===========================================================================


elev:	; disasm: Elevator
		moveq	#0,d0
		move.b	r_no0(a0),d0
		move.w	Elev_Index(pc,d0.w),d1
		jsr	Elev_Index(pc,d1.w)
		out_of_range.w	frameout,elev_origX(a0)
		bra.w	actionsub
; ===========================================================================
Elev_Index:	dc.w Elev_Main-Elev_Index
		dc.w Elev_Platform-Elev_Index
		dc.w Elev_Action-Elev_Index
		dc.w Elev_MakeMulti-Elev_Index

Elev_Var1:	dc.b $28, 0		; width, frame number

Elev_Var2:	dc.b $10, 1		; distance to move, action type
		dc.b $20, 1
		dc.b $34, 1
		dc.b $10, 3
		dc.b $20, 3
		dc.b $34, 3
		dc.b $14, 1
		dc.b $24, 1
		dc.b $2C, 1
		dc.b $14, 3
		dc.b $24, 3
		dc.b $2C, 3
		dc.b $20, 5
		dc.b $20, 7
		dc.b $30, 9
; ===========================================================================

Elev_Main:	; Routine 0
		addq.b	#2,r_no0(a0)
		moveq	#0,d0
		move.b	userflag(a0),d0
		bpl.s	.normal		; branch for types 00-7F
		addq.b	#4,r_no0(a0) ; goto Elev_MakeMulti next
		andi.w	#$7F,d0
		mulu.w	#6,d0
		move.w	d0,elev_dist(a0)
		move.w	d0,objoff_3E(a0)
		addq.l	#4,sp
		rts
; ===========================================================================

.normal:
		lsr.w	#3,d0
		andi.w	#$1E,d0
		lea	Elev_Var1(pc,d0.w),a2
		move.b	(a2)+,sprhsize(a0) ; set width
		move.b	(a2)+,patno(a0) ; set frame
		moveq	#0,d0
		move.b	userflag(a0),d0
		add.w	d0,d0
		andi.w	#$1E,d0
		lea	Elev_Var2(pc,d0.w),a2
		move.b	(a2)+,d0
		lsl.w	#2,d0
		move.w	d0,elev_dist(a0)	; set distance to move
		move.b	(a2)+,userflag(a0)	; set type
		move.l	#elevpat,patbase(a0)
		move.w	#make_art_tile(ArtTile_Level,2,0),sproffset(a0)
		move.b	#4,actflg(a0)
		move.b	#4,sprpri(a0)
		move.w	xposi(a0),elev_origX(a0)
		move.w	yposi(a0),elev_origY(a0)

Elev_Platform:	; Routine 2
		moveq	#0,d1
		move.b	sprhsize(a0),d1
		jsr	(rideonchk).l
		bra.w	Elev_Types
; ===========================================================================

Elev_Action:	; Routine 4
		moveq	#0,d1
		move.b	sprhsize(a0),d1
		jsr	(ridechk).l
		move.w	xposi(a0),-(sp)
		bsr.w	Elev_Types
		move.w	(sp)+,d2
		_tst.b	actno(a0)
		beq.s	.deleted
		jmp	(rideplayset).l

.deleted:
	if FixBugs
		; Avoid returning to Elevator to prevent display-and-delete
		; and double-delete bugs.
		addq.l	#4,sp
	endif
		rts
; ===========================================================================

Elev_Types:
		moveq	#0,d0
		move.b	userflag(a0),d0
		andi.w	#$F,d0
		add.w	d0,d0
		move.w	.index(pc,d0.w),d1
		jmp	.index(pc,d1.w)
; ===========================================================================
.index:		dc.w .type00-.index, .type01-.index
		dc.w .type02-.index, .type01-.index
		dc.w .type04-.index, .type01-.index
		dc.w .type06-.index, .type01-.index
		dc.w .type08-.index, .type09-.index
; ===========================================================================

.type00:
		rts
; ===========================================================================

.type01:
		cmpi.b	#4,r_no0(a0) ; check if Sonic is standing on the object
		bne.s	.notstanding
		addq.b	#1,userflag(a0) ; if yes, add 1 to type

.notstanding:
		rts
; ===========================================================================

.type02:
		bsr.w	Elev_Move
		move.w	objoff_34(a0),d0
		neg.w	d0
		add.w	elev_origY(a0),d0
		move.w	d0,yposi(a0)
		rts
; ===========================================================================

.type04:
		bsr.w	Elev_Move
		move.w	objoff_34(a0),d0
		add.w	elev_origY(a0),d0
		move.w	d0,yposi(a0)
		rts
; ===========================================================================

.type06:
		bsr.w	Elev_Move
		move.w	objoff_34(a0),d0
		asr.w	#1,d0
		neg.w	d0
		add.w	elev_origY(a0),d0
		move.w	d0,yposi(a0)
		move.w	objoff_34(a0),d0
		add.w	elev_origX(a0),d0
		move.w	d0,xposi(a0)
		rts
; ===========================================================================

.type08:
		bsr.w	Elev_Move
		move.w	objoff_34(a0),d0
		asr.w	#1,d0
		add.w	elev_origY(a0),d0
		move.w	d0,yposi(a0)
		move.w	objoff_34(a0),d0
		neg.w	d0
		add.w	elev_origX(a0),d0
		move.w	d0,xposi(a0)
		rts
; ===========================================================================

.type09:
		bsr.w	Elev_Move
		move.w	objoff_34(a0),d0
		neg.w	d0
		add.w	elev_origY(a0),d0
		move.w	d0,yposi(a0)
		tst.b	userflag(a0)
		beq.w	.typereset
		rts
; ===========================================================================

.typereset:
		btst	#3,cddat(a0)
		beq.s	.delete
		bset	#1,cddat(a1)
		bclr	#3,cddat(a1)
		move.b	#2,r_no0(a1)

.delete:
		bra.w	frameout

; ||||||||||||||| S U B R O U T I N E |||||||||||||||||||||||||||||||||||||||


Elev_Move:
		move.w	objoff_38(a0),d0
		tst.b	objoff_3A(a0)
		bne.s	loc_10CC8
		cmpi.w	#$800,d0
		bhs.s	loc_10CD0
		addi.w	#$10,d0
		bra.s	loc_10CD0
; ===========================================================================

loc_10CC8:
		tst.w	d0
		beq.s	loc_10CD0
		subi.w	#$10,d0

loc_10CD0:
		move.w	d0,objoff_38(a0)
		ext.l	d0
		asl.l	#8,d0
		add.l	objoff_34(a0),d0
		move.l	d0,objoff_34(a0)
		swap	d0
		move.w	elev_dist(a0),d2
		cmp.w	d2,d0
		bls.s	loc_10CF0
		move.b	#1,objoff_3A(a0)

loc_10CF0:
		add.w	d2,d2
		cmp.w	d2,d0
		bne.s	locret_10CFA
		clr.b	userflag(a0)

locret_10CFA:
		rts
; End of function Elev_Move

; ===========================================================================

Elev_MakeMulti:	; Routine 6
		subq.w	#1,elev_dist(a0)
		bne.s	.chkdel
		move.w	objoff_3E(a0),elev_dist(a0)
		bsr.w	actwkchk
		bne.s	.chkdel
		_move.b	#elev_act,actno(a1) ; duplicate the object
		move.w	xposi(a0),xposi(a1)
		move.w	yposi(a0),yposi(a1)
		move.b	#$E,userflag(a1)

.chkdel:
		addq.l	#4,sp
		out_of_range.w	frameout
		rts

; ---- end _incObj/59 SLZ Elevators.asm
elevpat:	include	"_maps/SLZ Elevators.asm"	; disasm: Map_Elev
; ---- begin _incObj/5A SLZ Circling Platform.asm
; ---------------------------------------------------------------------------
; Object 5A - platforms moving in circles (SLZ)
; ---------------------------------------------------------------------------

circ_origX = objoff_32		; original x-axis position
circ_origY = objoff_30		; original y-axis position
