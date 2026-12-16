; ===========================================================================
; GAME.ASM
; Original file date 1991-05-15, ROM range 003796-0045DD (REV01)
; Layout per The Sonic Code Book, Appendix A (Module Map).
; ===========================================================================


; ---------------------------------------------------------------------------
; Music playlist
; ---------------------------------------------------------------------------
soundtblg:	; disasm: MusicList
		dc.b bgm_GHZ	; GHZ
		dc.b bgm_LZ	; LZ
		dc.b bgm_MZ	; MZ
		dc.b bgm_SLZ	; SLZ
		dc.b bgm_SYZ	; SYZ
		dc.b bgm_SBZ	; SBZ
		zonewarning soundtblg,1
		dc.b bgm_FZ	; Ending
		even
; ===========================================================================

; ---------------------------------------------------------------------------
; Level
; ---------------------------------------------------------------------------

game:	; disasm: GM_Level
		bset	#7,(gmmode).w ; add $80 to screen mode (for pre level sequence)
		tst.w	(demoflag).w
		bmi.s	Level_NoMusicFade
		move.b	#bgm_Fade,d0
		bsr.w	soundset ; fade out music

Level_NoMusicFade:
		bsr.w	divdevwkclr
		bsr.w	fadeout
		tst.w	(demoflag).w	; is an ending sequence demo running?
		bmi.s	Level_ClrRam	; if yes, branch
		disable_ints
		locVRAM	ArtTile_Title_Card*tile_size
		lea	(zonecg).l,a0 ; load title card patterns
		bsr.w	bitdev
		enable_ints
		moveq	#0,d0
		move.b	(stageno).w,d0
		lsl.w	#4,d0
		lea	(mapinittbl).l,a2
		lea	(a2,d0.w),a2
		moveq	#0,d0
		move.b	(a2),d0
		beq.s	loc_37FC
	if CB_SceneryArt&CB_TestZone
CBChooseScenery:
		cmpi.b	#plcid_GHZ,d0
		bne.s	.standard
		tst.b	(cbTestZoneMode).w
		beq.s	.standard
		moveq	#plcid_TestScenery,d0
.standard:
	endif
		bsr.w	divdevset		; load level patterns

loc_37FC:
		moveq	#plcid_Main2,d0
		bsr.w	divdevset		; load standard patterns

Level_ClrRam:
		clearRAM playerwk
		clearRAM v_misc_variables
		clearRAM v_levelvariables
		clearRAM v_timingandscreenvariables

		disable_ints
		bsr.w	scrinit
		lea	(vdp_control_port).l,a6
		move.w	#$8B03,(a6)	; line scroll mode
		move.w	#$8200+(vram_fg>>10),(a6) ; set foreground nametable address
		move.w	#$8400+(vram_bg>>13),(a6) ; set background nametable address
		move.w	#$8500+(vram_sprites>>9),(a6) ; set sprite table address
		move.w	#$9001,(a6)		; 64-cell hscroll size
		move.w	#$8004,(a6)		; 8-colour mode
		move.w	#$8720,(a6)		; set background colour (line 3; colour 0)
		move.w	#$8A00+223,(hintposi).w ; set palette change position (for water)
		move.w	(hintposi).w,(a6)
		cmpi.b	#id_LZ,(stageno).w ; is level LZ?
		bne.s	Level_LoadPal	; if not, branch

		move.w	#$8014,(a6)	; enable H-interrupts
		moveq	#0,d0
		move.b	(v_act).w,d0
		add.w	d0,d0
		lea	(waterpositbl).l,a1 ; load water height array
		move.w	(a1,d0.w),d0
		move.w	d0,(waterposi).w ; set water heights
		move.w	d0,(waterposi_m).w
		move.w	d0,(watermoveposi).w
		clr.b	(water_flag).w ; clear water routine counter
		clr.b	(waterflag).w	; clear water state
		move.b	#1,(waterspeed).w	; enable water

Level_LoadPal:
	if CB_LogArt|CB_Goggles|CB_TestTerrain
		jsr	(CBLoadPass5Art).l
	endif
	if CB_HogBurst
		cmpi.b	#id_SBZ,(stageno).w
		bne.s	.skipBurst
		cmpi.b	#2,(v_act).w
		bhs.s	.skipBurst
		jsr	(CBBurst_Load).l
.skipBurst:
	endif
		move.w	#30,(pl_air).w
		enable_ints
		moveq	#palid_Sonic,d0
		bsr.w	colorset2	; load Sonic's palette
		cmpi.b	#id_LZ,(stageno).w ; is level LZ?
		bne.s	Level_GetBgm	; if not, branch

		moveq	#palid_LZSonWater,d0 ; palette number $F (LZ)
		cmpi.b	#3,(v_act).w	; is act number 3?
		bne.s	Level_WaterPal	; if not, branch
		moveq	#palid_SBZ3SonWat,d0 ; palette number $10 (SBZ3)

Level_WaterPal:
		bsr.w	colorset3	; load underwater palette
		tst.b	(plflag).w
		beq.s	Level_GetBgm
		move.b	(waterflag_s).w,(waterflag).w

Level_GetBgm:
		tst.w	(demoflag).w
		bmi.s	Level_SkipTtlCard
		moveq	#0,d0
		move.b	(stageno).w,d0
		cmpi.w	#(id_LZ<<8)+3,(stageno).w ; is level SBZ3?
		bne.s	Level_BgmNotLZ4	; if not, branch
		moveq	#5,d0		; use 5th music (SBZ)

Level_BgmNotLZ4:
		cmpi.w	#(id_SBZ<<8)+2,(stageno).w ; is level FZ?
		bne.s	Level_PlayBgm	; if not, branch
		moveq	#6,d0		; use 6th music (FZ)

Level_PlayBgm:
		lea	(soundtblg).l,a1 ; load music playlist
		move.b	(a1,d0.w),d0
	if CB_CardMusic
		move.b	d0,(v_titlecard+objoff_34).w	; includes FZ/SBZ3 overrides
		move.b	#1,(v_titlecard+objoff_35).w
	else
		bsr.w	bgmset	; play music
	endif
		move.b	#zone_act,(v_titlecard).w ; load title card object

Level_TtlCardLoop:
		move.b	#$C,(int_flg).w
		bsr.w	sync
		jsr	(action).l
		jsr	(patset).l
		bsr.w	divdevcnt
		move.w	(v_ttlcardact+xposi).w,d0
		cmp.w	(v_ttlcardact+card_mainX).w,d0 ; has title card sequence finished?
		bne.s	Level_TtlCardLoop ; if not, branch
		tst.l	(divdevwk).w ; are there any items in the pattern load cue?
		bne.s	Level_TtlCardLoop ; if yes, branch
		jsr	(scoreinit).l	; load basic HUD gfx

Level_SkipTtlCard:
		moveq	#palid_Sonic,d0
		bsr.w	colorset	; load Sonic's palette
		bsr.w	scr_set
		bsr.w	scroll
		bset	#2,(scrflaga).w
		bsr.w	mapinit ; load block mappings and palettes
	if CB_TestZone
		tst.b	(cbTestZoneMode).w
		beq.s	.loaded
		jsr	(CBTestMapSet).l
.loaded:
	endif
		bsr.w	mapwrt
		jsr	(scdcnv).l
		bsr.w	scdset
		bsr.w	watercnt
		move.b	#play00_act,(v_player).w ; load Sonic object
		tst.w	(demoflag).w
		bmi.s	Level_ChkDebug
		move.b	#score_act,(v_hud).w ; load HUD object

Level_ChkDebug:
		tst.b	(f_debugcheat).w ; has debug cheat been entered?
		beq.s	Level_ChkWater	; if not, branch
		btst	#bitA,(swdata1).w ; is A button held?
		beq.s	Level_ChkWater	; if not, branch
		move.b	#1,(debugflag).w ; enable debug mode

Level_ChkWater:
	if CB_EarlyMotion|CB_StartShield
		tst.w	(demoflag).w
		bne.s	.skipKeys
		move.b	(swdata1).w,d0
		andi.b	#btnB+btnC,d0
	if CB_StageRecorder
		tst.b	(cbTestZoneMode).w
		beq.s	.noTape
		cmpi.b	#1,(cbTapeMode).w
		bne.s	.takeKeys
		move.b	(cbTapeKeys).w,d0
		bra.s	.noTape
.takeKeys:
		move.b	d0,(cbTapeKeys).w
.noTape:
	endif
		move.b	d0,(cbStartKeys).w
.skipKeys:
	endif
		move.w	#0,(swdata).w
		move.w	#0,(swdata1).w
		cmpi.b	#id_LZ,(stageno).w ; is level LZ?
		bne.s	Level_LoadObj	; if not, branch
		move.b	#water_act,(v_watersurface1).w ; load water surface object
		move.w	#$60,(v_watersurface1+xposi).w
		move.b	#water_act,(v_watersurface2).w
		move.w	#$120,(v_watersurface2+xposi).w

Level_LoadObj:
		jsr	(actsetchk).l
		jsr	(action).l
		jsr	(patset).l
		moveq	#0,d0
		tst.b	(plflag).w	; are you starting from a lamppost?
		bne.s	Level_SkipClr	; if yes, branch
		move.w	d0,(plring).w	; clear rings
		move.l	d0,(pltime).w	; clear time
		move.b	d0,(plring_f2).w ; clear lives counter

Level_SkipClr:
		move.b	d0,(pltimeover_f).w
		move.b	d0,(plpower_b).w	; clear shield
		move.b	d0,(plpower_m).w	; clear invincibility
		move.b	d0,(plpower_s).w	; clear speed shoes
		move.b	d0,(plpower_a).w
		move.w	d0,(editmode).w
		move.w	d0,(gameflag).w
		move.w	d0,(gametimer).w
	if CB_StartShield
		tst.w	(debugflag).w
		beq.s	.noShield
		btst	#bitC,(cbStartKeys).w
		beq.s	.noShield
		move.b	#1,(plpower_b).w
		move.b	#baria_act,(v_shieldobj).w	; GAME:149
.noShield:
	endif
		bsr.w	sysdirinit
		move.b	#1,(plscore_f).w ; update score counter
		move.b	#1,(plring_f).w ; update rings counter
		move.b	#1,(pltime_f).w ; update time counter
		move.w	#0,(swbufcnt).w
		lea	(replaytbl).l,a1 ; load demo data
		moveq	#0,d0
		move.b	(stageno).w,d0
		lsl.w	#2,d0
		movea.l	(a1,d0.w),a1
		tst.w	(demoflag).w	; is demo mode on?
		bpl.s	Level_Demo	; if yes, branch
		lea	(replaytbl2).l,a1 ; load ending demo data
		move.w	(enddemono).w,d0
		subq.w	#1,d0
		lsl.w	#2,d0
		movea.l	(a1,d0.w),a1

Level_Demo:
		move.b	1(a1),(replaycnt).w ; load key press duration
		subq.b	#1,(replaycnt).w ; subtract 1 from duration
		move.w	#1800,(waittimer).w
		tst.w	(demoflag).w
		bpl.s	Level_ChkWaterPal
		move.w	#540,(waittimer).w
		cmpi.w	#4,(enddemono).w
		bne.s	Level_ChkWaterPal
		move.w	#510,(waittimer).w

Level_ChkWaterPal:
		cmpi.b	#id_LZ,(stageno).w ; is level LZ/SBZ3?
		bne.s	Level_Delay	; if not, branch
		moveq	#palid_LZWater,d0 ; palette $B (LZ underwater)
		cmpi.b	#3,(v_act).w	; is level SBZ3?
		bne.s	Level_WtrNotSbz	; if not, branch
		moveq	#palid_SBZ3Water,d0 ; palette $D (SBZ3 underwater)

Level_WtrNotSbz:
		bsr.w	colorset4

Level_Delay:
		move.w	#4-1,d1

Level_DelayLoop:
		move.b	#8,(int_flg).w
		bsr.w	sync
		dbf	d1,Level_DelayLoop

		move.w	#$202F,(startcolor).w ; fade in 2nd, 3rd & 4th palette lines
		bsr.w	fadein0
		tst.w	(demoflag).w	; is an ending sequence demo running?
		bmi.s	Level_ClrCardArt ; if yes, branch
		addq.b	#2,(v_ttlcardname+r_no0).w ; make title card move
		addq.b	#4,(v_ttlcardzone+r_no0).w
		addq.b	#4,(v_ttlcardact+r_no0).w
		addq.b	#4,(v_ttlcardoval+r_no0).w
		bra.s	Level_StartGame
; ===========================================================================

Level_ClrCardArt:
		moveq	#plcid_Explode,d0
		jsr	(divdevset).l	; load explosion gfx
		moveq	#0,d0
		move.b	(stageno).w,d0
		addi.w	#plcid_GHZAnimals,d0
		jsr	(divdevset).l	; load animal gfx (level no. + $15)

Level_StartGame:
	if CB_StageRecorder
		tst.b	(cbTestZoneMode).w
		beq.s	.normal
		jsr	(CBTapeInit).l
.normal:
	endif
		bclr	#7,(gmmode).w ; subtract $80 from mode to end pre-level stuff

; ---------------------------------------------------------------------------
; Main level loop (when all title card and loading sequences are finished)
; ---------------------------------------------------------------------------

gameloop:	; disasm: Level_MainLoop
		bsr.w	pause
		move.b	#8,(int_flg).w
		bsr.w	sync
	if CB_TestZone
		tst.b	(cbTestZoneMode).w
		beq.s	.noTestInput
		btst	#bitStart,(v_jpadpress1).w
		beq.s	.noTestInput
		btst	#bitDn,(swdata1).w
		bne.s	.leaveTest
	if CB_StageRecorder
		btst	#bitL,(swdata1).w
		beq.s	.newTake
		tst.w	(cbTapeEnd).w
		beq.s	.noTestInput
		move.b	#1,(cbTapeMode).w
		bra.s	.reload
.newTake:
		btst	#bitR,(swdata1).w
		bne.s	.reload
	endif
		btst	#bitUp,(swdata1).w
		beq.s	.noTestInput
		eori.b	#3,(cbTestZoneMode).w
.reload:
		clr.b	(plflag).w
		clr.b	(v_jpadpress1).w
		bra.w	game
.leaveTest:
		clr.b	(cbTestZoneMode).w
		clr.b	(plflag).w
		move.b	#advamd,(gmmode).w
		rts
.noTestInput:
	endif
		addq.w	#1,(gametimer).w ; add 1 to level timer
		bsr.w	swbufset
	if CB_StageRecorder
		tst.b	(cbTestZoneMode).w
		beq.s	.noTape
		jsr	(CBTapeInput).l
.noTape:
	endif
	if CB_Pose
		tst.w	(debugflag).w
		beq.s	.play
		tst.w	(editmode).w
		bne.s	.play
		tst.w	(demoflag).w
		bne.s	.play
		cmpi.b	#2,(v_player+r_no0).w
		bne.s	.play
	if CB_PhotoStages
		tst.b	(cbPhotoRequest).w
		beq.s	.checkStudio
		cmpi.w	#90,(gametimer).w	; let the title card clear
		blo.s	.play
		tst.l	(divdevwk).w
		bne.s	.play
		bra.s	.studio
.checkStudio:
		btst	#bitDn,(swdata1).w
		beq.s	.poseOnly
		btst	#bitB,(v_jpadpress1).w
		beq.s	.play
.studio:
		clr.b	(cbPhotoRequest).w
		move.b	#1,(photoflag).w
		jsr	(CBPhoto).l
		clr.b	(photoflag).w
		tst.b	(cbPhotoRequest).w
		bne.w	game
		rts			; Start selected title
.poseOnly:
	endif
		btst	#bitUp,(swdata1).w
		beq.s	.play
		btst	#bitB,(v_jpadpress1).w
		beq.s	.play
		jsr	(CBPhoto).l
		bra.w	gameloop
.play:
	endif
		bsr.w	watercnt
		jsr	(action).l
	if Revision<>0
		tst.w	(gameflag).w
		bne.w	game
	endif
		tst.w	(editmode).w	; is debug mode being used?
		bne.s	Level_DoScroll	; if yes, branch
		cmpi.b	#6,(v_player+r_no0).w ; has Sonic just died?
		bhs.s	Level_SkipScroll ; if yes, branch

Level_DoScroll:
		bsr.w	scroll

Level_SkipScroll:
		jsr	(patset).l
		jsr	(actsetchk).l
		bsr.w	clchgctr
		bsr.w	divdevcnt
		bsr.w	sysdircnt
		bsr.w	SynchroAnimate
		bsr.w	clearcheck

		cmpi.b	#demomd,(gmmode).w
		beq.s	Level_ChkDemo	; if mode is 8 (demo), branch
	if Revision=0
		tst.w	(gameflag).w	; is the level set to restart?
		bne.w	game	; if yes, branch
	endif
		cmpi.b	#gamemd,(gmmode).w
		beq.w	gameloop	; if mode is $C (level), branch
		rts
; ===========================================================================

Level_ChkDemo:
		tst.w	(gameflag).w	; is level set to restart?
		bne.s	gameend2	; if yes, branch
		tst.w	(waittimer).w ; is there time left on the demo?
		beq.s	gameend2	; if not, branch
		cmpi.b	#demomd,(gmmode).w
		beq.w	gameloop	; if mode is 8 (demo), branch
		move.b	#logomd,(gmmode).w ; go to Sega screen
		rts
; ===========================================================================

gameend2:	; disasm: Level_EndDemo
		cmpi.b	#demomd,(gmmode).w
		bne.s	Level_FadeDemo	; if mode is 8 (demo), branch
		move.b	#logomd,(gmmode).w ; go to Sega screen
		tst.w	(demoflag).w	; is demo mode on & not ending sequence?
		bpl.s	Level_FadeDemo	; if yes, branch
		move.b	#enddemomd,(gmmode).w ; go to credits

Level_FadeDemo:
		move.w	#60,(waittimer).w
		move.w	#$3F,(startcolor).w
		clr.w	(fouttimer).w

gameloop2:	; disasm: Level_FDLoop
		move.b	#8,(int_flg).w
		bsr.w	sync
		bsr.w	swbufset
		jsr	(action).l
		jsr	(patset).l
		jsr	(actsetchk).l
		subq.w	#1,(fouttimer).w
		bpl.s	loc_3BC8
		move.w	#2,(fouttimer).w
		bsr.w	fadeout1

loc_3BC8:
		tst.w	(waittimer).w
		bne.s	gameloop2
		rts
; ===========================================================================

; ---- begin _inc/LZWaterFeatures.asm
; ---------------------------------------------------------------------------
; Subroutine to do special water effects in Labyrinth Zone
; ---------------------------------------------------------------------------

watercnt:	; disasm: LZWaterFeatures
		cmpi.b	#id_LZ,(stageno).w ; check if level is LZ
		bne.s	.notlabyrinth	; if not, branch
	if Revision<>0
		tst.b   (scroll_start).w
		bne.s	.setheight
	endif
		cmpi.b	#6,(v_player+r_no0).w ; has Sonic just died?
		bhs.s	.setheight	; if yes, skip other effects

		bsr.w	watercoli
		bsr.w	mizucoli
		bsr.w	watercntsub

.setheight:
		clr.b	(waterflag).w
		moveq	#0,d0
		move.b	(sysdirflag+2).w,d0
		lsr.w	#1,d0
		add.w	(waterposi_m).w,d0
		move.w	d0,(waterposi).w
		move.w	(waterposi).w,d0
		sub.w	(scra_v_posit).w,d0
		bcc.s	.isbelow
		tst.w	d0
		bpl.s	.isbelow	; if water is below top of screen, branch

		move.b	#223,(v_hbla_line).w
		move.b	#1,(waterflag).w ; screen is all underwater

.isbelow:
		cmpi.w	#223,d0		; is water within 223 pixels of top of screen?
		blo.s	.isvisible	; if yes, branch
		move.w	#223,d0

.isvisible:
		move.b	d0,(v_hbla_line).w ; set water surface as on-screen

.notlabyrinth:
		rts
; ===========================================================================
; ---------------------------------------------------------------------------
; Initial water heights
; ---------------------------------------------------------------------------
waterpositbl:	dc.w $B8	; Labyrinth 1 [disasm: WaterHeight]
		dc.w $328	; Labyrinth 2
		dc.w $900	; Labyrinth 3
		dc.w $228	; Scrap Brain 3
		even
; ===========================================================================

; ---------------------------------------------------------------------------
; Labyrinth dynamic water routines
; ---------------------------------------------------------------------------

watercntsub:	; disasm: LZDynamicWater
	if CB_WaterTest
		tst.w	(debugflag).w
		beq.s	.script
		move.b	(swdata2).w,d0	; GAME:401-412, controller two, held
		andi.b	#btnL+btnR,d0
		beq.s	.script
		cmpi.b	#btnL,d0
		bne.s	.lower
		tst.w	(waterposi_m).w
		beq.s	.held
		subq.w	#1,(waterposi_m).w
		bra.s	.held
.lower:
		cmpi.w	#$FFF,(waterposi_m).w
		bhs.s	.held
		addq.w	#1,(waterposi_m).w
.held:
		rts
.script:
	endif
		moveq	#0,d0
		move.b	(v_act).w,d0
		add.w	d0,d0
		move.w	watertbl(pc,d0.w),d0
		jsr	watertbl(pc,d0.w)
		moveq	#0,d1
		move.b	(waterspeed).w,d1
		move.w	(watermoveposi).w,d0
		sub.w	(waterposi_m).w,d0
		beq.s	.exit		; if water level is correct, branch
		bcc.s	.movewater	; if water level is too high, branch
		neg.w	d1		; set water to move up instead

.movewater:
		add.w	d1,(waterposi_m).w ; move water up/down

.exit:
		rts
; ===========================================================================
watertbl:	dc.w water1chk-watertbl	; disasm: DynWater_Index
		dc.w water2chk-watertbl
		dc.w water3chk-watertbl
		dc.w water4chk-watertbl
; ===========================================================================

water1chk:	; disasm: DynWater_LZ1
		move.w	(scra_h_posit).w,d0
		move.b	(water_flag).w,d2
		bne.s	.routine2
		move.w	#$B8,d1		; water height
		cmpi.w	#$600,d0	; has screen reached next position?
		blo.s	.setwater	; if not, branch
		move.w	#$108,d1
		cmpi.w	#$200,(v_player+yposi).w ; is Sonic above $200 y-axis?
		blo.s	.sonicishigh	; if yes, branch
		cmpi.w	#$C00,d0
		blo.s	.setwater
		move.w	#$318,d1
		cmpi.w	#$1080,d0
		blo.s	.setwater
		move.b	#$80,(switchflag+5).w
		move.w	#$5C8,d1
		cmpi.w	#$1380,d0
		blo.s	.setwater
		move.w	#$3A8,d1
		cmp.w	(waterposi_m).w,d1 ; has water reached last height?
		bne.s	.setwater	; if not, branch
		move.b	#1,(water_flag).w ; use second routine next

.setwater:
		move.w	d1,(watermoveposi).w
		rts
; ===========================================================================

.sonicishigh:
		cmpi.w	#$C80,d0
		blo.s	.setwater
		move.w	#$E8,d1
		cmpi.w	#$1500,d0
		blo.s	.setwater
		move.w	#$108,d1
		bra.s	.setwater
; ===========================================================================

.routine2:
.water1chk2:				; original name (disasm: DynWater_LZ1+$6C)
		subq.b	#1,d2
		bne.s	.skip
		cmpi.w	#$2E0,(v_player+yposi).w ; is Sonic above $2E0 y-axis?
		bhs.s	.skip		; if not, branch
		move.w	#$3A8,d1
		cmpi.w	#$1300,d0
		blo.s	.setwater2
		move.w	#$108,d1
		move.b	#2,(water_flag).w

.setwater2:
		move.w	d1,(watermoveposi).w

.skip:
.water1chk3:				; original name (disasm: DynWater_LZ1+$90)
		rts
; ===========================================================================

water2chk:	; disasm: DynWater_LZ2
		move.w	(scra_h_posit).w,d0
		move.w	#$328,d1
		cmpi.w	#$500,d0
		blo.s	.setwater
		move.w	#$3C8,d1
		cmpi.w	#$B00,d0
		blo.s	.setwater
		move.w	#$428,d1

.setwater:
		move.w	d1,(watermoveposi).w
		rts
; ===========================================================================

water3chk:	; disasm: DynWater_LZ3
		move.w	(scra_h_posit).w,d0
		move.b	(water_flag).w,d2
		bne.s	.routine2

		move.w	#$900,d1
		cmpi.w	#$600,d0	; has screen reached position?
		blo.s	.setwaterlz3	; if not, branch
		cmpi.w	#$3C0,(v_player+yposi).w
		blo.s	.setwaterlz3
		cmpi.w	#$600,(v_player+yposi).w ; is Sonic in a y-axis range?
		bhs.s	.setwaterlz3	; if not, branch

		move.w	#$4C8,d1	; set new water height
		move.b	#$4B,(mapwka+$80*2+6).w ; update level layout
		move.b	#1,(water_flag).w ; use second routine next
		move.w	#sfx_Rumbling,d0
		bsr.w	soundset ; play sound $B7 (rumbling)

.setwaterlz3:
		move.w	d1,(watermoveposi).w
		move.w	d1,(waterposi_m).w ; change water height instantly
		rts
; ===========================================================================

.routine2:
.water3chk2:				; original name (disasm: DynWater_LZ3+$46)
		subq.b	#1,d2
		bne.s	.routine3
		move.w	#$4C8,d1
		cmpi.w	#$770,d0
		blo.s	.setwater2
		move.w	#$308,d1
		cmpi.w	#$1400,d0
		blo.s	.setwater2
		cmpi.w	#$508,(watermoveposi).w
		beq.s	.sonicislow
		cmpi.w	#$600,(v_player+yposi).w ; is Sonic below $600 y-axis?
		bhs.s	.sonicislow	; if yes, branch
		cmpi.w	#$280,(v_player+yposi).w
		bhs.s	.setwater2

.sonicislow:
		move.w	#$508,d1
		move.w	d1,(waterposi_m).w
		cmpi.w	#$1770,d0
		blo.s	.setwater2
		move.b	#2,(water_flag).w

.setwater2:
		move.w	d1,(watermoveposi).w
		rts
; ===========================================================================

.routine3:
.water3chk3:				; original name (disasm: DynWater_LZ3+$90)
		subq.b	#1,d2
		bne.s	.routine4
		move.w	#$508,d1
		cmpi.w	#$1860,d0
		blo.s	.setwater3
		move.w	#$188,d1
		cmpi.w	#$1AF0,d0
		bhs.s	.loc_3DC6
		cmp.w	(waterposi_m).w,d1
		bne.s	.setwater3

.loc_3DC6:
		move.b	#3,(water_flag).w

.setwater3:
		move.w	d1,(watermoveposi).w
		rts
; ===========================================================================

.routine4:
.water3chk4:				; original name (disasm: DynWater_LZ3+$BA)
		subq.b	#1,d2
		bne.s	.routine5
		move.w	#$188,d1
		cmpi.w	#$1AF0,d0
		blo.s	.setwater4
		move.w	#$900,d1
		cmpi.w	#$1BC0,d0
		blo.s	.setwater4
		move.b	#4,(water_flag).w
		move.w	#$608,(watermoveposi).w
		move.w	#$7C0,(waterposi_m).w
		move.b	#1,(switchflag+8).w
		rts
; ===========================================================================

.setwater4:
		move.w	d1,(watermoveposi).w
		move.w	d1,(waterposi_m).w
		rts
; ===========================================================================

.routine5:
.water3chk5:				; original name (disasm: DynWater_LZ3+$F6)
		cmpi.w	#$1E00,d0	; has screen passed final position?
		blo.s	.dontset	; if not, branch
		move.w	#$128,(watermoveposi).w

.dontset:
		rts
; ===========================================================================

water4chk:	; disasm: DynWater_SBZ3
		move.w	#$228,d1
		cmpi.w	#$F00,(scra_h_posit).w
		blo.s	.setwater
		move.w	#$4C8,d1

.setwater:
		move.w	d1,(watermoveposi).w
		rts

; ---------------------------------------------------------------------------
; Labyrinth Zone "wind tunnels" subroutine
; ---------------------------------------------------------------------------

; ||||||||||||||| S U B R O U T I N E |||||||||||||||||||||||||||||||||||||||


watercoli:	; disasm: LZWindTunnels
		tst.w	(editmode).w	; is debug mode being used?
		bne.w	.quit	; if yes, branch
		lea	(watercolitbl+8).l,a2
		moveq	#0,d0
		move.b	(v_act).w,d0	; get act number
		lsl.w	#3,d0		; multiply by 8
		adda.w	d0,a2		; add to address for data
		moveq	#0,d1
		tst.b	(v_act).w	; is act number 1?
		bne.s	.notact1	; if not, branch
		moveq	#1,d1
		subq.w	#8,a2		; use different data for act 1

.notact1:
		lea	(v_player).w,a1

.chksonic:
		move.w	xposi(a1),d0
		cmp.w	(a2),d0
		blo.w	.chknext
		cmp.w	4(a2),d0
		bhs.w	.chknext
		move.w	yposi(a1),d2
		cmp.w	2(a2),d2
	if FixBugs
		blo.w	.chknext
	else
		blo.s	.chknext
	endif
		cmp.w	6(a2),d2
		bhs.s	.chknext	; branch if Sonic is outside a range
	if FixBugs
		; d0 is overwritten but later used as if it wasn't!
		move.w	d0,d1
	endif
		move.b	(v_vbla_byte).w,d0
		andi.b	#$3F,d0		; does VInt counter fall on 0, $40, $80 or $C0?
		bne.s	.skipsound	; if not, branch
		move.w	#sfx_Waterfall,d0
		jsr	(soundset).l	; play rushing water sound (only every $40 frames)

.skipsound:
		tst.b	(waterstop).w ; are wind tunnels disabled?
		bne.w	.quit	; if yes, branch
		cmpi.b	#4,r_no0(a1) ; is Sonic hurt/dying?
		bhs.s	.clrquit	; if yes, branch
		move.b	#1,(watercoliflag).w
	if FixBugs
		; See above.
		move.w	d1,d0
	endif
		subi.w	#$80,d0
		cmp.w	(a2),d0
		bhs.s	.movesonic
		moveq	#2,d0
		cmpi.b	#1,(v_act).w	; is act number 2?
		bne.s	.notact2	; if not, branch
		neg.w	d0

.notact2:
		add.w	d0,yposi(a1)	; adjust Sonic's y-axis for curve of tunnel

.movesonic:
		addq.w	#4,xposi(a1)
		move.w	#$400,xspeed(a1) ; move Sonic horizontally
		move.w	#0,yspeed(a1)
		move.b	#id_Float2,mstno(a1)	; use floating animation
		bset	#1,cddat(a1)
		btst	#bitUp,(swdata).w ; is up pressed?
		beq.s	.down		; if not, branch
		subq.w	#1,yposi(a1)	; move Sonic up on pole

.down:
		btst	#bitDn,(swdata).w ; is down being pressed?
		beq.s	.end		; if not, branch
		addq.w	#1,yposi(a1)	; move Sonic down on pole

.end:
		rts
; ===========================================================================

.chknext:
		addq.w	#8,a2		; use second set of values (act 1 only)
		dbf	d1,.chksonic	; on act 1, repeat for a second tunnel
		tst.b	(watercoliflag).w ; is Sonic still in a tunnel?
		beq.s	.quit		; if yes, branch
		move.b	#id_Walk,mstno(a1)	; use walking animation

.clrquit:
		clr.b	(watercoliflag).w ; finish tunnel

.quit:
		rts
; End of function LZWindTunnels

; ===========================================================================

		;    left, top,  right, bottom boundaries
watercolitbl:	dc.w $A80, $300, $C10,  $380 ; act 1 values (set 1) [disasm: LZWind_Data]
		dc.w $F80, $100, $1410,	$180 ; act 1 values (set 2)
		dc.w $460, $400, $710,  $480 ; act 2 values
		dc.w $A20, $600, $1610, $6E0 ; act 3 values
		dc.w $C80, $600, $13D0, $680 ; SBZ act 3 values
		even

; ---------------------------------------------------------------------------
; Labyrinth Zone water slide subroutine
; ---------------------------------------------------------------------------

; ||||||||||||||| S U B R O U T I N E |||||||||||||||||||||||||||||||||||||||


mizucoli:	; disasm: LZWaterSlides
		lea	(v_player).w,a1
		btst	#1,cddat(a1)	; is Sonic jumping?
		bne.s	loc_3F6A	; if not, branch
		move.w	yposi(a1),d0
		lsr.w	#1,d0
		andi.w	#$380,d0
		move.b	xposi(a1),d1
		andi.w	#$7F,d1
		add.w	d1,d0
		lea	(mapwka).w,a2
		move.b	(a2,d0.w),d0
		lea	Slide_Chunks_End(pc),a2
		moveq	#Slide_Chunks_End-mizutbl-1,d1

loc_3F62:
		cmp.b	-(a2),d0
		dbeq	d1,loc_3F62
		beq.s	LZSlide_Move

loc_3F6A:
		tst.b	(mizuflag).w
		beq.s	locret_3F7A
		move.w	#5,falltimer(a1)	; lock D-Pad for 5 frames
		clr.b	(mizuflag).w

locret_3F7A:
		rts
; ===========================================================================

LZSlide_Move:
		cmpi.w	#3,d1
		bhs.s	loc_3F84
		nop	

loc_3F84:
		bclr	#0,cddat(a1)
		move.b	mizuflagtbl(pc,d1.w),d0
		move.b	d0,mspeed(a1)
		bpl.s	loc_3F9A
		bset	#0,cddat(a1)

loc_3F9A:
		clr.b	mspeed+1(a1)
		move.b	#id_WaterSlide,mstno(a1) ; use Sonic's "sliding" animation
		move.b	#1,(mizuflag).w	; set water slide flag
		move.b	(v_vbla_byte).w,d0
		andi.b	#$1F,d0
		bne.s	locret_3FBE
		move.w	#sfx_Waterfall,d0
		jsr	(soundset).l	; play water sound

locret_3FBE:
		rts
; End of function LZWaterSlides

; ===========================================================================
; byte_3FC0:
mizuflagtbl:	; disasm: Slide_Speeds
	if CB_SlideSpeeds
		dc.b 6, -7, 6, -6, -7, -8, 7
	else
		dc.b 10, -11, 10, -10, -11, -12, 11
	endif
		even

mizutbl:	; disasm: Slide_Chunks
		dc.b 2, 7, 3, $4C, $4B, 8, 4
; byte_3FCF
Slide_Chunks_End
		even

; ---- end _inc/LZWaterFeatures.asm
; ---- begin _inc/MoveSonicInDemo.asm
; ---------------------------------------------------------------------------
; Subroutine to move Sonic in demo mode
; ---------------------------------------------------------------------------

; ||||||||||||||| S U B R O U T I N E |||||||||||||||||||||||||||||||||||||||


swbufset:	; disasm: MoveSonicInDemo
		tst.w	(demoflag).w	; is demo mode on?
		bne.s	replay	; if yes, branch
		rts
; ===========================================================================

; This is an unused subroutine for recording a demo

DemoRecorder:
		; This was likely intended for a deveveloper cartridge that used RAM instead of ROM.
		lea	(swbuffer).l,a1 ; Write past the end of the ROM.
		move.w	(swbufcnt).w,d0
		adda.w	d0,a1
		move.b	(swdata1).w,d0
		cmp.b	(a1),d0
		bne.s	.next
		addq.b	#1,1(a1)
		cmpi.b	#$FF,1(a1)
		beq.s	.next
		rts

.next:
		move.b	d0,2(a1)
		move.b	#0,3(a1)
		addq.w	#2,(swbufcnt).w
		andi.w	#$3FF,(swbufcnt).w
		rts
; ===========================================================================

replay:	; disasm: MDemo_On
		tst.b	(swdata1).w	; is start button pressed?
		bpl.s	.dontquit	; if not, branch
		tst.w	(demoflag).w	; is this an ending sequence demo?
		bmi.s	.dontquit	; if yes, branch
		move.b	#advamd,(gmmode).w ; go to title screen

.dontquit:
		lea	(replaytbl).l,a1
		moveq	#0,d0
		move.b	(stageno).w,d0
		cmpi.b	#spgamemd,(gmmode).w ; is this a special stage?
		bne.s	.notspecial	; if not, branch
		moveq	#6,d0		; use demo #6

.notspecial:
		lsl.w	#2,d0
		movea.l	(a1,d0.w),a1	; fetch address for demo data
		tst.w	(demoflag).w	; is this an ending sequence demo?
		bpl.s	.notcredits	; if not, branch
		lea	(replaytbl2).l,a1
		move.w	(enddemono).w,d0
		subq.w	#1,d0
		lsl.w	#2,d0
		movea.l	(a1,d0.w),a1	; fetch address for credits demo

.notcredits:
		move.w	(swbufcnt).w,d0
		adda.w	d0,a1
		move.b	(a1),d0
		lea	(swdata1).w,a0
		move.b	d0,d1

	if FixBugs
		; Fix demo playback
		; https://info.sonicretro.org/SCHG_How-to:Fix_demo_playback
		move.b	swdata-swdata1(a0),d2
	else
		if Revision=0
			move.b	(a0),d2
		else
			moveq	#0,d2
		endif
	endif

		eor.b	d2,d0
		move.b	d1,(a0)+
		and.b	d1,d0
		move.b	d0,(a0)+
		subq.b	#1,(replaycnt).w
		bcc.s	.end
		move.b	3(a1),(replaycnt).w
		addq.w	#2,(swbufcnt).w

.end:
		rts
; End of function MoveSonicInDemo

; ===========================================================================
; ---------------------------------------------------------------------------
; Demo sequence pointers
; ---------------------------------------------------------------------------
replaytbl:	dc.l zone0demo		; demos run after the title screen [disasm: DemoDataPtr]
		dc.l zone0demo
		dc.l zone1demo
		dc.l zone1demo
		dc.l zone2demo
		dc.l zone2demo
		dc.l zone6demo
		dc.l zone6demo

replaytbl2:	dc.l end0demo	; demos run during the credits [disasm: DemoEndDataPtr]
		dc.l end1demo
		dc.l end2demo
		dc.l end3demo
		dc.l end4demo
		dc.l end5demo
		dc.l end6demo
		dc.l end7demo

; Stray demo data is present here. It involves Sonic slowly running
; right, jumping once, then running at full speed for a few seconds.
; Interestingly, this lines up with our knowledge of the fabled
; Tokyo Game Show prototype.
; See it in action: https://youtu.be/S8_IAfQbUu0
swbufdat:	binclude	"demodata/Unused Demo.bin"	; disasm: Demo_Unused
		even

; ---- end _inc/MoveSonicInDemo.asm

; ---------------------------------------------------------------------------
; Collision index pointer loading subroutine
; ---------------------------------------------------------------------------

; ||||||||||||||| S U B R O U T I N E |||||||||||||||||||||||||||||||||||||||


scdset:	; disasm: ColIndexLoad
		moveq	#0,d0
		move.b	(stageno).w,d0
		lsl.w	#2,d0
		move.l	scdsettbl(pc,d0.w),(scdadr).w
		rts
; End of function ColIndexLoad

; ===========================================================================
; ---------------------------------------------------------------------------
; Collision index pointers
; ---------------------------------------------------------------------------
scdsettbl:	dc.l zone1scd	; disasm: ColPointers
		dc.l zone2scd
		dc.l zone3scd
		dc.l zone4scd
		dc.l zone5scd
		dc.l zone6scd
		zonewarning scdsettbl,4
;		dc.l Col_GHZ ; Pointer for Ending is missing by default.

; ---- begin _inc/Oscillatory Routines.asm
; ---------------------------------------------------------------------------
; Oscillating number subroutines
; ---------------------------------------------------------------------------

; ||||||||||||||| S U B R O U T I N E |||||||||||||||||||||||||||||||||||||||

; Initialise the values

sysdirinit:	; disasm: OscillateNumInit
		lea	(sysdirflag).w,a1
		lea	(.baselines).l,a2
		moveq	#$20,d1

.loop:
		move.w	(a2)+,(a1)+	; copy baseline values to RAM
		dbf	d1,.loop
		rts


; ===========================================================================
.sysdirinittbl:				; original name (disasm: OscillateNumInit+$14)
.baselines:	dc.w %0000000001111100	; oscillation direction bitfield
		dc.w $80, 0
		dc.w $80, 0
		dc.w $80, 0
		dc.w $80, 0
		dc.w $80, 0
		dc.w $80, 0
		dc.w $80, 0
		dc.w $80, 0
		dc.w $80, 0
		dc.w $50F0, $11E
		dc.w $2080, $B4
		dc.w $3080, $10E
		dc.w $5080, $1C2
		dc.w $7080, $276
		dc.w $80, 0
		dc.w $80, 0
		even

; ||||||||||||||| S U B R O U T I N E |||||||||||||||||||||||||||||||||||||||

; Oscillate values

sysdircnt:	; disasm: OscillateNumDo
		cmpi.b	#6,(v_player+r_no0).w ; has Sonic just died?
		bhs.s	.end		; if yes, branch
		lea	(sysdirflag).w,a1
		lea	(.settings).l,a2
		move.w	(a1)+,d3	; get oscillation direction bitfield
		moveq	#$F,d1

.loop:
		move.w	(a2)+,d2	; get frequency
		move.w	(a2)+,d4	; get amplitude
		btst	d1,d3		; check oscillation direction
		bne.s	.down		; branch if 1

.up:
		move.w	2(a1),d0	; get current rate
		add.w	d2,d0		; add frequency
		move.w	d0,2(a1)
		_add.w	d0,0(a1)	; add rate to value
		_cmp.b	0(a1),d4
		bhi.s	.next
		bset	d1,d3
		bra.s	.next

.down:
		move.w	2(a1),d0
		sub.w	d2,d0
		move.w	d0,2(a1)
		_add.w	d0,0(a1)
		_cmp.b	0(a1),d4
		bls.s	.next
		bclr	d1,d3

.next:
		addq.w	#4,a1
		dbf	d1,.loop
		move.w	d3,(sysdirflag).w

.end:
		rts
; End of function OscillateNumDo

; ===========================================================================
.sysdirtbl:				; original name (disasm: OscillateNumDo+$58)
.settings:	dc.w 2,	$10	; frequency, amplitude
		dc.w 2,	$18
		dc.w 2,	$20
		dc.w 2,	$30
		dc.w 4,	$20
		dc.w 8,	8
		dc.w 8,	$40
		dc.w 4,	$40
		dc.w 2,	$50
		dc.w 2,	$50
		dc.w 2,	$20
		dc.w 3,	$30
		dc.w 5,	$50
		dc.w 7,	$70
		dc.w 2,	$10
		dc.w 2,	$10
		even

; ---- end _inc/Oscillatory Routines.asm

; ---------------------------------------------------------------------------
; Subroutine to change synchronised animation variables (rings, giant rings)
; ---------------------------------------------------------------------------

; ||||||||||||||| S U B R O U T I N E |||||||||||||||||||||||||||||||||||||||


SynchroAnimate:

; Used for GHZ spiked log
syspatchg:	; disasm: Sync1
		subq.b	#1,(sys_pattim).w ; has timer reached 0?
		bpl.s	Sync2		; if not, branch
		move.b	#$C-1,(sys_pattim).w ; reset timer
		subq.b	#1,(sys_patno).w ; next frame
		andi.b	#7,(sys_patno).w ; max frame is 7

; Used for rings and giant rings
Sync2:
		subq.b	#1,(sys_pattim2).w
		bpl.s	Sync3
		move.b	#8-1,(sys_pattim2).w
		addq.b	#1,(sys_patno2).w
		andi.b	#3,(sys_patno2).w

; Used for nothing
Sync3:
		subq.b	#1,(sys_pattim3).w
		bpl.s	Sync4
		move.b	#8-1,(sys_pattim3).w
		addq.b	#1,(sys_patno3).w
		cmpi.b	#6,(sys_patno3).w
		blo.s	Sync4
		move.b	#0,(sys_patno3).w

; Used for bouncing rings
Sync4:
		tst.b	(sys_pattim4).w
		beq.s	SyncEnd
		moveq	#0,d0
		move.b	(sys_pattim4).w,d0
		add.w	(sys_ringtimer).w,d0
		move.w	d0,(sys_ringtimer).w
		rol.w	#7,d0
		andi.w	#3,d0
		move.b	d0,(sys_patno4).w
		subq.b	#1,(sys_pattim4).w

SyncEnd:
		rts
; End of function SynchroAnimate

; ---------------------------------------------------------------------------
; End-of-act signpost pattern loading subroutine
; ---------------------------------------------------------------------------

; ||||||||||||||| S U B R O U T I N E |||||||||||||||||||||||||||||||||||||||


clearcheck:	; disasm: SignpostArtLoad
	if CB_TestZone
		tst.b	(cbTestZoneMode).w
		bne.s	.exit
	endif
		tst.w	(editmode).w	; is debug mode being used?
		bne.w	.exit		; if yes, branch
		cmpi.b	#2,(v_act).w	; is act number 02 (act 3)?
		beq.s	.exit		; if yes, branch

		move.w	(scra_h_posit).w,d0
		move.w	(scralim_right).w,d1
		subi.w	#$100,d1
		cmp.w	d1,d0		; has Sonic reached the edge of the level?
		blt.s	.exit		; if not, branch
		tst.b	(pltime_f).w
		beq.s	.exit
		cmp.w	(scralim_left).w,d1
		beq.s	.exit
		move.w	d1,(scralim_left).w ; move left boundary to current screen position
		moveq	#plcid_Signpost,d0
		bra.w	divdevset2		; load signpost patterns

.exit:
		rts
; End of function SignpostArtLoad

; ===========================================================================
zone0demo:	binclude	"demodata/Intro - GHZ.bin"	; disasm: Demo_GHZ
zone1demo:	binclude	"demodata/Intro - MZ.bin"	; disasm: Demo_MZ
zone2demo:	binclude	"demodata/Intro - SYZ.bin"	; disasm: Demo_SYZ
zone6demo:	binclude	"demodata/Intro - Special Stage.bin"	; disasm: Demo_SS
