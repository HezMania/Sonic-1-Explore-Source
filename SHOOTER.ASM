; ===========================================================================
; SHOOTER.ASM
; Original file date 1991-04-25, ROM range 016DD0-01709B (REV01)
; Layout per The Sonic Code Book, Appendix A (Module Map).
; ===========================================================================

; ---- begin _incObj/72 Teleporter.asm
; ---------------------------------------------------------------------------
; Object 72 - teleporter (SBZ)
; ---------------------------------------------------------------------------

shooter:	; disasm: Teleport
		moveq	#0,d0
		move.b	r_no0(a0),d0
		move.w	Tele_Index(pc,d0.w),d1
		jsr	Tele_Index(pc,d1.w)
		out_of_range.s	.delete
		rts

.delete:
		jmp	(frameout).l
; ===========================================================================
Tele_Index:	dc.w Tele_Main-Tele_Index
		dc.w loc_166C8-Tele_Index
		dc.w loc_1675E-Tele_Index
		dc.w loc_16798-Tele_Index
; ===========================================================================

Tele_Main:	; Routine 0
		addq.b	#2,r_no0(a0)
		move.b	userflag(a0),d0
		add.w	d0,d0
		andi.w	#$1E,d0
		lea	Tele_Data(pc),a2
		adda.w	(a2,d0.w),a2
		move.w	(a2)+,objoff_3A(a0)
		move.l	a2,objoff_3C(a0)
		move.w	(a2)+,objoff_36(a0)
		move.w	(a2)+,objoff_38(a0)

loc_166C8:	; Routine 2
		lea	(v_player).w,a1
		move.w	xposi(a1),d0
		sub.w	xposi(a0),d0
		btst	#0,cddat(a0)
		beq.s	loc_166E0
		addi.w	#$F,d0

loc_166E0:
		cmpi.w	#$10,d0
		bhs.s	locret_1675C
		move.w	yposi(a1),d1
		sub.w	yposi(a0),d1
		addi.w	#$20,d1
		cmpi.w	#$40,d1
		bhs.s	locret_1675C
		tst.b	(playerflag).w
		bne.s	locret_1675C
		cmpi.b	#7,userflag(a0)
		bne.s	loc_1670E
		cmpi.w	#50,(plring).w
		blo.s	locret_1675C

loc_1670E:
		addq.b	#2,r_no0(a0)
		move.b	#$81,(playerflag).w ; lock controls and disable object interaction
		move.b	#id_Roll,mstno(a1) ; use Sonic's rolling animation
		move.w	#$800,mspeed(a1)
		move.w	#0,xspeed(a1)
		move.w	#0,yspeed(a1)
		bclr	#5,cddat(a0)
		bclr	#5,cddat(a1)
		bset	#1,cddat(a1)
		move.w	xposi(a0),xposi(a1)
		move.w	yposi(a0),yposi(a1)
		clr.b	objoff_32(a0)
		move.w	#sfx_Roll,d0
		jsr	(soundset).l	; play Sonic rolling sound

locret_1675C:
		rts
; ===========================================================================

loc_1675E:	; Routine 4
		lea	(v_player).w,a1
		move.b	objoff_32(a0),d0
		addq.b	#2,objoff_32(a0)
		jsr	(sinset).l
		asr.w	#5,d0
		move.w	yposi(a0),d2
		sub.w	d0,d2
		move.w	d2,yposi(a1)
		cmpi.b	#$80,objoff_32(a0)
		bne.s	locret_16796
		bsr.w	sub_1681C
		addq.b	#2,r_no0(a0)
		move.w	#sfx_Teleport,d0
		jsr	(soundset).l	; play teleport sound

locret_16796:
		rts
; ===========================================================================

loc_16798:	; Routine 6
		addq.l	#4,sp
		lea	(v_player).w,a1
		subq.b	#1,objoff_2E(a0)
		bpl.s	loc_167DA
		move.w	objoff_36(a0),xposi(a1)
		move.w	objoff_38(a0),yposi(a1)
		moveq	#0,d1
		move.b	objoff_3A(a0),d1
		addq.b	#4,d1
		cmp.b	objoff_3B(a0),d1
		blo.s	loc_167C2
		moveq	#0,d1
		bra.s	loc_16800
; ===========================================================================

loc_167C2:
		move.b	d1,objoff_3A(a0)
		movea.l	objoff_3C(a0),a2
		move.w	(a2,d1.w),objoff_36(a0)
		move.w	2(a2,d1.w),objoff_38(a0)
		bra.w	sub_1681C
; ===========================================================================

loc_167DA:
		move.l	xposi(a1),d2
		move.l	yposi(a1),d3
		move.w	xspeed(a1),d0
		ext.l	d0
		asl.l	#8,d0
		add.l	d0,d2
		move.w	yspeed(a1),d0
		ext.l	d0
		asl.l	#8,d0
		add.l	d0,d3
		move.l	d2,xposi(a1)
		move.l	d3,yposi(a1)
		rts
; ===========================================================================

loc_16800:
		andi.w	#$7FF,yposi(a1)
		clr.b	r_no0(a0)
		clr.b	(playerflag).w
		move.w	#0,xspeed(a1)
	if CB_TubeLaunch
		btst	#bitUp,(swdata1).w
		beq.s	.drop
		move.w	#-$800,yspeed(a1)
		tst.b	userflag(a0)
		beq.s	.exit
		move.w	#-$C00,yspeed(a1)
.exit:
		rts
.drop:
	endif
		move.w	#$200,yspeed(a1)
		rts

; ||||||||||||||| S U B R O U T I N E |||||||||||||||||||||||||||||||||||||||


sub_1681C:
		moveq	#0,d0
		move.w	#$1000,d2
		move.w	objoff_36(a0),d0
		sub.w	xposi(a1),d0
		bge.s	loc_16830
		neg.w	d0
		neg.w	d2

loc_16830:
		moveq	#0,d1
		move.w	#$1000,d3
		move.w	objoff_38(a0),d1
		sub.w	yposi(a1),d1
		bge.s	loc_16844
		neg.w	d1
		neg.w	d3

loc_16844:
		cmp.w	d0,d1
		blo.s	loc_1687A
		moveq	#0,d1
		move.w	objoff_38(a0),d1
		sub.w	yposi(a1),d1
		swap	d1
		divs.w	d3,d1
		moveq	#0,d0
		move.w	objoff_36(a0),d0
		sub.w	xposi(a1),d0
		beq.s	loc_16866
		swap	d0
		divs.w	d1,d0

loc_16866:
		move.w	d0,xspeed(a1)
		move.w	d3,yspeed(a1)
		tst.w	d1
		bpl.s	loc_16874
		neg.w	d1

loc_16874:
		move.w	d1,objoff_2E(a0)
		rts
; ===========================================================================

loc_1687A:
		moveq	#0,d0
		move.w	objoff_36(a0),d0
		sub.w	xposi(a1),d0
		swap	d0
		divs.w	d2,d0
		moveq	#0,d1
		move.w	objoff_38(a0),d1
		sub.w	yposi(a1),d1
		beq.s	loc_16898
		swap	d1
		divs.w	d0,d1

loc_16898:
		move.w	d1,yspeed(a1)
		move.w	d2,xspeed(a1)
		tst.w	d0
		bpl.s	loc_168A6
		neg.w	d0

loc_168A6:
		move.w	d0,objoff_2E(a0)
		rts
; End of function sub_1681C

; ===========================================================================
Tele_Data:	dc.w .type00-Tele_Data, .type01-Tele_Data, .type02-Tele_Data
		dc.w .type03-Tele_Data, .type04-Tele_Data, .type05-Tele_Data
		dc.w .type06-Tele_Data, .type07-Tele_Data
.type00:	dc.w 4,	$794, $98C
.type01:	dc.w 4,	$94, $38C
.type02:	dc.w $1C, $794,	$2E8
		dc.w $7A4, $2C0, $7D0
		dc.w $2AC, $858, $2AC
		dc.w $884, $298, $894
		dc.w $270, $894, $190
.type03:	dc.w 4,	$894, $690
.type04:	dc.w $1C, $1194, $470
		dc.w $1184, $498, $1158
		dc.w $4AC, $FD0, $4AC
		dc.w $FA4, $4C0, $F94
		dc.w $4E8, $F94, $590
.type05:	dc.w 4,	$1294, $490
.type06:	dc.w $1C, $1594, $FFE8
		dc.w $1584, $FFC0, $1560
		dc.w $FFAC, $14D0, $FFAC
		dc.w $14A4, $FF98, $1494
		dc.w $FF70, $1494, $FD90
.type07:	dc.w 4,	$894, $90

; ---- end _incObj/72 Teleporter.asm
