; ===========================================================================
; SCROLL.ASM
; Original file date 1991-05-15, ROM range 005ECC-0073B5 (REV01)
; Layout per The Sonic Code Book, Appendix A (Module Map).
; ===========================================================================
; ---------------------------------------------------------------------------
; Translated developer comments from the original SCROLL.ASM
; (The Sonic Code Book, Appendices N/O). Line numbers are the original file's.
; Comments tied to a known label are placed inline above that label instead.
; ---------------------------------------------------------------------------
; [SCROLL.ASM:1443] ＺＯＮＥ４＆ＺＯＮＥ５
;     "ZONE4 & ZONE5” (SLZ & SYZ)"
;     (annotates: live)
; [SCROLL.ASM:1467] ＺＯＮＥ３＆ＺＯＮＥ６
;     "ZONE3 & ZONE6"
;     (annotates: inside comment @ 1466-1517 (dead))
; [SCROLL.ASM:1528 / 1674] ＺＯＮＥ１ 山２ / *ＺＯＮＥ１ 山１
;     "ZONE1 mountains 2 / 1"
;     (annotates: live redraw paths)
; [SCROLL.ASM:1551 / 1697] ＺＯＮＥ３ 森 / *ＺＯＮＥ３ 山
;     "ZONE3 forest / mountains"
;     (annotates: headers of dead blocks 1552-1605 / 1698-1751)



	if Revision=0
; ---- begin _inc/LevelSizeLoad & BgScrollSpeed.asm
; ---------------------------------------------------------------------------
; Subroutine to load level boundaries and start locations
; ---------------------------------------------------------------------------

; ||||||||||||||| S U B R O U T I N E |||||||||||||||||||||||||||||||||||||||


scr_set:	; disasm: LevelSizeLoad
		moveq	#0,d0
		move.b	d0,(scrh_flag).w
		move.b	d0,(scrv_flag).w
		move.b	d0,(scr_die).w
		move.b	d0,(scr_timer).w
		move.b	d0,(zone_flag).w
		move.w	(stageno).w,d0
		lsl.b	#6,d0
		lsr.w	#4,d0
		move.w	d0,d1
		add.w	d0,d0
		add.w	d1,d0
		lea	scr_dir_tbl(pc,d0.w),a0 ; load level boundaries
		move.w	(a0)+,d0
		move.w	d0,(scrar_no).w
		move.l	(a0)+,d0
		move.l	d0,(scralim_left).w
		move.l	d0,(scralim_n_left).w
		move.l	(a0)+,d0
		move.l	d0,(scralim_up).w
		move.l	d0,(scralim_n_up).w
		move.w	(scralim_left).w,d0
		addi.w	#$240,d0
		move.w	d0,(scra_h_keep).w
		move.w	#$1010,(scra_h_count).w ; and v_fg_yblock
		move.w	(a0)+,d0
		move.w	d0,(scra_vline).w
		bra.w	playposiset
; ===========================================================================
; ---------------------------------------------------------------------------
; Level size array
; ---------------------------------------------------------------------------
scr_dir_tbl:	; disasm: LevelSizeArray
; ---- begin _inc/LevelSizeArray.asm
; ---------------------------------------------------------------------------
; Level size array
; ---------------------------------------------------------------------------

		;    |----------------------------------------Unused
		;    |      |---------------------------------Left boundary
		;    |      |      |--------------------------Right boundary
		;    |      |      |      |-------------------Top boundary
		;    |      |      |      |      |------------Bottom boundary
		; GHZ|      |      |      |      |      |-----Vertical screen shift (redundant)
		dc.w $0004, $0000, $24BF, $0000, $0300, $0060
		dc.w $0004, $0000, $1EBF, $0000, $0300, $0060
		dc.w $0004, $0000, $2960, $0000, $0300, $0060
		dc.w $0004, $0000, $2ABF, $0000, $0300, $0060
		; LZ
		dc.w $0004, $0000, $19BF, $0000, $0530, $0060
		dc.w $0004, $0000, $10AF, $0000, $0720, $0060
		dc.w $0004, $0000, $202F, $FF00, $0800, $0060
		dc.w $0004, $0000, $20BF, $0000, $0720, $0060
		; MZ
		dc.w $0004, $0000, $17BF, $0000, $01D0, $0060
		dc.w $0004, $0000, $17BF, $0000, $0520, $0060
		dc.w $0004, $0000, $1800, $0000, $0720, $0060
		dc.w $0004, $0000, $16BF, $0000, $0720, $0060
		; SLZ
		dc.w $0004, $0000, $1FBF, $0000, $0640, $0060
		dc.w $0004, $0000, $1FBF, $0000, $0640, $0060
		dc.w $0004, $0000, $2000, $0000, $06C0, $0060
		dc.w $0004, $0000, $3EC0, $0000, $0720, $0060
		; SYZ
		dc.w $0004, $0000, $22C0, $0000, $0420, $0060
		dc.w $0004, $0000, $28C0, $0000, $0520, $0060
		dc.w $0004, $0000, $2C00, $0000, $0620, $0060
		dc.w $0004, $0000, $2EC0, $0000, $0620, $0060
		; SBZ
		dc.w $0004, $0000, $21C0, $0000, $0720, $0060
		dc.w $0004, $0000, $1E40, $FF00, $0800, $0060
		dc.w $0004, $2080, $2460, $0510, $0510, $0060
		dc.w $0004, $0000, $3EC0, $0000, $0720, $0060
		zonewarning scr_dir_tbl,$30
		; Ending
		dc.w $0004, $0000, $0500, $0110, $0110, $0060
		dc.w $0004, $0000, $0DC0, $0110, $0110, $0060
		dc.w $0004, $0000, $2FFF, $0000, $0320, $0060
		dc.w $0004, $0000, $2FFF, $0000, $0320, $0060
		even

; ---- end _inc/LevelSizeArray.asm

; ---------------------------------------------------------------------------
; Ending start location array
; ---------------------------------------------------------------------------
endplpositbl:	; disasm: EndingStLocArray
; ---- begin _inc/Start Location Array - Ending.asm
; ---------------------------------------------------------------------------
; Ending start location array
; ---------------------------------------------------------------------------

		binclude	"startpos/ghz1 (Credits demo 1).bin"
		binclude	"startpos/mz2 (Credits demo).bin"
		binclude	"startpos/syz3 (Credits demo).bin"
		binclude	"startpos/lz3 (Credits demo).bin"
		binclude	"startpos/slz3 (Credits demo).bin"
		binclude	"startpos/sbz1 (Credits demo).bin"
		binclude	"startpos/sbz2 (Credits demo).bin"
		binclude	"startpos/ghz1 (Credits demo 2).bin"
		even

; ---- end _inc/Start Location Array - Ending.asm

; ===========================================================================

playposiset:	; disasm: LevSz_ChkLamp
		tst.b	(plflag).w	; have any lampposts been hit?
		beq.s	LevSz_StartLoc	; if not, branch

		jsr	(playload).l
		move.w	(v_player+xposi).w,d1
		move.w	(v_player+yposi).w,d0
		bra.s	LevSz_SkipStartPos
; ===========================================================================

LevSz_StartLoc:
	if FixBugs
		; Fix title screen position
		; https://info.sonicretro.org/SCHG_How-to:Fix_the_Title_Screen_position_in_Sonic_1#Fix_vertical_position_after_editing_GHZ1
		cmpi.b	#advamd,(gmmode).w	; is this the title screen?
		bne.s	LevSz_NotTitle			; if not, branch
		move.w	#$0050,d1			; X coordinate (this also dictates the little delay before the title screen starts scrolling)
		move.w	#$03B0,d0			; Y coordinate
		move.w	d1,(v_player+xposi).w		; set X coordinate
		move.w	d0,(v_player+yposi).w		; set Y coordinate
		bra.s	LevSz_SkipStartPos		; skip normal logic
LevSz_NotTitle:
	endif
		move.w	(stageno).w,d0
		lsl.b	#6,d0
		lsr.w	#4,d0
		lea	playpositbl(pc,d0.w),a1 ; load Sonic's start location
		tst.w	(demoflag).w	; is ending demo mode on?
		bpl.s	LevSz_SonicPos	; if not, branch

		move.w	(enddemono).w,d0
		subq.w	#1,d0
		lsl.w	#2,d0
		lea	endplpositbl(pc,d0.w),a1 ; load Sonic's start location

LevSz_SonicPos:
		moveq	#0,d1
		move.w	(a1)+,d1
		move.w	d1,(v_player+xposi).w ; set Sonic's position on x-axis
		moveq	#0,d0
		move.w	(a1),d0
		move.w	d0,(v_player+yposi).w ; set Sonic's position on y-axis

SetScreen:
LevSz_SkipStartPos:
	if CB_TestZone
		tst.b	(cbTestZoneMode).w
		beq.s	.normalStart
		jsr	(CBZoneStart).l
.normalStart:
	endif
		subi.w	#160,d1		; is Sonic more than 160px from left edge?
		bcc.s	SetScr_WithinLeft ; if yes, branch
		moveq	#0,d1

SetScr_WithinLeft:
		move.w	(scralim_right).w,d2
		cmp.w	d2,d1		; is Sonic inside the right edge?
		blo.s	SetScr_WithinRight ; if yes, branch
		move.w	d2,d1

SetScr_WithinRight:
		move.w	d1,(scra_h_posit).w ; set horizontal screen position

		subi.w	#96,d0		; is Sonic within 96px of upper edge?
		bcc.s	SetScr_WithinTop ; if yes, branch
		moveq	#0,d0

SetScr_WithinTop:
		cmp.w	(scralim_down).w,d0 ; is Sonic above the bottom edge?
		blt.s	SetScr_WithinBottom ; if yes, branch
		move.w	(scralim_down).w,d0

SetScr_WithinBottom:
		move.w	d0,(scra_v_posit).w ; set vertical screen position
		bsr.w	scrbinit
		moveq	#0,d0
		move.b	(stageno).w,d0
		lsl.b	#2,d0
		move.l	playmapnotbl(pc,d0.w),(loopmapno).w
		bra.w	LevSz_LoadScrollBlockSize
; ===========================================================================
; ---------------------------------------------------------------------------
; Sonic start location array
; ---------------------------------------------------------------------------
playpositbl:
; ---- begin _inc/Start Location Array - Levels.asm ; disasm: StartLocArray
; ---------------------------------------------------------------------------
; Sonic start location array
; ---------------------------------------------------------------------------

		binclude	"startpos/ghz1.bin"
		binclude	"startpos/ghz2.bin"
		binclude	"startpos/ghz3.bin"
		dc.w	$80,$A8

		binclude	"startpos/lz1.bin"
		binclude	"startpos/lz2.bin"
		binclude	"startpos/lz3.bin"
		binclude	"startpos/sbz3.bin"

		binclude	"startpos/mz1.bin"
		binclude	"startpos/mz2.bin"
		binclude	"startpos/mz3.bin"
		dc.w	$80,$A8

		binclude	"startpos/slz1.bin"
		binclude	"startpos/slz2.bin"
		binclude	"startpos/slz3.bin"
		dc.w	$80,$A8

		binclude	"startpos/syz1.bin"
		binclude	"startpos/syz2.bin"
		binclude	"startpos/syz3.bin"
		dc.w	$80,$A8

		binclude	"startpos/sbz1.bin"
		binclude	"startpos/sbz2.bin"
		binclude	"startpos/fz.bin"
		dc.w	$80,$A8

		zonewarning playpositbl,$10

		binclude	"startpos/end1.bin"
		binclude	"startpos/end2.bin"
		dc.w	$80,$A8
		dc.w	$80,$A8

		even

; ---- end _inc/Start Location Array - Levels.asm

; ---------------------------------------------------------------------------
; Which 256x256 tiles contain loops or roll-tunnels
; ---------------------------------------------------------------------------

playmapnotbl:	; disasm: LoopTileNums

; 			loop	loop	tunnel	tunnel

		dc.b	$B5,	$7F,	$1F,	$20	; Green Hill
		dc.b	$7F,	$7F,	$7F,	$7F	; Labyrinth
		dc.b	$7F,	$7F,	$7F,	$7F	; Marble
		dc.b	$AA,	$B4,	$7F,	$7F	; Star Light
		dc.b	$7F,	$7F,	$7F,	$7F	; Spring Yard
		dc.b	$7F,	$7F,	$7F,	$7F	; Scrap Brain
		zonewarning playmapnotbl,4
		dc.b	$7F,	$7F,	$7F,	$7F	; Ending (Green Hill)

		even

; ===========================================================================
; LevSz_Unk:
LevSz_LoadScrollBlockSize:
		moveq	#0,d0
		move.b	(stageno).w,d0
		lsl.w	#3,d0
		lea	BGScrollBlockSizes(pc,d0.w),a1
		lea	(hscrollwk).w,a2
		move.l	(a1)+,(a2)+
		move.l	(a1)+,(a2)+
		rts
; End of function LevelSizeLoad

; ===========================================================================
; dword_61B4:
BGScrollBlockSizes:
		; GHZ
		dc.w $70
		dc.w $100	; I guess these used to be per act?
		dc.w $100	; Or maybe each scroll block got its own size?
		dc.w $100	; Either way, these are unused now.
		; LZ
		dc.w $800
		dc.w $100
		dc.w $100
		dc.w 0
		; MZ
		dc.w $800
		dc.w $100
		dc.w $100
		dc.w 0
		; SLZ
		dc.w $800
		dc.w $100
		dc.w $100
		dc.w 0
		; SYZ
		dc.w $800
		dc.w $100
		dc.w $100
		dc.w 0
		; SBZ
		dc.w $800
		dc.w $100
		dc.w $100
		dc.w 0
		zonewarning BGScrollBlockSizes,8
		; Ending
		dc.w $70
		dc.w $100
		dc.w $100
		dc.w $100

; ---------------------------------------------------------------------------
; Subroutine to set scroll speed of some backgrounds
; ---------------------------------------------------------------------------

; ||||||||||||||| S U B R O U T I N E |||||||||||||||||||||||||||||||||||||||


scrbinit:	; disasm: BgScrollSpeed
		tst.b	(plflag).w
		bne.s	loc_6206
		move.w	d0,(scrb_v_posit).w
		move.w	d0,(scrc_v_posit).w
		move.w	d1,(scrb_h_posit).w
		move.w	d1,(scrc_h_posit).w
		move.w	d1,(scrz_h_posit).w

loc_6206:
		moveq	#0,d2
		move.b	(stageno).w,d2
		add.w	d2,d2
		move.w	scrbinittbl(pc,d2.w),d2
		jmp	scrbinittbl(pc,d2.w)
; End of function BgScrollSpeed

; ===========================================================================
scrbinittbl:	dc.w zone1init-scrbinittbl, zone2init-scrbinittbl	; disasm: BgScroll_Index
		dc.w zone3init-scrbinittbl, zone4init-scrbinittbl
		dc.w zone5init-scrbinittbl, zone6init-scrbinittbl
		zonewarning scrbinittbl,2
		dc.w BgScroll_End-scrbinittbl
; ===========================================================================

zone1init:	; disasm: BgScroll_GHZ
		bra.w	zone1set
; ===========================================================================

zone2init:	; disasm: BgScroll_LZ
		asr.l	#1,d0
		move.w	d0,(scrb_v_posit).w
		rts
; ===========================================================================

zone3init:	; disasm: BgScroll_MZ
		rts
; ===========================================================================

zone4init:	; disasm: BgScroll_SLZ
		asr.l	#1,d0
		addi.w	#$C0,d0
		move.w	d0,(scrb_v_posit).w
		rts
; ===========================================================================

zone5init:	; disasm: BgScroll_SYZ
		asl.l	#4,d0
		move.l	d0,d2
		asl.l	#1,d0
		add.l	d2,d0
		asr.l	#8,d0
		move.w	d0,(scrb_v_posit).w
		move.w	d0,(scrc_v_posit).w
		rts
; ===========================================================================

zone6init:	; disasm: BgScroll_SBZ
		asl.l	#4,d0
		asl.l	#1,d0
		asr.l	#8,d0
		move.w	d0,(scrb_v_posit).w
		rts
; ===========================================================================

BgScroll_End:
		move.w	#$1E,(scrb_v_posit).w
		move.w	#$1E,(scrc_v_posit).w
		rts
; ===========================================================================
		move.w	#$A8,(scrb_h_posit).w
		move.w	#$1E,(scrb_v_posit).w
		move.w	#-$40,(scrc_h_posit).w
		move.w	#$1E,(scrc_v_posit).w
		rts

; ---- end _inc/LevelSizeLoad & BgScrollSpeed.asm
; ---- begin _inc/DeformLayers.asm
; ---------------------------------------------------------------------------
; Background layer deformation subroutines
; ---------------------------------------------------------------------------

; ||||||||||||||| S U B R O U T I N E |||||||||||||||||||||||||||||||||||||||


scroll:	; disasm: DeformLayers
		tst.b	(scroll_start).w
		beq.s	.bgscroll
		rts
; ===========================================================================

	.bgscroll:
		clr.w	(scrflaga).w
		clr.w	(scrflagb).w
		clr.w	(scrflagc).w
		clr.w	(scrflagz).w
		bsr.w	scroll_h
		bsr.w	scroll_v
		bsr.w	scrchk
		move.w	(scra_h_posit).w,(hscroll).w
		move.w	(scra_v_posit).w,(vscroll).w
		move.w	(scrb_h_posit).w,(v_bgscrposx_vdp).w
		move.w	(scrb_v_posit).w,(v_bgscrposy_vdp).w
		move.w	(scrz_h_posit).w,(hscroll3).w
		move.w	(scrz_v_posit).w,(vscroll3).w
		moveq	#0,d0
		move.b	(stageno).w,d0
		add.w	d0,d0
		move.w	scrsettbl(pc,d0.w),d0
		jmp	scrsettbl(pc,d0.w)
; End of function DeformLayers

; ===========================================================================
; ---------------------------------------------------------------------------
; Offset index for background layer deformation code
; ---------------------------------------------------------------------------
scrsettbl:	dc.w zone1set-scrsettbl, zone2set-scrsettbl	; disasm: Deform_Index
		dc.w zone3set-scrsettbl, zone4set-scrsettbl
		dc.w zone5set-scrsettbl, zone6set-scrsettbl
		zonewarning scrsettbl,2
		dc.w zone1set-scrsettbl
; ---------------------------------------------------------------------------
; Green Hill Zone background layer deformation code
; ---------------------------------------------------------------------------

; ||||||||||||||| S U B R O U T I N E |||||||||||||||||||||||||||||||||||||||


; [SCROLL.ASM:357 / 362] 山１ / *山２
;     "Mountains 1” / “Mountains 2"
;     (annotates: BG layer calls in zone1set = Deform_GHZ (scrollz_h/scrollc_h = BGScroll_Block3/2))
zone1set:	; disasm: Deform_GHZ
		move.w	(scra_hz).w,d4
		ext.l	d4
		asl.l	#5,d4
		move.l	d4,d1
		asl.l	#1,d4
		add.l	d1,d4
		moveq	#0,d5
		bsr.w	ScrollBlock1
		bsr.w	ScrollBlock4
		lea	(hscrollbuff).w,a1
		move.w	(scra_v_posit).w,d0
		andi.w	#$7FF,d0
		lsr.w	#5,d0
		neg.w	d0
		addi.w	#$26,d0
		move.w	d0,(scrc_v_posit).w
		move.w	d0,d4
		bsr.w	ScrollBlock3
		move.w	(scrb_v_posit).w,(v_bgscrposy_vdp).w
		move.w	#$6F,d1
		sub.w	d4,d1
		move.w	(scra_h_posit).w,d0
		cmpi.b	#advamd,(gmmode).w
		bne.s	loc_633C
		moveq	#0,d0

loc_633C:
		neg.w	d0
		swap	d0
		move.w	(scrb_h_posit).w,d0
		neg.w	d0

loc_6346:
		move.l	d0,(a1)+
		dbf	d1,loc_6346
		move.w	#$27,d1
		move.w	(scrc_h_posit).w,d0
		neg.w	d0

loc_6356:
		move.l	d0,(a1)+
		dbf	d1,loc_6356
		move.w	(scrc_h_posit).w,d0
		addi.w	#0,d0
		move.w	(scra_h_posit).w,d2
		addi.w	#-$200,d2
		sub.w	d0,d2
		ext.l	d2
		asl.l	#8,d2
		divs.w	#$68,d2
		ext.l	d2
		asl.l	#8,d2
		moveq	#0,d3
		move.w	d0,d3
		move.w	#$47,d1
		add.w	d4,d1

loc_6384:
		move.w	d3,d0
		neg.w	d0
		move.l	d0,(a1)+
		swap	d3
		add.l	d2,d3
		swap	d3
		dbf	d1,loc_6384
		rts
; End of function Deform_GHZ

; ---------------------------------------------------------------------------
; Labyrinth Zone background layer deformation code
; ---------------------------------------------------------------------------

; ||||||||||||||| S U B R O U T I N E |||||||||||||||||||||||||||||||||||||||


zone2set:	; disasm: Deform_LZ
		move.w	(scra_hz).w,d4
		ext.l	d4
		asl.l	#7,d4
		move.w	(scra_vz).w,d5
		ext.l	d5
		asl.l	#7,d5
		bsr.w	ScrollBlock1
		move.w	(scrb_v_posit).w,(v_bgscrposy_vdp).w
		lea	(hscrollbuff).w,a1
		move.w	#223,d1
		move.w	(scra_h_posit).w,d0
		neg.w	d0
		swap	d0
		move.w	(scrb_h_posit).w,d0
		neg.w	d0

loc_63C6:
		move.l	d0,(a1)+
		dbf	d1,loc_63C6
		move.w	(waterposi).w,d0
		sub.w	(scra_v_posit).w,d0
		rts
; End of function Deform_LZ

; ---------------------------------------------------------------------------
; Marble Zone background layer deformation code
; ---------------------------------------------------------------------------

; ||||||||||||||| S U B R O U T I N E |||||||||||||||||||||||||||||||||||||||


; [SCROLL.ASM:563 / 569 / 574] 壁＆雲 / *山 / *森
;     "Wall & clouds” / “Mountains” / “Forest"
;     (annotates: zone3set = Deform_MZ (Block1/3/2))
zone3set:	; disasm: Deform_MZ
		move.w	(scra_hz).w,d4
		ext.l	d4
		asl.l	#6,d4
		move.l	d4,d1
		asl.l	#1,d4
		add.l	d1,d4
		moveq	#0,d5
		bsr.w	ScrollBlock1
		move.w	#$200,d0
		move.w	(scra_v_posit).w,d1
		subi.w	#$1C8,d1
		bcs.s	loc_6402
		move.w	d1,d2
		add.w	d1,d1
		add.w	d2,d1
		asr.w	#2,d1
		add.w	d1,d0

loc_6402:
		move.w	d0,(scrc_v_posit).w
		bsr.w	ScrollBlock3
		move.w	(scrb_v_posit).w,(v_bgscrposy_vdp).w
		lea	(hscrollbuff).w,a1
		move.w	#223,d1
		move.w	(scra_h_posit).w,d0
		neg.w	d0
		swap	d0
		move.w	(scrb_h_posit).w,d0
		neg.w	d0

loc_6426:
		move.l	d0,(a1)+
		dbf	d1,loc_6426
		rts
; End of function Deform_MZ

; ---------------------------------------------------------------------------
; Star Light Zone background layer deformation code
; ---------------------------------------------------------------------------

; ||||||||||||||| S U B R O U T I N E |||||||||||||||||||||||||||||||||||||||


zone4set:	; disasm: Deform_SLZ
		move.w	(scra_hz).w,d4
		ext.l	d4
		asl.l	#7,d4
		move.w	(scra_vz).w,d5
		ext.l	d5
		asl.l	#7,d5
		bsr.w	ScrollBlock2
		move.w	(scrb_v_posit).w,(v_bgscrposy_vdp).w
		bsr.w	Deform_SLZ_2
		lea	(hscrollwork).w,a2
		move.w	(scrb_v_posit).w,d0
		move.w	d0,d2
		subi.w	#$C0,d0
		andi.w	#$3F0,d0
		lsr.w	#3,d0
		lea	(a2,d0.w),a2
		lea	(hscrollbuff).w,a1
		move.w	#$E,d1
		move.w	(scra_h_posit).w,d0
		neg.w	d0
		swap	d0
		andi.w	#$F,d2
		add.w	d2,d2
		move.w	(a2)+,d0
		jmp	loc_6482(pc,d2.w)
; ===========================================================================

loc_6480:
		move.w	(a2)+,d0

loc_6482:
		move.l	d0,(a1)+
		move.l	d0,(a1)+
		move.l	d0,(a1)+
		move.l	d0,(a1)+
		move.l	d0,(a1)+
		move.l	d0,(a1)+
		move.l	d0,(a1)+
		move.l	d0,(a1)+
		move.l	d0,(a1)+
		move.l	d0,(a1)+
		move.l	d0,(a1)+
		move.l	d0,(a1)+
		move.l	d0,(a1)+
		move.l	d0,(a1)+
		move.l	d0,(a1)+
		move.l	d0,(a1)+
		dbf	d1,loc_6480
		rts
; End of function Deform_SLZ


; ||||||||||||||| S U B R O U T I N E |||||||||||||||||||||||||||||||||||||||


Deform_SLZ_2:
		lea	(hscrollwork).w,a1
		move.w	(scra_h_posit).w,d2
		neg.w	d2
		move.w	d2,d0
		asr.w	#3,d0
		sub.w	d2,d0
		ext.l	d0
		asl.l	#4,d0
		divs.w	#$1C,d0
		ext.l	d0
		asl.l	#4,d0
		asl.l	#8,d0
		moveq	#0,d3
		move.w	d2,d3
		move.w	#$1B,d1

loc_64CE:
		move.w	d3,(a1)+
		swap	d3
		add.l	d0,d3
		swap	d3
		dbf	d1,loc_64CE
		move.w	d2,d0
		asr.w	#3,d0
		move.w	#4,d1

loc_64E2:
		move.w	d0,(a1)+
		dbf	d1,loc_64E2
		move.w	d2,d0
		asr.w	#2,d0
		move.w	#4,d1

loc_64F0:
		move.w	d0,(a1)+
		dbf	d1,loc_64F0
		move.w	d2,d0
		asr.w	#1,d0
		move.w	#$1D,d1

loc_64FE:
		move.w	d0,(a1)+
		dbf	d1,loc_64FE
		rts
; End of function Deform_SLZ_2

; ---------------------------------------------------------------------------
; Spring Yard Zone background layer deformation code
; ---------------------------------------------------------------------------

; ||||||||||||||| S U B R O U T I N E |||||||||||||||||||||||||||||||||||||||


zone5set:	; disasm: Deform_SYZ
		move.w	(scra_hz).w,d4
		ext.l	d4
		asl.l	#6,d4
		move.w	(scra_vz).w,d5
		ext.l	d5
		asl.l	#4,d5
		move.l	d5,d1
		asl.l	#1,d5
		add.l	d1,d5
		bsr.w	ScrollBlock1
		move.w	(scrb_v_posit).w,(v_bgscrposy_vdp).w
		lea	(hscrollbuff).w,a1
		move.w	#223,d1
		move.w	(scra_h_posit).w,d0
		neg.w	d0
		swap	d0
		move.w	(scrb_h_posit).w,d0
		neg.w	d0

loc_653C:
		move.l	d0,(a1)+
		dbf	d1,loc_653C
		rts
; End of function Deform_SYZ

; ---------------------------------------------------------------------------
; Scrap Brain Zone background layer deformation code
; ---------------------------------------------------------------------------

; ||||||||||||||| S U B R O U T I N E |||||||||||||||||||||||||||||||||||||||


; [SCROLL.ASM:826 / 832 / 841] 建物Ｃ / *建物Ａ / *建物Ｂ
;     "Building C / A / B"
;     (annotates: zone6set = Deform_SBZ)
zone6set:	; disasm: Deform_SBZ
		move.w	(scra_hz).w,d4
		ext.l	d4
		asl.l	#6,d4
		move.w	(scra_vz).w,d5
		ext.l	d5
		asl.l	#4,d5
		asl.l	#1,d5
		bsr.w	ScrollBlock1
		move.w	(scrb_v_posit).w,(v_bgscrposy_vdp).w
		lea	(hscrollbuff).w,a1
		move.w	#223,d1
		move.w	(scra_h_posit).w,d0
		neg.w	d0
		swap	d0
		move.w	(scrb_h_posit).w,d0
		neg.w	d0

loc_6576:
		move.l	d0,(a1)+
		dbf	d1,loc_6576
		rts
; End of function Deform_SBZ

; ---------------------------------------------------------------------------
; Subroutine to scroll the level horizontally as Sonic moves
; ---------------------------------------------------------------------------

; ||||||||||||||| S U B R O U T I N E |||||||||||||||||||||||||||||||||||||||


scroll_h:	; disasm: ScrollHoriz
		move.w	(scra_h_posit).w,d4 ; save old screen position
		bsr.s	scrh_move
		move.w	(scra_h_posit).w,d0
		andi.w	#$10,d0
		move.b	(scra_h_count).w,d1
		eor.b	d1,d0
		bne.s	locret_65B0
		eori.b	#$10,(scra_h_count).w
		move.w	(scra_h_posit).w,d0
		sub.w	d4,d0		; compare new with old screen position
		bpl.s	SH_Forward

		bset	#2,(scrflaga).w ; screen moves backward
		rts

SH_Forward:
		bset	#3,(scrflaga).w ; screen moves forward

locret_65B0:
		rts
; End of function ScrollHoriz


; ||||||||||||||| S U B R O U T I N E |||||||||||||||||||||||||||||||||||||||


scrh_move:	; disasm: MoveScreenHoriz
		move.w	(v_player+xposi).w,d0
		sub.w	(scra_h_posit).w,d0 ; Sonic's distance from left edge of screen
	if CB_CenterCamera
		subi.w	#160,d0		; SCROLL:954,962-964
		blt.s	left_check
		bgt.s	right_check
	else
	if FixBugs
		; Fix horizontal wrap bug
		; https://info.sonicretro.org/SCHG_How-to:Fix_the_camera_follow_bug
		subi.w	#(320/2)-16,d0	; is distance less than 144px?
		blt.s	left_check	; if yes, branch
		subi.w	#16,d0		; is distance more than 160px?
		bge.s	right_check	; if yes, branch
	else
		subi.w	#(320/2)-16,d0	; is distance less than 144px?
		bcs.s	left_check	; if yes, branch
		subi.w	#16,d0		; is distance more than 160px?
		bcc.s	right_check	; if yes, branch
	endif
	endif
		clr.w	(scra_hz).w
		rts
; ===========================================================================

right_check:	; disasm: SH_AheadOfMid
		cmpi.w	#16,d0		; is Sonic within 16px of middle area?
		blo.s	SH_Ahead16	; if yes, branch
		move.w	#16,d0		; set to 16 if greater

SH_Ahead16:
		add.w	(scra_h_posit).w,d0
		cmp.w	(scralim_right).w,d0
		blt.s	check_ok
		move.w	(scralim_right).w,d0

check_ok:	; disasm: SH_SetScreen
		move.w	d0,d1
		sub.w	(scra_h_posit).w,d1
		asl.w	#8,d1
		move.w	d0,(scra_h_posit).w ; set new screen position
		move.w	d1,(scra_hz).w ; set distance for screen movement
		rts
; ===========================================================================

left_check:	; disasm: SH_BehindMid
	if FixBugs
		; Fix the camera follow bug
		; https://info.sonicretro.org/SCHG_How-to:Fix_the_camera_follow_bug
		cmpi.w	#-16,d0		; is Sonic within -16px of middle area?
		bgt.s	SH_Behind16	; if yes, branch
		move.w	#-16,d0		; set to -16 if lower
SH_Behind16:
	endif
		add.w	(scra_h_posit).w,d0
		cmp.w	(scralim_left).w,d0
		bgt.s	check_ok
		move.w	(scralim_left).w,d0
		bra.s	check_ok
; End of function MoveScreenHoriz

; ===========================================================================
		tst.w	d0
		bpl.s	hs_plus
		move.w	#-2,d0
		bra.s	left_check

hs_plus:	; disasm: loc_6610
		move.w	#2,d0
		bra.s	right_check

; ---------------------------------------------------------------------------
; Subroutine to scroll the level vertically as Sonic moves
; ---------------------------------------------------------------------------

; ||||||||||||||| S U B R O U T I N E |||||||||||||||||||||||||||||||||||||||


; [SCROLL.ASM:1015] 普通 $60 上 $08 下 $c8
;     "Normal $60, up $08, down $c8"
;     (annotates: scroll_v, see §0 #23)
scroll_v:	; disasm: ScrollVertical
		moveq	#0,d1
		move.w	(v_player+yposi).w,d0
		sub.w	(scra_v_posit).w,d0 ; Sonic's distance from top of screen
		btst	#2,(v_player+cddat).w ; is Sonic rolling?
		beq.s	SV_NotRolling	; if not, branch
		subq.w	#5,d0

SV_NotRolling:
		btst	#1,(v_player+cddat).w ; is Sonic jumping?
		beq.s	loc_664A	; if not, branch

		addi.w	#32,d0
		sub.w	(scra_vline).w,d0
		bcs.s	sv_move_main2
		subi.w	#64,d0
		bcc.s	sv_move_main2
		tst.b	(limmoveflag).w
		bne.s	sv_move_sub2
		bra.s	sv_end
; ===========================================================================

loc_664A:
		sub.w	(scra_vline).w,d0
		bne.s	sv_move_main
		tst.b	(limmoveflag).w
		bne.s	sv_move_sub2

sv_end:	; disasm: loc_6656
		clr.w	(scra_vz).w
		rts
; ===========================================================================

; [SCROLL.ASM:1026] プレイヤー歩き
;     "Player walking"
;     (annotates: sv_move_main (scra_vline == $60))
sv_move_main:	; disasm: loc_665C
		cmpi.w	#$60,(scra_vline).w
		bne.s	sv_move_main1
		move.w	(v_player+mspeed).w,d1
		bpl.s	loc_666C
		neg.w	d1

loc_666C:
		cmpi.w	#$800,d1
		bhs.s	sv_move_main2
		move.w	#$600,d1
		cmpi.w	#6,d0
		bgt.s	sv_move_plus
		cmpi.w	#-6,d0
		blt.s	sv_move_minus
		bra.s	sv_move_sub
; ===========================================================================

; [SCROLL.ASM:1040] 上や下を見たとき
;     "When looking up or down"
;     (annotates: sv_move_main1)
sv_move_main1:	; disasm: loc_6684
		move.w	#$200,d1
		cmpi.w	#2,d0
		bgt.s	sv_move_plus
		cmpi.w	#-2,d0
		blt.s	sv_move_minus
		bra.s	sv_move_sub
; ===========================================================================

; [SCROLL.ASM:1049] プレイヤージャンプ
;     "Player jumping"
;     (annotates: sv_move_main2 (also used when |mspeed| ≥ $800))
sv_move_main2:	; disasm: loc_6696
		move.w	#$1000,d1
		cmpi.w	#$10,d0
		bgt.s	sv_move_plus
		cmpi.w	#-$10,d0
		blt.s	sv_move_minus
		bra.s	sv_move_sub
; ===========================================================================

sv_move_sub2:	; disasm: loc_66A8
		moveq	#0,d0
		move.b	d0,(limmoveflag).w

sv_move_sub:	; disasm: loc_66AE
		moveq	#0,d1
		move.w	d0,d1
		add.w	(scra_v_posit).w,d1
		tst.w	d0
		bpl.w	scrv_down_ch
		bra.w	scrv_up_ch
; ===========================================================================

sv_move_minus:	; disasm: loc_66C0
		neg.w	d1
		ext.l	d1
		asl.l	#8,d1
		add.l	(scra_v_posit).w,d1
		swap	d1

scrv_up_ch:	; disasm: loc_66CC
		cmp.w	(scralim_up).w,d1
		bgt.s	scrv_move
		cmpi.w	#-$100,d1
		bgt.s	loc_66F0
		andi.w	#$7FF,d1
		andi.w	#$7FF,(v_player+yposi).w
		andi.w	#$7FF,(scra_v_posit).w
		andi.w	#$3FF,(scrb_v_posit).w
		bra.s	scrv_move
; ===========================================================================

loc_66F0:
		move.w	(scralim_up).w,d1
		bra.s	scrv_move
; ===========================================================================

sv_move_plus:	; disasm: loc_66F6
		ext.l	d1
		asl.l	#8,d1
		add.l	(scra_v_posit).w,d1
		swap	d1

scrv_down_ch:	; disasm: loc_6700
		cmp.w	(scralim_down).w,d1
		blt.s	scrv_move
		subi.w	#$800,d1
		bcs.s	loc_6720
		andi.w	#$7FF,(v_player+yposi).w
		subi.w	#$800,(scra_v_posit).w
		andi.w	#$3FF,(scrb_v_posit).w
		bra.s	scrv_move
; ===========================================================================

loc_6720:
		move.w	(scralim_down).w,d1

scrv_move:	; disasm: loc_6724
		move.w	(scra_v_posit).w,d4
		swap	d1
		move.l	d1,d3
		sub.l	(scra_v_posit).w,d3
		ror.l	#8,d3
		move.w	d3,(scra_vz).w
		move.l	d1,(scra_v_posit).w
		move.w	(scra_v_posit).w,d0
		andi.w	#$10,d0
		move.b	(scra_v_count).w,d1
		eor.b	d1,d0
		bne.s	locret_6766
		eori.b	#$10,(scra_v_count).w
		move.w	(scra_v_posit).w,d0
		sub.w	d4,d0
		bpl.s	loc_6760
		bset	#0,(scrflaga).w
		rts
; ===========================================================================

loc_6760:
		bset	#1,(scrflaga).w

locret_6766:
		rts
; End of function ScrollVertical


; ||||||||||||||| S U B R O U T I N E |||||||||||||||||||||||||||||||||||||||


ScrollBlock1:
		move.l	(scrb_h_posit).w,d2
		move.l	d2,d0
		add.l	d4,d0
		move.l	d0,(scrb_h_posit).w
		move.l	d0,d1
		swap	d1
		andi.w	#$10,d1
		move.b	(scrb_h_count).w,d3
		eor.b	d3,d1
		bne.s	loc_679C
		eori.b	#$10,(scrb_h_count).w
		sub.l	d2,d0
		bpl.s	loc_6796
		bset	#2,(scrflagb).w
		bra.s	loc_679C
; ===========================================================================

loc_6796:
		bset	#3,(scrflagb).w

loc_679C:
		move.l	(scrb_v_posit).w,d3
		move.l	d3,d0
		add.l	d5,d0
		move.l	d0,(scrb_v_posit).w
		move.l	d0,d1
		swap	d1
		andi.w	#$10,d1
		move.b	(scrb_v_count).w,d2
		eor.b	d2,d1
		bne.s	locret_67D0
		eori.b	#$10,(scrb_v_count).w
		sub.l	d3,d0
		bpl.s	loc_67CA
		bset	#0,(scrflagb).w
		rts
; ===========================================================================

loc_67CA:
		bset	#1,(scrflagb).w

locret_67D0:
		rts
; End of function ScrollBlock1


; ||||||||||||||| S U B R O U T I N E |||||||||||||||||||||||||||||||||||||||


ScrollBlock2:
		move.l	(scrb_h_posit).w,d2
		move.l	d2,d0
		add.l	d4,d0
		move.l	d0,(scrb_h_posit).w
		move.l	(scrb_v_posit).w,d3
		move.l	d3,d0
		add.l	d5,d0
		move.l	d0,(scrb_v_posit).w
		move.l	d0,d1
		swap	d1
		andi.w	#$10,d1
		move.b	(scrb_v_count).w,d2
		eor.b	d2,d1
		bne.s	locret_6812
		eori.b	#$10,(scrb_v_count).w
		sub.l	d3,d0
		bpl.s	loc_680C
		bset	#0,(scrflagb).w
		rts
; ===========================================================================

loc_680C:
		bset	#1,(scrflagb).w

locret_6812:
		rts
; End of function ScrollBlock2


; ||||||||||||||| S U B R O U T I N E |||||||||||||||||||||||||||||||||||||||


ScrollBlock3:
		move.w	(scrb_v_posit).w,d3
		move.w	d0,(scrb_v_posit).w
		move.w	d0,d1
		andi.w	#$10,d1
		move.b	(scrb_v_count).w,d2
		eor.b	d2,d1
		bne.s	locret_6842
		eori.b	#$10,(scrb_v_count).w
		sub.w	d3,d0
		bpl.s	loc_683C
		bset	#0,(scrflagb).w
		rts
; ===========================================================================

loc_683C:
		bset	#1,(scrflagb).w

locret_6842:
		rts
; End of function ScrollBlock3


; ||||||||||||||| S U B R O U T I N E |||||||||||||||||||||||||||||||||||||||


ScrollBlock4:
		move.w	(scrc_h_posit).w,d2
		move.w	(scrc_v_posit).w,d3
		move.w	(scra_hz).w,d0
		ext.l	d0
		asl.l	#7,d0
		add.l	d0,(scrc_h_posit).w
		move.w	(scrc_h_posit).w,d0
		andi.w	#$10,d0
		move.b	(scrc_h_count).w,d1
		eor.b	d1,d0
		bne.s	locret_6884
		eori.b	#$10,(scrc_h_count).w
		move.w	(scrc_h_posit).w,d0
		sub.w	d2,d0
		bpl.s	loc_687E
		bset	#2,(scrflagc).w
		bra.s	locret_6884
; ===========================================================================

loc_687E:
		bset	#3,(scrflagc).w

locret_6884:
		rts
; End of function ScrollBlock4

; ---- end _inc/DeformLayers.asm
; ---- begin _inc/Level Drawing.asm
; ||||||||||||||| S U B R O U T I N E |||||||||||||||||||||||||||||||||||||||

; sub_6886:
scrollwrtadva:	; disasm: LoadTilesAsYouMove_BGOnly
		lea	(vdp_control_port).l,a5
		lea	(vdp_data_port).l,a6
		lea	(scrflagb).w,a2
		lea	(scrb_h_posit).w,a3
		lea	(mapwka+$40).w,a4
		move.w	#$6000,d2
		bsr.w	scrollwrtb
		lea	(scrflagc).w,a2
		lea	(scrc_h_posit).w,a3
		bra.w	scrollwrtc
; End of function sub_6886

; ---------------------------------------------------------------------------
; Subroutine to display correct tiles as you move
; ---------------------------------------------------------------------------

; ||||||||||||||| S U B R O U T I N E |||||||||||||||||||||||||||||||||||||||


scrollwrt:	; disasm: LoadTilesAsYouMove
		lea	(vdp_control_port).l,a5
		lea	(vdp_data_port).l,a6
		; First, update the background
		lea	(scrflagbw).w,a2	; Scroll block 1 scroll flags
		lea	(scrb_h_posiw).w,a3	; Scroll block 1 X coordinate
		lea	(mapwka+$40).w,a4
		move.w	#$6000,d2			; VRAM thing for selecting Plane B
		bsr.w	scrollwrtb
		lea	(scrflagcw).w,a2	; Scroll block 2 scroll flags
		lea	(scrc_h_posiw).w,a3	; Scroll block 2 X coordinate
		bsr.w	scrollwrtc
		; Then, update the foreground
		lea	(scrflagaw).w,a2	; Foreground scroll flags
		lea	(scra_h_posiw).w,a3		; Foreground X coordinate
		lea	(mapwka).w,a4
		move.w	#$4000,d2			; VRAM thing for selecting Plane A
		; The FG's update function is inlined here
		tst.b	(a2)
		beq.s	locret_6952	; If there are no flags set, nothing needs updating
		bclr	#0,(a2)
		beq.s	loc_6908
		; Draw new tiles at the top
		moveq	#-16,d4	; Y coordinate. Note that 16 is the size of a block in pixels
		moveq	#-16,d5 ; X coordinate
		bsr.w	vramadrset
		moveq	#-16,d4 ; Y coordinate
		moveq	#-16,d5 ; X coordinate
		bsr.w	hblockwrt

loc_6908:
		bclr	#1,(a2)
		beq.s	loc_6922
		; Draw new tiles at the bottom
		move.w	#224,d4	; Start at bottom of the screen. Since this draws from top to bottom, we don't need 224+16
		moveq	#-16,d5
		bsr.w	vramadrset
		move.w	#224,d4
		moveq	#-16,d5
		bsr.w	hblockwrt

loc_6922:
		bclr	#2,(a2)
		beq.s	loc_6938
		; Draw new tiles on the left
		moveq	#-16,d4
		moveq	#-16,d5
		bsr.w	vramadrset
		moveq	#-16,d4
		moveq	#-16,d5
		bsr.w	vblockwrt

loc_6938:
		bclr	#3,(a2)
		beq.s	locret_6952
		; Draw new tiles on the right
		moveq	#-16,d4
		move.w	#320,d5
		bsr.w	vramadrset
		moveq	#-16,d4
		move.w	#320,d5
		bsr.w	vblockwrt

locret_6952:
		rts
; End of function LoadTilesAsYouMove


; ||||||||||||||| S U B R O U T I N E |||||||||||||||||||||||||||||||||||||||

; sub_6954:
scrollwrtb:	; disasm: DrawBGScrollBlock1
		tst.b	(a2)
		beq.w	locret_69F2
		bclr	#0,(a2)
		beq.s	loc_6972
		; Draw new tiles at the top
		moveq	#-16,d4
		moveq	#-16,d5
		bsr.w	vramadrset
		moveq	#-16,d4
		moveq	#-16,d5
		moveq	#(512/16)-1,d6	 ; Draw entire row of plane
		bsr.w	hblockwrt2

loc_6972:
		bclr	#1,(a2)
		beq.s	loc_698E
		; Draw new tiles at the top
		move.w	#224,d4
		moveq	#-16,d5
		bsr.w	vramadrset
		move.w	#224,d4
		moveq	#-16,d5
		moveq	#(512/16)-1,d6
		bsr.w	hblockwrt2

loc_698E:
		bclr	#2,(a2)
		beq.s	loc_69BE
		; Draw new tiles on the left
		moveq	#-16,d4
		moveq	#-16,d5
		bsr.w	vramadrset
		moveq	#-16,d4
		moveq	#-16,d5
		move.w	(hscrollwk).w,d6
		move.w	4(a3),d1
		andi.w	#-16,d1		; Floor camera Y coordinate to the nearest block
		sub.w	d1,d6
		blt.s	loc_69BE	; If scroll block 1 is offscreen, skip loading its tiles
		lsr.w	#4,d6		; Get number of rows not above the screen
		cmpi.w	#((224+16+16)/16)-1,d6
		blo.s	loc_69BA
		moveq	#((224+16+16)/16)-1,d6	; Cap at height of screen

loc_69BA:
		bsr.w	vblockwrt2

loc_69BE:
		bclr	#3,(a2)
		beq.s	locret_69F2
		; Draw new tiles on the right
		moveq	#-16,d4
		move.w	#320,d5
		bsr.w	vramadrset
		moveq	#-16,d4
		move.w	#320,d5
		move.w	(hscrollwk).w,d6
		move.w	4(a3),d1
		andi.w	#-16,d1
		sub.w	d1,d6
		blt.s	locret_69F2
		lsr.w	#4,d6
		cmpi.w	#((224+16+16)/16)-1,d6
		blo.s	loc_69EE
		moveq	#((224+16+16)/16)-1,d6

loc_69EE:
		bsr.w	vblockwrt2

locret_69F2:
		rts
; End of function DrawBGScrollBlock1


; ||||||||||||||| S U B R O U T I N E |||||||||||||||||||||||||||||||||||||||

; Essentially, this draws everything that isn't scroll block 1
; sub_69F4:
scrollwrtc:	; disasm: DrawBGScrollBlock2
		tst.b	(a2)
		beq.w	locret_6A80
		bclr	#2,(a2)
		beq.s	loc_6A3E
		; Draw new tiles on the left
		cmpi.w	#16,(a3)
		blo.s	loc_6A3E
		move.w	(hscrollwk).w,d4
		move.w	4(a3),d1
		andi.w	#-16,d1
		sub.w	d1,d4	; Get remaining coverage of screen that isn't scroll block 1
		move.w	d4,-(sp)
		moveq	#-16,d5
		bsr.w	vramadrset
		move.w	(sp)+,d4
		moveq	#-16,d5
		move.w	(hscrollwk).w,d6
		move.w	4(a3),d1
		andi.w	#-16,d1
		sub.w	d1,d6
		blt.s	loc_6A3E	; If scroll block 1 is completely offscreen, branch?
		lsr.w	#4,d6
		subi.w	#((224+16)/16)-1,d6	; Get however many of the rows on screen are not scroll block 1
		bhs.s	loc_6A3E
		neg.w	d6
		bsr.w	vblockwrt2

loc_6A3E:
		bclr	#3,(a2)
		beq.s	locret_6A80
		; Draw new tiles on the right
		move.w	(hscrollwk).w,d4
		move.w	4(a3),d1
		andi.w	#-16,d1
		sub.w	d1,d4
		move.w	d4,-(sp)
		move.w	#320,d5
		bsr.w	vramadrset
		move.w	(sp)+,d4
		move.w	#320,d5
		move.w	(hscrollwk).w,d6
		move.w	4(a3),d1
		andi.w	#-16,d1
		sub.w	d1,d6
		blt.s	locret_6A80
		lsr.w	#4,d6
		subi.w	#((224+16)/16)-1,d6
		bhs.s	locret_6A80
		neg.w	d6
		bsr.w	vblockwrt2

locret_6A80:
		rts
; End of function DrawBGScrollBlock2

; ===========================================================================

; Abandoned unused scroll block code.
; This would have drawn a scroll block that started at 208 pixels down, and was 48 pixels long.
		tst.b	(a2)
		beq.s	locret_6AD6
		bclr	#2,(a2)
		beq.s	loc_6AAC
		; Draw new tiles on the left
		move.w	#224-16,d4	; Note that full screen coverage is normally 224+16+16. This is exactly three blocks less.
		move.w	4(a3),d1
		andi.w	#-16,d1
		sub.w	d1,d4
		move.w	d4,-(sp)
		moveq	#-16,d5
		bsr.w	vramadrset2
		move.w	(sp)+,d4
		moveq	#-16,d5
		moveq	#3-1,d6	; Draw only three rows
		bsr.w	vblockwrt2

loc_6AAC:
		bclr	#3,(a2)
		beq.s	locret_6AD6
		; Draw new tiles on the right
		move.w	#224-16,d4
		move.w	4(a3),d1
		andi.w	#-16,d1
		sub.w	d1,d4
		move.w	d4,-(sp)
		move.w	#320,d5
		bsr.w	vramadrset2
		move.w	(sp)+,d4
		move.w	#320,d5
		moveq	#3-1,d6
		bsr.w	vblockwrt2

locret_6AD6:
		rts


; ||||||||||||||| S U B R O U T I N E |||||||||||||||||||||||||||||||||||||||

; Don't be fooled by the name: this function's for drawing from left to right
; when the camera's moving up or down
; DrawTiles_LR:
hblockwrt:	; disasm: DrawBlocks_LR
		moveq	#((320+16+16)/16)-1,d6	; Draw the entire width of the screen + two extra columns
; DrawTiles_LR_2:
hblockwrt2:	; disasm: DrawBlocks_LR_2
		move.l	#$800000,d7	; Delta between rows of tiles
		move.l	d0,d1

.loop:
		movem.l	d4-d5,-(sp)
		bsr.w	mapadrset
		move.l	d1,d0
		bsr.w	blockwrt
		addq.b	#4,d1		; Two tiles ahead
		andi.b	#$7F,d1		; Wrap around row
		movem.l	(sp)+,d4-d5
		addi.w	#16,d5		; Move X coordinate one block ahead
		dbf	d6,.loop
		rts
; End of function DrawBlocks_LR


; ||||||||||||||| S U B R O U T I N E |||||||||||||||||||||||||||||||||||||||

; Don't be fooled by the name: this function's for drawing from top to bottom
; when the camera's moving left or right
; DrawTiles_TB:
vblockwrt:	; disasm: DrawBlocks_TB
		moveq	#((224+16+16)/16)-1,d6	; Draw the entire height of the screen + two extra rows
; DrawTiles_TB_2:
vblockwrt2:	; disasm: DrawBlocks_TB_2
		move.l	#$800000,d7	; Delta between rows of tiles
		move.l	d0,d1

.loop:
		movem.l	d4-d5,-(sp)
		bsr.w	mapadrset
		move.l	d1,d0
		bsr.w	blockwrt
		addi.w	#$100,d1	; Two rows ahead
		andi.w	#$FFF,d1	; Wrap around plane
		movem.l	(sp)+,d4-d5
		addi.w	#16,d4		; Move X coordinate one block ahead
		dbf	d6,.loop
		rts
; End of function DrawBlocks_TB_2


; ||||||||||||||| S U B R O U T I N E |||||||||||||||||||||||||||||||||||||||

; Draws a block's worth of tiles
; Parameters:
; a0 = Pointer to block metadata (block index and X/Y flip)
; a1 = Pointer to block
; a5 = Pointer to VDP command port
; a6 = Pointer to VDP data port
; d0 = VRAM command to access plane
; d2 = VRAM plane A/B specifier
; d7 = Plane row delta
; DrawTiles:
blockwrt:	; disasm: DrawBlock
		or.w	d2,d0	; OR in that plane A/B specifier to the VRAM command
		swap	d0
		btst	#4,(a0)	; Check Y-flip bit
		bne.s	blkwrt_ud
		btst	#3,(a0)	; Check X-flip bit
		bne.s	blkwrt_lr
		move.l	d0,(a5)
		move.l	(a1)+,(a6)	; Write top two tiles
		add.l	d7,d0		; Next row
		move.l	d0,(a5)
		move.l	(a1)+,(a6)	; Write bottom two tiles
		rts
; ===========================================================================

blkwrt_lr:	; disasm: DrawFlipX
		move.l	d0,(a5)
		move.l	(a1)+,d4
		eori.l	#$8000800,d4	; Invert X-flip bits of each tile
		swap	d4		; Swap the tiles around
		move.l	d4,(a6)		; Write top two tiles
		add.l	d7,d0		; Next row
		move.l	d0,(a5)
		move.l	(a1)+,d4
		eori.l	#$8000800,d4
		swap	d4
		move.l	d4,(a6)		; Write bottom two tiles
		rts
; ===========================================================================

blkwrt_ud:	; disasm: DrawFlipY
		btst	#3,(a0)
		bne.s	blkwrt_ul
		move.l	d0,(a5)
		move.l	(a1)+,d5
		move.l	(a1)+,d4
		eori.l	#$10001000,d4
		move.l	d4,(a6)
		add.l	d7,d0
		move.l	d0,(a5)
		eori.l	#$10001000,d5
		move.l	d5,(a6)
		rts
; ===========================================================================

blkwrt_ul:	; disasm: DrawFlipXY
		move.l	d0,(a5)
		move.l	(a1)+,d5
		move.l	(a1)+,d4
		eori.l	#$18001800,d4
		swap	d4
		move.l	d4,(a6)
		add.l	d7,d0
		move.l	d0,(a5)
		eori.l	#$18001800,d5
		swap	d5
		move.l	d5,(a6)
		rts
; End of function DrawBlocks

; ===========================================================================
; unused garbage
; This is interesting. It draws a block, but not before
; incrementing its palette lines by 1. This may have been
; a debug function to discolour mirrored tiles, to test
; if they're loading properly.
		rts
		move.l	d0,(a5)
		move.w	#$2000,d5
		move.w	(a1)+,d4
		add.w	d5,d4
		move.w	d4,(a6)
		move.w	(a1)+,d4
		add.w	d5,d4
		move.w	d4,(a6)
		add.l	d7,d0
		move.l	d0,(a5)
		move.w	(a1)+,d4
		add.w	d5,d4
		move.w	d4,(a6)
		move.w	(a1)+,d4
		add.w	d5,d4
		move.w	d4,(a6)
		rts

; ||||||||||||||| S U B R O U T I N E |||||||||||||||||||||||||||||||||||||||

; Gets address of block at a certain coordinate
; Parameters:
; a4 = Pointer to level layout
; d4 = Relative Y coordinate
; d5 = Relative X coordinate
; Returns:
; a0 = Address of block metadata
; a1 = Address of block
; DrawBlocks:
mapadrset:	; disasm: GetBlockData
		lea	(blockwk).w,a1
		add.w	4(a3),d4	; Add camera Y coordinate to relative coordinate
		add.w	(a3),d5		; Add camera X coordinate to relative coordinate
		; Turn Y coordinate into index into level layout
		move.w	d4,d3
		lsr.w	#1,d3
		andi.w	#$380,d3
		; Turn X coordinate into index into level layout
		lsr.w	#3,d5
		move.w	d5,d0
		lsr.w	#5,d0
		andi.w	#$7F,d0
		; Get chunk from level layout
		add.w	d3,d0
		moveq	#-1,d3
		move.b	(a4,d0.w),d3
		beq.s	locret_6C1E	; If chunk 00, just return a pointer to the first block (expected to be empty)
		; Turn chunk ID into index into chunk table
		subq.b	#1,d3
		andi.w	#$7F,d3
		ror.w	#7,d3
		; Turn Y coordinate into index into chunk
		add.w	d4,d4
		andi.w	#$1E0,d4
		; Turn X coordinate into index into chunk
		andi.w	#$1E,d5
		; Get block metadata from chunk
		add.w	d4,d3
		add.w	d5,d3
		movea.l	d3,a0
		move.w	(a0),d3
		; Turn block ID into address
		andi.w	#$3FF,d3
		lsl.w	#3,d3
		adda.w	d3,a1

locret_6C1E:
		rts
; End of function GetBlockData


; ||||||||||||||| S U B R O U T I N E |||||||||||||||||||||||||||||||||||||||

; Produces a VRAM plane access command from coordinates
; Parameters:
; d4 = Relative Y coordinate
; d5 = Relative X coordinate
; Returns VDP command in d0
vramadrset:	; disasm: Calc_VRAM_Pos
		add.w	4(a3),d4	; Add camera Y coordinate
		add.w	(a3),d5		; Add camera X coordinate
		; Floor the coordinates to the nearest pair of tiles (the size of a block).
		; Also note that this wraps the value to the size of the plane:
		; The plane is 64*8 wide, so wrap at $100, and it's 32*8 tall, so wrap at $200
		andi.w	#$F0,d4
		andi.w	#$1F0,d5
		; Transform the adjusted coordinates into a VDP command
		lsl.w	#4,d4
		lsr.w	#2,d5
		add.w	d5,d4
		moveq	#3,d0	; Highest bits of plane VRAM address
		swap	d0
		move.w	d4,d0
		rts
; End of function Calc_VRAM_Pos


; ||||||||||||||| S U B R O U T I N E |||||||||||||||||||||||||||||||||||||||
; not used

; This is just like Calc_VRAM_Pos, but seemingly for an earlier
; VRAM layout: the only difference is the high bits of the
; plane's VRAM address, which are 10 instead of 11.
; Both the foreground and background are at $C000 and $E000
; respectively, so this one starting at $8000 makes no sense.
; sub_6C3C:
vramadrset2:	; disasm: Calc_VRAM_Pos_Unknown
		add.w	4(a3),d4
		add.w	(a3),d5
		andi.w	#$F0,d4
		andi.w	#$1F0,d5
		lsl.w	#4,d4
		lsr.w	#2,d5
		add.w	d5,d4
		moveq	#2,d0
		swap	d0
		move.w	d4,d0
		rts
; End of function Calc_VRAM_Pos_Unknown

; ---------------------------------------------------------------------------
; Subroutine to load tiles as soon as the level appears
; ---------------------------------------------------------------------------

; ||||||||||||||| S U B R O U T I N E |||||||||||||||||||||||||||||||||||||||


mapwrt:	; disasm: LoadTilesFromStart
		lea	(vdp_control_port).l,a5
		lea	(vdp_data_port).l,a6
		lea	(scra_h_posit).w,a3
		lea	(mapwka).w,a4
		move.w	#$4000,d2
		bsr.s	mapwrt2
		lea	(scrb_h_posit).w,a3
		lea	(mapwka+$40).w,a4
		move.w	#$6000,d2
; End of function LoadTilesFromStart


; ||||||||||||||| S U B R O U T I N E |||||||||||||||||||||||||||||||||||||||

mapwrt2:	; disasm: DrawChunks
		moveq	#-16,d4
		moveq	#((224+16+16)/16)-1,d6

.loop:
		movem.l	d4-d6,-(sp)
		moveq	#0,d5
		move.w	d4,d1
		bsr.w	vramadrset
		move.w	d1,d4
		moveq	#0,d5
		moveq	#(512/16)-1,d6
		bsr.w	hblockwrt2
		movem.l	(sp)+,d4-d6
		addi.w	#16,d4
		dbf	d6,.loop
		rts
; End of function DrawChunks

; ---- end _inc/Level Drawing.asm
	else
; ---- begin _inc/LevelSizeLoad & BgScrollSpeed (JP1).asm
; ---------------------------------------------------------------------------
; Subroutine to load level boundaries and start locations
; ---------------------------------------------------------------------------

; ||||||||||||||| S U B R O U T I N E |||||||||||||||||||||||||||||||||||||||


scr_set:	; disasm: LevelSizeLoad
		moveq	#0,d0
		move.b	d0,(scrh_flag).w
		move.b	d0,(scrv_flag).w
		move.b	d0,(scr_die).w
		move.b	d0,(scr_timer).w
		move.b	d0,(zone_flag).w
		move.w	(stageno).w,d0
		lsl.b	#6,d0
		lsr.w	#4,d0
		move.w	d0,d1
		add.w	d0,d0
		add.w	d1,d0
		lea	scr_dir_tbl(pc,d0.w),a0 ; load level boundaries
		move.w	(a0)+,d0
		move.w	d0,(scrar_no).w
		move.l	(a0)+,d0
		move.l	d0,(scralim_left).w
		move.l	d0,(scralim_n_left).w
		move.l	(a0)+,d0
		move.l	d0,(scralim_up).w
		move.l	d0,(scralim_n_up).w
		move.w	(scralim_left).w,d0
		addi.w	#$240,d0
		move.w	d0,(scra_h_keep).w
		move.w	#$1010,(scra_h_count).w ; and v_fg_yblock
		move.w	(a0)+,d0
		move.w	d0,(scra_vline).w
		bra.w	playposiset
; ===========================================================================
; ---------------------------------------------------------------------------
; Level size array
; ---------------------------------------------------------------------------
scr_dir_tbl:	; disasm: LevelSizeArray
; ---- begin _inc/LevelSizeArray.asm
; ---------------------------------------------------------------------------
; Level size array
; ---------------------------------------------------------------------------

		;    |----------------------------------------Unused
		;    |      |---------------------------------Left boundary
		;    |      |      |--------------------------Right boundary
		;    |      |      |      |-------------------Top boundary
		;    |      |      |      |      |------------Bottom boundary
		; GHZ|      |      |      |      |      |-----Vertical screen shift (redundant)
		dc.w $0004, $0000, $24BF, $0000, $0300, $0060
		dc.w $0004, $0000, $1EBF, $0000, $0300, $0060
		dc.w $0004, $0000, $2960, $0000, $0300, $0060
		dc.w $0004, $0000, $2ABF, $0000, $0300, $0060
		; LZ
		dc.w $0004, $0000, $19BF, $0000, $0530, $0060
		dc.w $0004, $0000, $10AF, $0000, $0720, $0060
		dc.w $0004, $0000, $202F, $FF00, $0800, $0060
		dc.w $0004, $0000, $20BF, $0000, $0720, $0060
		; MZ
		dc.w $0004, $0000, $17BF, $0000, $01D0, $0060
		dc.w $0004, $0000, $17BF, $0000, $0520, $0060
		dc.w $0004, $0000, $1800, $0000, $0720, $0060
		dc.w $0004, $0000, $16BF, $0000, $0720, $0060
		; SLZ
		dc.w $0004, $0000, $1FBF, $0000, $0640, $0060
		dc.w $0004, $0000, $1FBF, $0000, $0640, $0060
		dc.w $0004, $0000, $2000, $0000, $06C0, $0060
		dc.w $0004, $0000, $3EC0, $0000, $0720, $0060
		; SYZ
		dc.w $0004, $0000, $22C0, $0000, $0420, $0060
		dc.w $0004, $0000, $28C0, $0000, $0520, $0060
		dc.w $0004, $0000, $2C00, $0000, $0620, $0060
		dc.w $0004, $0000, $2EC0, $0000, $0620, $0060
		; SBZ
		dc.w $0004, $0000, $21C0, $0000, $0720, $0060
		dc.w $0004, $0000, $1E40, $FF00, $0800, $0060
		dc.w $0004, $2080, $2460, $0510, $0510, $0060
		dc.w $0004, $0000, $3EC0, $0000, $0720, $0060
		zonewarning scr_dir_tbl,$30
		; Ending
		dc.w $0004, $0000, $0500, $0110, $0110, $0060
		dc.w $0004, $0000, $0DC0, $0110, $0110, $0060
		dc.w $0004, $0000, $2FFF, $0000, $0320, $0060
		dc.w $0004, $0000, $2FFF, $0000, $0320, $0060
		even

; ---- end _inc/LevelSizeArray.asm

; ---------------------------------------------------------------------------
; Ending start location array
; ---------------------------------------------------------------------------
endplpositbl:	; disasm: EndingStLocArray
; ---- begin _inc/Start Location Array - Ending.asm
; ---------------------------------------------------------------------------
; Ending start location array
; ---------------------------------------------------------------------------

		binclude	"startpos/ghz1 (Credits demo 1).bin"
		binclude	"startpos/mz2 (Credits demo).bin"
		binclude	"startpos/syz3 (Credits demo).bin"
		binclude	"startpos/lz3 (Credits demo).bin"
		binclude	"startpos/slz3 (Credits demo).bin"
		binclude	"startpos/sbz1 (Credits demo).bin"
		binclude	"startpos/sbz2 (Credits demo).bin"
		binclude	"startpos/ghz1 (Credits demo 2).bin"
		even

; ---- end _inc/Start Location Array - Ending.asm

; ===========================================================================

playposiset:	; disasm: LevSz_ChkLamp
		tst.b	(plflag).w	; have any lampposts been hit?
		beq.s	LevSz_StartLoc	; if not, branch

		jsr	(playload).l
		move.w	(v_player+xposi).w,d1
		move.w	(v_player+yposi).w,d0
		bra.s	LevSz_SkipStartPos
; ===========================================================================

LevSz_StartLoc:
	if FixBugs
		; Fix title screen position
		; https://info.sonicretro.org/SCHG_How-to:Fix_the_Title_Screen_position_in_Sonic_1#Fix_vertical_position_after_editing_GHZ1
		cmpi.b	#advamd,(gmmode).w	; is this the title screen?
		bne.s	LevSz_NotTitle			; if not, branch
		move.w	#$0050,d1			; X coordinate (this also dictates the little delay before the title screen starts scrolling)
		move.w	#$03B0,d0			; Y coordinate
		move.w	d1,(v_player+xposi).w		; set X coordinate
		move.w	d0,(v_player+yposi).w		; set Y coordinate
		bra.s	LevSz_SkipStartPos		; skip normal logic
LevSz_NotTitle:
	endif
		move.w	(stageno).w,d0
		lsl.b	#6,d0
		lsr.w	#4,d0
		lea	playpositbl(pc,d0.w),a1 ; load Sonic's start location
		tst.w	(demoflag).w	; is ending demo mode on?
		bpl.s	LevSz_SonicPos	; if not, branch

		move.w	(enddemono).w,d0
		subq.w	#1,d0
		lsl.w	#2,d0
		lea	endplpositbl(pc,d0.w),a1 ; load Sonic's start location

LevSz_SonicPos:
		moveq	#0,d1
		move.w	(a1)+,d1
		move.w	d1,(v_player+xposi).w ; set Sonic's position on x-axis
		moveq	#0,d0
		move.w	(a1),d0
		move.w	d0,(v_player+yposi).w ; set Sonic's position on y-axis

SetScreen:
LevSz_SkipStartPos:
	if CB_TestZone
		tst.b	(cbTestZoneMode).w
		beq.s	.normalStart
		jsr	(CBZoneStart).l
.normalStart:
	endif
		subi.w	#160,d1		; is Sonic more than 160px from left edge?
		bcc.s	SetScr_WithinLeft ; if yes, branch
		moveq	#0,d1

SetScr_WithinLeft:
		move.w	(scralim_right).w,d2
		cmp.w	d2,d1		; is Sonic inside the right edge?
		blo.s	SetScr_WithinRight ; if yes, branch
		move.w	d2,d1

SetScr_WithinRight:
		move.w	d1,(scra_h_posit).w ; set horizontal screen position

		subi.w	#96,d0		; is Sonic within 96px of upper edge?
		bcc.s	SetScr_WithinTop ; if yes, branch
		moveq	#0,d0

SetScr_WithinTop:
		cmp.w	(scralim_down).w,d0 ; is Sonic above the bottom edge?
		blt.s	SetScr_WithinBottom ; if yes, branch
		move.w	(scralim_down).w,d0

SetScr_WithinBottom:
		move.w	d0,(scra_v_posit).w ; set vertical screen position
		bsr.w	scrbinit
		moveq	#0,d0
		move.b	(stageno).w,d0
		lsl.b	#2,d0
		move.l	playmapnotbl(pc,d0.w),(loopmapno).w
		rts
; ===========================================================================
; ---------------------------------------------------------------------------
; Sonic start location array
; ---------------------------------------------------------------------------
playpositbl:
; ---- begin _inc/Start Location Array - Levels.asm ; disasm: StartLocArray
; ---------------------------------------------------------------------------
; Sonic start location array
; ---------------------------------------------------------------------------

		binclude	"startpos/ghz1.bin"
		binclude	"startpos/ghz2.bin"
		binclude	"startpos/ghz3.bin"
		dc.w	$80,$A8

		binclude	"startpos/lz1.bin"
		binclude	"startpos/lz2.bin"
		binclude	"startpos/lz3.bin"
		binclude	"startpos/sbz3.bin"

		binclude	"startpos/mz1.bin"
		binclude	"startpos/mz2.bin"
		binclude	"startpos/mz3.bin"
		dc.w	$80,$A8

		binclude	"startpos/slz1.bin"
		binclude	"startpos/slz2.bin"
		binclude	"startpos/slz3.bin"
		dc.w	$80,$A8

		binclude	"startpos/syz1.bin"
		binclude	"startpos/syz2.bin"
		binclude	"startpos/syz3.bin"
		dc.w	$80,$A8

		binclude	"startpos/sbz1.bin"
		binclude	"startpos/sbz2.bin"
		binclude	"startpos/fz.bin"
		dc.w	$80,$A8

		zonewarning playpositbl,$10

		binclude	"startpos/end1.bin"
		binclude	"startpos/end2.bin"
		dc.w	$80,$A8
		dc.w	$80,$A8

		even

; ---- end _inc/Start Location Array - Levels.asm

; ---------------------------------------------------------------------------
; Which 256x256 tiles contain loops or roll-tunnels
; ---------------------------------------------------------------------------

playmapnotbl:	; disasm: LoopTileNums

; 			loop	loop	tunnel	tunnel

		dc.b	$B5,	$7F,	$1F,	$20	; Green Hill
		dc.b	$7F,	$7F,	$7F,	$7F	; Labyrinth
		dc.b	$7F,	$7F,	$7F,	$7F	; Marble
		dc.b	$AA,	$B4,	$7F,	$7F	; Star Light
		dc.b	$7F,	$7F,	$7F,	$7F	; Spring Yard
		dc.b	$7F,	$7F,	$7F,	$7F	; Scrap Brain
		zonewarning playmapnotbl,4
		dc.b	$7F,	$7F,	$7F,	$7F	; Ending (Green Hill)

		even

; ---------------------------------------------------------------------------
; Subroutine to set scroll speed of some backgrounds
; ---------------------------------------------------------------------------

; ||||||||||||||| S U B R O U T I N E |||||||||||||||||||||||||||||||||||||||


scrbinit:	; disasm: BgScrollSpeed
		tst.b	(plflag).w
		bne.s	loc_6206
		move.w	d0,(scrb_v_posit).w
		move.w	d0,(scrc_v_posit).w
		move.w	d1,(scrb_h_posit).w
		move.w	d1,(scrc_h_posit).w
		move.w	d1,(scrz_h_posit).w

loc_6206:
		moveq	#0,d2
		move.b	(stageno).w,d2
		add.w	d2,d2
		move.w	scrbinittbl(pc,d2.w),d2
		jmp	scrbinittbl(pc,d2.w)
; End of function BgScrollSpeed

; ===========================================================================
scrbinittbl:	dc.w zone1init-scrbinittbl, zone2init-scrbinittbl	; disasm: BgScroll_Index
		dc.w zone3init-scrbinittbl, zone4init-scrbinittbl
		dc.w zone5init-scrbinittbl, zone6init-scrbinittbl
		zonewarning scrbinittbl,2
		dc.w BgScroll_End-scrbinittbl
; ===========================================================================

zone1init:	; disasm: BgScroll_GHZ
		clr.l	(scrb_h_posit).w
		clr.l	(scrb_v_posit).w
		clr.l	(scrc_v_posit).w
		clr.l	(scrz_v_posit).w
		lea	(hscrollwork).w,a2
		clr.l	(a2)+
		clr.l	(a2)+
		clr.l	(a2)+
		rts
; ===========================================================================

zone2init:	; disasm: BgScroll_LZ
		asr.l	#1,d0
		move.w	d0,(scrb_v_posit).w
		rts
; ===========================================================================

zone3init:	; disasm: BgScroll_MZ
		rts
; ===========================================================================

zone4init:	; disasm: BgScroll_SLZ
		asr.l	#1,d0
		addi.w	#$C0,d0
		move.w	d0,(scrb_v_posit).w
		clr.l	(scrb_h_posit).w
		rts
; ===========================================================================

zone5init:	; disasm: BgScroll_SYZ
		asl.l	#4,d0
		move.l	d0,d2
		asl.l	#1,d0
		add.l	d2,d0
		asr.l	#8,d0
		addq.w	#1,d0
		move.w	d0,(scrb_v_posit).w
		clr.l	(scrb_h_posit).w
		rts
; ===========================================================================

zone6init:	; disasm: BgScroll_SBZ
		andi.w	#$7F8,d0
		asr.w	#3,d0
		addq.w	#1,d0
		move.w	d0,(scrb_v_posit).w
		rts
; ===========================================================================

BgScroll_End:
.zone7init:				; original name (disasm: BgScroll_SBZ+$E)
		move.w	(scra_h_posit).w,d0
		asr.w	#1,d0
		move.w	d0,(scrb_h_posit).w
		move.w	d0,(scrc_h_posit).w
		asr.w	#2,d0
		move.w	d0,d1
		add.w	d0,d0
		add.w	d1,d0
		move.w	d0,(scrz_h_posit).w
		clr.l	(scrb_v_posit).w
		clr.l	(scrc_v_posit).w
		clr.l	(scrz_v_posit).w
		lea	(hscrollwork).w,a2
		clr.l	(a2)+
		clr.l	(a2)+
		clr.l	(a2)+
		rts

; ---- end _inc/LevelSizeLoad & BgScrollSpeed (JP1).asm
; ---- begin _inc/DeformLayers (JP1).asm
; ---------------------------------------------------------------------------
; Background layer deformation subroutines
; ---------------------------------------------------------------------------

; ||||||||||||||| S U B R O U T I N E |||||||||||||||||||||||||||||||||||||||


scroll:	; disasm: DeformLayers
		tst.b	(scroll_start).w
		beq.s	.bgscroll
		rts
; ===========================================================================

	.bgscroll:
		clr.w	(scrflaga).w
		clr.w	(scrflagb).w
		clr.w	(scrflagc).w
		clr.w	(scrflagz).w
		bsr.w	scroll_h
.scroll1:				; original name (disasm: DeformLayers+$1C)
		bsr.w	scroll_v
.scroll2:				; original name (disasm: DeformLayers+$20)
		bsr.w	scrchk
.scroll_end:				; original name (disasm: DeformLayers+$24)
		move.w	(scra_v_posit).w,(vscroll).w
		move.w	(scrb_v_posit).w,(v_bgscrposy_vdp).w
		moveq	#0,d0
		move.b	(stageno).w,d0
		add.w	d0,d0
		move.w	scrsettbl(pc,d0.w),d0
		jmp	scrsettbl(pc,d0.w)
; End of function DeformLayers

; ===========================================================================
; ---------------------------------------------------------------------------
; Offset index for background layer deformation code
; ---------------------------------------------------------------------------
scrsettbl:	dc.w zone1set-scrsettbl, zone2set-scrsettbl	; disasm: Deform_Index
		dc.w zone3set-scrsettbl, zone4set-scrsettbl
		dc.w zone5set-scrsettbl, zone6set-scrsettbl
		zonewarning scrsettbl,2
		dc.w zone1set-scrsettbl
; ---------------------------------------------------------------------------
; Green Hill Zone background layer deformation code
; ---------------------------------------------------------------------------

; ||||||||||||||| S U B R O U T I N E |||||||||||||||||||||||||||||||||||||||


zone1set:	; disasm: Deform_GHZ
	; block 3 - distant mountains
		move.w	(scra_hz).w,d4
		ext.l	d4
		asl.l	#5,d4
		move.l	d4,d1
		asl.l	#1,d4
		add.l	d1,d4
		moveq	#0,d6
		bsr.w	scrollz_h
	; block 2 - hills & waterfalls
		move.w	(scra_hz).w,d4
		ext.l	d4
		asl.l	#7,d4
		moveq	#0,d6
		bsr.w	scrollc_h
	; calculate Y position
		lea	(hscrollbuff).w,a1
		move.w	(scra_v_posit).w,d0
		andi.w	#$7FF,d0
		lsr.w	#5,d0
		neg.w	d0
		addi.w	#$20,d0
		bpl.s	.limitY
		moveq	#0,d0
	.limitY:
		move.w	d0,d4
		move.w	d0,(v_bgscrposy_vdp).w
		move.w	(scra_h_posit).w,d0
		cmpi.b	#advamd,(gmmode).w
		bne.s	.notTitle
		moveq	#0,d0	; reset foreground position in title screen
	.notTitle:
		neg.w	d0
		swap	d0
	; auto-scroll clouds
		lea	(hscrollwork).w,a2
		addi.l	#$10000,(a2)+
		addi.l	#$C000,(a2)+
		addi.l	#$8000,(a2)+
	; calculate background scroll
		move.w	(hscrollwork).w,d0
		add.w	(scrz_h_posit).w,d0
		neg.w	d0
		move.w	#$1F,d1
		sub.w	d4,d1
		bcs.s	.gotoCloud2
	.cloudLoop1:		; upper cloud (32px)
		move.l	d0,(a1)+
		dbf	d1,.cloudLoop1

	.gotoCloud2:
		move.w	(hscrollwork+4).w,d0
		add.w	(scrz_h_posit).w,d0
		neg.w	d0
		move.w	#$F,d1
	.cloudLoop2:		; middle cloud (16px)
		move.l	d0,(a1)+
		dbf	d1,.cloudLoop2

		move.w	(hscrollwork+8).w,d0
		add.w	(scrz_h_posit).w,d0
		neg.w	d0
		move.w	#$F,d1
	.cloudLoop3:		; lower cloud (16px)
		move.l	d0,(a1)+
		dbf	d1,.cloudLoop3

		move.w	#$2F,d1
		move.w	(scrz_h_posit).w,d0
		neg.w	d0
	.mountainLoop:		; distant mountains (48px)
		move.l	d0,(a1)+
		dbf	d1,.mountainLoop

		move.w	#$27,d1
		move.w	(scrc_h_posit).w,d0
		neg.w	d0
	.hillLoop:			; hills & waterfalls (40px)
		move.l	d0,(a1)+
		dbf	d1,.hillLoop

		move.w	(scrc_h_posit).w,d0
		move.w	(scra_h_posit).w,d2
		sub.w	d0,d2
		ext.l	d2
		asl.l	#8,d2
		divs.w	#$68,d2
		ext.l	d2
		asl.l	#8,d2
		moveq	#0,d3
		move.w	d0,d3
		move.w	#$47,d1
		add.w	d4,d1
	.waterLoop:			; water deformation
		move.w	d3,d0
		neg.w	d0
		move.l	d0,(a1)+
		swap	d3
		add.l	d2,d3
		swap	d3
		dbf	d1,.waterLoop
		rts
; End of function Deform_GHZ

; ---------------------------------------------------------------------------
; Labyrinth Zone background layer deformation code
; ---------------------------------------------------------------------------

; ||||||||||||||| S U B R O U T I N E |||||||||||||||||||||||||||||||||||||||


zone2set:	; disasm: Deform_LZ
	; plain background scroll
		move.w	(scra_hz).w,d4
		ext.l	d4
		asl.l	#7,d4
		move.w	(scra_vz).w,d5
		ext.l	d5
		asl.l	#7,d5
		bsr.w	scrollb_hv

		move.w	(scrb_v_posit).w,(v_bgscrposy_vdp).w
		lea	(zone2settbl).l,a3
		lea	(awasintbl).l,a2
		move.b	(waterdirec).w,d2
		move.b	d2,d3
		addi.w	#$80,(waterdirec).w

		add.w	(scrb_v_posit).w,d2
		andi.w	#$FF,d2
		add.w	(scra_v_posit).w,d3
		andi.w	#$FF,d3
		lea	(hscrollbuff).w,a1
		move.w	#$DF,d1
		move.w	(scra_h_posit).w,d0
		neg.w	d0
		move.w	d0,d6
		swap	d0
		move.w	(scrb_h_posit).w,d0
		neg.w	d0
	if CB_FullRipple
		; SCROLL:518-538. Repeat each phase after 128 lines, even above water.
	else
		move.w	(waterposi).w,d4
		move.w	(scra_v_posit).w,d5
	; write normal scroll before meeting water position
	.normalLoop:		
		cmp.w	d4,d5	; is current y >= water y?
		bge.s	.underwaterLoop	; if yes, branch
		move.l	d0,(a1)+
		addq.w	#1,d5
		addq.b	#1,d2
		addq.b	#1,d3
		dbf	d1,.normalLoop
		rts
	; apply water deformation when underwater
	endif
	.underwaterLoop:
	if CB_FullRipple
		andi.w	#$7F,d2
		andi.w	#$7F,d3
	endif
		move.b	(a3,d3.w),d4
		ext.w	d4
		add.w	d6,d4
		move.w	d4,(a1)+
		move.b	(a2,d2.w),d4
		ext.w	d4
		add.w	d0,d4
		move.w	d4,(a1)+
		addq.b	#1,d2
		addq.b	#1,d3
		dbf	d1,.underwaterLoop
		rts

zone2settbl:	; disasm: Lz_Scroll_Data
		dc.b   1,  1,  2,  2,  3,  3,  3,  3,  2,  2,  1,  1,  0,  0,  0,  0
		dc.b   0,  0,  0,  0,  0,  0,  0,  0,  0,  0,  0,  0,  0,  0,  0,  0
		dc.b   0,  0,  0,  0,  0,  0,  0,  0,  0,  0,  0,  0,  0,  0,  0,  0
		dc.b   0,  0,  0,  0,  0,  0,  0,  0,  0,  0,  0,  0,  0,  0,  0,  0
		dc.b   0,  0,  0,  0,  0,  0,  0,  0,  0,  0,  0,  0,  0,  0,  0,  0
		dc.b   0,  0,  0,  0,  0,  0,  0,  0,  0,  0,  0,  0,  0,  0,  0,  0
		dc.b   0,  0,  0,  0,  0,  0,  0,  0,  0,  0,  0,  0,  0,  0,  0,  0
		dc.b   0,  0,  0,  0,  0,  0,  0,  0,  0,  0,  0,  0,  0,  0,  0,  0
		dc.b  -1, -1, -2, -2, -3, -3, -3, -3, -2, -2, -1, -1,  0,  0,  0,  0
		dc.b   0,  0,  0,  0,  0,  0,  0,  0,  0,  0,  0,  0,  0,  0,  0,  0
		dc.b   1,  1,  2,  2,  3,  3,  3,  3,  2,  2,  1,  1,  0,  0,  0,  0
		dc.b   0,  0,  0,  0,  0,  0,  0,  0,  0,  0,  0,  0,  0,  0,  0,  0
		dc.b   0,  0,  0,  0,  0,  0,  0,  0,  0,  0,  0,  0,  0,  0,  0,  0
		dc.b   0,  0,  0,  0,  0,  0,  0,  0,  0,  0,  0,  0,  0,  0,  0,  0
		dc.b   0,  0,  0,  0,  0,  0,  0,  0,  0,  0,  0,  0,  0,  0,  0,  0
		dc.b   0,  0,  0,  0,  0,  0,  0,  0,  0,  0,  0,  0,  0,  0,  0,  0
; End of function Deform_LZ

; ---------------------------------------------------------------------------
; Marble Zone background layer deformation code
; ---------------------------------------------------------------------------

; ||||||||||||||| S U B R O U T I N E |||||||||||||||||||||||||||||||||||||||


zone3set:	; disasm: Deform_MZ
	; block 1 - dungeon interior
		move.w	(scra_hz).w,d4
		ext.l	d4
		asl.l	#6,d4
		move.l	d4,d1
		asl.l	#1,d4
		add.l	d1,d4
		moveq	#2,d6
		bsr.w	scrollb_h
	; block 3 - mountains
		move.w	(scra_hz).w,d4
		ext.l	d4
		asl.l	#6,d4
		moveq	#6,d6
		bsr.w	scrollz_h
	; block 2 - bushes & antique buildings
		move.w	(scra_hz).w,d4
		ext.l	d4
		asl.l	#7,d4
		moveq	#4,d6
		bsr.w	scrollc_h
	; calculate y-position of background
		move.w	#$200,d0	; start with 512px, ignoring 2 chunks
		move.w	(scra_v_posit).w,d1
		subi.w	#$1C8,d1	; 0% scrolling when y <= 56px 
		bcs.s	.noYscroll
		move.w	d1,d2
		add.w	d1,d1
		add.w	d2,d1
		asr.w	#2,d1
		add.w	d1,d0
	.noYscroll:
		move.w	d0,(scrc_v_posit).w
		move.w	d0,(scrz_v_posit).w
		bsr.w	scrollb_v
		move.w	(scrb_v_posit).w,(v_bgscrposy_vdp).w
	; do something with redraw flags
		move.b	(scrflagb).w,d0
		or.b	(scrflagc).w,d0
		or.b	d0,(scrflagz).w
		clr.b	(scrflagb).w
		clr.b	(scrflagc).w
	; calculate background scroll buffer
		lea	(hscrollwork).w,a1
		move.w	(scra_h_posit).w,d2
		neg.w	d2
		move.w	d2,d0
		asr.w	#2,d0
		sub.w	d2,d0
		ext.l	d0
		asl.l	#3,d0
		divs.w	#5,d0
		ext.l	d0
		asl.l	#4,d0
		asl.l	#8,d0
		moveq	#0,d3
		move.w	d2,d3
		asr.w	#1,d3
		move.w	#4,d1
	.cloudLoop:		
		move.w	d3,(a1)+
		swap	d3
		add.l	d0,d3
		swap	d3
		dbf	d1,.cloudLoop

		move.w	(scrz_h_posit).w,d0
		neg.w	d0
		move.w	#1,d1
	.mountainLoop:		
		move.w	d0,(a1)+
		dbf	d1,.mountainLoop

		move.w	(scrc_h_posit).w,d0
		neg.w	d0
		move.w	#8,d1
	.bushLoop:		
		move.w	d0,(a1)+
		dbf	d1,.bushLoop

		move.w	(scrb_h_posit).w,d0
		neg.w	d0
		move.w	#$F,d1
	.interiorLoop:		
		move.w	d0,(a1)+
		dbf	d1,.interiorLoop

		lea	(hscrollwork).w,a2
		move.w	(scrb_v_posit).w,d0
		subi.w	#$200,d0	; subtract 512px (unused 2 chunks)
		move.w	d0,d2
		cmpi.w	#$100,d0
		blo.s	.limitY
		move.w	#$100,d0
	.limitY:
		andi.w	#$1F0,d0
		lsr.w	#3,d0
		lea	(a2,d0.w),a2
		bra.w	zonescrsetsub
; End of function Deform_MZ

; ---------------------------------------------------------------------------
; Star Light Zone background layer deformation code
; ---------------------------------------------------------------------------

; ||||||||||||||| S U B R O U T I N E |||||||||||||||||||||||||||||||||||||||


zone4set:	; disasm: Deform_SLZ
	; vertical scrolling
		move.w	(scra_vz).w,d5
		ext.l	d5
		asl.l	#7,d5
		bsr.w	scrollb_hv2
		move.w	(scrb_v_posit).w,(v_bgscrposy_vdp).w
	; calculate background scroll buffer
		lea	(hscrollwork).w,a1
		move.w	(scra_h_posit).w,d2
		neg.w	d2
		move.w	d2,d0
		asr.w	#3,d0
		sub.w	d2,d0
		ext.l	d0
		asl.l	#4,d0
		divs.w	#$1C,d0
		ext.l	d0
		asl.l	#4,d0
		asl.l	#8,d0
		moveq	#0,d3
		move.w	d2,d3
		move.w	#$1B,d1
	.starLoop:		
		move.w	d3,(a1)+
		swap	d3
		add.l	d0,d3
		swap	d3
		dbf	d1,.starLoop

		move.w	d2,d0
		asr.w	#3,d0
		move.w	d0,d1
		asr.w	#1,d1
		add.w	d1,d0
		move.w	#4,d1
	.buildingLoop1:		; distant black buildings
		move.w	d0,(a1)+
		dbf	d1,.buildingLoop1

		move.w	d2,d0
		asr.w	#2,d0
		move.w	#4,d1
	.buildingLoop2:		; closer buildings
		move.w	d0,(a1)+
		dbf	d1,.buildingLoop2

		move.w	d2,d0
		asr.w	#1,d0
		move.w	#$1D,d1
	.bottomLoop:		; bottom part of background
		move.w	d0,(a1)+
		dbf	d1,.bottomLoop

		lea	(hscrollwork).w,a2
		move.w	(scrb_v_posit).w,d0
		move.w	d0,d2
		subi.w	#$C0,d0
		andi.w	#$3F0,d0
		lsr.w	#3,d0
		lea	(a2,d0.w),a2
;-------------------------------------------------------------------------------
;-------------------------------------------------------------------------------
zonescrsetsub:	; disasm: Bg_Scroll_X
		lea	(hscrollbuff).w,a1
		move.w	#$E,d1
		move.w	(scra_h_posit).w,d0
		neg.w	d0
		swap	d0
		andi.w	#$F,d2
		add.w	d2,d2
		move.w	(a2)+,d0
		jmp	.pixelJump(pc,d2.w)		; skip pixels for first row
	.blockLoop:
		move.w	(a2)+,d0
	.pixelJump:		
		move.l	d0,(a1)+
		move.l	d0,(a1)+
		move.l	d0,(a1)+
		move.l	d0,(a1)+
		move.l	d0,(a1)+
		move.l	d0,(a1)+
		move.l	d0,(a1)+
		move.l	d0,(a1)+
		move.l	d0,(a1)+
		move.l	d0,(a1)+
		move.l	d0,(a1)+
		move.l	d0,(a1)+
		move.l	d0,(a1)+
		move.l	d0,(a1)+
		move.l	d0,(a1)+
		move.l	d0,(a1)+
		dbf	d1,.blockLoop
		rts

; ---------------------------------------------------------------------------
; Spring Yard Zone background layer deformation code
; ---------------------------------------------------------------------------

; ||||||||||||||| S U B R O U T I N E |||||||||||||||||||||||||||||||||||||||


zone5set:	; disasm: Deform_SYZ
	; vertical scrolling
		move.w	(scra_vz).w,d5
		ext.l	d5
		asl.l	#4,d5
		move.l	d5,d1
		asl.l	#1,d5
		add.l	d1,d5
		bsr.w	scrollb_hv2
		move.w	(scrb_v_posit).w,(v_bgscrposy_vdp).w
	; calculate background scroll buffer
		lea	(hscrollwork).w,a1
		move.w	(scra_h_posit).w,d2
		neg.w	d2
		move.w	d2,d0
		asr.w	#3,d0
		sub.w	d2,d0
		ext.l	d0
		asl.l	#3,d0
		divs.w	#8,d0
		ext.l	d0
		asl.l	#4,d0
		asl.l	#8,d0
		moveq	#0,d3
		move.w	d2,d3
		asr.w	#1,d3
		move.w	#7,d1
	.cloudLoop:		
		move.w	d3,(a1)+
		swap	d3
		add.l	d0,d3
		swap	d3
		dbf	d1,.cloudLoop

		move.w	d2,d0
		asr.w	#3,d0
		move.w	#4,d1
	.mountainLoop:		
		move.w	d0,(a1)+
		dbf	d1,.mountainLoop

		move.w	d2,d0
		asr.w	#2,d0
		move.w	#5,d1
	.buildingLoop:		
		move.w	d0,(a1)+
		dbf	d1,.buildingLoop

		move.w	d2,d0
		move.w	d2,d1
		asr.w	#1,d1
		sub.w	d1,d0
		ext.l	d0
		asl.l	#4,d0
		divs.w	#$E,d0
		ext.l	d0
		asl.l	#4,d0
		asl.l	#8,d0
		moveq	#0,d3
		move.w	d2,d3
		asr.w	#1,d3
		move.w	#$D,d1
	.bushLoop:		
		move.w	d3,(a1)+
		swap	d3
		add.l	d0,d3
		swap	d3
		dbf	d1,.bushLoop

		lea	(hscrollwork).w,a2
		move.w	(scrb_v_posit).w,d0
		move.w	d0,d2
		andi.w	#$1F0,d0
		lsr.w	#3,d0
		lea	(a2,d0.w),a2
		bra.w	zonescrsetsub
; End of function Deform_SYZ

; ---------------------------------------------------------------------------
; Scrap Brain Zone background layer deformation code
; ---------------------------------------------------------------------------

; ||||||||||||||| S U B R O U T I N E |||||||||||||||||||||||||||||||||||||||


zone6set:	; disasm: Deform_SBZ
		tst.b	(v_act).w
		bne.w	zone6set_2
	; block 1 - lower black buildings
		move.w	(scra_hz).w,d4
		ext.l	d4
		asl.l	#7,d4
		moveq	#2,d6
		bsr.w	scrollb_h
	; block 3 - distant brown buildings
		move.w	(scra_hz).w,d4
		ext.l	d4
		asl.l	#6,d4
		moveq	#6,d6
		bsr.w	scrollz_h
	; block 2 - upper black buildings
		move.w	(scra_hz).w,d4
		ext.l	d4
		asl.l	#5,d4
		move.l	d4,d1
		asl.l	#1,d4
		add.l	d1,d4
		moveq	#4,d6
		bsr.w	scrollc_h
	; vertical scrolling
		moveq	#0,d4
		move.w	(scra_vz).w,d5
		ext.l	d5
		asl.l	#5,d5
		bsr.w	scrollb_hvv

		move.w	(scrb_v_posit).w,d0
		move.w	d0,(scrc_v_posit).w
		move.w	d0,(scrz_v_posit).w
		move.w	d0,(v_bgscrposy_vdp).w
		move.b	(scrflagb).w,d0
		or.b	(scrflagz).w,d0
		or.b	d0,(scrflagc).w
		clr.b	(scrflagb).w
		clr.b	(scrflagz).w
	; calculate background scroll buffer
		lea	(hscrollwork).w,a1
		move.w	(scra_h_posit).w,d2
		neg.w	d2
		asr.w	#2,d2
		move.w	d2,d0
		asr.w	#1,d0
		sub.w	d2,d0
		ext.l	d0
		asl.l	#3,d0
		divs.w	#4,d0
		ext.l	d0
		asl.l	#4,d0
		asl.l	#8,d0
		moveq	#0,d3
		move.w	d2,d3
		move.w	#3,d1
	.cloudLoop:		
		move.w	d3,(a1)+
		swap	d3
		add.l	d0,d3
		swap	d3
		dbf	d1,.cloudLoop

		move.w	(scrz_h_posit).w,d0
		neg.w	d0
		move.w	#9,d1
	.buildingLoop1:		; distant brown buildings
		move.w	d0,(a1)+
		dbf	d1,.buildingLoop1

		move.w	(scrc_h_posit).w,d0
		neg.w	d0
		move.w	#6,d1
	.buildingLoop2:		; upper black buildings
		move.w	d0,(a1)+
		dbf	d1,.buildingLoop2

		move.w	(scrb_h_posit).w,d0
		neg.w	d0
		move.w	#$A,d1
	.buildingLoop3:		; lower black buildings
		move.w	d0,(a1)+
		dbf	d1,.buildingLoop3
		lea	(hscrollwork).w,a2
		move.w	(scrb_v_posit).w,d0
		move.w	d0,d2
		andi.w	#$1F0,d0
		lsr.w	#3,d0
		lea	(a2,d0.w),a2
		bra.w	zonescrsetsub
;-------------------------------------------------------------------------------
zone6set_2:;loc_68A2: [disasm: Deform_SBZ2]
	; plain background deformation
		move.w	(scra_hz).w,d4
		ext.l	d4		
		asl.l	#6,d4
		move.w	(scra_vz).w,d5
		ext.l	d5
		asl.l	#5,d5
		bsr.w	scrollb_hv
		move.w	(scrb_v_posit).w,(v_bgscrposy_vdp).w
	; copy fg & bg x-position to hscroll table
		lea	(hscrollbuff).w,a1
		move.w	#223,d1
		move.w	(scra_h_posit).w,d0
		neg.w	d0
		swap	d0
		move.w	(scrb_h_posit).w,d0
		neg.w	d0
	.loop:		
		move.l	d0,(a1)+
		dbf	d1,.loop
		rts
; End of function Deform_SBZ

; ---------------------------------------------------------------------------
; Subroutine to scroll the level horizontally as Sonic moves
; ---------------------------------------------------------------------------

; ||||||||||||||| S U B R O U T I N E |||||||||||||||||||||||||||||||||||||||


scroll_h:	; disasm: ScrollHoriz
		move.w	(scra_h_posit).w,d4 ; save old screen position
		bsr.s	scrh_move
		move.w	(scra_h_posit).w,d0
		andi.w	#$10,d0
		move.b	(scra_h_count).w,d1
		eor.b	d1,d0
		bne.s	.return
		eori.b	#$10,(scra_h_count).w
		move.w	(scra_h_posit).w,d0
		sub.w	d4,d0		; compare new with old screen position
		bpl.s	.scrollRight

		bset	#2,(scrflaga).w ; screen moves backward
		rts

	.scrollRight:
		bset	#3,(scrflaga).w ; screen moves forward

	.return:
		rts
; End of function ScrollHoriz


; ||||||||||||||| S U B R O U T I N E |||||||||||||||||||||||||||||||||||||||


scrh_move:	; disasm: MoveScreenHoriz
		move.w	(v_player+xposi).w,d0
		sub.w	(scra_h_posit).w,d0 ; Sonic's distance from left edge of screen
	if CB_CenterCamera
		subi.w	#160,d0		; SCROLL:954,962-964
		blt.s	left_check
		bgt.s	right_check
	else
	if FixBugs
		; Fix horizontal wrap bug
		; https://info.sonicretro.org/SCHG_How-to:Fix_the_camera_follow_bug
		subi.w	#(320/2)-16,d0	; is distance less than 144px?
		blt.s	left_check	; if yes, branch
		subi.w	#16,d0		; is distance more than 160px?
		bge.s	right_check	; if yes, branch
	else
		subi.w	#(320/2)-16,d0	; is distance less than 144px?
		bcs.s	left_check	; if yes, branch
		subi.w	#16,d0		; is distance more than 160px?
		bcc.s	right_check	; if yes, branch
	endif
	endif
.scrl_h_end:				; original name (disasm: MoveScreenHoriz+$14)
		clr.w	(scra_hz).w
		rts
; ===========================================================================

right_check:	; disasm: SH_AheadOfMid
		cmpi.w	#16,d0		; is Sonic within 16px of middle area?
		blo.s	SH_Ahead16	; if yes, branch
		move.w	#16,d0		; set to 16 if greater

SH_Ahead16:
		add.w	(scra_h_posit).w,d0
		cmp.w	(scralim_right).w,d0
		blt.s	check_ok
		move.w	(scralim_right).w,d0

check_ok:	; disasm: SH_SetScreen
		move.w	d0,d1
		sub.w	(scra_h_posit).w,d1
		asl.w	#8,d1
		move.w	d0,(scra_h_posit).w ; set new screen position
		move.w	d1,(scra_hz).w ; set distance for screen movement
		rts
; ===========================================================================

left_check:	; disasm: SH_BehindMid
	if FixBugs
		; Fix the camera follow bug
		; https://info.sonicretro.org/SCHG_How-to:Fix_the_camera_follow_bug
		cmpi.w	#-16,d0		; is Sonic within -16px of middle area?
		bgt.s	SH_Behind16	; if yes, branch
		move.w	#-16,d0		; set to -16 if lower
SH_Behind16:
	endif
		add.w	(scra_h_posit).w,d0
		cmp.w	(scralim_left).w,d0
		bgt.s	check_ok
		move.w	(scralim_left).w,d0
		bra.s	check_ok
; End of function MoveScreenHoriz

; ===========================================================================
.hs_move:				; original name (disasm: SH_BehindMid+$10)
		tst.w	d0
		bpl.s	hs_plus
		move.w	#-2,d0
		bra.s	left_check

hs_plus:	; disasm: loc_6610
		move.w	#2,d0
		bra.s	right_check

; ---------------------------------------------------------------------------
; Subroutine to scroll the level vertically as Sonic moves
; ---------------------------------------------------------------------------

; ||||||||||||||| S U B R O U T I N E |||||||||||||||||||||||||||||||||||||||


scroll_v:	; disasm: ScrollVertical
		moveq	#0,d1
		move.w	(v_player+yposi).w,d0
		sub.w	(scra_v_posit).w,d0 ; Sonic's distance from top of screen
		btst	#2,(v_player+cddat).w ; is Sonic rolling?
		beq.s	SV_NotRolling	; if not, branch
		subq.w	#5,d0

SV_NotRolling:
		btst	#1,(v_player+cddat).w ; is Sonic jumping?
		beq.s	loc_664A	; if not, branch

		addi.w	#32,d0
		sub.w	(scra_vline).w,d0
		bcs.s	sv_move_main2
		subi.w	#64,d0
		bcc.s	sv_move_main2
		tst.b	(limmoveflag).w
		bne.s	sv_move_sub2
		bra.s	sv_end
; ===========================================================================

loc_664A:
		sub.w	(scra_vline).w,d0
		bne.s	sv_move_main
		tst.b	(limmoveflag).w
		bne.s	sv_move_sub2

sv_end:	; disasm: loc_6656
		clr.w	(scra_vz).w
		rts
; ===========================================================================

sv_move_main:	; disasm: loc_665C
		cmpi.w	#$60,(scra_vline).w
		bne.s	sv_move_main1
		move.w	(v_player+mspeed).w,d1
		bpl.s	loc_666C
		neg.w	d1

loc_666C:
		cmpi.w	#$800,d1
		bhs.s	sv_move_main2
		move.w	#$600,d1
		cmpi.w	#6,d0
		bgt.s	sv_move_plus
		cmpi.w	#-6,d0
		blt.s	sv_move_minus
		bra.s	sv_move_sub
; ===========================================================================

sv_move_main1:	; disasm: loc_6684
		move.w	#$200,d1
		cmpi.w	#2,d0
		bgt.s	sv_move_plus
		cmpi.w	#-2,d0
		blt.s	sv_move_minus
		bra.s	sv_move_sub
; ===========================================================================

sv_move_main2:	; disasm: loc_6696
		move.w	#$1000,d1
		cmpi.w	#$10,d0
		bgt.s	sv_move_plus
		cmpi.w	#-$10,d0
		blt.s	sv_move_minus
		bra.s	sv_move_sub
; ===========================================================================

sv_move_sub2:	; disasm: loc_66A8
		moveq	#0,d0
		move.b	d0,(limmoveflag).w

sv_move_sub:	; disasm: loc_66AE
		moveq	#0,d1
		move.w	d0,d1
		add.w	(scra_v_posit).w,d1
		tst.w	d0
		bpl.w	scrv_down_ch
		bra.w	scrv_up_ch
; ===========================================================================

sv_move_minus:	; disasm: loc_66C0
		neg.w	d1
		ext.l	d1
		asl.l	#8,d1
		add.l	(scra_v_posit).w,d1
		swap	d1

scrv_up_ch:	; disasm: loc_66CC
		cmp.w	(scralim_up).w,d1
		bgt.s	scrv_move
		cmpi.w	#-$100,d1
		bgt.s	loc_66F0
		andi.w	#$7FF,d1
		andi.w	#$7FF,(v_player+yposi).w
		andi.w	#$7FF,(scra_v_posit).w
		andi.w	#$3FF,(scrb_v_posit).w
		bra.s	scrv_move
; ===========================================================================

loc_66F0:
		move.w	(scralim_up).w,d1
		bra.s	scrv_move
; ===========================================================================

sv_move_plus:	; disasm: loc_66F6
		ext.l	d1
		asl.l	#8,d1
		add.l	(scra_v_posit).w,d1
		swap	d1

scrv_down_ch:	; disasm: loc_6700
		cmp.w	(scralim_down).w,d1
		blt.s	scrv_move
		subi.w	#$800,d1
		bcs.s	loc_6720
		andi.w	#$7FF,(v_player+yposi).w
		subi.w	#$800,(scra_v_posit).w
		andi.w	#$3FF,(scrb_v_posit).w
		bra.s	scrv_move
; ===========================================================================

loc_6720:
		move.w	(scralim_down).w,d1

scrv_move:	; disasm: loc_6724
		move.w	(scra_v_posit).w,d4
		swap	d1
		move.l	d1,d3
		sub.l	(scra_v_posit).w,d3
		ror.l	#8,d3
		move.w	d3,(scra_vz).w
		move.l	d1,(scra_v_posit).w
		move.w	(scra_v_posit).w,d0
		andi.w	#$10,d0
		move.b	(scra_v_count).w,d1
		eor.b	d1,d0
		bne.s	.return
		eori.b	#$10,(scra_v_count).w
		move.w	(scra_v_posit).w,d0
		sub.w	d4,d0
		bpl.s	.scrollBottom
		bset	#0,(scrflaga).w
		rts
; ===========================================================================

	.scrollBottom:
		bset	#1,(scrflaga).w

	.return:
		rts
; End of function ScrollVertical


; ||||||||||||||| S U B R O U T I N E |||||||||||||||||||||||||||||||||||||||
; Scrolls background and sets redraw flags.
; d4 - background x offset * $10000
; d5 - background y offset * $10000

scrollb_hv:	; disasm: BGScroll_XY
		move.l	(scrb_h_posit).w,d2
		move.l	d2,d0
		add.l	d4,d0
		move.l	d0,(scrb_h_posit).w
		move.l	d0,d1
		swap	d1
		andi.w	#$10,d1
		move.b	(scrb_h_count).w,d3
		eor.b	d3,d1
		bne.s	scrollb_hvv	; no change in Y
		eori.b	#$10,(scrb_h_count).w
		sub.l	d2,d0	; new - old
		bpl.s	.scrollRight
		bset	#2,(scrflagb).w
		bra.s	scrollb_hvv
	.scrollRight:
		bset	#3,(scrflagb).w
scrollb_hvv:	; disasm: BGScroll_YRelative
		move.l	(scrb_v_posit).w,d3
		move.l	d3,d0
		add.l	d5,d0
		move.l	d0,(scrb_v_posit).w
		move.l	d0,d1
		swap	d1
		andi.w	#$10,d1
		move.b	(scrb_v_count).w,d2
		eor.b	d2,d1
		bne.s	.return
		eori.b	#$10,(scrb_v_count).w
		sub.l	d3,d0
		bpl.s	.scrollBottom
		bset	#0,(scrflagb).w
		rts
	.scrollBottom:
		bset	#1,(scrflagb).w
	.return:
		rts
; End of function BGScroll_XY

scrollb_hv2:	; disasm: Bg_Scroll_Y
		move.l	(scrb_v_posit).w,d3
		move.l	d3,d0
		add.l	d5,d0
		move.l	d0,(scrb_v_posit).w
		move.l	d0,d1
		swap	d1
		andi.w	#$10,d1
		move.b	(scrb_v_count).w,d2
		eor.b	d2,d1
		bne.s	.return
		eori.b	#$10,(scrb_v_count).w
		sub.l	d3,d0
		bpl.s	.scrollBottom
		bset	#4,(scrflagb).w
		rts
	.scrollBottom:
		bset	#5,(scrflagb).w
	.return:
		rts


; ||||||||||||||| S U B R O U T I N E |||||||||||||||||||||||||||||||||||||||


scrollb_v:	; disasm: BGScroll_YAbsolute
		move.w	(scrb_v_posit).w,d3
		move.w	d0,(scrb_v_posit).w
		move.w	d0,d1
		andi.w	#$10,d1
		move.b	(scrb_v_count).w,d2
		eor.b	d2,d1
		bne.s	.return
		eori.b	#$10,(scrb_v_count).w
		sub.w	d3,d0
		bpl.s	.scrollBottom
		bset	#0,(scrflagb).w
		rts
	.scrollBottom:
		bset	#1,(scrflagb).w
	.return:
		rts
; End of function BGScroll_YAbsolute


; ||||||||||||||| S U B R O U T I N E |||||||||||||||||||||||||||||||||||||||
; d6 - bit to set for redraw

scrollb_h:	; disasm: BGScroll_Block1
		move.l	(scrb_h_posit).w,d2
		move.l	d2,d0
		add.l	d4,d0
		move.l	d0,(scrb_h_posit).w
		move.l	d0,d1
		swap	d1
		andi.w	#$10,d1
		move.b	(scrb_h_count).w,d3
		eor.b	d3,d1
		bne.s	.return
		eori.b	#$10,(scrb_h_count).w
		sub.l	d2,d0
		bpl.s	.scrollRight
		bset	d6,(scrflagb).w
		bra.s	.return
	.scrollRight:
		addq.b	#1,d6
		bset	d6,(scrflagb).w
	.return:
		rts
; End of function BGScroll_Block1


; ||||||||||||||| S U B R O U T I N E |||||||||||||||||||||||||||||||||||||||


scrollc_h:	; disasm: BGScroll_Block2
		move.l	(scrc_h_posit).w,d2
		move.l	d2,d0
		add.l	d4,d0
		move.l	d0,(scrc_h_posit).w
		move.l	d0,d1
		swap	d1
		andi.w	#$10,d1
		move.b	(scrc_h_count).w,d3
		eor.b	d3,d1
		bne.s	.return
		eori.b	#$10,(scrc_h_count).w
		sub.l	d2,d0
		bpl.s	.scrollRight
		bset	d6,(scrflagc).w
		bra.s	.return
	.scrollRight:
		addq.b	#1,d6
		bset	d6,(scrflagc).w
	.return:
		rts
;-------------------------------------------------------------------------------
scrollz_h:	; disasm: BGScroll_Block3
		move.l	(scrz_h_posit).w,d2
		move.l	d2,d0
		add.l	d4,d0
		move.l	d0,(scrz_h_posit).w
		move.l	d0,d1
		swap	d1
		andi.w	#$10,d1
		move.b	(scrz_h_count).w,d3
		eor.b	d3,d1
		bne.s	.return
		eori.b	#$10,(scrz_h_count).w
		sub.l	d2,d0
		bpl.s	.scrollRight
		bset	d6,(scrflagz).w
		bra.s	.return
	.scrollRight:
		addq.b	#1,d6
		bset	d6,(scrflagz).w
	.return:
		rts

; ---- end _inc/DeformLayers (JP1).asm
; ---- begin _inc/Level Drawing (JP1).asm
; ||||||||||||||| S U B R O U T I N E |||||||||||||||||||||||||||||||||||||||

; sub_6886:
scrollwrtadva:	; disasm: LoadTilesAsYouMove_BGOnly
		lea	(vdp_control_port).l,a5
		lea	(vdp_data_port).l,a6
		lea	(scrflagb).w,a2
		lea	(scrb_h_posit).w,a3
		lea	(mapwka+$40).w,a4
		move.w	#$6000,d2
		bsr.w	scrollwrtb
		lea	(scrflagc).w,a2
		lea	(scrc_h_posit).w,a3
		bra.w	scrollwrtc
; End of function sub_6886

; ---------------------------------------------------------------------------
; Subroutine to display correct tiles as you move
; ---------------------------------------------------------------------------

; ||||||||||||||| S U B R O U T I N E |||||||||||||||||||||||||||||||||||||||


scrollwrt:	; disasm: LoadTilesAsYouMove
		lea	(vdp_control_port).l,a5
		lea	(vdp_data_port).l,a6
		; First, update the background
		lea	(scrflagbw).w,a2	; Scroll block 1 scroll flags
		lea	(scrb_h_posiw).w,a3	; Scroll block 1 X coordinate
		lea	(mapwka+$40).w,a4
		move.w	#$6000,d2			; VRAM thing for selecting Plane B
		bsr.w	scrollwrtb
		lea	(scrflagcw).w,a2	; Scroll block 2 scroll flags
		lea	(scrc_h_posiw).w,a3	; Scroll block 2 X coordinate
		bsr.w	scrollwrtc
		; REV01 added a third scroll block, though, technically,
		; the RAM for it was already there in REV00
		lea	(scrflagzw).w,a2	; Scroll block 3 scroll flags
		lea	(scrz_h_posiw).w,a3	; Scroll block 3 X coordinate
		bsr.w	scrollwrtz
		; Then, update the foreground
		lea	(scrflagaw).w,a2	; Foreground scroll flags
		lea	(scra_h_posiw).w,a3		; Foreground X coordinate
		lea	(mapwka).w,a4
		move.w	#$4000,d2			; VRAM thing for selecting Plane A
		; The FG's update function is inlined here
.scrollwrt2:				; original name (disasm: LoadTilesAsYouMove+$48)
		tst.b	(a2)
		beq.s	locret_6952	; If there are no flags set, nothing needs updating
		bclr	#0,(a2)
		beq.s	loc_6908
		; Draw new tiles at the top
		moveq	#-16,d4	; Y coordinate. Note that 16 is the size of a block in pixels
		moveq	#-16,d5 ; X coordinate
		bsr.w	vramadrset
		moveq	#-16,d4 ; Y coordinate
		moveq	#-16,d5 ; X coordinate
		bsr.w	hblockwrt

loc_6908:
		bclr	#1,(a2)
		beq.s	loc_6922
		; Draw new tiles at the bottom
		move.w	#224,d4	; Start at bottom of the screen. Since this draws from top to bottom, we don't need 224+16
		moveq	#-16,d5
		bsr.w	vramadrset
		move.w	#224,d4
		moveq	#-16,d5
		bsr.w	hblockwrt

loc_6922:
		bclr	#2,(a2)
		beq.s	loc_6938
		; Draw new tiles on the left
		moveq	#-16,d4
		moveq	#-16,d5
		bsr.w	vramadrset
		moveq	#-16,d4
		moveq	#-16,d5
		bsr.w	vblockwrt

loc_6938:
		bclr	#3,(a2)
		beq.s	locret_6952
		; Draw new tiles on the right
		moveq	#-16,d4
		move.w	#320,d5
		bsr.w	vramadrset
		moveq	#-16,d4
		move.w	#320,d5
		bsr.w	vblockwrt

locret_6952:
		rts
; End of function LoadTilesAsYouMove


; ||||||||||||||| S U B R O U T I N E |||||||||||||||||||||||||||||||||||||||

; sub_6954:
scrollwrtb:	; disasm: DrawBGScrollBlock1
		tst.b	(a2)
		beq.w	locret_69F2
		bclr	#0,(a2)
		beq.s	loc_6972
		; Draw new tiles at the top
		moveq	#-16,d4
		moveq	#-16,d5
		bsr.w	vramadrset
		moveq	#-16,d4
		moveq	#-16,d5
		bsr.w	hblockwrt

loc_6972:
		bclr	#1,(a2)
		beq.s	loc_698E
		; Draw new tiles at the top
		move.w	#224,d4
		moveq	#-16,d5
		bsr.w	vramadrset
		move.w	#224,d4
		moveq	#-16,d5
		bsr.w	hblockwrt

loc_698E:
		bclr	#2,(a2)
		beq.s	locj_6D56
		; Draw new tiles on the left
		moveq	#-16,d4
		moveq	#-16,d5
		bsr.w	vramadrset
		moveq	#-16,d4
		moveq	#-16,d5
		bsr.w	vblockwrt

locj_6D56:
		bclr	#3,(a2)
		beq.s	locj_6D70
		; Draw new tiles on the right
		moveq	#-16,d4
		move.w	#320,d5
		bsr.w	vramadrset
		moveq	#-16,d4
		move.w	#320,d5
		bsr.w	vblockwrt

locj_6D70:
		bclr	#4,(a2)
		beq.s	locj_6D88
		; Draw entire row at the top
		moveq	#-16,d4
		moveq	#0,d5
		bsr.w	vramadrset1
		moveq	#-16,d4
		moveq	#0,d5
		moveq	#(512/16)-1,d6
		bsr.w	hblockwrt1

locj_6D88:
		bclr	#5,(a2)
		beq.s	locret_69F2
		; Draw entire row at the bottom
		move.w	#224,d4
		moveq	#0,d5
		bsr.w	vramadrset1
		move.w	#224,d4
		moveq	#0,d5
		moveq	#(512/16)-1,d6
		bsr.w	hblockwrt1

locret_69F2:
		rts
; End of function DrawBGScrollBlock1


; ||||||||||||||| S U B R O U T I N E |||||||||||||||||||||||||||||||||||||||

; Essentially, this draws everything that isn't scroll block 1
; sub_69F4:
scrollwrtc:	; disasm: DrawBGScrollBlock2
		tst.b	(a2)
		beq.w	locj_6DF2
		cmpi.b	#id_SBZ,(stageno).w
		beq.w	scrollwrtc2
		bclr	#0,(a2)
		beq.s	locj_6DD2
		; Draw new tiles on the left
		move.w	#224/2,d4	; Draw the bottom half of the screen
		moveq	#-16,d5
		bsr.w	vramadrset
		move.w	#224/2,d4
		moveq	#-16,d5
		moveq	#3-1,d6		; Draw three rows... could this be a repurposed version of the above unused code?
		bsr.w	vblockwrt2

locj_6DD2:
		bclr	#1,(a2)
		beq.s	locj_6DF2
		; Draw new tiles on the right
		move.w	#224/2,d4
		move.w	#320,d5
		bsr.w	vramadrset
		move.w	#224/2,d4
		move.w	#320,d5
		moveq	#3-1,d6
		bsr.w	vblockwrt2

locj_6DF2:
		rts
;===============================================================================

; [SCROLL.ASM:1609 / 1755] ＺＯＮＥ６ / *ＺＯＮＥ３
;     "ZONE6” / “ZONE3"
;     (annotates: zone6wrttbl / zone3wrttbl (live))
zone6wrttbl:	; disasm: locj_6DF4
		dc.b $00,$00,$00,$00,$00,$06,$06,$06,$06,$06,$06,$06,$06,$06,$06,$04
		dc.b $04,$04,$04,$04,$04,$04,$02,$02,$02,$02,$02,$02,$02,$02,$02,$02
		dc.b $02,$00						
;===============================================================================

scrollwrtc2:	; disasm: Draw_SBz
		moveq	#-16,d4
		bclr	#0,(a2)
		bne.s	locj_6E28
		bclr	#1,(a2)
		beq.s	locj_6E72
		move.w	#224,d4

locj_6E28:
		lea	(zone6wrttbl+1).l,a0
		move.w	(scrb_v_posit).w,d0
		add.w	d4,d0
		andi.w	#$1F0,d0
		lsr.w	#4,d0
		move.b	(a0,d0.w),d0
		lea	(vblockwrt3tbl).l,a3
		movea.w	(a3,d0.w),a3
		beq.s	locj_6E5E
		moveq	#-16,d5
		movem.l	d4/d5,-(sp)
		bsr.w	vramadrset
		movem.l	(sp)+,d4/d5
		bsr.w	hblockwrt
		bra.s	locj_6E72
;===============================================================================

locj_6E5E:
		moveq	#0,d5
		movem.l	d4/d5,-(sp)
		bsr.w	vramadrset1
		movem.l	(sp)+,d4/d5
		moveq	#(512/16)-1,d6
		bsr.w	hblockwrt1

locj_6E72:
		tst.b	(a2)
		bne.s	scrollwrtc3
		rts
;===============================================================================

scrollwrtc3:	; disasm: locj_6E78
		moveq	#-16,d4
		moveq	#-16,d5
		move.b	(a2),d0
		andi.b	#$A8,d0
		beq.s	locj_6E8C
		lsr.b	#1,d0
		move.b	d0,(a2)
		move.w	#320,d5

locj_6E8C:
		lea	(zone6wrttbl).l,a0
		move.w	(scrb_v_posit).w,d0
		andi.w	#$1F0,d0
		lsr.w	#4,d0
		lea	(a0,d0.w),a0
		bra.w	vblockwrt3						
;===============================================================================

; locj_6EA4:
scrollwrtz:	; disasm: DrawBGScrollBlock3
		tst.b	(a2)
		beq.w	locj_6EF0
		cmpi.b	#id_MZ,(stageno).w
		beq.w	scrollwrtz2
		bclr	#0,(a2)
		beq.s	locj_6ED0
		; Draw new tiles on the left
		move.w	#$40,d4
		moveq	#-16,d5
		bsr.w	vramadrset
		move.w	#$40,d4
		moveq	#-16,d5
		moveq	#3-1,d6
		bsr.w	vblockwrt2

locj_6ED0:
		bclr	#1,(a2)
		beq.s	locj_6EF0
		; Draw new tiles on the right
		move.w	#$40,d4
		move.w	#320,d5
		bsr.w	vramadrset
		move.w	#$40,d4
		move.w	#320,d5
		moveq	#3-1,d6
		bsr.w	vblockwrt2

locj_6EF0:
		rts

;===============================================================================

zone3wrttbl:	; disasm: locj_6EF2
		dc.b $00,$00,$00,$00,$00,$00,$06,$06,$04,$04,$04,$04,$04,$04,$04,$04
		dc.b $04,$02,$02,$02,$02,$02,$02,$02,$02,$02,$02,$02,$02,$02,$02,$02
		dc.b $02,$02,$02,$02,$02,$02,$02,$02,$02,$02,$02,$02,$02,$02,$02,$02
		dc.b $02,$02,$02,$02,$02,$02,$02,$02,$02,$02,$02,$02,$02,$02,$02,$02
		dc.b $02,$02,$02,$02,$02,$02,$02,$02,$02,$02,$02,$02,$02,$02,$02,$02
		dc.b $02,$02,$02,$02,$02,$02,$02,$02,$02,$02,$02,$02,$02,$02,$02,$02
		dc.b $02,$00
;===============================================================================

scrollwrtz2:	; disasm: Draw_Mz
		moveq	#-16,d4
		bclr	#0,(a2)
		bne.s	locj_6F66
		bclr	#1,(a2)
		beq.s	locj_6FAE
		move.w	#224,d4

locj_6F66:
		lea	(zone3wrttbl+1).l,a0
		move.w	(scrb_v_posit).w,d0
		subi.w	#$200,d0
		add.w	d4,d0
		andi.w	#$7F0,d0
		lsr.w	#4,d0
		move.b	(a0,d0.w),d0
		movea.w	vblockwrt3tbl(pc,d0.w),a3
		beq.s	locj_6F9A
		moveq	#-16,d5
		movem.l	d4/d5,-(sp)
		bsr.w	vramadrset
		movem.l	(sp)+,d4/d5
		bsr.w	hblockwrt
		bra.s	locj_6FAE
;===============================================================================

locj_6F9A:
		moveq	#0,d5
		movem.l	d4/d5,-(sp)
		bsr.w	vramadrset1
		movem.l	(sp)+,d4/d5
		moveq	#(512/16)-1,d6
		bsr.w	hblockwrt1

locj_6FAE:
		tst.b	(a2)
		bne.s	scrollwrtz3
		rts
;===============================================================================

scrollwrtz3:	; disasm: locj_6FB4
		moveq	#-16,d4
		moveq	#-16,d5
		move.b	(a2),d0
		andi.b	#$A8,d0
		beq.s	locj_6FC8
		lsr.b	#1,d0
		move.b	d0,(a2)
		move.w	#320,d5

locj_6FC8:
		lea	(zone3wrttbl).l,a0
		move.w	(scrb_v_posit).w,d0
		subi.w	#$200,d0
		andi.w	#$7F0,d0
		lsr.w	#4,d0
		lea	(a0,d0.w),a0
		bra.w	vblockwrt3
;===============================================================================

vblockwrt3tbl:	; disasm: locj_6FE4
		dc.w scrb_h_posiw
		dc.w scrb_h_posiw
		dc.w scrc_h_posiw
		dc.w scrz_h_posiw
;===============================================================================

vblockwrt3:	; disasm: locj_6FEC
		moveq	#((224+16+16)/16)-1,d6
		move.l	#$800000,d7

locj_6FF4:			
		moveq	#0,d0
		move.b	(a0)+,d0
		btst	d0,(a2)
		beq.s	locj_701C
		movea.w	vblockwrt3tbl(pc,d0.w),a3
		movem.l	d4/d5/a0,-(sp)
		movem.l	d4/d5,-(sp)
		bsr.w	mapadrset
		movem.l	(sp)+,d4/d5
		bsr.w	vramadrset
		bsr.w	blockwrt
		movem.l	(sp)+,d4/d5/a0
	
locj_701C:
		addi.w	#16,d4
		dbf	d6,locj_6FF4
		clr.b	(a2)
		rts

; ||||||||||||||| S U B R O U T I N E |||||||||||||||||||||||||||||||||||||||

; Don't be fooled by the name: this function's for drawing from left to right
; when the camera's moving up or down
; DrawTiles_LR:
hblockwrt:	; disasm: DrawBlocks_LR
		moveq	#((320+16+16)/16)-1,d6	; Draw the entire width of the screen + two extra columns
; DrawTiles_LR_2:
hblockwrt2:	; disasm: DrawBlocks_LR_2
		move.l	#$800000,d7	; Delta between rows of tiles
		move.l	d0,d1

.loop:
		movem.l	d4-d5,-(sp)
		bsr.w	mapadrset
		move.l	d1,d0
		bsr.w	blockwrt
		addq.b	#4,d1		; Two tiles ahead
		andi.b	#$7F,d1		; Wrap around row
		movem.l	(sp)+,d4-d5
		addi.w	#16,d5		; Move X coordinate one block ahead
		dbf	d6,.loop
		rts
; End of function DrawBlocks_LR


; ||||||||||||||| S U B R O U T I N E |||||||||||||||||||||||||||||||||||||||

; DrawTiles_LR_3:
hblockwrt1:	; disasm: DrawBlocks_LR_3
		move.l	#$800000,d7
		move.l	d0,d1

.loop:
		movem.l	d4-d5,-(sp)
		bsr.w	mapadrset1
		move.l	d1,d0
		bsr.w	blockwrt
		addq.b	#4,d1
		andi.b	#$7F,d1
		movem.l	(sp)+,d4-d5
		addi.w	#16,d5
		dbf	d6,.loop
		rts
; End of function DrawBlocks_LR_3


; ||||||||||||||| S U B R O U T I N E |||||||||||||||||||||||||||||||||||||||

; Don't be fooled by the name: this function's for drawing from top to bottom
; when the camera's moving left or right
; DrawTiles_TB:
vblockwrt:	; disasm: DrawBlocks_TB
		moveq	#((224+16+16)/16)-1,d6	; Draw the entire height of the screen + two extra rows
; DrawTiles_TB_2:
vblockwrt2:	; disasm: DrawBlocks_TB_2
		move.l	#$800000,d7	; Delta between rows of tiles
		move.l	d0,d1

.loop:
		movem.l	d4-d5,-(sp)
		bsr.w	mapadrset
		move.l	d1,d0
		bsr.w	blockwrt
		addi.w	#$100,d1	; Two rows ahead
		andi.w	#$FFF,d1	; Wrap around plane
		movem.l	(sp)+,d4-d5
		addi.w	#16,d4		; Move X coordinate one block ahead
		dbf	d6,.loop
		rts
; End of function DrawBlocks_TB_2


; ||||||||||||||| S U B R O U T I N E |||||||||||||||||||||||||||||||||||||||

; Draws a block's worth of tiles
; Parameters:
; a0 = Pointer to block metadata (block index and X/Y flip)
; a1 = Pointer to block
; a5 = Pointer to VDP command port
; a6 = Pointer to VDP data port
; d0 = VRAM command to access plane
; d2 = VRAM plane A/B specifier
; d7 = Plane row delta
; DrawTiles:
blockwrt:	; disasm: DrawBlock
		or.w	d2,d0	; OR in that plane A/B specifier to the VRAM command
		swap	d0
.blkwrt_nl:				; original name (disasm: DrawBlock+$4)
		btst	#4,(a0)	; Check Y-flip bit
		bne.s	blkwrt_ud
		btst	#3,(a0)	; Check X-flip bit
		bne.s	blkwrt_lr
		move.l	d0,(a5)
		move.l	(a1)+,(a6)	; Write top two tiles
		add.l	d7,d0		; Next row
		move.l	d0,(a5)
		move.l	(a1)+,(a6)	; Write bottom two tiles
		rts
; ===========================================================================

blkwrt_lr:	; disasm: DrawFlipX
		move.l	d0,(a5)
		move.l	(a1)+,d4
		eori.l	#$8000800,d4	; Invert X-flip bits of each tile
		swap	d4		; Swap the tiles around
		move.l	d4,(a6)		; Write top two tiles
		add.l	d7,d0		; Next row
		move.l	d0,(a5)
		move.l	(a1)+,d4
		eori.l	#$8000800,d4
		swap	d4
		move.l	d4,(a6)		; Write bottom two tiles
		rts
; ===========================================================================

blkwrt_ud:	; disasm: DrawFlipY
		btst	#3,(a0)
		bne.s	blkwrt_ul
		move.l	d0,(a5)
		move.l	(a1)+,d5
		move.l	(a1)+,d4
		eori.l	#$10001000,d4
		move.l	d4,(a6)
		add.l	d7,d0
		move.l	d0,(a5)
		eori.l	#$10001000,d5
		move.l	d5,(a6)
		rts
; ===========================================================================

blkwrt_ul:	; disasm: DrawFlipXY
		move.l	d0,(a5)
		move.l	(a1)+,d5
		move.l	(a1)+,d4
		eori.l	#$18001800,d4
		swap	d4
		move.l	d4,(a6)
		add.l	d7,d0
		move.l	d0,(a5)
		eori.l	#$18001800,d5
		swap	d5
		move.l	d5,(a6)
		rts
; End of function DrawBlocks


; ||||||||||||||| S U B R O U T I N E |||||||||||||||||||||||||||||||||||||||

; Gets address of block at a certain coordinate
; Parameters:
; a4 = Pointer to level layout
; d4 = Relative Y coordinate
; d5 = Relative X coordinate
; Returns:
; a0 = Address of block metadata
; a1 = Address of block
; DrawBlocks:
mapadrset:	; disasm: GetBlockData
		add.w	(a3),d5

mapadrset1:	; disasm: GetBlockData_2
		add.w	4(a3),d4
.mapadrset2:				; original name (disasm: GetBlockData_2+$4)
		lea	(blockwk).w,a1
		; Turn Y coordinate into index into level layout
		move.w	d4,d3
		lsr.w	#1,d3
		andi.w	#$380,d3
		; Turn X coordinate into index into level layout
		lsr.w	#3,d5
		move.w	d5,d0
		lsr.w	#5,d0
		andi.w	#$7F,d0
		; Get chunk from level layout
		add.w	d3,d0
		moveq	#-1,d3
		move.b	(a4,d0.w),d3
		beq.s	locret_6C1E	; If chunk 00, just return a pointer to the first block (expected to be empty)
		; Turn chunk ID into index into chunk table
		subq.b	#1,d3
		andi.w	#$7F,d3
		ror.w	#7,d3
		; Turn Y coordinate into index into chunk
		add.w	d4,d4
		andi.w	#$1E0,d4
		; Turn X coordinate into index into chunk
		andi.w	#$1E,d5
		; Get block metadata from chunk
		add.w	d4,d3
		add.w	d5,d3
		movea.l	d3,a0
		move.w	(a0),d3
		; Turn block ID into address
		andi.w	#$3FF,d3
		lsl.w	#3,d3
		adda.w	d3,a1

locret_6C1E:
		rts
; End of function GetBlockData


; ||||||||||||||| S U B R O U T I N E |||||||||||||||||||||||||||||||||||||||

; Produces a VRAM plane access command from coordinates
; Parameters:
; d4 = Relative Y coordinate
; d5 = Relative X coordinate
; Returns VDP command in d0
vramadrset:	; disasm: Calc_VRAM_Pos
		add.w	(a3),d5

vramadrset1:	; disasm: Calc_VRAM_Pos_2
		add.w	4(a3),d4
		; Floor the coordinates to the nearest pair of tiles (the size of a block).
		; Also note that this wraps the value to the size of the plane:
		; The plane is 64*8 wide, so wrap at $100, and it's 32*8 tall, so wrap at $200
		andi.w	#$F0,d4
		andi.w	#$1F0,d5
		; Transform the adjusted coordinates into a VDP command
		lsl.w	#4,d4
		lsr.w	#2,d5
		add.w	d5,d4
		moveq	#3,d0	; Highest bits of plane VRAM address
		swap	d0
		move.w	d4,d0
		rts
; End of function Calc_VRAM_Pos


; ||||||||||||||| S U B R O U T I N E |||||||||||||||||||||||||||||||||||||||
; not used

; This is just like Calc_VRAM_Pos, but seemingly for an earlier
; VRAM layout: the only difference is the high bits of the
; plane's VRAM address, which are 10 instead of 11.
; Both the foreground and background are at $C000 and $E000
; respectively, so this one starting at $8000 makes no sense.
; sub_6C3C:
vramadrset2:	; disasm: Calc_VRAM_Pos_Unknown
		add.w	4(a3),d4
		add.w	(a3),d5
		andi.w	#$F0,d4
		andi.w	#$1F0,d5
		lsl.w	#4,d4
		lsr.w	#2,d5
		add.w	d5,d4
		moveq	#2,d0
		swap	d0
		move.w	d4,d0
		rts
; End of function Calc_VRAM_Pos_Unknown

; ---------------------------------------------------------------------------
; Subroutine to load tiles as soon as the level appears
; ---------------------------------------------------------------------------

; ||||||||||||||| S U B R O U T I N E |||||||||||||||||||||||||||||||||||||||


mapwrt:	; disasm: LoadTilesFromStart
		lea	(vdp_control_port).l,a5
		lea	(vdp_data_port).l,a6
		lea	(scra_h_posit).w,a3
		lea	(mapwka).w,a4
		move.w	#$4000,d2
		bsr.s	mapwrt2
		lea	(scrb_h_posit).w,a3
		lea	(mapwka+$40).w,a4
		move.w	#$6000,d2
		tst.b	(stageno).w
		beq.w	mapwrt_z1
		cmpi.b	#id_MZ,(stageno).w
		beq.w	mapwrt_z3
		cmpi.w	#(id_SBZ<<8)+0,(stageno).w
		beq.w	mapwrt_z6
		cmpi.b	#id_EndZ,(stageno).w
		beq.w	mapwrt_z1
; End of function LoadTilesFromStart


; ||||||||||||||| S U B R O U T I N E |||||||||||||||||||||||||||||||||||||||

mapwrt2:	; disasm: DrawChunks
		moveq	#-16,d4
		moveq	#((224+16+16)/16)-1,d6

.loop:
.mapwrt3:				; original name (disasm: DrawChunks+$4)
		movem.l	d4-d6,-(sp)
		moveq	#0,d5
		move.w	d4,d1
		bsr.w	vramadrset
		move.w	d1,d4
		moveq	#0,d5
		moveq	#(512/16)-1,d6
		bsr.w	hblockwrt2
		movem.l	(sp)+,d4-d6
		addi.w	#16,d4
		dbf	d6,.loop
		rts
; End of function DrawChunks


; ||||||||||||||| S U B R O U T I N E |||||||||||||||||||||||||||||||||||||||

mapwrt_z1:	; disasm: Draw_GHz_Bg
		moveq	#0,d4
		moveq	#((224+16+16)/16)-1,d6

locj_7224:		
		movem.l	d4-d6,-(sp)
		lea	(zone1wrttbl).l,a0
		move.w	(scrb_v_posit).w,d0
		add.w	d4,d0
		andi.w	#$F0,d0
		bsr.w	mapwrt_sub
		movem.l	(sp)+,d4-d6
		addi.w	#16,d4
		dbf	d6,locj_7224
		rts
; ===========================================================================

zone1wrttbl:	; disasm: locj_724a
		dc.b $00,$00,$00,$00,$06,$06,$06,$04,$04,$04,$00,$00,$00,$00,$00,$00
; ===========================================================================

;locj_725a:
mapwrt_z3:	; disasm: Draw_Mz_Bg
		moveq	#-16,d4
		moveq	#((224+16+16)/16)-1,d6

locj_725E:			
		movem.l	d4-d6,-(sp)
		lea	(zone3wrttbl+1).l,a0
		move.w	(scrb_v_posit).w,d0
		subi.w	#$200,d0
		add.w	d4,d0
		andi.w	#$7F0,d0
		bsr.w	mapwrt_sub
		movem.l	(sp)+,d4-d6
		addi.w	#16,d4
		dbf	d6,locj_725E
		rts
; ===========================================================================

;locj_7288:
mapwrt_z6:	; disasm: Draw_SBz_Bg
		moveq	#-16,d4
		moveq	#((224+16+16)/16)-1,d6

locj_728C:			
		movem.l	d4-d6,-(sp)
		lea	(zone6wrttbl+1).l,a0
		move.w	(scrb_v_posit).w,d0
		add.w	d4,d0
		andi.w	#$1F0,d0
		bsr.w	mapwrt_sub
		movem.l	(sp)+,d4-d6
		addi.w	#16,d4
		dbf	d6,locj_728C
		rts
; ===========================================================================

mapwrt_tbl:	; disasm: locj_72B2
		dc.w scrb_h_posit
		dc.w scrb_h_posit
		dc.w scrc_h_posit
		dc.w scrz_h_posit
; ===========================================================================

mapwrt_sub:	; disasm: locj_72Ba
		lsr.w	#4,d0
		move.b	(a0,d0.w),d0
		movea.w	mapwrt_tbl(pc,d0.w),a3
		beq.s	locj_72da
		moveq	#-16,d5
		movem.l	d4/d5,-(sp)
		bsr.w	vramadrset
		movem.l	(sp)+,d4/d5
		bsr.w	hblockwrt
		bra.s	locj_72EE

locj_72da:
		moveq	#0,d5
		movem.l	d4/d5,-(sp)
		bsr.w	vramadrset1
		movem.l	(sp)+,d4/d5
		moveq	#(512/16)-1,d6
		bsr.w	hblockwrt1

locj_72EE:
		rts

; ---- end _inc/Level Drawing (JP1).asm
	endif

; ---------------------------------------------------------------------------
; Subroutine to load basic level data
; ---------------------------------------------------------------------------

; ||||||||||||||| S U B R O U T I N E |||||||||||||||||||||||||||||||||||||||


mapinit:	; disasm: LevelDataLoad
		moveq	#0,d0
		move.b	(stageno).w,d0
		lsl.w	#4,d0
		lea	(mapinittbl).l,a2
		lea	(a2,d0.w),a2
		move.l	a2,-(sp)
		addq.l	#4,a2
		movea.l	(a2)+,a0
		lea	(blockwk).w,a1	; RAM address for 16x16 mappings
		move.w	#make_art_tile(ArtTile_Level,0,FALSE),d0
		bsr.w	mapdevr
		movea.l	(a2)+,a0
		lea	(workram).l,a1 ; RAM address for 256x256 mappings
		bsr.w	unlze
		bsr.w	mapset
		move.w	(a2)+,d0
		move.w	(a2),d0
		andi.w	#$FF,d0
		cmpi.w	#(id_LZ<<8)+3,(stageno).w ; is level SBZ3 (LZ4) ?
		bne.s	.notSBZ3	; if not, branch
		moveq	#palid_SBZ3,d0	; use SB3 palette

.notSBZ3:
		cmpi.w	#(id_SBZ<<8)+1,(stageno).w ; is level SBZ2?
		beq.s	.isSBZorFZ	; if yes, branch
		cmpi.w	#(id_SBZ<<8)+2,(stageno).w ; is level FZ?
		bne.s	.normalpal	; if not, branch

.isSBZorFZ:
		moveq	#palid_SBZ2,d0	; use SBZ2/FZ palette

.normalpal:
		bsr.w	colorset	; load palette (based on d0)
		movea.l	(sp)+,a2
		addq.w	#4,a2		; read number for 2nd PLC
		moveq	#0,d0
		move.b	(a2),d0
		beq.s	.skipPLC	; if 2nd PLC is 0 (i.e. the ending sequence), branch
		bsr.w	divdevset		; load pattern load cues

.skipPLC:
		rts
; End of function LevelDataLoad

; ---------------------------------------------------------------------------
; Level layout loading subroutine
; ---------------------------------------------------------------------------

; ||||||||||||||| S U B R O U T I N E |||||||||||||||||||||||||||||||||||||||


mapset:	; disasm: LevelLayoutLoad
		lea	(mapwka).w,a3
	if FixBugs
		move.w	#(mapwka_end-mapwka)/4-1,d1
	else
		; ; v_lvllayout is only $400 bytes, but this clears $800...
		; In Sonic 2, this function was corrected to only clear the
		; layout buffer.
		move.w	#(mapwka_end-mapwka)/2-1,d1
	endif
		moveq	#0,d0

LevLoad_ClrRam:
		move.l	d0,(a3)+
		dbf	d1,LevLoad_ClrRam ; clear the RAM ($A400-A7FF)

		lea	(mapwka).w,a3 ; RAM address for level layout
		moveq	#0,d1
		bsr.w	mapset2 ; load level layout into RAM
		lea	(mapwka+$40).w,a3 ; RAM address for background layout
		moveq	#2,d1
; End of function LevelLayoutLoad

; "LevelLayoutLoad2" is run twice - for the level and the background

; ||||||||||||||| S U B R O U T I N E |||||||||||||||||||||||||||||||||||||||


mapset2:	; disasm: LevelLayoutLoad2
		move.w	(stageno).w,d0
		lsl.b	#6,d0
		lsr.w	#5,d0
		move.w	d0,d2
		add.w	d0,d0
		add.w	d2,d0
		add.w	d1,d0
		lea	(zonemaptbl).l,a1
		move.w	(a1,d0.w),d0
		lea	(a1,d0.w),a1
		moveq	#0,d1
		move.w	d1,d2
		move.b	(a1)+,d1	; load level width (in tiles)
		move.b	(a1)+,d2	; load level height (in tiles)

LevLoad_NumRows:
		move.w	d1,d0
		movea.l	a3,a0

LevLoad_Row:
		move.b	(a1)+,(a0)+
		dbf	d0,LevLoad_Row	; load 1 row
		lea	$80(a3),a3	; do next row
		dbf	d2,LevLoad_NumRows ; repeat for number of rows
		rts
