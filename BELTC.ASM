; ===========================================================================
; BELTC.ASM
; Original file date 1991-04-28, ROM range 0169D2-016C91 (REV01)
; Layout per The Sonic Code Book, Appendix A (Module Map).
; ===========================================================================

; ---- begin _incObj/6F SBZ Spin Platform Conveyor.asm
; ---------------------------------------------------------------------------
; Object 6F - spinning platforms that move around a conveyor belt (SBZ)
; ---------------------------------------------------------------------------

beltc:	; disasm: SpinConvey
		moveq	#0,d0
		move.b	r_no0(a0),d0
		move.w	SpinC_Index(pc,d0.w),d1
		jsr	SpinC_Index(pc,d1.w)
		out_of_range.s	loc_1629A,objoff_30(a0)

SpinC_Display:
		jmp	(actionsub).l
; ===========================================================================

loc_1629A:
		cmpi.b	#2,(v_act).w	; check if act is 3
		bne.s	SpinC_Act1or2	; if not, branch
		cmpi.w	#-$80,d0
		bhs.s	SpinC_Display

SpinC_Act1or2:
		move.b	objoff_2F(a0),d0
		bpl.s	SpinC_Delete
		andi.w	#$7F,d0
		lea	(kassyaflag0).w,a2
		bclr	#0,(a2,d0.w)

SpinC_Delete:
		jmp	(frameout).l
; ===========================================================================
SpinC_Index:	dc.w SpinC_Main-SpinC_Index
		dc.w loc_163D8-SpinC_Index
; ===========================================================================

SpinC_Main:	; Routine 0
		move.b	userflag(a0),d0
		bmi.w	loc_16380
		addq.b	#2,r_no0(a0)
		move.l	#yukafpat,patbase(a0)
		move.w	#make_art_tile(ArtTile_SBZ_Spinning_Platform,0,0),sproffset(a0)
		move.b	#$10,sprhsize(a0)
		ori.b	#4,actflg(a0)
		move.b	#4,sprpri(a0)
		moveq	#0,d0
		move.b	userflag(a0),d0
		move.w	d0,d1
		lsr.w	#3,d0
		andi.w	#$1E,d0
		lea	SpinC_Data(pc),a2
		adda.w	(a2,d0.w),a2
		move.w	(a2)+,objoff_38(a0)
		move.w	(a2)+,objoff_30(a0)
		move.l	a2,objoff_3C(a0)
		andi.w	#$F,d1
		lsl.w	#2,d1
		move.b	d1,objoff_38(a0)
		move.b	#4,objoff_3A(a0)
		tst.b	(kassyaflag).w
		beq.s	loc_16356
		move.b	#1,objoff_3B(a0)
		neg.b	objoff_3A(a0)
		moveq	#0,d1
		move.b	objoff_38(a0),d1
		add.b	objoff_3A(a0),d1
		cmp.b	objoff_39(a0),d1
		blo.s	loc_16352
		move.b	d1,d0
		moveq	#0,d1
		tst.b	d0
		bpl.s	loc_16352
		move.b	objoff_39(a0),d1
		subq.b	#4,d1

loc_16352:
		move.b	d1,objoff_38(a0)

loc_16356:
		move.w	(a2,d1.w),objoff_34(a0)
		move.w	2(a2,d1.w),objoff_36(a0)
		tst.w	d1
		bne.s	loc_1636C
		move.b	#1,mstno(a0)

loc_1636C:
		cmpi.w	#8,d1
		bne.s	loc_16378
		move.b	#0,mstno(a0)

loc_16378:
		bsr.w	kassyaspdset
		bra.w	loc_163D8
; ===========================================================================

loc_16380:
		move.b	d0,objoff_2F(a0)
		andi.w	#$7F,d0
		lea	(kassyaflag0).w,a2
		bset	#0,(a2,d0.w)
		beq.s	loc_1639A
		jmp	(frameout).l
; ===========================================================================

loc_1639A:
		add.w	d0,d0
		andi.w	#$1E,d0
		addi.w	#ObjPosSBZPlatform_Index-asettbl,d0
		lea	(asettbl).l,a2
		adda.w	(a2,d0.w),a2
		move.w	(a2)+,d1
		movea.l	a0,a1
		bra.s	SpinC_LoadPform
; ===========================================================================

SpinC_Loop:
		jsr	(actwkchk).l
		bne.s	loc_163D0

SpinC_LoadPform:
		_move.b	#beltc_act,actno(a1)
		move.w	(a2)+,xposi(a1)
		move.w	(a2)+,yposi(a1)
		move.w	(a2)+,d0
		move.b	d0,userflag(a1)

loc_163D0:
		dbf	d1,SpinC_Loop

		addq.l	#4,sp
		rts
; ===========================================================================

loc_163D8:	; Routine 2
		lea	(Ani_SpinConvey).l,a1
		jsr	(patchg).l
		tst.b	patno(a0)
		bne.s	loc_16404
		move.w	xposi(a0),-(sp)
		bsr.w	loc_16424
		move.w	#$1B,d1
		move.w	#7,d2
		move.w	d2,d3
		addq.w	#1,d3
		move.w	(sp)+,d4
		bra.w	atariridesub
; ===========================================================================

loc_16404:
		btst	#3,cddat(a0)
		beq.s	loc_16420
		lea	(v_player).w,a1
		bclr	#3,cddat(a1)
		bclr	#3,cddat(a0)
		clr.b	obSolid(a0)

loc_16420:
		bra.w	loc_16424

loc_16424:
		move.w	xposi(a0),d0
		cmp.w	objoff_34(a0),d0
		bne.s	loc_16484
		move.w	yposi(a0),d0
		cmp.w	objoff_36(a0),d0
		bne.s	loc_16484
		moveq	#0,d1
		move.b	objoff_38(a0),d1
		add.b	objoff_3A(a0),d1
		cmp.b	objoff_39(a0),d1
		blo.s	loc_16456
		move.b	d1,d0
		moveq	#0,d1
		tst.b	d0
		bpl.s	loc_16456
		move.b	objoff_39(a0),d1
		subq.b	#4,d1

loc_16456:
		move.b	d1,objoff_38(a0)
		movea.l	objoff_3C(a0),a1
		move.w	(a1,d1.w),objoff_34(a0)
		move.w	2(a1,d1.w),objoff_36(a0)
		tst.w	d1
		bne.s	loc_16474
		move.b	#1,mstno(a0)

loc_16474:
		cmpi.w	#8,d1
		bne.s	loc_16480
		move.b	#0,mstno(a0)

loc_16480:
		bsr.w	kassyaspdset

loc_16484:
		jmp	(speedset2).l

; ===========================================================================
; We need to include animations from here to keep the corner data in this file...
		include	"_anim/SBZ Spin Platform Conveyor.asm"

; ===========================================================================
; Conveyor belt corner target coordinate definitions.
; Each group corresponds to the lower nybble of the given subtype.
; Format:
; 	dc.w number of entries, times 4
; 	dc.w base X position (used for out_of_range check)
; 	dc.w entries...
; Entries consist of a target X position and target Y position.

SpinC_Data:	dc.w .group0-SpinC_Data
		dc.w .group1-SpinC_Data
		dc.w .group2-SpinC_Data
		dc.w .group3-SpinC_Data
		dc.w .group4-SpinC_Data
		dc.w .group5-SpinC_Data

.group0:
		.baseX_0: = $E80
		.baseY_0: = $358
		dc.w 4*4
		dc.w .baseX_0
		dc.w .baseX_0-$6C, .baseY_0+$18
		dc.w .baseX_0+$6F, .baseY_0-$56
		dc.w .baseX_0+$6F, .baseY_0-$18
		dc.w .baseX_0-$6C, .baseY_0+$56

.group1:
		.baseX_1: = $F80
		.baseY_1: = $2C8
		dc.w 4*4
		dc.w .baseX_1
		dc.w .baseX_1-$6C, .baseY_1+$18
		dc.w .baseX_1+$6F, .baseY_1-$56
		dc.w .baseX_1+$6F, .baseY_1-$18
		dc.w .baseX_1-$6C, .baseY_1+$56

.group2:
		.baseX_2: = $1080
		.baseY_2: = $228
		dc.w 4*4
		dc.w .baseX_2
		dc.w .baseX_2-$6C, .baseY_2+$48
		dc.w .baseX_2+$6F, .baseY_2-$26
		dc.w .baseX_2+$6F, .baseY_2+$18
		dc.w .baseX_2-$6C, .baseY_2+$86

.group3:
		.baseX_3: = $F80
		.baseY_3: = $558
		dc.w 4*4
		dc.w .baseX_3
		dc.w .baseX_3-$6C, .baseY_3+$18
		dc.w .baseX_3+$6F, .baseY_3-$56
		dc.w .baseX_3+$6F, .baseY_3-$18
		dc.w .baseX_3-$6C, .baseY_3+$56

.group4:
		.baseX_4: = $1B80
		.baseY_4: = $658
		dc.w 4*4
		dc.w .baseX_4
		dc.w .baseX_4-$6C, .baseY_4+$18
		dc.w .baseX_4+$6F, .baseY_4-$56
		dc.w .baseX_4+$6F, .baseY_4-$18
		dc.w .baseX_4-$6C, .baseY_4+$56

.group5:
		.baseX_5: = $1C80
		.baseY_5: = $5C8
		dc.w 4*4
		dc.w .baseX_5
		dc.w .baseX_5-$6C, .baseY_5+$18
		dc.w .baseX_5+$6F, .baseY_5-$56
		dc.w .baseX_5+$6F, .baseY_5-$18
		dc.w .baseX_5-$6C, .baseY_5+$56

		even
; ---- end _incObj/6F SBZ Spin Platform Conveyor.asm
