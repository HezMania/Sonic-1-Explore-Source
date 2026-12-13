; ===========================================================================
; SPGAME.ASM
; Original file date 1991-05-15, ROM range 0045DE-004CEB (REV01)
; Layout per The Sonic Code Book, Appendix A (Module Map).
; ===========================================================================

; ===========================================================================

; ---------------------------------------------------------------------------
; Special Stage
; ---------------------------------------------------------------------------

spgame:	; disasm: GM_Special
		move.w	#sfx_EnterSS,d0
		bsr.w	soundset ; play special stage entry sound
		bsr.w	flashout
		disable_ints
		lea	(vdp_control_port).l,a6
		move.w	#$8B03,(a6)	; line scroll mode
		move.w	#$8004,(a6)	; 8-colour mode
		move.w	#$8A00+175,(hintposi).w
		move.w	#$9011,(a6)	; 128-cell hscroll size
		disable_display
		bsr.w	scrinit
		enable_ints
		fillVRAM	0, ArtTile_SS_Plane_1*tile_size+plane_size_64x32, ArtTile_SS_Plane_5*tile_size
		bsr.w	spmapset
		moveq	#plcid_SpecialStage,d0
		bsr.w	alldevset	; load special stage patterns

		clearRAM playerwk
		clearRAM v_levelvariables
		clearRAM sysdirec0
		clearRAM bitdevwk

		clr.b	(waterflag).w
		clr.w	(gameflag).w
		moveq	#palid_Special,d0
		bsr.w	colorset	; load special stage palette
	if CB_TestStages
		move.b	(cbSSRequest).w,(cbSSActive).w
		clr.b	(cbSSRequest).w
	endif
		jsr	(sprmapset).l		; load SS layout data
		move.l	#0,(scra_h_posit).w
		move.l	#0,(scra_v_posit).w
		move.b	#play01_act,(v_player).w ; load special stage Sonic object
		bsr.w	spbgcnt
		clr.w	(rotdir).w	; set stage angle to "upright"
		move.w	#$40,(rotspd).w ; set stage rotation speed
		move.w	#bgm_SS,d0
		bsr.w	bgmset	; play special stage BG music
		move.w	#0,(swbufcnt).w
		lea	(replaytbl).l,a1
		moveq	#6,d0
		lsl.w	#2,d0
		movea.l	(a1,d0.w),a1
		move.b	1(a1),(replaycnt).w
		subq.b	#1,(replaycnt).w
		clr.w	(plring).w
		clr.b	(plring_f2).w
		move.w	#0,(editmode).w
		move.w	#1800,(waittimer).w
		tst.b	(f_debugcheat).w ; has debug cheat been entered?
		beq.s	SS_NoDebug	; if not, branch
		btst	#bitA,(swdata1).w ; is A button pressed?
		beq.s	SS_NoDebug	; if not, branch
		move.b	#1,(debugflag).w ; enable debug mode

SS_NoDebug:
		enable_display
		bsr.w	flashin

; ---------------------------------------------------------------------------
; Main Special Stage loop
; ---------------------------------------------------------------------------

spgameloop:	; disasm: SS_MainLoop
	if CB_TestStages
		tst.b	(cbSSActive).w
		bne.s	.sample		; Start is a rotation control in these tests
	endif
		bsr.w	pause
.sample:
		move.b	#$A,(int_flg).w
		bsr.w	sync
		bsr.w	swbufset
		move.w	(swdata1).w,(swdata).w
	if CB_TestStages
		tst.b	(cbSSActive).w
		beq.s	.normal
		bsr.w	CBSS_Controls
		tst.b	d0
		bne.w	spgameend2	; Down+Start exits without a results screen
.normal:
	endif
	if CB_StageRetry
		tst.b	(v_player+objoff_3E).w
		beq.s	.run
		bsr.w	CBSS_Retry
.run:
	endif
		jsr	(action).l
		jsr	(patset).l
		jsr	(sprscr).l
		bsr.w	spbgscr
		tst.w	(demoflag).w	; is demo mode on?
		beq.s	SS_ChkEnd	; if not, branch
		tst.w	(waittimer).w ; is there time left on the demo?
		beq.w	spgameend2	; if not, branch

SS_ChkEnd:
		cmpi.b	#spgamemd,(gmmode).w ; is game mode $10 (special stage)?
		beq.w	spgameloop	; if yes, branch

.spgameend:				; original name (disasm: SS_ChkEnd+$A)
		tst.w	(demoflag).w	; is demo mode on?
	if Revision=0
		bne.w	spgameend2	; if yes, branch
	else
		bne.w	spgameend3
	endif
		move.b	#gamemd,(gmmode).w ; set screen mode to $0C (level)
		cmpi.w	#(id_SBZ<<8)+3,(stageno).w ; is level number higher than FZ?
		blo.s	SS_Finish	; if not, branch
		clr.w	(stageno).w	; set to GHZ1

SS_Finish:
		move.w	#60,(waittimer).w ; set delay time to 1 second
		move.w	#$3F,(startcolor).w
		clr.w	(fouttimer).w

spgameloop2:	; disasm: SS_FinLoop
		move.b	#$16,(int_flg).w
		bsr.w	sync
		bsr.w	swbufset
		move.w	(swdata1).w,(swdata).w
		jsr	(action).l
		jsr	(patset).l
		jsr	(sprscr).l
		bsr.w	spbgscr
		subq.w	#1,(fouttimer).w
		bpl.s	loc_47D4
		move.w	#2,(fouttimer).w
		bsr.w	flashout1

loc_47D4:
		tst.w	(waittimer).w
		bne.s	spgameloop2

		disable_ints
		lea	(vdp_control_port).l,a6
		move.w	#$8200+(vram_fg>>10),(a6) ; set foreground nametable address
		move.w	#$8400+(vram_bg>>13),(a6) ; set background nametable address
		move.w	#$9001,(a6)		; 64-cell hscroll size
		bsr.w	scrinit
		locVRAM	ArtTile_Title_Card*tile_size
		lea	(zonecg).l,a0 ; load title card patterns
		bsr.w	bitdev
		jsr	(scoreinit).l
		enable_ints
		moveq	#palid_SSResult,d0
		bsr.w	colorset2	; load results screen palette
		moveq	#plcid_Main,d0
		bsr.w	divdevset2
		moveq	#plcid_SSResult,d0
		bsr.w	divdevset		; load results screen patterns
		move.b	#1,(plscore_f).w ; update score counter
		move.b	#1,(bonus_f).w ; update ring bonus counter
		move.w	(plring).w,d0
		mulu.w	#10,d0		; multiply rings by 10
		move.w	d0,(ringbonus).w ; set rings bonus
		move.w	#bgm_GotThrough,d0
		jsr	(soundset).l	 ; play end-of-level music

		; Expanded clearRAM so the documented loop label is on the store.
		lea	(playerwk).w,a1
		moveq	#0,d0
		move.w	#(playerwk_end-playerwk)/4-1,d1
.loop:
		move.l	d0,(a1)+
		dbf	d1,.loop

		move.b	#spclear_act,(v_ssrescard).w ; load results screen object

spgameloop3:	; disasm: SS_NormalExit
		bsr.w	pause
		move.b	#$C,(int_flg).w
		bsr.w	sync
		jsr	(action).l
		jsr	(patset).l
		bsr.w	divdevcnt
		tst.w	(gameflag).w
		beq.s	spgameloop3
		tst.l	(divdevwk).w
		bne.s	spgameloop3
		move.w	#sfx_EnterSS,d0
		bsr.w	soundset ; play special stage exit sound
		bsr.w	flashout
		rts
; ===========================================================================

spgameend2:	; disasm: SS_ToSegaScreen
		move.b	#logomd,(gmmode).w ; goto Sega screen
		rts

	if Revision<>0
spgameend3:	; disasm: SS_ToLevel
		cmpi.b	#gamemd,(gmmode).w
		beq.s	spgameend2
		rts
	endif

; ---------------------------------------------------------------------------
	if CB_StageRetry
; SPACT:334-341. The stage counter already points to the next layout.
; Rewind it once and let sprmapset rebuild the field between object passes.
CBSS_Retry:
		subq.b	#1,(spstageno).w
		bpl.s	.reload
		move.b	#5,(spstageno).w
.reload:
		clr.w	(plring).w
		clr.b	(plring_f2).w
		moveq	#0,d0
		bra.w	CBSS_Reset
	endif

	if CB_TestStages
; SPACT:130-144. Keep these controls confined to the two test layouts.
CBSS_Controls:
		move.b	(swdata1).w,d0
		btst	#bitStart,d0
		beq.s	.turn
		btst	#bitDn,d0
		bne.s	.quit
		clr.w	(rotspd).w
		bra.s	.bounds
.turn:
		btst	#bitA,d0
		beq.s	.right
		cmpi.w	#-$100,(rotspd).w
		ble.s	.right
		subq.w	#2,(rotspd).w
.right:
		btst	#bitB,d0
		beq.s	.bounds
		cmpi.w	#$100,(rotspd).w
		bge.s	.bounds
		addq.w	#2,(rotspd).w
.bounds:
		andi.w	#(btnC<<8)+btnC,(swdata).w	; C alone jumps
		btst	#bitUp,(v_jpadpress1).w
		bne.s	.again
		; An open edge should restart the test, never index outside the field.
		move.w	#32*24-32,d1
		move.w	#64*24,d2
		btst	#bitB,(cbSSActive).w
		beq.s	.check
		addi.w	#14*24,d1
		move.w	#36*24,d2
.check:
		move.w	(v_player+xposi).w,d0
		sub.w	d1,d0
		cmp.w	d2,d0
		bhs.s	.again
		move.w	(v_player+yposi).w,d0
		addi.w	#48,d0
		sub.w	d1,d0
		cmp.w	d2,d0
		blo.s	.done
.again:
		move.b	(cbSSActive).w,d0
		bsr.s	CBSS_Reset
.done:
		moveq	#0,d0
		rts
.quit:
		moveq	#1,d0
		rts
	endif

	if CB_TestStages|CB_StageRetry
CBSS_Reset:
		lea	(v_player).w,a1
		moveq	#actwide/4-1,d1
.clear:
		clr.l	(a1)+
		dbf	d1,.clear
	if CB_TestStages
		move.b	d0,(cbSSActive).w
	endif
		move.b	#play01_act,(v_player).w
		clr.w	(rotdir).w
		move.w	#$40,(rotspd).w
		jmp	(sprmapset).l
	endif

; ---------------------------------------------------------------------------
; Special stage background loading subroutine
; ---------------------------------------------------------------------------

; ||||||||||||||| S U B R O U T I N E |||||||||||||||||||||||||||||||||||||||


spmapset:	; disasm: SS_BGLoad
		lea	(v_ssbuffer1).l,a1
		lea	(tilemap).l,a0 ; load mappings for the birds and fish
		move.w	#make_art_tile(ArtTile_SS_Background_Fish,2,0),d0
		bsr.w	mapdevr
		locVRAM	ArtTile_SS_Plane_1*tile_size+plane_size_64x32,d3
		lea	(v_ssbuffer1+$80).l,a2
		moveq	#7-1,d7 ; $5000, $6000, $7000, $8000, $9000, $A000, $B000.

loc_48BE:
		move.l	d3,d0
		moveq	#3,d6
		moveq	#0,d4
		cmpi.w	#4-1,d7 ; $8000
		bhs.s	loc_48CC
		moveq	#1,d4

loc_48CC:
		moveq	#8-1,d5

loc_48CE:
		movea.l	a2,a1
		eori.b	#1,d4
		bne.s	loc_48E2
		cmpi.w	#6,d7
		bne.s	loc_48F2

		lea	(v_ssbuffer1).l,a1

loc_48E2:
		movem.l	d0-d4,-(sp)
		moveq	#8-1,d1
		moveq	#8-1,d2
		bsr.w	boxwrt
		movem.l	(sp)+,d0-d4

loc_48F2:
		addi.l	#$100000,d0
		dbf	d5,loc_48CE

		addi.l	#$3800000,d0
		eori.b	#1,d4
		dbf	d6,loc_48CC

		addi.l	#$10000000,d3
		bpl.s	loc_491C
		swap	d3
		addi.l	#$C000,d3
		swap	d3

loc_491C:
		adda.w	#$80,a2
		dbf	d7,loc_48BE

		lea	(v_ssbuffer1).l,a1
		lea	(spawamap).l,a0 ; load mappings for the clouds
		move.w	#make_art_tile(ArtTile_SS_Background_Clouds,2,0),d0
		bsr.w	mapdevr
		copyTilemap	v_ssbuffer1,ArtTile_SS_Plane_5*tile_size,64,32
		copyTilemap	v_ssbuffer1,ArtTile_SS_Plane_5*tile_size+plane_size_64x32,64,64
		rts
; End of function SS_BGLoad

; ---------------------------------------------------------------------------
; Palette cycling routine - special stage
; ---------------------------------------------------------------------------

; ||||||||||||||| S U B R O U T I N E |||||||||||||||||||||||||||||||||||||||


spbgcnt:	; disasm: PalCycle_SS
		tst.w	(pauseflag).w
		bne.s	locret_49E6
		subq.w	#1,(spbgtim).w
		bpl.s	locret_49E6

		lea	(vdp_control_port).l,a6
		move.w	(spbgno).w,d0
		addq.w	#1,(spbgno).w
		andi.w	#$1F,d0
		lsl.w	#2,d0
		lea	(spbgcnttbl).l,a0
		adda.w	d0,a0

		; Time
		move.b	(a0)+,d0
		bpl.s	loc_4992
		move.w	#$1FF,d0

loc_4992:
		move.w	d0,(spbgtim).w

		; Anim
		moveq	#0,d0
		move.b	(a0)+,d0
		move.w	d0,(spbgflag).w
		lea	(bgscratbl).l,a1
		lea	(a1,d0.w),a1
		; FG VRAM
		move.w	#$8200,d0
		move.b	(a1)+,d0
		move.w	d0,(a6)
		; Y coordinate
		move.b	(a1),(vscroll).w

		; BG VRAM
		move.w	#$8400,d0
		move.b	(a0)+,d0
		move.w	d0,(a6)
		move.l	#$40000010,(vdp_control_port).l
		move.l	(vscroll).w,(vdp_data_port).l

		; Palette cycle index
		moveq	#0,d0
		move.b	(a0)+,d0
		bmi.s	loc_49E8
		lea	(spbgcolortbl).l,a1
		adda.w	d0,a1
		lea	(colorwk+$4E).w,a2
		move.l	(a1)+,(a2)+
		move.l	(a1)+,(a2)+
		move.l	(a1)+,(a2)+

locret_49E6:
		rts
; ===========================================================================

loc_49E8:
		move.w	(spbgcol).w,d1	; Doesn't seem to ever be modified...
		cmpi.w	#$8A,d0
		blo.s	loc_49F4
		addq.w	#1,d1

loc_49F4:
		mulu.w	#$2A,d1
		lea	(spbgcolortbl2).l,a1
		adda.w	d1,a1
		andi.w	#$7F,d0

		bclr	#0,d0
		beq.s	loc_4A18
		lea	(colorwk+$6E).w,a2
		move.l	(a1),(a2)+
		move.l	4(a1),(a2)+
		move.l	8(a1),(a2)+

loc_4A18:
		adda.w	#$C,a1
		lea	(colorwk+$5A).w,a2
		cmpi.w	#$A,d0
		blo.s	loc_4A2E
		subi.w	#$A,d0
		lea	(colorwk+$7A).w,a2

loc_4A2E:
		move.w	d0,d1
		add.w	d0,d0
		add.w	d1,d0
		adda.w	d0,a1
		move.l	(a1)+,(a2)+
		move.w	(a1)+,(a2)+
		rts
; End of function PalCycle_SS

; ===========================================================================
SSBGData:	macro time,anim,vram,index,flag1,flag2
		dc.b	(time), (anim), ((vram)*tile_size)>>13
	if flag1
		dc.b	(index)|$80|(flag2)
	else
		dc.b	(index)*12
	endif
		endm

spbgcnttbl:	; disasm: byte_4A3C
		; Time, anim, BG VRAM, palette cycle index & flags
		SSBGData  3,  0, ArtTile_SS_Plane_6, 18, TRUE , FALSE
		SSBGData  3,  0, ArtTile_SS_Plane_6, 16, TRUE , FALSE
		SSBGData  3,  0, ArtTile_SS_Plane_6, 14, TRUE , FALSE
		SSBGData  3,  0, ArtTile_SS_Plane_6, 12, TRUE , FALSE
		SSBGData  3,  0, ArtTile_SS_Plane_6, 10, TRUE , TRUE

		SSBGData  3,  0, ArtTile_SS_Plane_6,  0, TRUE , FALSE
		SSBGData  3,  0, ArtTile_SS_Plane_6,  2, TRUE , FALSE
		SSBGData  3,  0, ArtTile_SS_Plane_6,  4, TRUE , FALSE
		SSBGData  3,  0, ArtTile_SS_Plane_6,  6, TRUE , FALSE
		SSBGData  3,  0, ArtTile_SS_Plane_6,  8, TRUE , FALSE


		SSBGData  7,  8, ArtTile_SS_Plane_6,  0, FALSE, FALSE
		SSBGData  7, 10, ArtTile_SS_Plane_6,  1, FALSE, FALSE
		SSBGData -1, 12, ArtTile_SS_Plane_6,  2, FALSE, FALSE
		SSBGData -1, 12, ArtTile_SS_Plane_6,  2, FALSE, FALSE
		SSBGData  7, 10, ArtTile_SS_Plane_6,  1, FALSE, FALSE
		SSBGData  7,  8, ArtTile_SS_Plane_6,  0, FALSE, FALSE
		SSBGData  3,  0, ArtTile_SS_Plane_5,  8, TRUE , FALSE
		SSBGData  3,  0, ArtTile_SS_Plane_5,  6, TRUE , FALSE
		SSBGData  3,  0, ArtTile_SS_Plane_5,  4, TRUE , FALSE
		SSBGData  3,  0, ArtTile_SS_Plane_5,  2, TRUE , FALSE
		SSBGData  3,  0, ArtTile_SS_Plane_5,  0, TRUE , TRUE

		SSBGData  3,  0, ArtTile_SS_Plane_5, 10, TRUE , FALSE
		SSBGData  3,  0, ArtTile_SS_Plane_5, 12, TRUE , FALSE
		SSBGData  3,  0, ArtTile_SS_Plane_5, 14, TRUE , FALSE
		SSBGData  3,  0, ArtTile_SS_Plane_5, 16, TRUE , FALSE
		SSBGData  3,  0, ArtTile_SS_Plane_5, 18, TRUE , FALSE

		SSBGData  7,  2, ArtTile_SS_Plane_5,  3, FALSE, FALSE
		SSBGData  7,  4, ArtTile_SS_Plane_5,  4, FALSE, FALSE
		SSBGData -1,  6, ArtTile_SS_Plane_5,  5, FALSE, FALSE
		SSBGData -1,  6, ArtTile_SS_Plane_5,  5, FALSE, FALSE
		SSBGData  7,  4, ArtTile_SS_Plane_5,  4, FALSE, FALSE
		SSBGData  7,  2, ArtTile_SS_Plane_5,  3, FALSE, FALSE
		even

SSFGData:	macro vram,y
		dc.b ((vram)*tile_size)>>10, (y)>>8
		endm

bgscratbl:	; disasm: byte_4ABC
		; FG VRAM, Y coordinate
		SSFGData ArtTile_SS_Plane_1, $100
		SSFGData ArtTile_SS_Plane_2,    0
		SSFGData ArtTile_SS_Plane_2, $100
		SSFGData ArtTile_SS_Plane_3,    0
		SSFGData ArtTile_SS_Plane_3, $100
		SSFGData ArtTile_SS_Plane_4,    0
		SSFGData ArtTile_SS_Plane_4, $100
		even

spbgcolortbl:	binclude	"palette/Cycle - Special Stage 1.bin"	; disasm: Pal_SSCyc1
		even
spbgcolortbl2:	binclude	"palette/Cycle - Special Stage 2.bin"	; disasm: Pal_SSCyc2
		even

; ---------------------------------------------------------------------------
; Subroutine to make the special stage background animated
; ---------------------------------------------------------------------------

; ||||||||||||||| S U B R O U T I N E |||||||||||||||||||||||||||||||||||||||


spbgscr:	; disasm: SS_BGAnimate
		move.w	(spbgflag).w,d0
		bne.s	loc_4BF6
		move.w	#0,(scrb_v_posit).w
		move.w	(scrb_v_posit).w,(v_bgscrposy_vdp).w

loc_4BF6:
		cmpi.w	#8,d0
		bhs.s	spbgscr1
		cmpi.w	#6,d0
		bne.s	loc_4C10
		addq.w	#1,(scrz_h_posit).w
		addq.w	#1,(scrb_v_posit).w
		move.w	(scrb_v_posit).w,(v_bgscrposy_vdp).w

loc_4C10:
		moveq	#0,d0
		move.w	(scrb_h_posit).w,d0
		neg.w	d0
		swap	d0
		lea	(spbgscrtbl3).l,a1
		lea	(bitdevwk).w,a3
		moveq	#$A-1,d3

loc_4C26:
		move.w	2(a3),d0
		bsr.w	sinset
		moveq	#0,d2
		move.b	(a1)+,d2
		muls.w	d2,d0
		asr.l	#8,d0
		move.w	d0,(a3)+
		move.b	(a1)+,d2
		ext.w	d2
		add.w	d2,(a3)+
		dbf	d3,loc_4C26
		lea	(bitdevwk).w,a3
		lea	(spbgscrtbl).l,a2
		bra.s	spbgscr2
; ===========================================================================

spbgscr1:	; disasm: loc_4C4E
		cmpi.w	#$C,d0
		bne.s	loc_4C74
		subq.w	#1,(scrz_h_posit).w
		lea	(v_ssscroll_buffer).w,a3
		move.l	#$18000,d2
		moveq	#7-1,d1

loc_4C64:
		move.l	(a3),d0
		sub.l	d2,d0
		move.l	d0,(a3)+
		subi.l	#$2000,d2
		dbf	d1,loc_4C64

loc_4C74:
		lea	(v_ssscroll_buffer).w,a3
		lea	(spbgscrtbl2).l,a2

spbgscr2:	; disasm: loc_4C7E
		lea	(hscrollbuff).w,a1
		move.w	(scrz_h_posit).w,d0
		neg.w	d0
		swap	d0
		moveq	#0,d3
		move.b	(a2)+,d3
		move.w	(scrb_v_posit).w,d2
		neg.w	d2
		andi.w	#$FF,d2
		lsl.w	#2,d2

loc_4C9A:
		move.w	(a3)+,d0
		addq.w	#2,a3
		moveq	#0,d1
		move.b	(a2)+,d1
		subq.w	#1,d1

loc_4CA4:
		move.l	d0,(a1,d2.w)
		addq.w	#4,d2
		andi.w	#$3FC,d2
		dbf	d1,loc_4CA4
		dbf	d3,loc_4C9A
		rts
; End of function SS_BGAnimate

; ===========================================================================
spbgscrtbl:	dc.b 9,	$28, $18, $10, $28, $18, $10, $30, $18,	8, $10,	0	; disasm: byte_4CB8
		even
spbgscrtbl2:	dc.b 6,	$30, $30, $30, $28, $18, $18, $18	; disasm: byte_4CC4
		even
spbgscrtbl3:	dc.b 8,	2, 4, $FF, 2, 3, 8, $FF, 4, 2, 2, 3, 8,	$FD, 4,	2, 2, 3, 2, $FF	; disasm: byte_4CCC
		even
