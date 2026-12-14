; ===========================================================================
; SPRSCR.ASM
; Original file date 1991-04-23, ROM range 01B904-01C139 (REV01)
; Layout per The Sonic Code Book, Appendix A (Module Map).
; ===========================================================================


; ---------------------------------------------------------------------------
; Subroutine to show the special stage layout
; ---------------------------------------------------------------------------

; ||||||||||||||| S U B R O U T I N E |||||||||||||||||||||||||||||||||||||||


sprscr:	; disasm: SS_ShowLayout
		bsr.w	SS_AniWallsRings
		bsr.w	SS_AniItems
		move.w	d5,-(sp)
		lea	(v_ssbuffer3).w,a1
		move.b	(rotdir).w,d0
		andi.b	#$FC,d0
		jsr	(sinset).l
		move.w	d0,d4
		move.w	d1,d5
		muls.w	#$18,d4
		muls.w	#$18,d5
		moveq	#0,d2
		move.w	(scra_h_posit).w,d2
		divu.w	#$18,d2
		swap	d2
		neg.w	d2
		addi.w	#-$B4,d2
		moveq	#0,d3
		move.w	(scra_v_posit).w,d3
		divu.w	#$18,d3
		swap	d3
		neg.w	d3
		addi.w	#-$B4,d3
		move.w	#$10-1,d7

loc_1B19E:
		movem.w	d0-d2,-(sp)
		movem.w	d0-d1,-(sp)
		neg.w	d0
		muls.w	d2,d1
		muls.w	d3,d0
		move.l	d0,d6
		add.l	d1,d6
		movem.w	(sp)+,d0-d1
		muls.w	d2,d0
		muls.w	d3,d1
		add.l	d0,d1
		move.l	d6,d2
		move.w	#$F,d6

loc_1B1C0:
		move.l	d2,d0
		asr.l	#8,d0
		move.w	d0,(a1)+
		move.l	d1,d0
		asr.l	#8,d0
		move.w	d0,(a1)+
		add.l	d5,d2
		add.l	d4,d1
		dbf	d6,loc_1B1C0

		movem.w	(sp)+,d0-d2
		addi.w	#$18,d3
		dbf	d7,loc_1B19E

		move.w	(sp)+,d5
.sprscre:				; original name (disasm: loc_1B1C0+$22)
		lea	(v_ssbuffer1).l,a0
		moveq	#0,d0
		move.w	(scra_v_posit).w,d0
		divu.w	#$18,d0
		mulu.w	#$80,d0
		adda.l	d0,a0
		moveq	#0,d0
		move.w	(scra_h_posit).w,d0
		divu.w	#$18,d0
		adda.w	d0,a0
		lea	(v_ssbuffer3).w,a4
		move.w	#$10-1,d7

; SPRSCR 141-183. Emit the same renderer for both directions. Reverse
; the grid and its precomputed coordinate pairs together on alternate frames.
SSGridCell:	macro skipcell
		beq.s	skipcell
		cmpi.b	#$4E,d0
		bhi.s	skipcell
		move.w	(a4),d3
		addi.w	#$120,d3
		cmpi.w	#$70,d3
		blo.s	skipcell
		cmpi.w	#$1D0,d3
		bhs.s	skipcell
		move.w	2(a4),d2
		addi.w	#$F0,d2
		cmpi.w	#$70,d2
		blo.s	skipcell
		cmpi.w	#$170,d2
		bhs.s	skipcell
		lea	(v_ssblocktypes).l,a5
		lsl.w	#3,d0
		lea	(a5,d0.w),a5
		movea.l	(a5)+,a1
		move.w	(a5)+,d1
		add.w	d1,d1
		adda.w	(a1,d1.w),a1
		movea.w	(a5)+,a3
		moveq	#0,d1
		move.b	(a1)+,d1
		subq.b	#1,d1
		bmi.s	skipcell
		jsr	(spatsetsub).l
		endm

	if CB_ReverseWalls
CBSSGrid:
		btst	#0,(v_vbla_byte).w
		beq.w	loc_1B20C
		lea	15*$80+16(a0),a0
		lea	255*4(a4),a4
CBSSBackRow:
		move.w	#$F,d6
CBSSBackCell:
		moveq	#0,d0
		move.b	-(a0),d0
		SSGridCell CBSSBackNext
CBSSBackNext:
		subq.w	#4,a4
		dbf	d6,CBSSBackCell
		lea	-$70(a0),a0
		dbf	d7,CBSSBackRow
		bra.w	CBSSGridEnd
	endif
loc_1B20C:
		move.w	#$F,d6

loc_1B210:
		moveq	#0,d0
		move.b	(a0)+,d0
		SSGridCell loc_1B268

loc_1B268:
		addq.w	#4,a4
		dbf	d6,loc_1B210

		lea	$70(a0),a0
		dbf	d7,loc_1B20C
	if CB_ReverseWalls
CBSSGridEnd:
	endif

		move.b	d5,(linkdata).w
		cmpi.b	#$50,d5
		beq.s	loc_1B288
		move.l	#0,(a2)
		rts
; ===========================================================================

loc_1B288:
		move.b	#0,-5(a2)
		rts
; End of function SS_ShowLayout

; ---------------------------------------------------------------------------
; Subroutine to animate walls and rings in the special stage
; ---------------------------------------------------------------------------

; ||||||||||||||| S U B R O U T I N E |||||||||||||||||||||||||||||||||||||||


SS_AniWallsRings:
		lea	(v_ssblocktypes+$C).l,a1
		moveq	#0,d0
		move.b	(rotdir).w,d0
		lsr.b	#2,d0
		andi.w	#$F,d0
		moveq	#$24-1,d1

loc_1B2A4:
		move.w	d0,(a1)
		addq.w	#8,a1
		dbf	d1,loc_1B2A4

		lea	(v_ssblocktypes+5).l,a1
		subq.b	#1,(sys_pattim2).w
		bpl.s	loc_1B2C8
		move.b	#7,(sys_pattim2).w
		addq.b	#1,(sys_patno2).w
		andi.b	#3,(sys_patno2).w

loc_1B2C8:
		move.b	(sys_patno2).w,$1D0(a1)
		subq.b	#1,(sys_pattim3).w
		bpl.s	loc_1B2E4
		move.b	#7,(sys_pattim3).w
		addq.b	#1,(sys_patno3).w
		andi.b	#1,(sys_patno3).w

loc_1B2E4:
		move.b	(sys_patno3).w,d0
		move.b	d0,$138(a1)
		move.b	d0,$160(a1)
		move.b	d0,$148(a1)
		move.b	d0,$150(a1)
		move.b	d0,$1D8(a1)
		move.b	d0,$1E0(a1)
		move.b	d0,$1E8(a1)
		move.b	d0,$1F0(a1)
		move.b	d0,$1F8(a1)
		move.b	d0,$200(a1)
		subq.b	#1,(sys_pattim4).w
		bpl.s	loc_1B326
		move.b	#4,(sys_pattim4).w
		addq.b	#1,(sys_patno4).w
		andi.b	#3,(sys_patno4).w

loc_1B326:
		move.b	(sys_patno4).w,d0
		move.b	d0,$168(a1)
		move.b	d0,$170(a1)
		move.b	d0,$178(a1)
		move.b	d0,$180(a1)
		subq.b	#1,(sys_pattim).w
		bpl.s	loc_1B350
		move.b	#7,(sys_pattim).w
		subq.b	#1,(sys_patno).w
		andi.b	#7,(sys_patno).w

loc_1B350:
		lea	(v_ssblocktypes+$16).l,a1
		lea	(SS_WaRiVramSet).l,a0
		moveq	#0,d0
		move.b	(sys_patno).w,d0
		add.w	d0,d0
		lea	(a0,d0.w),a0
		move.w	(a0),(a1)
		move.w	2(a0),8(a1)
		move.w	4(a0),$10(a1)
		move.w	6(a0),$18(a1)
		move.w	8(a0),$20(a1)
		move.w	$A(a0),$28(a1)
		move.w	$C(a0),$30(a1)
		move.w	$E(a0),$38(a1)
		adda.w	#$20,a0
		adda.w	#$48,a1
		move.w	(a0),(a1)
		move.w	2(a0),8(a1)
		move.w	4(a0),$10(a1)
		move.w	6(a0),$18(a1)
		move.w	8(a0),$20(a1)
		move.w	$A(a0),$28(a1)
		move.w	$C(a0),$30(a1)
		move.w	$E(a0),$38(a1)
		adda.w	#$20,a0
		adda.w	#$48,a1
		move.w	(a0),(a1)
		move.w	2(a0),8(a1)
		move.w	4(a0),$10(a1)
		move.w	6(a0),$18(a1)
		move.w	8(a0),$20(a1)
		move.w	$A(a0),$28(a1)
		move.w	$C(a0),$30(a1)
		move.w	$E(a0),$38(a1)
		adda.w	#$20,a0
		adda.w	#$48,a1
		move.w	(a0),(a1)
		move.w	2(a0),8(a1)
		move.w	4(a0),$10(a1)
		move.w	6(a0),$18(a1)
		move.w	8(a0),$20(a1)
		move.w	$A(a0),$28(a1)
		move.w	$C(a0),$30(a1)
		move.w	$E(a0),$38(a1)
		adda.w	#$20,a0
		adda.w	#$48,a1
		rts
; End of function SS_AniWallsRings

; ===========================================================================
SS_WaRiVramSet:	dc.w $142, $6142, $142,	$142, $142, $142, $142,	$6142
		dc.w $142, $6142, $142,	$142, $142, $142, $142,	$6142
		dc.w $2142, $142, $2142, $2142,	$2142, $2142, $2142, $142
		dc.w $2142, $142, $2142, $2142,	$2142, $2142, $2142, $142
		dc.w $4142, $2142, $4142, $4142, $4142,	$4142, $4142, $2142
		dc.w $4142, $2142, $4142, $4142, $4142,	$4142, $4142, $2142
		dc.w $6142, $4142, $6142, $6142, $6142,	$6142, $6142, $4142
		dc.w $6142, $4142, $6142, $6142, $6142,	$6142, $6142, $4142
; ---------------------------------------------------------------------------
; Subroutine to remove items when you collect them in the special stage
; ---------------------------------------------------------------------------

; ||||||||||||||| S U B R O U T I N E |||||||||||||||||||||||||||||||||||||||


scrwkchk:	; disasm: SS_RemoveCollectedItem
		lea	(v_ssitembuffer).l,a2
		move.w	#(v_ssitembuffer_end-v_ssitembuffer)/8-1,d0

loc_1B4C4:
		tst.b	(a2)
		beq.s	locret_1B4CE
		addq.w	#8,a2
		dbf	d0,loc_1B4C4

locret_1B4CE:
		rts
; End of function SS_RemoveCollectedItem

; ---------------------------------------------------------------------------
; Subroutine to animate special stage items when you touch them
; ---------------------------------------------------------------------------

; ||||||||||||||| S U B R O U T I N E |||||||||||||||||||||||||||||||||||||||


SS_AniItems:
		lea	(v_ssitembuffer).l,a0
		move.w	#(v_ssitembuffer_end-v_ssitembuffer)/8-1,d7

loc_1B4DA:
		moveq	#0,d0
		move.b	(a0),d0
		beq.s	loc_1B4E8
		lsl.w	#2,d0
		movea.l	SS_AniIndex-4(pc,d0.w),a1
		jsr	(a1)

loc_1B4E8:
		addq.w	#8,a0

loc_1B4EA:
		dbf	d7,loc_1B4DA

		rts
; End of function SS_AniItems

; ===========================================================================
SS_AniIndex:	dc.l SS_AniRingSparks
		dc.l SS_AniBumper
		dc.l SS_Ani1Up
		dc.l SS_AniReverse
		dc.l SS_AniEmeraldSparks
		dc.l SS_AniGlassBlock
; ===========================================================================

SS_AniRingSparks:
		subq.b	#1,2(a0)
		bpl.s	locret_1B530
		move.b	#5,2(a0)
		moveq	#0,d0
		move.b	3(a0),d0
		addq.b	#1,3(a0)
		movea.l	4(a0),a1
		move.b	SS_AniRingData(pc,d0.w),d0
		move.b	d0,(a1)
		bne.s	locret_1B530
		clr.l	(a0)
		clr.l	4(a0)

locret_1B530:
		rts
; ===========================================================================
SS_AniRingData:	dc.b $42, $43, $44, $45, 0, 0
; ===========================================================================

SS_AniBumper:
		subq.b	#1,2(a0)
		bpl.s	locret_1B566
		move.b	#7,2(a0)
		moveq	#0,d0
		move.b	3(a0),d0
		addq.b	#1,3(a0)
		movea.l	4(a0),a1
		move.b	SS_AniBumpData(pc,d0.w),d0
		bne.s	loc_1B564
		clr.l	(a0)
		clr.l	4(a0)
		move.b	#$25,(a1)
		rts
; ===========================================================================

loc_1B564:
		move.b	d0,(a1)

locret_1B566:
		rts
; ===========================================================================
SS_AniBumpData:	dc.b $32, $33, $32, $33, 0, 0
; ===========================================================================

SS_Ani1Up:
		subq.b	#1,2(a0)
		bpl.s	locret_1B596
		move.b	#5,2(a0)
		moveq	#0,d0
		move.b	3(a0),d0
		addq.b	#1,3(a0)
		movea.l	4(a0),a1
		move.b	SS_Ani1UpData(pc,d0.w),d0
		move.b	d0,(a1)
		bne.s	locret_1B596
		clr.l	(a0)
		clr.l	4(a0)

locret_1B596:
		rts
; ===========================================================================
SS_Ani1UpData:	dc.b $46, $47, $48, $49, 0, 0
; ===========================================================================

SS_AniReverse:
		subq.b	#1,2(a0)
		bpl.s	locret_1B5CC
		move.b	#7,2(a0)
		moveq	#0,d0
		move.b	3(a0),d0
		addq.b	#1,3(a0)
		movea.l	4(a0),a1
		move.b	SS_AniRevData(pc,d0.w),d0
		bne.s	loc_1B5CA
		clr.l	(a0)
		clr.l	4(a0)
		move.b	#$2B,(a1)
		rts
; ===========================================================================

loc_1B5CA:
		move.b	d0,(a1)

locret_1B5CC:
		rts
; ===========================================================================
SS_AniRevData:	dc.b $2B, $31, $2B, $31, 0, 0
; ===========================================================================

SS_AniEmeraldSparks:
		subq.b	#1,2(a0)
		bpl.s	locret_1B60C
		move.b	#5,2(a0)
		moveq	#0,d0
		move.b	3(a0),d0
		addq.b	#1,3(a0)
		movea.l	4(a0),a1
		move.b	SS_AniEmerData(pc,d0.w),d0
		move.b	d0,(a1)
		bne.s	locret_1B60C
		clr.l	(a0)
		clr.l	4(a0)
		move.b	#4,(v_player+r_no0).w
		move.w	#sfx_SSGoal,d0
		jsr	(soundset).l	; play special stage GOAL sound

locret_1B60C:
		rts
; ===========================================================================
SS_AniEmerData:	dc.b $46, $47, $48, $49, 0, 0
; ===========================================================================

SS_AniGlassBlock:
		subq.b	#1,2(a0)
		bpl.s	locret_1B640
		move.b	#1,2(a0)
		moveq	#0,d0
		move.b	3(a0),d0
		addq.b	#1,3(a0)
		movea.l	4(a0),a1
		move.b	SS_AniGlassData(pc,d0.w),d0
		move.b	d0,(a1)
		bne.s	locret_1B640
		move.b	4(a0),(a1)
		clr.l	(a0)
		clr.l	4(a0)

locret_1B640:
		rts
; ===========================================================================
SS_AniGlassData:dc.b $4B, $4C, $4D, $4E, $4B, $4C, $4D,	$4E, 0,	0

; ---------------------------------------------------------------------------
	if CB_TestStages
; The test maps bypass emerald selection and never advance the six-stage index.
; Values 1..22 are all safe wall IDs in the final renderer. No invented goals.
CBSS_Load:
		lea	(v_ssbuffer2).l,a1
		btst	#bitB,(cbSSActive).w
		beq.s	.field
		move.w	#(32+14+18)*24-32,(v_player+xposi).w
		move.w	#(32+14+20)*24-80,(v_player+yposi).w
		move.w	#4096/4-1,d1
.blank:
		clr.l	(a1)+
		dbf	d1,.blank
		lea	(v_ssbuffer2+14*64+14).l,a1
		lea	(CBSS_Early).l,a0
		moveq	#36-1,d1
.row:
		moveq	#36/4-1,d2
.copy:
		move.l	(a0)+,(a1)+
		dbf	d2,.copy
		lea	64-36(a1),a1
		dbf	d1,.row
		bra.w	SS_PadLayout
.field:
		move.w	#(32+33)*24-32,(v_player+xposi).w
		move.w	#(32+32)*24-80,(v_player+yposi).w
		lea	(CBSS_Field).l,a0
		move.w	#4096/4-1,d1
.fill:
		move.l	(a0)+,(a1)+
		dbf	d1,.fill
		bra.w	SS_PadLayout
	endif

; Special stage layout pointers
; ---------------------------------------------------------------------------
SS_LayoutIndex:
		dc.l rotmaptbl0
		dc.l rotmaptbl1
		dc.l rotmaptbl2
		dc.l rotmaptbl3
		dc.l rotmaptbl4
		dc.l rotmaptbl5
		even

; ---------------------------------------------------------------------------
; Special stage start locations
; ---------------------------------------------------------------------------
SS_StartLoc:
; ---- begin _inc/Start Location Array - Special Stages.asm
; ---------------------------------------------------------------------------
; Special stage start locations
; ---------------------------------------------------------------------------

		binclude	"startpos/ss1.bin"
		binclude	"startpos/ss2.bin"
		binclude	"startpos/ss3.bin"
		binclude	"startpos/ss4.bin"
		binclude	"startpos/ss5.bin"
		binclude	"startpos/ss6.bin"
		even

; ---- end _inc/Start Location Array - Special Stages.asm

; ---------------------------------------------------------------------------
; Subroutine to load special stage layout
; ---------------------------------------------------------------------------

; ||||||||||||||| S U B R O U T I N E |||||||||||||||||||||||||||||||||||||||


sprmapset:	; disasm: SS_Load
	if CB_TestStages
		tst.b	(cbSSActive).w
		bne.w	CBSS_Load
	endif
		moveq	#0,d0
		move.b	(spstageno).w,d0 ; load number of last special stage entered
		addq.b	#1,(spstageno).w
		cmpi.b	#6,(spstageno).w
		blo.s	SS_ChkEmldNum
		move.b	#0,(spstageno).w ; reset if higher than 6

SS_ChkEmldNum:
		cmpi.b	#6,(chaoscnt).w ; do you have all emeralds?
		beq.s	SS_LoadData	; if yes, branch
		moveq	#0,d1
		move.b	(chaoscnt).w,d1
		subq.b	#1,d1
		blo.s	SS_LoadData
		lea	(chaosflag).w,a3 ; check which emeralds you have

SS_ChkEmldLoop:	
		cmp.b	(a3,d1.w),d0
		bne.s	SS_ChkEmldRepeat
		bra.s	sprmapset
; ===========================================================================

SS_ChkEmldRepeat:
		dbf	d1,SS_ChkEmldLoop

SS_LoadData:
		; Load player position data
		lsl.w	#2,d0
		lea	SS_StartLoc(pc,d0.w),a1
		move.w	(a1)+,(v_player+xposi).w
		move.w	(a1)+,(v_player+yposi).w

		; Load layout data
	if CB_TestStages
		lea	SS_LayoutIndex(pc),a0
		movea.l	(a0,d0.w),a0
	else
		movea.l	SS_LayoutIndex(pc,d0.w),a0
	endif
		lea	(v_ssbuffer2).l,a1
		move.w	#make_art_tile(ArtTile_SS_Background_Clouds,0,FALSE),d0
		jsr	(mapdevr).l

SS_PadLayout:
		; Clear everything from v_ssbuffer1 to v_ssbuffer2
		lea	(v_ssbuffer1).l,a1
		move.w	#(v_ssbuffer2-v_ssbuffer1)/4-1,d0

SS_ClrRAM3:
		clr.l	(a1)+
		dbf	d0,SS_ClrRAM3

		; Copy $1000 of data from v_ssbuffer2 to v_ssblockbuffer,
		; inserting $40 bytes of padding for every $40 bytes copied.
		lea	(v_ssblockbuffer).l,a1
		lea	(v_ssbuffer2).l,a0
		moveq	#(v_ssblockbuffer_end-v_ssblockbuffer)/$80-1,d1

loc_1B6F6:
		moveq	#$40-1,d2

loc_1B6F8:
		move.b	(a0)+,(a1)+
		dbf	d2,loc_1B6F8

		lea	$40(a1),a1
		dbf	d1,loc_1B6F6

		lea	(v_ssblocktypes+8).l,a1
		lea	(SS_MapIndex).l,a0
		moveq	#(SS_MapIndex_End-SS_MapIndex)/6-1,d1

loc_1B714:
		move.l	(a0)+,(a1)+
		move.w	#0,(a1)+
		move.b	-4(a0),-1(a1)
		move.w	(a0)+,(a1)+
		dbf	d1,loc_1B714

		lea	(v_ssitembuffer).l,a1
		move.w	#(v_ssitembuffer_end-v_ssitembuffer)/4-1,d1

loc_1B730:

		clr.l	(a1)+
		dbf	d1,loc_1B730

		rts
; End of function SS_Load

; ===========================================================================

SS_MapIndex:
; ---- begin _inc/Special Stage Mappings & VRAM Pointers.asm
; ---------------------------------------------------------------------------
; Special stage mappings and VRAM pointers
; ---------------------------------------------------------------------------
specialStageData: macro frame,mappings,palette,vram
		dc.l	mappings|(frame<<24)
		dc.w	make_art_tile(vram,palette,0)
		endm

		specialStageData	0, metpat,   0, ArtTile_SS_Wall
		specialStageData	0, metpat,   0, ArtTile_SS_Wall
		specialStageData	0, metpat,   0, ArtTile_SS_Wall
		specialStageData	0, metpat,   0, ArtTile_SS_Wall
		specialStageData	0, metpat,   0, ArtTile_SS_Wall
		specialStageData	0, metpat,   0, ArtTile_SS_Wall
		specialStageData	0, metpat,   0, ArtTile_SS_Wall
		specialStageData	0, metpat,   0, ArtTile_SS_Wall
		specialStageData	0, metpat,   0, ArtTile_SS_Wall
		specialStageData	0, metpat,   1, ArtTile_SS_Wall
		specialStageData	0, metpat,   1, ArtTile_SS_Wall
		specialStageData	0, metpat,   1, ArtTile_SS_Wall
		specialStageData	0, metpat,   1, ArtTile_SS_Wall
		specialStageData	0, metpat,   1, ArtTile_SS_Wall
		specialStageData	0, metpat,   1, ArtTile_SS_Wall
		specialStageData	0, metpat,   1, ArtTile_SS_Wall
		specialStageData	0, metpat,   1, ArtTile_SS_Wall
		specialStageData	0, metpat,   1, ArtTile_SS_Wall
		specialStageData	0, metpat,   2, ArtTile_SS_Wall
		specialStageData	0, metpat,   2, ArtTile_SS_Wall
		specialStageData	0, metpat,   2, ArtTile_SS_Wall
		specialStageData	0, metpat,   2, ArtTile_SS_Wall
		specialStageData	0, metpat,   2, ArtTile_SS_Wall
		specialStageData	0, metpat,   2, ArtTile_SS_Wall
		specialStageData	0, metpat,   2, ArtTile_SS_Wall
		specialStageData	0, metpat,   2, ArtTile_SS_Wall
		specialStageData	0, metpat,   2, ArtTile_SS_Wall
		specialStageData	0, metpat,   3, ArtTile_SS_Wall
		specialStageData	0, metpat,   3, ArtTile_SS_Wall
		specialStageData	0, metpat,   3, ArtTile_SS_Wall
		specialStageData	0, metpat,   3, ArtTile_SS_Wall
		specialStageData	0, metpat,   3, ArtTile_SS_Wall
		specialStageData	0, metpat,   3, ArtTile_SS_Wall
		specialStageData	0, metpat,   3, ArtTile_SS_Wall
		specialStageData	0, metpat,   3, ArtTile_SS_Wall
		specialStageData	0, metpat,   3, ArtTile_SS_Wall
		specialStageData	0, bobinpat,      0, ArtTile_SS_Bumper
		specialStageData	0, Map_SS_R,      0, ArtTile_SS_W_Block
		specialStageData	0, Map_SS_R,      0, ArtTile_SS_Goal
		specialStageData	0, Map_SS_R,      0, ArtTile_SS_Extra_Life
		specialStageData	0, Map_SS_Up,     0, ArtTile_SS_Up_Down
		specialStageData	0, Map_SS_Down,   0, ArtTile_SS_Up_Down
		specialStageData	0, Map_SS_R,      1, ArtTile_SS_R_Block
		specialStageData	0, Map_SS_Glass,  0, ArtTile_SS_Red_White_Block
		specialStageData	0, Map_SS_Glass,  0, ArtTile_SS_Glass
		specialStageData	0, Map_SS_Glass,  3, ArtTile_SS_Glass
		specialStageData	0, Map_SS_Glass,  1, ArtTile_SS_Glass
		specialStageData	0, Map_SS_Glass,  2, ArtTile_SS_Glass
		specialStageData	0, Map_SS_R,      0, ArtTile_SS_R_Block
		specialStageData	1, bobinpat,      0, ArtTile_SS_Bumper
		specialStageData	2, bobinpat,      0, ArtTile_SS_Bumper
		specialStageData	0, Map_SS_R,      0, ArtTile_SS_Zone_1
		specialStageData	0, Map_SS_R,      0, ArtTile_SS_Zone_2
		specialStageData	0, Map_SS_R,      0, ArtTile_SS_Zone_3
		specialStageData	0, Map_SS_R,      0, ArtTile_SS_Zone_4
		specialStageData	0, Map_SS_R,      0, ArtTile_SS_Zone_5
		specialStageData	0, Map_SS_R,      0, ArtTile_SS_Zone_6
		specialStageData	0, ringpat,      1, ArtTile_Ring
		specialStageData	0, Map_SS_Chaos3, 0, ArtTile_SS_Emerald
		specialStageData	0, Map_SS_Chaos3, 1, ArtTile_SS_Emerald
		specialStageData	0, Map_SS_Chaos3, 2, ArtTile_SS_Emerald
		specialStageData	0, Map_SS_Chaos3, 3, ArtTile_SS_Emerald
		specialStageData	0, Map_SS_Chaos1, 0, ArtTile_SS_Emerald
		specialStageData	0, Map_SS_Chaos2, 0, ArtTile_SS_Emerald
		specialStageData	0, Map_SS_R,      0, ArtTile_SS_Ghost_Block
		specialStageData	4, ringpat,      1, ArtTile_Ring
		specialStageData	5, ringpat,      1, ArtTile_Ring
		specialStageData	6, ringpat,      1, ArtTile_Ring
		specialStageData	7, ringpat,      1, ArtTile_Ring
		specialStageData	0, Map_SS_Glass,  1, ArtTile_SS_Emerald_Sparkle
		specialStageData	1, Map_SS_Glass,  1, ArtTile_SS_Emerald_Sparkle
		specialStageData	2, Map_SS_Glass,  1, ArtTile_SS_Emerald_Sparkle
		specialStageData	3, Map_SS_Glass,  1, ArtTile_SS_Emerald_Sparkle
		specialStageData	2, Map_SS_R,      0, ArtTile_SS_Ghost_Block
		specialStageData	0, Map_SS_Glass,  0, ArtTile_SS_Glass
		specialStageData	0, Map_SS_Glass,  3, ArtTile_SS_Glass
		specialStageData	0, Map_SS_Glass,  1, ArtTile_SS_Glass
		specialStageData	0, Map_SS_Glass,  2, ArtTile_SS_Glass

; ---- end _inc/Special Stage Mappings & VRAM Pointers.asm
SS_MapIndex_End:

Map_SS_R:	include	"_maps/SS R Block.asm"
Map_SS_Glass:	include	"_maps/SS Glass Block.asm"
Map_SS_Up:	include	"_maps/SS UP Block.asm"
Map_SS_Down:	include	"_maps/SS DOWN Block.asm"
		include	"_maps/SS Chaos Emeralds.asm"
