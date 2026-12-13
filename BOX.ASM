; ===========================================================================
; BOX.ASM
; Original file date 1991-04-26, ROM range 00C55C-00C98F (REV01)
; Layout per The Sonic Code Book, Appendix A (Module Map).
; ===========================================================================
; ---------------------------------------------------------------------------
; Translated developer comments from the original BOX.ASM
; (The Sonic Code Book, Appendices N/O). Line numbers are the original file's.
; Comments tied to a known label are placed inline above that label instead.
; ---------------------------------------------------------------------------
; [BOX.ASM:131] 溶岩に落ちた後の動き専用
;     "Dedicated to the movement after [the block] has fallen into lava"
;     (annotates: boxmove2 (MZ block sinking in lava))



; ---- begin _incObj/33 Pushable Blocks.asm
; ---------------------------------------------------------------------------
; Object 33 - pushable blocks (MZ, LZ)
; ---------------------------------------------------------------------------

box:	; disasm: PushBlock
		moveq	#0,d0
		move.b	r_no0(a0),d0
		move.w	PushB_Index(pc,d0.w),d1
		jmp	PushB_Index(pc,d1.w)
; ===========================================================================
PushB_Index:	dc.w PushB_Main-PushB_Index
		dc.w loc_BF6E-PushB_Index
		dc.w loc_C02C-PushB_Index

PushB_Var:	dc.b $10, 0	; object width, frame number
		dc.b $40, 1
; ===========================================================================

PushB_Main:	; Routine 0
		addq.b	#2,r_no0(a0)
		move.b	#$F,sprvs(a0)
		move.b	#$F,sprhs(a0)
		move.l	#boxpat,patbase(a0)
		move.w	#make_art_tile(ArtTile_MZ_Block,2,0),sproffset(a0) ; MZ specific code
		cmpi.b	#id_LZ,(stageno).w
		bne.s	.notLZ
		move.w	#make_art_tile(ArtTile_LZ_Push_Block,2,0),sproffset(a0) ; LZ specific code

.notLZ:
		move.b	#4,actflg(a0)
		move.b	#3,sprpri(a0)
		move.w	xposi(a0),objoff_34(a0)
		move.w	yposi(a0),objoff_36(a0)
		moveq	#0,d0
		move.b	userflag(a0),d0
		add.w	d0,d0
		andi.w	#$E,d0
		lea	PushB_Var(pc,d0.w),a2
		move.b	(a2)+,sprhsize(a0)
		move.b	(a2)+,patno(a0)
		tst.b	userflag(a0)
		beq.s	.chkgone
		move.w	#make_art_tile(ArtTile_MZ_Block,2,1),sproffset(a0)

.chkgone:
		lea	(flagworkcnt).w,a2
		moveq	#0,d0
		move.b	cdsts(a0),d0
		beq.s	loc_BF6E
		bclr	#7,2(a2,d0.w)
		bset	#0,2(a2,d0.w)
		bne.w	frameout

loc_BF6E:	; Routine 2
		tst.b	objoff_32(a0)
		bne.w	loc_C046
		moveq	#0,d1
		move.b	sprhsize(a0),d1
		addi.w	#$B,d1
		move.w	#$10,d2
		move.w	#$11,d3
		move.w	xposi(a0),d4
		bsr.w	loc_C186
		cmpi.w	#(id_MZ<<8)+0,(stageno).w ; is the level MZ act 1?
		bne.s	loc_BFC6	; if not, branch
		bclr	#7,userflag(a0)
		move.w	xposi(a0),d0
		cmpi.w	#$A20,d0
		blo.s	loc_BFC6
		cmpi.w	#$AA1,d0
		bhs.s	loc_BFC6
		move.w	(rideposi).w,d0
		subi.w	#$1C,d0
		move.w	d0,yposi(a0)
		bset	#7,(rideposi).w
		bset	#7,userflag(a0)

loc_BFC6:
		out_of_range.s	loc_BFE6
		bra.w	actionsub
; ===========================================================================

loc_BFE6:
		out_of_range.s	loc_C016,objoff_34(a0)
		move.w	objoff_34(a0),xposi(a0)
		move.w	objoff_36(a0),yposi(a0)
		move.b	#4,r_no0(a0)
		bra.s	loc_C02C
; ===========================================================================

loc_C016:
		lea	(flagworkcnt).w,a2
		moveq	#0,d0
		move.b	cdsts(a0),d0
		beq.s	loc_C028
		bclr	#0,2(a2,d0.w)

loc_C028:
		bra.w	frameout
; ===========================================================================

loc_C02C:	; Routine 4
		bsr.w	scronchk2
		beq.s	locret_C044
		move.b	#2,r_no0(a0)
		clr.b	objoff_32(a0)
		clr.w	xspeed(a0)
		clr.w	yspeed(a0)

locret_C044:
		rts
; ===========================================================================

loc_C046:
		move.w	xposi(a0),-(sp)
		cmpi.b	#4,obSolid(a0)
		bhs.s	loc_C056
		bsr.w	speedset2

loc_C056:
		btst	#1,cddat(a0)
		beq.s	loc_C0A0
		addi.w	#$18,yspeed(a0)
		jsr	(emycol_d).l
		tst.w	d1
		bpl.w	loc_C09E
		add.w	d1,yposi(a0)
		clr.w	yspeed(a0)
		bclr	#1,cddat(a0)
		move.w	(a1),d0
		andi.w	#$3FF,d0
		cmpi.w	#$16A,d0
		blo.s	loc_C09E
		move.w	objoff_30(a0),d0
		asr.w	#3,d0
		move.w	d0,xspeed(a0)
		move.b	#1,objoff_32(a0)
		clr.w	yposi+2(a0)

loc_C09E:
		bra.s	loc_C0E6
; ===========================================================================

loc_C0A0:
		tst.w	xspeed(a0)
		beq.w	loc_C0D6
		bmi.s	loc_C0BC
		moveq	#0,d3
		move.b	sprhsize(a0),d3
		jsr	(emycol_r).l
		tst.w	d1		; has block touched a wall?
		bmi.s	PushB_StopPush	; if yes, branch
		bra.s	loc_C0E6
; ===========================================================================

loc_C0BC:
		moveq	#0,d3
		move.b	sprhsize(a0),d3
		not.w	d3
		jsr	(emycol_l).l
		tst.w	d1		; has block touched a wall?
		bmi.s	PushB_StopPush	; if yes, branch
		bra.s	loc_C0E6
; ===========================================================================

PushB_StopPush:
		clr.w	xspeed(a0)		; stop block moving
		bra.s	loc_C0E6
; ===========================================================================

loc_C0D6:
		addi.l	#$2001,yposi(a0)
		cmpi.b	#$A0,yposi+3(a0)
		bhs.s	loc_C104

loc_C0E6:
		moveq	#0,d1
		move.b	sprhsize(a0),d1
		addi.w	#$B,d1
		move.w	#$10,d2
		move.w	#$11,d3
		move.w	(sp)+,d4
		bsr.w	loc_C186
		bsr.s	PushB_ChkLava
		bra.w	loc_BFC6
; ===========================================================================

loc_C104:
		move.w	(sp)+,d4
		lea	(v_player).w,a1
		bclr	#3,cddat(a1)
		bclr	#3,cddat(a0)
		bra.w	loc_BFE6
; ===========================================================================

PushB_ChkLava:
		cmpi.w	#(id_MZ<<8)+1,(stageno).w ; is the level MZ act 2?
		bne.s	PushB_ChkLava2	; if not, branch
		move.w	#-$20,d2
		cmpi.w	#$DD0,xposi(a0)
		beq.s	PushB_LoadLava
		cmpi.w	#$CC0,xposi(a0)
		beq.s	PushB_LoadLava
		cmpi.w	#$BA0,xposi(a0)
		beq.s	PushB_LoadLava
		rts
; ===========================================================================

PushB_ChkLava2:
		cmpi.w	#(id_MZ<<8)+2,(stageno).w ; is the level MZ act 3?
		bne.s	PushB_NoLava	; if not, branch
		move.w	#$20,d2
		cmpi.w	#$560,xposi(a0)
		beq.s	PushB_LoadLava
		cmpi.w	#$5C0,xposi(a0)
		beq.s	PushB_LoadLava

PushB_NoLava:
		rts
; ===========================================================================

PushB_LoadLava:
		bsr.w	actwkchk
		bne.s	locret_C184
		_move.b	#myogan_act,actno(a1) ; load lava geyser object
		move.w	xposi(a0),xposi(a1)
		add.w	d2,xposi(a1)
		move.w	yposi(a0),yposi(a1)
		addi.w	#$10,yposi(a1)
		move.l	a0,objoff_3C(a1)

locret_C184:
		rts
; ===========================================================================

loc_C186:
		move.b	obSolid(a0),d0
		beq.w	loc_C218
		subq.b	#2,d0
		bne.s	loc_C1AA
		bsr.w	ridechk
		btst	#3,cddat(a1)
		bne.s	loc_C1A4
		clr.b	obSolid(a0)
		rts
; ===========================================================================

loc_C1A4:
		move.w	d4,d2
		bra.w	rideplayset2
; ===========================================================================

loc_C1AA:
		subq.b	#2,d0
		bne.s	loc_C1F2
		bsr.w	speedset2
		addi.w	#$18,yspeed(a0)
		jsr	(emycol_d).l
		tst.w	d1
		bpl.w	locret_C1F0
		add.w	d1,yposi(a0)
		clr.w	yspeed(a0)
		clr.b	obSolid(a0)
		move.w	(a1),d0
		andi.w	#$3FF,d0
		cmpi.w	#$16A,d0
		blo.s	locret_C1F0
		move.w	objoff_30(a0),d0
		asr.w	#3,d0
		move.w	d0,xspeed(a0)
		move.b	#1,objoff_32(a0)
		clr.w	yposi+2(a0)

locret_C1F0:
		rts
; ===========================================================================

loc_C1F2:
		bsr.w	speedset2
		move.w	xposi(a0),d0
		andi.w	#$C,d0
		bne.w	locret_C2E4
		andi.w	#-$10,xposi(a0)
		move.w	xspeed(a0),objoff_30(a0)
		clr.w	xspeed(a0)
		subq.b	#2,obSolid(a0)
		rts
; ===========================================================================

loc_C218:
		bsr.w	atariridechk
		tst.w	d4
		beq.w	locret_C2E4
		bmi.w	locret_C2E4
		tst.b	objoff_32(a0)
		beq.s	loc_C230
		bra.w	locret_C2E4
; ===========================================================================

loc_C230:
		tst.w	d0
		beq.w	locret_C2E4
		bmi.s	loc_C268
		btst	#0,cddat(a1)
		bne.w	locret_C2E4
		move.w	d0,-(sp)
		moveq	#0,d3
		move.b	sprhsize(a0),d3
		jsr	(emycol_r).l
		move.w	(sp)+,d0
		tst.w	d1
		bmi.w	locret_C2E4
		addi.l	#$10000,xposi(a0)
		moveq	#1,d0
		move.w	#$40,d1
		bra.s	loc_C294
; ===========================================================================

loc_C268:
		btst	#0,cddat(a1)
		beq.s	locret_C2E4
		move.w	d0,-(sp)
		moveq	#0,d3
		move.b	sprhsize(a0),d3
		not.w	d3
		jsr	(emycol_l).l
		move.w	(sp)+,d0
		tst.w	d1
		bmi.s	locret_C2E4
		subi.l	#$10000,xposi(a0)
		moveq	#-1,d0
		move.w	#-$40,d1

loc_C294:
		lea	(v_player).w,a1
		add.w	d0,xposi(a1)
		move.w	d1,mspeed(a1)
		move.w	#0,xspeed(a1)
		move.w	d0,-(sp)
		move.w	#sfx_Push,d0
		jsr	(soundset).l	 ; play pushing sound
		move.w	(sp)+,d0
		tst.b	userflag(a0)
		bmi.s	locret_C2E4
		move.w	d0,-(sp)
		jsr	(emycol_d).l
		move.w	(sp)+,d0
		cmpi.w	#4,d1
		ble.s	loc_C2E0
		move.w	#$400,xspeed(a0)
		tst.w	d0
		bpl.s	loc_C2D8
		neg.w	xspeed(a0)

loc_C2D8:
		move.b	#6,obSolid(a0)
		bra.s	locret_C2E4
; ===========================================================================

loc_C2E0:
		add.w	d1,yposi(a0)

locret_C2E4:
		rts

; ---- end _incObj/33 Pushable Blocks.asm
boxpat:	include	"_maps/Pushable Blocks.asm"	; disasm: Map_Push
