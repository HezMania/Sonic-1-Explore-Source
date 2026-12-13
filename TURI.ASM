; ===========================================================================
; TURI.ASM
; Original file date 1991-04-17, ROM range 00BD06-00C3B7 (REV01)
; Layout per The Sonic Code Book, Appendix A (Module Map).
; ===========================================================================

; ---- begin _incObj/31 Chained Stompers.asm
; ---------------------------------------------------------------------------
; Object 31 - stomping metal blocks on chains (MZ)
; ---------------------------------------------------------------------------

turi:	; disasm: ChainStomp
		moveq	#0,d0
		move.b	r_no0(a0),d0
		move.w	CStom_Index(pc,d0.w),d1
		jmp	CStom_Index(pc,d1.w)
; ===========================================================================
CStom_Index:	dc.w CStom_Main-CStom_Index
		dc.w loc_B798-CStom_Index
		dc.w loc_B7FE-CStom_Index
		dc.w CStom_Display2-CStom_Index
		dc.w loc_B7E2-CStom_Index

CStom_switch = objoff_3A		; switch number for the current stomper

CStom_SwchNums:	dc.b 0,	0		; switch number, obj number
		dc.b 1,	0

CStom_Var:	dc.b 2,	0, 0		; routine number, y-position, frame number
		dc.b 4,	$1C, 1
		dc.b 8,	$CC, 3
		dc.b 6,	$F0, 2

CStom_Lengths:	; chain lengths based on subtype
		dc.b $70, 0		
		dc.b $A0, 0
		dc.b $50, 0
		dc.b $78, 0
		dc.b $38, 0
		dc.b $58, 0
		dc.b $B8, 0
; ===========================================================================

CStom_Main:	; Routine 0
		moveq	#0,d0
		move.b	userflag(a0),d0
		bpl.s	loc_B6CE
		andi.w	#$7F,d0
		add.w	d0,d0
		lea	CStom_SwchNums(pc,d0.w),a2
		move.b	(a2)+,CStom_switch(a0)
		move.b	(a2)+,d0
		move.b	d0,userflag(a0)

loc_B6CE:
		andi.b	#$F,d0
		add.w	d0,d0
		move.w	CStom_Lengths(pc,d0.w),d2
		tst.w	d0
		bne.s	loc_B6E0
		move.w	d2,objoff_32(a0)

loc_B6E0:
		lea	(CStom_Var).l,a2
		movea.l	a0,a1
		moveq	#3,d1
		bra.s	CStom_MakeStomper
; ===========================================================================

CStom_Loop:
		bsr.w	actwkchk2
		bne.w	CStom_SetSize

CStom_MakeStomper:
		move.b	(a2)+,r_no0(a1)
		_move.b	#turi_act,actno(a1)
		move.w	xposi(a0),xposi(a1)
		move.b	(a2)+,d0
		ext.w	d0
		add.w	yposi(a0),d0
		move.w	d0,yposi(a1)
		move.l	#Map_CStom,patbase(a1)
		move.w	#make_art_tile(ArtTile_MZ_Spike_Stomper,0,0),sproffset(a1)
		move.b	#4,actflg(a1)
		move.w	yposi(a1),objoff_30(a1)
		move.b	userflag(a0),userflag(a1)
		move.b	#$10,sprhsize(a1)
		move.w	d2,objoff_34(a1)
		move.b	#4,sprpri(a1)
		move.b	(a2)+,patno(a1)
		cmpi.b	#1,patno(a1)
		bne.s	loc_B76A
		subq.w	#1,d1
		move.b	userflag(a0),d0
		andi.w	#$F0,d0
		cmpi.w	#$20,d0
		beq.s	CStom_MakeStomper
		move.b	#$38,sprhsize(a1)
		move.b	#$90,colino(a1)
		addq.w	#1,d1

loc_B76A:
		move.l	a0,objoff_3C(a1)
		dbf	d1,CStom_Loop

		move.b	#3,sprpri(a1)

CStom_SetSize:
		moveq	#0,d0
		move.b	userflag(a0),d0
		lsr.w	#3,d0
		andi.b	#$E,d0
		lea	CStom_Var2(pc,d0.w),a2
		move.b	(a2)+,sprhsize(a0)
		move.b	(a2)+,patno(a0)
		bra.s	loc_B798
; ===========================================================================
CStom_Var2:	dc.b $38, 0		; width, frame number
		dc.b $30, 9
		dc.b $10, $A
; ===========================================================================

loc_B798:	; Routine 2
		bsr.w	CStom_Types
		move.w	yposi(a0),(rideposi).w
		moveq	#0,d1
		move.b	sprhsize(a0),d1
		addi.w	#$B,d1
		move.w	#$C,d2
		move.w	#$D,d3
		move.w	xposi(a0),d4
		bsr.w	atariridesub
		btst	#3,cddat(a0)
		beq.s	CStom_Display
		cmpi.b	#$10,objoff_32(a0)
		bhs.s	CStom_Display
		movea.l	a0,a2
		lea	(v_player).w,a0
		jsr	(playdieset).l
		movea.l	a2,a0

CStom_Display:
	if FixBugs=0
		bsr.w	actionsub
	endif
		bra.w	CStom_ChkDel
; ===========================================================================

loc_B7E2:	; Routine 8
		move.b	#$80,sprvs(a0)
		bset	#4,actflg(a0)
		movea.l	objoff_3C(a0),a1
		move.b	objoff_32(a1),d0
		lsr.b	#5,d0
		addq.b	#3,d0
		move.b	d0,patno(a0)

loc_B7FE:	; Routine 4
		movea.l	objoff_3C(a0),a1
		moveq	#0,d0
		move.b	objoff_32(a1),d0
		add.w	objoff_30(a0),d0
		move.w	d0,yposi(a0)

CStom_Display2:	; Routine 6
	if FixBugs=0
		bsr.w	actionsub
	endif

CStom_ChkDel:
		out_of_range.w	frameout
	if FixBugs
		; Objects shouldn't call DisplaySprite and DeleteObject on
		; the same frame or else cause a null-pointer dereference.
		bra.w	actionsub
	else
		rts
	endif
; ===========================================================================

CStom_Types:
		move.b	userflag(a0),d0
		andi.w	#$F,d0
		add.w	d0,d0
		move.w	CStom_TypeIndex(pc,d0.w),d1
		jmp	CStom_TypeIndex(pc,d1.w)
; ===========================================================================
CStom_TypeIndex:dc.w CStom_Type00-CStom_TypeIndex
		dc.w CStom_Type01-CStom_TypeIndex
		dc.w CStom_Type01-CStom_TypeIndex
		dc.w CStom_Type03-CStom_TypeIndex
		dc.w CStom_Type01-CStom_TypeIndex
		dc.w CStom_Type03-CStom_TypeIndex
		dc.w CStom_Type01-CStom_TypeIndex
; ===========================================================================

CStom_Type00:
		lea	(switchflag).w,a2	; load switch statuses
		moveq	#0,d0
		move.b	CStom_switch(a0),d0 ; move number 0 or 1 to d0
		tst.b	(a2,d0.w)	; has switch (d0) been pressed?
		beq.s	loc_B8A8	; if not, branch
		tst.w	(rideposi).w
		bpl.s	loc_B872
		cmpi.b	#$10,objoff_32(a0)
		beq.s	loc_B8A0

loc_B872:
		tst.w	objoff_32(a0)
		beq.s	loc_B8A0
		move.b	(v_vbla_byte).w,d0
		andi.b	#$F,d0
		bne.s	loc_B892
		tst.b	actflg(a0)
		bpl.s	loc_B892
		move.w	#sfx_ChainRise,d0
		jsr	(soundset).l	; play rising chain sound

loc_B892:
		subi.w	#$80,objoff_32(a0)
		bcc.s	CStom_Restart
		move.w	#0,objoff_32(a0)

loc_B8A0:
		move.w	#0,yspeed(a0)
		bra.s	CStom_Restart
; ===========================================================================

loc_B8A8:
		move.w	objoff_34(a0),d1
		cmp.w	objoff_32(a0),d1
		beq.s	CStom_Restart
		move.w	yspeed(a0),d0
		addi.w	#$70,yspeed(a0)	; make object fall
		add.w	d0,objoff_32(a0)
		cmp.w	objoff_32(a0),d1
		bhi.s	CStom_Restart
		move.w	d1,objoff_32(a0)
		move.w	#0,yspeed(a0)	; stop object falling
		tst.b	actflg(a0)
		bpl.s	CStom_Restart
		move.w	#sfx_ChainStomp,d0
		jsr	(soundset).l	; play stomping sound

CStom_Restart:
		moveq	#0,d0
		move.b	objoff_32(a0),d0
		add.w	objoff_30(a0),d0
		move.w	d0,yposi(a0)
		rts
; ===========================================================================

CStom_Type01:
		tst.w	objoff_36(a0)
		beq.s	loc_B938
		tst.w	objoff_38(a0)
		beq.s	loc_B902
		subq.w	#1,objoff_38(a0)
		bra.s	loc_B97C
; ===========================================================================

loc_B902:
		move.b	(v_vbla_byte).w,d0
		andi.b	#$F,d0
		bne.s	loc_B91C
		tst.b	actflg(a0)
		bpl.s	loc_B91C
		move.w	#sfx_ChainRise,d0
		jsr	(soundset).l	; play rising chain sound

loc_B91C:
		subi.w	#$80,objoff_32(a0)
		bcc.s	loc_B97C
		move.w	#0,objoff_32(a0)
		move.w	#0,yspeed(a0)
		move.w	#0,objoff_36(a0)
		bra.s	loc_B97C
; ===========================================================================

loc_B938:
		move.w	objoff_34(a0),d1
		cmp.w	objoff_32(a0),d1
		beq.s	loc_B97C
		move.w	yspeed(a0),d0
		addi.w	#$70,yspeed(a0)	; make object fall
		add.w	d0,objoff_32(a0)
		cmp.w	objoff_32(a0),d1
		bhi.s	loc_B97C
		move.w	d1,objoff_32(a0)
		move.w	#0,yspeed(a0)	; stop object falling
		move.w	#1,objoff_36(a0)
		move.w	#$3C,objoff_38(a0)
		tst.b	actflg(a0)
		bpl.s	loc_B97C
		move.w	#sfx_ChainStomp,d0
		jsr	(soundset).l	; play stomping sound

loc_B97C:
		bra.w	CStom_Restart
; ===========================================================================

CStom_Type03:
		move.w	(v_player+xposi).w,d0
		sub.w	xposi(a0),d0
		bcc.s	loc_B98C
		neg.w	d0

loc_B98C:
		cmpi.w	#$90,d0
		bhs.s	loc_B996
		addq.b	#1,userflag(a0)

loc_B996:
		bra.w	CStom_Restart

; ---- end _incObj/31 Chained Stompers.asm
; ---- begin _incObj/45 Sideways Stomper.asm
; ---------------------------------------------------------------------------
; Object 45 - spiked metal block from beta version (MZ)
; ---------------------------------------------------------------------------

yturi:	; disasm: SideStomp
		moveq	#0,d0
		move.b	r_no0(a0),d0
		move.w	SStom_Index(pc,d0.w),d1
		jmp	SStom_Index(pc,d1.w)
; ===========================================================================
SStom_Index:	dc.w SStom_Main-SStom_Index
		dc.w SStom_Solid-SStom_Index
		dc.w loc_BA8E-SStom_Index
		dc.w SStom_Display-SStom_Index
		dc.w SStom_Pole-SStom_Index

		;	routine		frame
		;		 xpos
SStom_Var:	dc.b	2,  	 4,	0	; main block
		dc.b	4,	-$1C,	1	; spikes
		dc.b	8,	 $34,	3	; pole
		dc.b	6,	 $28,	2	; wall bracket

;word_B9BE:	; Note that this indicates three subtypes
SStom_Len:	dc.w $3800	; short
		dc.w $A000	; long
		dc.w $5000	; medium
; ===========================================================================

SStom_Main:	; Routine 0
		moveq	#0,d0
		move.b	userflag(a0),d0
		add.w	d0,d0
		move.w	SStom_Len(pc,d0.w),d2
		lea	(SStom_Var).l,a2
		movea.l	a0,a1
		moveq	#3,d1
		bra.s	.load

.loop:
		bsr.w	actwkchk2
		bne.s	.fail

.load:
		move.b	(a2)+,r_no0(a1)
		_move.b	#yturi_act,actno(a1)
		move.w	yposi(a0),yposi(a1)
		move.b	(a2)+,d0
		ext.w	d0
		add.w	xposi(a0),d0
		move.w	d0,xposi(a1)
		move.l	#Map_SStom,patbase(a1)
		move.w	#make_art_tile(ArtTile_MZ_Spike_Stomper,0,0),sproffset(a1)
		move.b	#4,actflg(a1)
		move.w	xposi(a1),objoff_30(a1)
		move.w	xposi(a0),objoff_3A(a1)
		move.b	userflag(a0),userflag(a1)
		move.b	#$20,sprhsize(a1)
		move.w	d2,objoff_34(a1)
		move.b	#4,sprpri(a1)
		cmpi.b	#1,(a2)		; is subobject spikes?
		bne.s	.notspikes	; if not, branch
		move.b	#$91,colino(a1) ; use harmful collision type

.notspikes:
		move.b	(a2)+,patno(a1)
		move.l	a0,objoff_3C(a1)
		dbf	d1,.loop	; repeat 3 times

		move.b	#3,sprpri(a1)

.fail:
		move.b	#$10,sprhsize(a0)

SStom_Solid:	; Routine 2
		move.w	xposi(a0),-(sp)
		bsr.w	SStom_Move
		move.w	#$17,d1
		move.w	#$20,d2
		move.w	#$20,d3
		move.w	(sp)+,d4
		bsr.w	atariridesub
		bsr.w	actionsub
		bra.w	SStom_ChkDel
; ===========================================================================

SStom_Pole:	; Routine 8
		movea.l	objoff_3C(a0),a1
		move.b	objoff_32(a1),d0
		addi.b	#$10,d0
		lsr.b	#5,d0
		addq.b	#3,d0
		move.b	d0,patno(a0)

loc_BA8E:	; Routine 4
		movea.l	objoff_3C(a0),a1
		moveq	#0,d0
		move.b	objoff_32(a1),d0
		neg.w	d0
		add.w	objoff_30(a0),d0
		move.w	d0,xposi(a0)

SStom_Display:	; Routine 6
		bsr.w	actionsub

SStom_ChkDel:
		out_of_range.w	frameout,objoff_3A(a0)
		rts

; ||||||||||||||| S U B R O U T I N E |||||||||||||||||||||||||||||||||||||||


SStom_Move:
		moveq	#0,d0
		move.b	userflag(a0),d0
		add.w	d0,d0
		move.w	off_BAD6(pc,d0.w),d1
		jmp	off_BAD6(pc,d1.w)
; End of function SStom_Move

; ===========================================================================
		; This indicates only two subtypes... that do the same thing
		; Compare to SStom_Len. This breaks subtype 02
off_BAD6:	dc.w loc_BADA-off_BAD6
		dc.w loc_BADA-off_BAD6
; ===========================================================================

loc_BADA:
		tst.w	objoff_36(a0)
		beq.s	loc_BB08
		tst.w	objoff_38(a0)
		beq.s	loc_BAEC
		subq.w	#1,objoff_38(a0)
		bra.s	loc_BB3C
; ===========================================================================

loc_BAEC:
		subi.w	#$80,objoff_32(a0)
		bcc.s	loc_BB3C
		move.w	#0,objoff_32(a0)
		move.w	#0,xspeed(a0)
		move.w	#0,objoff_36(a0)
		bra.s	loc_BB3C
; ===========================================================================

loc_BB08:
		move.w	objoff_34(a0),d1
		cmp.w	objoff_32(a0),d1
		beq.s	loc_BB3C
		move.w	xspeed(a0),d0
		addi.w	#$70,xspeed(a0)
		add.w	d0,objoff_32(a0)
		cmp.w	objoff_32(a0),d1
		bhi.s	loc_BB3C
		move.w	d1,objoff_32(a0)
		move.w	#0,xspeed(a0)
		move.w	#1,objoff_36(a0)
		move.w	#$3C,objoff_38(a0)

loc_BB3C:
		moveq	#0,d0
		move.b	objoff_32(a0),d0
		neg.w	d0
		add.w	objoff_30(a0),d0
		move.w	d0,xposi(a0)
		rts

; ---- end _incObj/45 Sideways Stomper.asm
Map_CStom:	include	"_maps/Chained Stompers.asm"
Map_SStom:	include	"_maps/Sideways Stomper.asm"
