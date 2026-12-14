; ===========================================================================
; ADVA.ASM
; Original file date 1991-05-15, ROM range 002EF4-003795 (REV01)
; Layout per The Sonic Code Book, Appendix A (Module Map).
; ===========================================================================

; ===========================================================================

; ---------------------------------------------------------------------------
; Title screen
; ---------------------------------------------------------------------------

adva:	; disasm: GM_Title
	if CB_StageRecorder
		clr.b	(cbTapeMode).w
	endif
	if CB_TestZone
		clr.b	(cbTestZoneMode).w
	endif
	if CB_TestStages
		clr.b	(cbSSRequest).w
	endif
		move.b	#bgm_Stop,d0
		bsr.w	soundset ; stop music
		bsr.w	divdevwkclr
		bsr.w	fadeout
		disable_ints
		bsr.w	soundinit
		lea	(vdp_control_port).l,a6
		move.w	#$8004,(a6)	; 8-colour mode
		move.w	#$8200+(vram_fg>>10),(a6) ; set foreground nametable address
		move.w	#$8400+(vram_bg>>13),(a6) ; set background nametable address
		move.w	#$9001,(a6)	; 64-cell hscroll size
		move.w	#$9200,(a6)	; window vertical position
		move.w	#$8B03,(a6)
		move.w	#$8720,(a6)	; set background colour (palette line 2, entry 0)
		clr.b	(waterflag).w
		bsr.w	scrinit

		clearRAM playerwk

		locVRAM	ArtTile_Title_Japanese_Text*tile_size
		lea	(tonderucg).l,a0 ; load Japanese credits
		bsr.w	bitdev
		locVRAM	ArtTile_Sonic_Team_Font*tile_size
		lea	(staffcg).l,a0 ; load alphabet
		bsr.w	bitdev
		lea	(v_ram_start).l,a1
		lea	(tonderumap).l,a0 ; load mappings for Japanese credits
		move.w	#make_art_tile(ArtTile_Title_Japanese_Text,0,FALSE),d0
		bsr.w	mapdevr

		copyTilemap	v_ram_start,vram_fg,40,28

		clearRAM colorwk2

		moveq	#palid_Sonic,d0	; load Sonic's palette
		bsr.w	colorset
		move.b	#staff_act,(v_sonicteam).w ; load "SONIC TEAM PRESENTS" object
		jsr	(action).l
		jsr	(patset).l
		bsr.w	fadein
		disable_ints
		locVRAM	ArtTile_Title_Foreground*tile_size
		lea	(titlecg).l,a0 ; load title screen patterns
		bsr.w	bitdev
		locVRAM	ArtTile_Title_Sonic*tile_size
		lea	(titlesp).l,a0 ; load Sonic title screen patterns
		bsr.w	bitdev
		locVRAM	ArtTile_Title_Trademark*tile_size
		lea	(tmcg).l,a0 ; load "TM" patterns
		bsr.w	bitdev
		lea	(vdp_data_port).l,a6
		locVRAM	ArtTile_Level_Select_Font*tile_size,4(a6)
		lea	(ascii).l,a5	; load level select font
		move.w	#(Art_Text_End-ascii)/2-1,d1

Tit_LoadText:
		move.w	(a5)+,(a6)
		dbf	d1,Tit_LoadText	; load level select font

		move.b	#0,(plflag).w ; clear lamppost counter
		move.w	#0,(editmode).w ; disable debug item placement mode
		move.w	#0,(demoflag).w	; disable debug mode
		move.w	#0,(yu2).w ; unused variable
		move.w	#(id_GHZ<<8),(stageno).w	; set level to GHZ (00)
		move.w	#0,(clchgtim).w ; disable palette cycling
		bsr.w	scr_set
		bsr.w	scroll
		lea	(blockwk).w,a1
		lea	(zone1blk).l,a0 ; load GHZ 16x16 mappings
		move.w	#make_art_tile(ArtTile_Level,0,FALSE),d0
		bsr.w	mapdevr
		lea	(zone1map).l,a0 ; load GHZ 256x256 mappings
		lea	(workram).l,a1
		bsr.w	unlze
		bsr.w	mapset
		bsr.w	fadeout
		disable_ints
		bsr.w	scrinit
		lea	(vdp_control_port).l,a5
		lea	(vdp_data_port).l,a6
		lea	(scrb_h_posit).w,a3
		lea	(mapwka+$40).w,a4
		move.w	#$6000,d2
		bsr.w	mapwrt2
		lea	(v_ram_start).l,a1 ; overwriting unused chunk RAM
		lea	(titlemap).l,a0 ; load title screen mappings
		move.w	#0,d0
		bsr.w	mapdevr

	if FixBugs
		; Fix title screen position
		; https://info.sonicretro.org/SCHG_How-to:Fix_the_Title_Screen_position_in_Sonic_1
		copyTilemap	v_ram_start,vram_fg+$208,34,22
	else
		copyTilemap	v_ram_start,vram_fg+$206,34,22
	endif

		locVRAM	ArtTile_Level*tile_size
		lea	(enkeicg).l,a0 ; load GHZ patterns
		bsr.w	bitdev
		moveq	#palid_Title,d0	; load title screen palette
		bsr.w	colorset
		move.b	#bgm_Title,d0
		bsr.w	soundset	; play title screen music
	if CB_PhotoStages
		clr.b	(cbPhotoRequest).w
	endif
		move.b	#0,(debugflag).w ; disable debug mode
		move.w	#376,(waittimer).w ; run title screen for 376 frames
		
	if FixBugs
		; Fix the Press Start Button text
		; https://info.sonicretro.org/SCHG_How-to:Display_the_Press_Start_Button_text
		clearRAM v_sonicteam,v_sonicteam+actwide
	else
		; Bug: this only clears half of the "SONIC TEAM PRESENTS" slot.
		; This is responsible for why the "PRESS START BUTTON" text doesn't
		; show up, as the routine ID isn't reset.
		clearRAM v_sonicteam,v_sonicteam+actwide/2
	endif

		move.b	#advasp0_act,(v_titlesonic).w ; load big Sonic object
		move.b	#advasp1_act,(v_pressstart).w ; load "PRESS START BUTTON" object
		;clr.b	(v_pressstart+obRoutine).w ; The 'Mega Games 10' version of Sonic 1 added this line, to fix the 'PRESS START BUTTON' object not appearing

	if Revision<>0
		tst.b	(mdstatus).w	; is console Japanese?
		bpl.s	.isjap		; if yes, branch
	endif

		move.b	#advasp1_act,(v_titletm).w ; load "TM" object
		move.b	#3,(v_titletm+patno).w
.isjap:
		move.b	#advasp1_act,(v_ttlsonichide).w ; load object which hides part of Sonic
		move.b	#2,(v_ttlsonichide+patno).w
		jsr	(action).l
		bsr.w	scroll
		jsr	(patset).l
		moveq	#plcid_Main,d0
		bsr.w	divdevset2
		move.w	#0,(kakurecnt).w
		move.w	#0,(kakurecnt2).w
		enable_display
		bsr.w	fadein

; ---------------------------------------------------------------------------
; Title screen main loop and cheat checks
; ---------------------------------------------------------------------------

Tit_MainLoop:
		move.b	#4,(int_flg).w	; set routine 4 in V-Int
		bsr.w	sync		; wait for V-Blank to finish
		jsr	(action).l	; execute title screen objects
		bsr.w	scroll		; run background deformation
		jsr	(patset).l	; display sprites
		bsr.w	clchgadva		; run title screen palette cycle
		bsr.w	divdevcnt			; run any potential PLC

		move.w	(v_player+xposi).w,d0	; get current title screen position (big Sonic object)
		addq.w	#2,d0			; move it 2px to the right
		move.w	d0,(v_player+xposi).w	; write new X position
		cmpi.w	#$1C00,d0		; has Sonic object passed $1C00 on x-axis?
		blo.s	Tit_ChkRegion		; if not, branch
		; Will never happen due to the short title screen generic timer.
		; This likely was an old failsafe before Demos were introduced.
		move.b	#logomd,(gmmode).w	; return to Sega screen
		rts
; ===========================================================================

Tit_ChkRegion:
		tst.b	(mdstatus).w		; check if the machine is US or Japanese
		bpl.s	Tit_RegionJap		; if Japanese, branch
		lea	(LevSelCode_US).l,a0	; load US code
		bra.s	Tit_EnterCheat		; skip over

Tit_RegionJap:
		lea	(LevSelCode_J).l,a0	; load J code

Tit_EnterCheat:
		move.w	(kakurecnt).w,d0	; get number of successful D-Pad cheat inputs
		adda.w	d0,a0			; add to loaded code to find current cheat input requirement
		move.b	(v_jpadpress1).w,d0	; get buttons pressed this frame
		andi.b	#btnDir,d0		; read only D-Pad buttons (UDLR)
		cmp.b	(a0),d0			; does button press match current cheat entry?
		bne.s	Tit_ResetCheat		; if not, branch and reset cheat
		addq.w	#1,(kakurecnt).w	; increment number of successful D-Pad cheat inputs
		tst.b	d0			; has end of cheat code been reached? (0-entry in cheat)
		bne.s	Tit_CountC		; if not, branch
		
Tit_ActivateCheat:
		; (On JAPANESE consoles only) Activated cheat depends on the amount of times C was pressed:
		; 0-1 level select -- 2-3 slow motion -- 4-5 debug mode -- 6-7: hidden Japanese credits / sound test skips
		; For any other regions, pressing C twice or more will ALWAYS result in slow motion and debug mode.
		lea	(kakureflag).w,a0	; get base cheat index
		move.w	(kakurecnt2).w,d1	; get number of tiles C was pressed
		lsr.w	#1,d1			; half pressed amount
		andi.w	#3,d1			; only four cheats are possible
		beq.s	Tit_PlayRing		; if C was not pressed, only activate level select
		tst.b	(mdstatus).w		; check if the machine is US or Japanese
		bpl.s	Tit_PlayRing		; if Japanese, branch
		moveq	#1,d1			; on non-Japanese console, force index to slow motion cheat
		move.b	d1,1(a0,d1.w)		; enable debug mode first (and slow motion in the next line)

Tit_PlayRing:
		move.b	#1,(a0,d1.w)		; activate cheat depending on C-press count
		move.b	#sfx_Ring,d0		; set ring sound when code is entered
		bsr.w	soundset		; play it
		bra.s	Tit_CountC		; skip over cheat reset 
; ===========================================================================

Tit_ResetCheat:
		tst.b	d0			; has D-Pad been pressed?
		beq.s	Tit_CountC		; if yes, branch
		cmpi.w	#9,(kakurecnt).w	; has cheat reached index 9? (impossible condition)
		beq.s	Tit_CountC		; if yes, don't reset D-Pad counter
		move.w	#0,(kakurecnt).w	; reset cheat index counter

Tit_CountC:
		move.b	(v_jpadpress1).w,d0	; get currently pressed buttons
		andi.b	#btnC,d0		; is C button pressed?
		beq.s	Tit_ChkStartOrDemo	; if not, branch
		addq.w	#1,(kakurecnt2).w	; increment C counter

; loc_3230:
Tit_ChkStartOrDemo:
		tst.w	(waittimer).w	; has title screen timer expired?
		beq.w	GotoDemo		; if yes, launch Demo mode
		andi.b	#btnStart,(v_jpadpress1).w ; check if Start is pressed
		beq.w	Tit_MainLoop		; if not, continue looping title screen

Tit_ChkLevSel:
		tst.b	(kakureflag).w	; check if level select code is on
		beq.w	PlayLevel		; if not, begin game by playing normal level
		btst	#bitA,(swdata1).w	; check if A was held while pressing Start
		beq.w	PlayLevel		; if not, begin game by playing normal level
; ---------------------------------------------------------------------------

Tit_EnterLevelSelect:
	if FixBugs
		; Fix the level selects graphics bug
		; https://info.sonicretro.org/SCHG_How-to:Fix_the_Level_Select_graphics_bug
		move.b	#4,(int_flg).w	; set routine 4 in V-Int
		bsr.w	sync		; run V-Blank one extra frame to prevent graphical glitches
	endif
		moveq	#palid_LevelSel,d0
		bsr.w	colorset2			; load level select palette

		clearRAM hscrollbuff	; clear H-Scroll buffer
		move.l	d0,(vscroll).w	; clear VSRAM (d0 is still 0)
		disable_ints			; disable interrupts

		lea	(vdp_data_port).l,a6	; prepare VDP data write
		locVRAM	vram_bg			; write to background nametable
		move.w	#plane_size_64x32/4-1,d1 ; write full screen
.LevSelClearBG:	move.l	d0,(a6)			; clear background plane
		dbf	d1,.LevSelClearBG	; loop until plane is fully cleared

		bsr.w	LevSelTextLoad		; load level select text before entering main loop

; ---------------------------------------------------------------------------
; Level Select main loop
; ---------------------------------------------------------------------------

LevelSelect:
		move.b	#4,(int_flg).w	; set routine 4 in V-Int
		bsr.w	sync		; wait for V-Blank to finish
		bsr.w	LevSelControls		; update selected line if necessary
		bsr.w	divdevcnt			; run any potential PLC
		tst.l	(divdevwk).w	; are any patterns in the PLC still left to be loaded?
		bne.s	LevelSelect		; if yes, block quitting level select until finished
		andi.b	#btnABC+btnStart,(v_jpadpress1).w ; is A, B, C, or Start pressed?
		beq.s	LevelSelect		; if not, loop level select

LevSel_SelectionMade:
		move.w	(advacnt).w,d0	; get currently selected line
		cmpi.w	#levsel_sndtest_row,d0	; have you selected item $14 (sound test)?
		bne.s	LevSel_Level_SS		; if not, go to Level/SS subroutine
		move.w	(soundcnt).w,d0	; get currently selected sound test entry
		addi.w	#$80,d0			; make it $80-based
		tst.b	(f_creditscheat).w	; is Japanese Credits cheat on?
		beq.s	LevSel_NoCheat		; if not, branch
		cmpi.w	#$9F,d0			; is sound $9F being played?
		beq.s	LevSel_Ending		; if yes, branch
		cmpi.w	#$9E,d0			; is sound $9E being played?
		beq.s	LevSel_Credits		; if yes, branch
LevSel_NoCheat:
	if FixBugs=0
		; This is a workaround for a bug; see PlaySoundID for more.
		cmpi.w	#bgm__Last+1,d0		; is sound $80-$93 being played?
		blo.s	LevSel_PlaySnd		; if yes, branch
		cmpi.w	#sfx__First,d0		; is sound $94-$9F being played?
		blo.s	LevelSelect		; if yes, branch
LevSel_PlaySnd:
	endif
		bsr.w	soundset		; play selected sound
		bra.s	LevelSelect		; loop level select
; ===========================================================================

LevSel_Ending:
		move.b	#endingmd,(gmmode).w ; set screen mode to $18 (Ending)
		move.w	#(id_EndZ<<8),(stageno).w  ; set level to 0600 (good Ending)
		rts
; ===========================================================================

LevSel_Credits:
		move.b	#enddemomd,(gmmode).w ; set screen mode to $1C (Credits)
		move.b	#bgm_Credits,d0		; set credits music
		bsr.w	soundset		; play it
		move.w	#0,(enddemono).w	; start at the first credits page
		rts
; ===========================================================================

LevSel_Level_SS:
		add.w	d0,d0			; double selected line for word-based indexing
	if CB_TestStages|CB_SelectDebug|CB_TestZone
		lea	LevSel_Ptrs(pc),a1
		move.w	(a1,d0.w),d0
	else
		move.w	LevSel_Ptrs(pc,d0.w),d0	; find relevant level pointer from table
	endif
		bmi.w	LevelSelect		; if it's an invalid entry, branch back to main loop
	if CB_SelectDebug
; Read the held button on the accepted selection. The title clears this
; flag, and neither level initialization nor the white flash overwrites it.
LevSel_Debug:
		btst	#bitA,(swdata1).w
		sne	(debugflag).w
		andi.b	#1,(debugflag).w
LevSel_DebugDone:
	endif
	if CB_TestZone
		clr.b	(cbTestZoneMode).w
		cmpi.w	#id_EndZ<<8,d0
		bne.s	.notTest
		move.b	#1,(cbTestZoneMode).w
		btst	#bitC,(swdata1).w
		beq.s	.west
		addq.b	#1,(cbTestZoneMode).w
.west:
		moveq	#0,d0		; GHZ resources with an independent layout
		bra.w	LevSel_Level
.notTest:
	endif
		cmpi.w	#id_SS<<8,d0		; check if selected level Special Stage (0700 is used as dummy value)
		bne.s	LevSel_Level		; if not, branch
	if CB_TestStages
		move.b	(v_jpadpress1).w,d0
		andi.b	#btnB+btnC,d0	; B = 36x36, C = 64x64, A/Start = regular
		move.b	d0,(cbSSRequest).w
	endif
		move.b	#spgamemd,(gmmode).w ; set screen mode to $10 (Special Stage)
		clr.w	(stageno).w		; clear level
		move.b	#3,(pl_suu).w		; set lives to 3
		moveq	#0,d0			; set d0 to 0
		move.w	d0,(plring).w		; clear rings
		move.l	d0,(pltime).w		; clear time
		move.l	d0,(plscore).w		; clear score
	if Revision<>0
		move.l	#5000,(extrascore).w	; extra life is awarded at 50000 points
	endif
		rts
; ===========================================================================

LevSel_Level:
		andi.w	#$3FFF,d0		; mask out invalid bits of level number
		move.w	d0,(stageno).w		; set new level number (zone and act)

PlayLevel:
		move.b	#gamemd,(gmmode).w ; set screen mode to $0C (level)
		move.b	#3,(pl_suu).w		; set lives to 3
		moveq	#0,d0			; set d0 to 0
		move.w	d0,(plring).w		; clear rings
		move.l	d0,(pltime).w		; clear time
		move.l	d0,(plscore).w		; clear score
		move.b	d0,(spstageno).w	; clear special stage number
		move.b	d0,(chaoscnt).w	; clear emeralds
		move.l	d0,(chaosflag).w	; clear emeralds
		move.l	d0,(chaosflag+4).w	; clear emeralds
		move.b	d0,(continue_suu).w	; clear continues
	if Revision<>0
		move.l	#5000,(extrascore).w	; extra life is awarded at 50000 points
	endif
		move.b	#bgm_Fade,d0		; set music fade-out command
		bsr.w	soundset		; fade out music
		rts
; ===========================================================================
; ---------------------------------------------------------------------------
; Level select - level pointers
; ---------------------------------------------------------------------------
; This is just for the pointers. For the text itself, see: LevelMenuText
; ---------------------------------------------------------------------------
LevSel_Ptrs:
	if Revision=0
		; old level order
		dc.b id_GHZ, 0
		dc.b id_GHZ, 1
		dc.b id_GHZ, 2
		dc.b id_LZ, 0
		dc.b id_LZ, 1
		dc.b id_LZ, 2
		dc.b id_MZ, 0
		dc.b id_MZ, 1
		dc.b id_MZ, 2
		dc.b id_SLZ, 0
		dc.b id_SLZ, 1
		dc.b id_SLZ, 2
		dc.b id_SYZ, 0
		dc.b id_SYZ, 1
		dc.b id_SYZ, 2
		dc.b id_SBZ, 0
		dc.b id_SBZ, 1
		dc.b id_LZ, 3		; Scrap Brain Zone 3
		dc.b id_SBZ, 2		; Final Zone
		dc.b id_SS, 0		; Special Stage
	if CB_TestZone
		dc.b id_EndZ,0		; menu discriminator, never dispatch the ending
	endif
		dc.b $80, 0		; Sound Test
	else
		; correct level order
		dc.b id_GHZ, 0
		dc.b id_GHZ, 1
		dc.b id_GHZ, 2
		dc.b id_MZ, 0
		dc.b id_MZ, 1
		dc.b id_MZ, 2
		dc.b id_SYZ, 0
		dc.b id_SYZ, 1
		dc.b id_SYZ, 2
		dc.b id_LZ, 0
		dc.b id_LZ, 1
		dc.b id_LZ, 2
		dc.b id_SLZ, 0
		dc.b id_SLZ, 1
		dc.b id_SLZ, 2
		dc.b id_SBZ, 0
		dc.b id_SBZ, 1
		dc.b id_LZ, 3		; Scrap Brain Zone 3
		dc.b id_SBZ, 2		; Final Zone
		dc.b id_SS, 0		; Special Stage
	if CB_TestZone
		dc.b id_EndZ,0		; menu discriminator, never dispatch the ending
	endif
		dc.b $80, 0		; Sound Test
	endif
LevSel_PtrsEnd:	even

; ===========================================================================
; ---------------------------------------------------------------------------
; Level select codes
; ---------------------------------------------------------------------------
LevSelCode_J:
	if CB_OldSecretCode
		; Code Book: the older code, "*	dc.b	$01,$01,$02,$02,$04,$08,$04,$08" (ADVA.ASM:333)
		dc.b btnUp,btnUp,btnDn,btnDn,btnL,btnR,btnL,btnR,0,$FF
	elseif Revision=0
		dc.b btnUp,btnDn,btnL,btnR,0,$FF
	else
		dc.b btnUp,btnDn,btnDn,btnDn,btnL,btnR,0,$FF
	endif
		even

LevSelCode_US:	dc.b btnUp,btnDn,btnL,btnR,0,$FF
		even

; ===========================================================================
; ---------------------------------------------------------------------------
; Demo mode
; ---------------------------------------------------------------------------

GotoDemo:
		move.w	#30,(waittimer).w

loc_33B6:
		move.b	#4,(int_flg).w
		bsr.w	sync
		bsr.w	scroll
		bsr.w	clchgctr
		bsr.w	divdevcnt
		move.w	(v_player+xposi).w,d0
		addq.w	#2,d0
		move.w	d0,(v_player+xposi).w
		cmpi.w	#$1C00,d0
		blo.s	loc_33E4
		move.b	#logomd,(gmmode).w
		rts
; ===========================================================================

loc_33E4:
		andi.b	#btnStart,(v_jpadpress1).w ; is Start button pressed?
		bne.w	Tit_ChkLevSel	; if yes, branch
		tst.w	(waittimer).w
		bne.w	loc_33B6
		move.b	#bgm_Fade,d0
		bsr.w	soundset ; fade out music
		move.w	(demono).w,d0 ; load demo number
		andi.w	#7,d0
		add.w	d0,d0
		move.w	Demo_Levels(pc,d0.w),d0	; load level number for demo
		move.w	d0,(stageno).w
		addq.w	#1,(demono).w ; add 1 to demo number
		cmpi.w	#4,(demono).w ; is demo number less than 4?
		blo.s	loc_3422	; if yes, branch
		move.w	#0,(demono).w ; reset demo number to 0

loc_3422:
		move.w	#1,(demoflag).w	; turn demo mode on
		move.b	#demomd,(gmmode).w ; set screen mode to 08 (demo)
		cmpi.w	#$600,d0	; is level number 0600 (special stage)?
		bne.s	Demo_Level	; if not, branch
		move.b	#spgamemd,(gmmode).w ; set screen mode to $10 (Special Stage)
		clr.w	(stageno).w	; clear level number
		clr.b	(spstageno).w ; clear special stage number

Demo_Level:
		move.b	#3,(pl_suu).w	; set lives to 3
		moveq	#0,d0
		move.w	d0,(plring).w	; clear rings
		move.l	d0,(pltime).w	; clear time
		move.l	d0,(plscore).w	; clear score
	if Revision<>0
		move.l	#5000,(extrascore).w ; extra life is awarded at 50000 points
	endif
		rts
; ===========================================================================
; ---------------------------------------------------------------------------
; Levels used in demos
; ---------------------------------------------------------------------------
Demo_Levels:	binclude	"misc/Demo Level Order - Intro.bin"
		even

; ===========================================================================
; ---------------------------------------------------------------------------
; Subroutine to change what you're selecting in the level select
; ---------------------------------------------------------------------------

LevSelControls:
		move.b	(v_jpadpress1).w,d1	; get current button presses
		andi.b	#btnUp+btnDn,d1		; is up/down pressed this frame?
		bne.s	LevSel_UpDown		; if yes, branch
		subq.w	#1,(advatimer).w	; if held, subtract 1 from delay until next move
		bpl.s	LevSel_SndTest		; if time remains, branch

LevSel_UpDown:
		move.w	#12-1,(advatimer).w	; reset time delay
		move.b	(swdata1).w,d1	; get currently held buttons
		andi.b	#btnUp+btnDn,d1		; is up/down held?
		beq.s	LevSel_SndTest		; if not, branch
		move.w	(advacnt).w,d0	; get currently selected line
		btst	#bitUp,d1		; is up held?
		beq.s	LevSel_Down		; if not, branch
		subq.w	#1,d0			; move up 1 selection
		bhs.s	LevSel_Down		; if entry is still valid, branch
		moveq	#levsel_line_count-1,d0	; if selection moves below 0, jump to selection last row

LevSel_Down:
		btst	#bitDn,d1		; is down held?
		beq.s	LevSel_Refresh		; if not, branch
		addq.w	#1,d0			; move down 1 selection
		cmpi.w	#levsel_line_count,d0	; is selection past the last one now?
		blo.s	LevSel_Refresh		; if not, branch
		moveq	#0,d0			; if selection moves past the last row, jump to selection 0

LevSel_Refresh:
		move.w	d0,(advacnt).w	; set new selection
		bsr.w	LevSelTextLoad		; refresh text
		rts
; ===========================================================================

LevSel_SndTest:
		cmpi.w	#levsel_sndtest_row,(advacnt).w ; is sound test row selected?
		bne.s	LevSel_NoMove		; if not, branch
		move.b	(v_jpadpress1).w,d1	; get currently pressed buttons
		andi.b	#btnR+btnL,d1		; is left/right pressed?
		beq.s	LevSel_NoMove		; if not, branch

		move.w	(soundcnt).w,d0	; get currently selected sound test number
		btst	#bitL,d1		; is left pressed?
		beq.s	LevSel_Right		; if not, branch
		subq.w	#1,d0			; subtract 1 from sound test
		bhs.s	LevSel_Right		; is result still positive? if yes, branch
		moveq	#sfx__Last-$80,d0 	; if sound test moves below 0, set to last entry (non-$80 based)

LevSel_Right:
		btst	#bitR,d1		; is right pressed?
		beq.s	LevSel_Refresh2		; if not, branch
		addq.w	#1,d0			; add 1 to sound test
		cmpi.w	#sfx__Last-$80+1,d0	; is result now past the last entry?
		blo.s	LevSel_Refresh2		; if not, branch
		moveq	#0,d0			; if sound test moves above last entry, set to 0

LevSel_Refresh2:
		move.w	d0,(soundcnt).w	; set sound test number
		bsr.w	LevSelTextLoad		; refresh text

LevSel_NoMove:
		rts
; End of function LevSelControls

; ===========================================================================
; ---------------------------------------------------------------------------
; Subroutine to load level select text
; ---------------------------------------------------------------------------

levsel_line_count:	equ 21+CB_TestZone	; total number of lines
levsel_line_length:	equ 24	; characters per line
levsel_sndtest_row:	equ levsel_line_count-1  ; row index of the sound test
levsel_sndtest_col:	equ levsel_line_length-8 ; column offset for the sound test number 

levsel_start_row:	equ 4	; top tile offset for start position
levsel_start_col:	equ 8	; left tile offset for start position
levsel_vram_main:	equ vram_bg+(levsel_start_row<<7)+(levsel_start_col<<1)	; nametable address in VRAM
levsel_vram_sndtestnum:	equ levsel_vram_main+(levsel_sndtest_row<<7)+(levsel_sndtest_col<<1) ; nametable address for sound test numbers

levsel_white:		equ make_art_tile(ArtTile_Level_Select_Font,3,TRUE) ; VRAM setting for white text (non-selected lines)
levsel_yellow:		equ make_art_tile(ArtTile_Level_Select_Font,2,TRUE) ; VRAM setting for yellow text (selected line)

; ---------------------------------------------------------------------------

LevSelTextLoad:
		; Write main text in white
		lea	(LevelMenuText).l,a1	; load menu text offset
		lea	(vdp_data_port).l,a6	; prepare VDP data write
		locVRAM	levsel_vram_main,d4	; prepare base VRAM nametable location in d4
		move.w	#levsel_white,d3	; VRAM setting
		moveq	#levsel_line_count-1,d1	; number of lines of text to write
.DrawAll:	move.l	d4,4(a6)		; write to VDP
		bsr.w	LevSel_ChgLine		; draw line of text
		addi.l	#$00800000,d4		; jump to next line
		dbf	d1,.DrawAll		; repeat until all lines are drawn

		; Draw currently selected line in yellow
		moveq	#0,d0			; clear d0
		move.w	(advacnt).w,d0	; get currently selected line
		move.w	d0,d1			; back up selected line
		locVRAM	levsel_vram_main,d4	; prepare base VRAM nametable location in d4
		lsl.w	#7,d0			; times $80
		swap	d0			; swap so that line now becomes VRAM nametable offset
		add.l	d0,d4			; add that to base VRAM location
		lea	(LevelMenuText).l,a1	; load menu text offset
	if levsel_line_length=24
		lsl.w	#3,d1			; times 8
		move.w	d1,d0			; copy result
		add.w	d1,d1			; times...
		add.w	d0,d1			; ...3 (because default line length 8 x 3 = 24)
	else
		; The above calculation assumes 24 as line length, we need a different approach if it changes.
		mulu.w	#levsel_line_length,d1	; multiply selected line index by line length
	endif
		adda.w	d1,a1			; add to menu text offset
		move.w	#levsel_yellow,d3 	; prepare selected-line VRAM setting
		move.l	d4,4(a6)		; write to VDP
		bsr.w	LevSel_ChgLine		; recolour selected line

		; Write sound test numbers
		move.w	#levsel_white,d3	; draw numbers in white by default
		cmpi.w	#levsel_sndtest_row,(advacnt).w ; is currently selected line the sound test?
		bne.s	LevSel_DrawSnd		; if not, branch
		move.w	#levsel_yellow,d3	; draw numbers in yellow
LevSel_DrawSnd:
		locVRAM	levsel_vram_sndtestnum	; write sound test number position to VRAM
		move.w	(soundcnt).w,d0	; get currently selected sound test number
		addi.w	#$80,d0			; make sound ID to be drawn $80-based
		move.b	d0,d2			; backup number
		lsr.b	#4,d0			; move first digit to lower nybble 
		bsr.w	LevSel_ChgSnd		; draw 1st digit
		move.b	d2,d0			; restore backup
		bsr.w	LevSel_ChgSnd		; draw 2nd digit
		rts
; ===========================================================================

LevSel_ChgSnd:
		andi.w	#$F,d0			; mask out upper nybble
		cmpi.b	#$A,d0			; is digit $A-$F?
		blo.s	.DrawNum		; if not, branch
		addi.b	#7,d0			; use letter characters
.DrawNum:	add.w	d3,d0			; combine number with VRAM setting (white or yellow)
		move.w	d0,(a6)			; send to VRAM
		rts
; ===========================================================================

LevSel_ChgLine:
		moveq	#levsel_line_length-1,d2 ; number of characters per line

.LineLoop:	moveq	#0,d0			; clear d0
		move.b	(a1)+,d0		; get current character
		bpl.s	.CharOk			; is it a valid ASCII character? if yes, branch
		move.w	#0,(a6)			; draw a blank character
		dbf	d2,.LineLoop		; loop until all characters are drawn
		rts

.CharOk:	add.w	d3,d0			; combine char with VRAM setting (white or yellow)
		move.w	d0,(a6)			; send to VRAM
		dbf	d2,.LineLoop		; loop until all characters are drawn
		rts
; End of function LevSelTextLoad

; ===========================================================================
; ---------------------------------------------------------------------------
; Level select menu text
; ---------------------------------------------------------------------------
; This is just for the actual text. For the level pointers, see: LevSel_Ptrs
; ---------------------------------------------------------------------------

LevelMenuText:
	charset ' ', $FF
	charset '0','9',$00
	charset '$', $0A
	charset '-', $0B
	charset '=', $0C
	charset '>', $0D
	;charset '>', $0E ; there are two right arrows in the font for some reason
	charset 'Y','Z',$0F ; Y and Z come before A-X
	charset 'A','X',$11

	if Revision=0
		; old level order
		dc.b "GREEN HILL ZONE  STAGE 1"
		dc.b "                 STAGE 2"
		dc.b "                 STAGE 3"
		dc.b "LABYRINTH ZONE   STAGE 1"
		dc.b "                 STAGE 2"
		dc.b "                 STAGE 3"
		dc.b "MARBLE ZONE      STAGE 1"
		dc.b "                 STAGE 2"
		dc.b "                 STAGE 3"
		dc.b "STAR LIGHT ZONE  STAGE 1"
		dc.b "                 STAGE 2"
		dc.b "                 STAGE 3"
		dc.b "SPRING YARD ZONE STAGE 1"
		dc.b "                 STAGE 2"
		dc.b "                 STAGE 3"
		dc.b "SCRAP BRAIN ZONE STAGE 1"
		dc.b "                 STAGE 2"
		dc.b "                 STAGE 3"
		dc.b "FINAL ZONE              "
		dc.b "SPECIAL STAGE           "
	if CB_TestZone
		dc.b "TEST STAGE              "
	endif
		dc.b "SOUND SELECT            "
		even
	else
		; correct level order
		dc.b "GREEN HILL ZONE  STAGE 1"
		dc.b "                 STAGE 2"
		dc.b "                 STAGE 3"
		dc.b "MARBLE ZONE      STAGE 1"
		dc.b "                 STAGE 2"
		dc.b "                 STAGE 3"
		dc.b "SPRING YARD ZONE STAGE 1"
		dc.b "                 STAGE 2"
		dc.b "                 STAGE 3"
		dc.b "LABYRINTH ZONE   STAGE 1"
		dc.b "                 STAGE 2"
		dc.b "                 STAGE 3"
		dc.b "STAR LIGHT ZONE  STAGE 1"
		dc.b "                 STAGE 2"
		dc.b "                 STAGE 3"
		dc.b "SCRAP BRAIN ZONE STAGE 1"
		dc.b "                 STAGE 2"
		dc.b "                 STAGE 3"
		dc.b "FINAL ZONE              "
		dc.b "SPECIAL STAGE           "
	if CB_TestZone
		dc.b "TEST STAGE              "
	endif
		dc.b "SOUND SELECT            "
		even
	endif

	if MOMPASS=1
		if *-(levsel_line_count*levsel_line_length)<>LevelMenuText
			warning "LevelMenuText does not match expected line count/length."
		endif
		if (LevSel_PtrsEnd-LevSel_Ptrs)/2<>levsel_line_count
			warning "LevSel_Ptrs does not match expected line count."
		endif
	endif
	charset
	even
