; ===========================================================================
; EDIT.ASM
; Original file date 1991-05-15, ROM range 01D6E6-01DD15 (REV01)
; Layout per The Sonic Code Book, Appendix A (Module Map).
; ===========================================================================


; ===========================================================================

; ---- begin _incObj/DebugMode.asm
; ---------------------------------------------------------------------------
; When debug mode is currently in use
; ---------------------------------------------------------------------------

edit:	; disasm: DebugMode
		moveq	#0,d0
		move.b	(editmode).w,d0
		move.w	Debug_Index(pc,d0.w),d1
		jmp	Debug_Index(pc,d1.w)
; ===========================================================================
Debug_Index:	dc.w Debug_Main-Debug_Index
		dc.w Debug_Action-Debug_Index
; ===========================================================================

Debug_Main:	; Routine 0
		addq.b	#2,(editmode).w
		move.w	(scralim_up).w,(editstack).w ; buffer level x-boundary
		move.w	(scralim_n_down).w,(editstack2).w ; buffer level y-boundary
		move.w	#0,(scralim_up).w
		move.w	#$720,(scralim_n_down).w
		andi.w	#$7FF,(v_player+yposi).w
		andi.w	#$7FF,(scra_v_posit).w
		andi.w	#$3FF,(scrb_v_posit).w
		move.b	#0,patno(a0)
		move.b	#id_Walk,mstno(a0)
		cmpi.b	#spgamemd,(gmmode).w ; is game mode $10 (special stage)?
		bne.s	.islevel	; if not, branch

		move.w	#0,(rotspd).w ; stop special stage rotating
		move.w	#0,(rotdir).w ; make special stage "upright"
		moveq	#6,d0		; use 6th debug item list
		bra.s	.selectlist
; ===========================================================================

.islevel:
		moveq	#0,d0
		move.b	(stageno).w,d0

.selectlist:
		lea	(DebugList).l,a2
		add.w	d0,d0
		adda.w	(a2,d0.w),a2
		move.w	(a2)+,d6
		cmp.b	(editno).w,d6 ; have you gone past the last item?
		bhi.s	.noreset	; if not, branch
		move.b	#0,(editno).w ; back to start of list

.noreset:
		bsr.w	Debug_ShowItem
		move.b	#12,(edittimer).w
		move.b	#1,(v_debugspeed).w

Debug_Action:	; Routine 2
		moveq	#6,d0
		cmpi.b	#spgamemd,(gmmode).w
		beq.s	.isntlevel

		moveq	#0,d0
		move.b	(stageno).w,d0

.isntlevel:
		lea	(DebugList).l,a2
		add.w	d0,d0
		adda.w	(a2,d0.w),a2
		move.w	(a2)+,d6
		bsr.w	Debug_Control
		jmp	(actionsub).l

; ||||||||||||||| S U B R O U T I N E |||||||||||||||||||||||||||||||||||||||


Debug_Control:
		moveq	#0,d4
		move.w	#1,d1
		move.b	(v_jpadpress1).w,d4
		andi.w	#btnDir,d4	; is up/down/left/right pressed?
		bne.s	.dirpressed	; if yes, branch

		move.b	(swdata1).w,d0
		andi.w	#btnDir,d0	; is up/down/left/right held?
		bne.s	.dirheld	; if yes, branch

		move.b	#12,(edittimer).w
		move.b	#15,(v_debugspeed).w
		bra.w	Debug_ChgItem
; ===========================================================================

.dirheld:
		subq.b	#1,(edittimer).w
		bne.s	loc_1D01C
		move.b	#1,(edittimer).w
		addq.b	#1,(v_debugspeed).w
		bne.s	.dirpressed
		move.b	#-1,(v_debugspeed).w

.dirpressed:
		move.b	(swdata1).w,d4

loc_1D01C:
		moveq	#0,d1
		move.b	(v_debugspeed).w,d1
		addq.w	#1,d1
		swap	d1
		asr.l	#4,d1
		move.l	yposi(a0),d2
		move.l	xposi(a0),d3
		btst	#bitUp,d4	; is up being pressed?
		beq.s	loc_1D03C	; if not, branch
		sub.l	d1,d2
		bcc.s	loc_1D03C
		moveq	#0,d2

loc_1D03C:
		btst	#bitDn,d4	; is down being pressed?
		beq.s	loc_1D052	; if not, branch
		add.l	d1,d2
		cmpi.l	#$7FF0000,d2
		blo.s	loc_1D052
		move.l	#$7FF0000,d2

loc_1D052:
		btst	#bitL,d4
		beq.s	loc_1D05E
		sub.l	d1,d3
		bcc.s	loc_1D05E
		moveq	#0,d3

loc_1D05E:
		btst	#bitR,d4
		beq.s	loc_1D066
		add.l	d1,d3

loc_1D066:
		move.l	d2,yposi(a0)
		move.l	d3,xposi(a0)

Debug_ChgItem:
		btst	#bitA,(swdata1).w ; is button A pressed?
		beq.s	.createitem	; if not, branch
		btst	#bitC,(v_jpadpress1).w ; is button C pressed?
		beq.s	.nextitem	; if not, branch
		subq.b	#1,(editno).w ; go back 1 item
		bcc.s	.display
		add.b	d6,(editno).w
		bra.s	.display
; ===========================================================================

.nextitem:
		btst	#bitA,(v_jpadpress1).w ; is button A pressed?
		beq.s	.createitem	; if not, branch
		addq.b	#1,(editno).w ; go forwards 1 item
		cmp.b	(editno).w,d6
		bhi.s	.display
		move.b	#0,(editno).w ; loop back to first item

.display:
		bra.w	Debug_ShowItem
; ===========================================================================

.createitem:
		btst	#bitC,(v_jpadpress1).w ; is button C pressed?
		beq.s	.backtonormal	; if not, branch
		jsr	(actwkchk).l
		bne.s	.backtonormal
		move.w	xposi(a0),xposi(a1)
		move.w	yposi(a0),yposi(a1)
		_move.b	patbase(a0),actno(a1)	; create object
		move.b	actflg(a0),actflg(a1)
		move.b	actflg(a0),cddat(a1)
		andi.b	#$7F,cddat(a1)
		moveq	#0,d0
		move.b	(editno).w,d0
		lsl.w	#3,d0
		move.b	4(a2,d0.w),userflag(a1)
		rts
; ===========================================================================

.backtonormal:
		btst	#bitB,(v_jpadpress1).w ; is button B pressed?
		beq.s	.stayindebug	; if not, branch
		moveq	#0,d0
		move.w	d0,(editmode).w ; deactivate debug mode
		move.l	#playpat,(v_player+patbase).w
		move.w	#$780,(v_player+sproffset).w
		move.b	d0,(v_player+mstno).w
		move.w	d0,xposi+2(a0)
		move.w	d0,yposi+2(a0)
		move.w	(editstack).w,(scralim_up).w ; restore level boundaries
		move.w	(editstack2).w,(scralim_n_down).w
		cmpi.b	#spgamemd,(gmmode).w ; are you in the special stage?
		bne.s	.stayindebug	; if not, branch

		clr.w	(rotdir).w
		move.w	#$40,(rotspd).w ; set new level rotation speed
		move.l	#playpat,(v_player+patbase).w
		move.w	#$780,(v_player+sproffset).w
		move.b	#id_Roll,(v_player+mstno).w
		bset	#2,(v_player+cddat).w
		bset	#1,(v_player+cddat).w

.stayindebug:
		rts
; End of function Debug_Control


; ||||||||||||||| S U B R O U T I N E |||||||||||||||||||||||||||||||||||||||


Debug_ShowItem:
		moveq	#0,d0
		move.b	(editno).w,d0
		lsl.w	#3,d0
		move.l	(a2,d0.w),patbase(a0) ; load mappings for item
		move.w	6(a2,d0.w),sproffset(a0) ; load VRAM setting for item
		move.b	5(a2,d0.w),patno(a0) ; load frame number
	if CB_GatePieces
		cmpi.l	#CBGateMap+(act04_act<<24),patbase(a0)
		bne.s	.notGate
		jmp	(CBGateBind).l
.notGate:
	endif
	if CB_HolePieces
		cmpi.l	#CBHoleMap+(act03_act<<24),patbase(a0)
		bne.s	.notPit
		jmp	(CBHoleBind).l
.notPit:
	endif
	if CB_SceneryArt&CB_TestZone
		cmpi.l	#CBSceneryMap+(act05_act<<24),patbase(a0)
		bne.s	.done
		jsr	(CBSceneryBind).l
		move.b	#act05_act,patbase(a0)	; C places the ID in the high byte
.done:
	endif
		rts
; End of function Debug_ShowItem

; ---- end _incObj/DebugMode.asm
; ---- begin _inc/DebugList.asm
; ---------------------------------------------------------------------------
; Debug mode item lists
; ---------------------------------------------------------------------------
DebugList:
		dc.w .GHZ-DebugList
		dc.w .LZ-DebugList
		dc.w .MZ-DebugList
		dc.w .SLZ-DebugList
		dc.w .SYZ-DebugList
		dc.w .SBZ-DebugList
		zonewarning DebugList,2
		dc.w .Ending-DebugList

dbug:	macro map,object,subtype,frame,vram
		dc.l map+(object<<24)
		dc.b subtype,frame
		dc.w vram
		endm

.GHZ:
		dc.w (.GHZend-.GHZ-2)/8

;			mappings	object		subtype	frame	VRAM setting
		dbug 	ringpat,	ring_act,	0,	0,	make_art_tile(ArtTile_Ring,1,0)
		dbug	itempat,	item_act,	0,	0,	make_art_tile(ArtTile_Monitor,0,0)
		dbug	kanipat,	kani_act,	0,	0,	make_art_tile(ArtTile_Crabmeat,0,0)
		dbug	hachipat,	hachi_act,	0,	0,	make_art_tile(ArtTile_Buzz_Bomber,0,0)
		dbug	fishpat,	fish_act,	0,	0,	make_art_tile(ArtTile_Chopper,0,0)
		dbug	togepat,	toge_act,	0,	0,	make_art_tile(ArtTile_Spikes,0,0)
		dbug	shimapat2,	shima_act, 0,	0,	make_art_tile(ArtTile_Level,2,0)
		dbug	jyamapat,	jyama_act,	0,	0,	make_art_tile(ArtTile_GHZ_Purple_Rock,3,0)
		dbug	musipat,	musi_act,	0,	0,	make_art_tile(ArtTile_Moto_Bug,0,0)
		dbug	sjumppat,	sjump_act,	0,	0,	make_art_tile(ArtTile_Spring_Horizontal,0,0)
		dbug	kamerepat,	kamere_act,	0,	0,	make_art_tile(ArtTile_Newtron,1,0)
		dbug	kagebpat,	kageb_act,	0,	0,	make_art_tile(ArtTile_GHZ_Edge_Wall,2,0)
		dbug	ballpat,	ball_act,	0,	0,	make_art_tile(ArtTile_GHZ_Giant_Ball,2,0)
		dbug	savepat,	save_act,	1,	0,	make_art_tile(ArtTile_Lamppost,0,0)
		dbug	bigringpat,	bigring_act,	0,	0,	make_art_tile(ArtTile_Giant_Ring,1,0)
		dbug	btenpat,	bten_act,	1,	1,	make_art_tile(ArtTile_Hidden_Points,0,1)
	if CB_EnemyTest
		dbug enemypat,act01_act,0,0,$03E8
		dbug enemypat2,act02_act,0,0,$23E8
		dbug enemypat2,act02_act,1,1,$23E8
		dbug enemypat2,act02_act,2,2,$23E8
	endif
	if CB_Diagonal
		dbug shimapat2,shima_act,$0D,0,$4000
		dbug shimapat2,shima_act,$0E,0,$4000
	endif
	if CB_SpikeBridge
	if CB_LogArt
		dbug thashipat,thashi_act,8,0,$4000
	else
		dbug thashipat,thashi_act,8,0,$438E
	endif
	endif
	if CB_SwitchDoor
		dbug Map_Swi,switch_act,0,0,$3FF7
		dbug CBGateMap,act04_act,0,0,$03E8
		dbug CBGateMap,act04_act,1,1,$43E8
	endif
	if CB_FHole
		dbug CBHoleMap,act03_act,0,0,$43E8
		dbug CBHoleMap,act03_act,1,0,$43E8
		dbug CBHoleMap,act03_act,2,1,$43E8
	endif
	if CB_ACTTests
		dbug CBActMap,act05_act,0,0,$63E8
		dbug CBActMap,act05_act,1,3,$63E8
		dbug CBActMap,act05_act,2,2,$63E8
		dbug CBActMap,act05_act,$10,4,$83E8
	endif
	if CB_Scenery
		dbug CBSceneryMap,act05_act,$80,0,$23E8
		dbug CBSceneryMap,act05_act,$81,1,$23E8
		dbug CBSceneryMap,act05_act,$82,2,$23E8
		dbug CBSceneryMap,act05_act,$83,3,CBYashiBase
		dbug CBSceneryMap,act05_act,$84,4,$23E8
	endif
	if CB_TouchSpikes
		dbug	togepat,toge_act,$08,0,make_art_tile(ArtTile_Spikes,0,0)
		dbug	togepat,toge_act,$18,1,make_art_tile(ArtTile_Spikes,0,0)
	endif
.GHZend:

.LZ:
		dc.w (.LZend-.LZ-2)/8

;			mappings	object		subtype	frame	VRAM setting
		dbug 	ringpat,	ring_act,	0,	0,	make_art_tile(ArtTile_Ring,1,0)
		dbug	itempat,	item_act,	0,	0,	make_art_tile(ArtTile_Monitor,0,0)
		dbug	sjumppat,	sjump_act,	0,	0,	make_art_tile(ArtTile_Spring_Horizontal,0,0)
		dbug	fish2pat,	fish2_act,	8,	0,	make_art_tile(ArtTile_Jaws,1,0)
		dbug	mogurapat,	mogura_act,	0,	2,	make_art_tile(ArtTile_Burrobot,0,1)
		dbug	yaripat,	yari_act,	0,	0,	make_art_tile(ArtTile_LZ_Harpoon,0,0)
		dbug	yaripat,	yari_act,	2,	3,	make_art_tile(ArtTile_LZ_Harpoon,0,0)
		dbug	boxpat,	box_act,	0,	0,	make_art_tile(ArtTile_LZ_Push_Block,2,0)
		dbug	switch2pat,	switch2_act,	0,	0,	make_art_tile(ArtTile_Button+4,0,0)
		dbug	togepat,	toge_act,	0,	0,	make_art_tile(ArtTile_Spikes,0,0)
		dbug	udaipat,	dai_act,	4,	0,	make_art_tile(ArtTile_LZ_Moving_Block,2,0)
		dbug	dai3pat,	dai3_act, 1,	0,	make_art_tile(ArtTile_LZ_Blocks,2,0)
		dbug	dai3pat,	dai3_act, $13,	1,	make_art_tile(ArtTile_LZ_Blocks,2,0)
		dbug	dai3pat,	dai3_act, 5,	0,	make_art_tile(ArtTile_LZ_Blocks,2,0)
	if FixBugs
		dbug	kazaripat,	kazari_act,	0,	0,	make_art_tile(ArtTile_LZ_Gargoyle,2,0)
	else
		dbug	kazaripat,	kazari_act,	0,	0,	make_art_tile(ArtTile_LZ_Sonic_Drowning-2,2,0) ; Incorrect VRAM address.
	endif
		dbug	dai3pat,	dai3_act, $27,	2,	make_art_tile(ArtTile_LZ_Blocks,2,0)
		dbug	dai3pat,	dai3_act, $30,	3,	make_art_tile(ArtTile_LZ_Blocks,2,0)
		dbug	kassyapat,	kassya_act, $7F, 0,	make_art_tile(ArtTile_LZ_Conveyor_Belt,0,0)
		dbug	unipat,	uni_act,	0,	0,	make_art_tile(ArtTile_LZ_Orbinaut,0,0)
		dbug	awapat,	awa_act,	$84,	$13,	make_art_tile(ArtTile_LZ_Bubbles,0,1)
		dbug	mizupat,	mizu_act,	2,	2,	make_art_tile(ArtTile_LZ_Splash,2,1)
		dbug	mizupat,	mizu_act,	9,	9,	make_art_tile(ArtTile_LZ_Splash,2,1)
		dbug	boupat,	bou_act,	0,	0,	make_art_tile(ArtTile_LZ_Pole,2,0)
		dbug	benpat,	ben_act,	2,	0,	make_art_tile(ArtTile_LZ_Flapping_Door,2,0)
		dbug	savepat,	save_act,	1,	0,	make_art_tile(ArtTile_Lamppost,0,0)
	if CB_EarlyBurro
		dbug	mogurapat,mogura_act,$80,0,make_art_tile(ArtTile_Burrobot,0,0)
	endif
.LZend:

.MZ:
		dc.w (.MZend-.MZ-2)/8

;			mappings	object		subtype	frame	VRAM setting
		dbug 	ringpat,	ring_act,	0,	0,	make_art_tile(ArtTile_Ring,1,0)
		dbug	itempat,	item_act,	0,	0,	make_art_tile(ArtTile_Monitor,0,0)
		dbug	hachipat,	hachi_act,	0,	0,	make_art_tile(ArtTile_Buzz_Bomber,0,0)
		dbug	togepat,	toge_act,	0,	0,	make_art_tile(ArtTile_Spikes,0,0)
		dbug	sjumppat,	sjump_act,	0,	0,	make_art_tile(ArtTile_Spring_Horizontal,0,0)
		dbug	firepat,	mfire_act,	0,	0,	make_art_tile(ArtTile_MZ_Fireball,0,0)
		dbug	fblockpat,	fblock_act,	0,	0,	make_art_tile(ArtTile_Level,2,0)
		dbug	yoganpat,	myogan_act,	0,	0,	make_art_tile(ArtTile_MZ_Lava,3,0)
		dbug	yogan2pat,	yogan2_act,	0,	0,	make_art_tile(ArtTile_MZ_Lava,3,0)
		dbug	boxpat,	box_act,	0,	0,	make_art_tile(ArtTile_MZ_Block,2,0)
	if CB_Splats
		dbug	usapat,	usa_act,	0,	0,	make_art_tile(ArtTile_MZ_Splats,1,0)
	endif
		dbug	yadopat,	yado_act,	0,	0,	make_art_tile(ArtTile_Yadrin,1,0)
		dbug	bryukapat,	bryuka_act,	0,	0,	make_art_tile(ArtTile_MZ_Block,2,0)
	if FixBugs
		dbug	daipat,	dai_act,	0,	0,	make_art_tile(ArtTile_MZ_Block,2,0)
		dbug	break2pat,	break2_act, 0,	0,	make_art_tile(ArtTile_MZ_Block,2,0)
	else
		dbug	daipat,	dai_act,	0,	0,	make_art_tile(ArtTile_MZ_Block,0,0) ; Incorrect palette line.
		dbug	break2pat,	break2_act, 0,	0,	make_art_tile(ArtTile_MZ_Block,3,0) ; Incorrect palette line.
	endif
		dbug	yogancpat,	yoganc_act,	0,	0,	make_art_tile(ArtTile_Monitor,0,1)
	if CB_LavaMarkers
		dbug	yogancpat,	yoganc_act,	1,	1,	make_art_tile(ArtTile_Monitor,0,1)
		dbug	yogancpat,	yoganc_act,	2,	2,	make_art_tile(ArtTile_Monitor,0,1)
	endif
		dbug	batpat,	bat_act,	0,	0,	make_art_tile(ArtTile_Basaran,0,0)
		dbug	imopat,	imo_act,	0,	0,	make_art_tile(ArtTile_MZ_SYZ_Caterkiller,1,0)
		dbug	savepat,	save_act,	1,	0,	make_art_tile(ArtTile_Lamppost,0,0)
	if CB_MarbleTests
		dbug CBMarbleMap,act06_act,0,0,$4371
		dbug CBMarbleMap,act06_act,1,1,$4371
		dbug CBMarbleMap,act06_act,2,2,$4371
	endif
	if CB_RatchetBrick
		dbug	fblockpat,fblock_act,5,0,make_art_tile(ArtTile_Level,2,0)
	endif
.MZend:

.SLZ:
		dc.w (.SLZend-.SLZ-2)/8

;			mappings	object		subtype	frame	VRAM setting
		dbug 	ringpat,	ring_act,	0,	0,	make_art_tile(ArtTile_Ring,1,0)
		dbug	itempat,	item_act,	0,	0,	make_art_tile(ArtTile_Monitor,0,0)
		dbug	elevpat,	elev_act,	0,	0,	make_art_tile(ArtTile_Level,2,0)
		dbug	break2pat,	break2_act, 0,	2,	make_art_tile(ArtTile_SLZ_Collapsing_Floor,2,0)
		dbug	z4daipat,	shima_act, 0,	0,	make_art_tile(ArtTile_Level,2,0)
		dbug	pedalpat,	pedal_act, 0,	0,	make_art_tile(ArtTile_Level,2,0)
		dbug	steppat,	step_act,	0,	0,	make_art_tile(ArtTile_Level,2,0)
		dbug	funpat,	fun_act,		0,	0,	make_art_tile(ArtTile_SLZ_Fan,2,0)
		dbug	sisoopat,	sisoo_act,	0,	0,	make_art_tile(ArtTile_SLZ_Seesaw,0,0)
		dbug	sjumppat,	sjump_act,	0,	0,	make_art_tile(ArtTile_Spring_Horizontal,0,0)
		dbug	firepat,	mfire_act,	0,	0,	make_art_tile(ArtTile_SLZ_Fireball,0,0)
		dbug	hassyapat,	bgspr_act,	0,	0,	make_art_tile(ArtTile_SLZ_Fireball_Launcher,2,0)
		dbug	brobopat,	brobo_act,	0,	0,	make_art_tile(ArtTile_Bomb,0,0)
		dbug	unipat,	uni_act,	0,	0,	make_art_tile(ArtTile_SLZ_Orbinaut,1,0)
	if CB_Splats
		dbug	usapat,	usa_act,	0,	0,	make_art_tile(ArtTile_Splats,0,0) ; Code Book: EDIT.ASM:347
	endif
		dbug	savepat,	save_act,	1,	0,	make_art_tile(ArtTile_Lamppost,0,0)
.SLZend:

.SYZ:
		dc.w (.SYZend-.SYZ-2)/8

;			mappings	object		subtype	frame	VRAM setting
		dbug 	ringpat,	ring_act,	0,	0,	make_art_tile(ArtTile_Ring,1,0)
		dbug	itempat,	item_act,	0,	0,	make_art_tile(ArtTile_Monitor,0,0)
		dbug	togepat,	toge_act,	0,	0,	make_art_tile(ArtTile_Spikes,0,0)
		dbug	sjumppat,	sjump_act,	0,	0,	make_art_tile(ArtTile_Spring_Horizontal,0,0)
		dbug	arumapat,	aruma_act,	0,	0,	make_art_tile(ArtTile_Roller,0,0)
		dbug	signalpat,	signal_act, 0,	0,	make_art_tile(ArtTile_Level,0,0)
		dbug	bobinpat,	bobin_act,	0,	0,	make_art_tile(ArtTile_SYZ_Bumper,0,0)
		dbug	kanipat,	kani_act,	0,	0,	make_art_tile(ArtTile_Crabmeat,0,0)
		dbug	hachipat,	hachi_act,	0,	0,	make_art_tile(ArtTile_Buzz_Bomber,0,0)
		dbug	yadopat,	yado_act,	0,	0,	make_art_tile(ArtTile_Yadrin,1,0)
		dbug	z5daipat,	shima_act, 0,	0,	make_art_tile(ArtTile_Level,2,0)
		dbug	dai2pat,	dai2_act, 0,	0,	make_art_tile(ArtTile_Level,2,0)
		dbug	switch2pat,	switch2_act,	0,	0,	make_art_tile(ArtTile_Button+4,0,0)
		dbug	imopat,	imo_act,	0,	0,	make_art_tile(ArtTile_MZ_SYZ_Caterkiller,1,0)
		dbug	savepat,	save_act,	1,	0,	make_art_tile(ArtTile_Lamppost,0,0)
.SYZend:

.SBZ:
		dc.w (.SBZend-.SBZ-2)/8

;			mappings	object		subtype	frame	VRAM setting
		dbug 	ringpat,	ring_act,	0,	0,	make_art_tile(ArtTile_Ring,1,0)
		dbug	itempat,	item_act,	0,	0,	make_art_tile(ArtTile_Monitor,0,0)
		dbug	brobopat,	brobo_act,	0,	0,	make_art_tile(ArtTile_Bomb,0,0)
		dbug	unipat,	uni_act,	0,	0,	make_art_tile(ArtTile_SBZ_Orbinaut,0,0)
		dbug	imopat,	imo_act,	0,	0,	make_art_tile(ArtTile_SBZ_Caterkiller,1,0)
		dbug	fetamapat,	buranko_act, 7,	2,	make_art_tile(ArtTile_SBZ_Swing,2,0)
		dbug	hagurumapat,	haguruma_act,	$E0,	0,	make_art_tile(ArtTile_SBZ_Disc,2,1)
		dbug	daipat,	dai_act,	$28,	2,	make_art_tile(ArtTile_SBZ_Moving_Block_Short,1,0)
		dbug	switch2pat,	switch2_act,	0,	0,	make_art_tile(ArtTile_Button+4,0,0)
		dbug	patapat,	pata_act, 3,	0,	make_art_tile(ArtTile_SBZ_Trap_Door,2,0)
		dbug	yukafpat,	pata_act, $83,	0,	make_art_tile(ArtTile_SBZ_Spinning_Platform,0,0)
		dbug	nokopat,	noko_act,	2,	0,	make_art_tile(ArtTile_SBZ_Saw,2,0)
		dbug	break2pat,	break2_act, 0,	0,	make_art_tile(ArtTile_SBZ_Collapsing_Floor,2,0)
		dbug	daipat,	dai_act,	$39,	3,	make_art_tile(ArtTile_SBZ_Moving_Block_Long,2,0)
		dbug	dai4pat,	dai4_act,	0,	0,	make_art_tile(ArtTile_SBZ_Moving_Block_Short,1,0)
		dbug	doorpat,	door_act,	0,	0,	make_art_tile(ArtTile_SBZ_Door,2,0)
		dbug	dai4pat,	dai4_act,	$13,	1,	make_art_tile(ArtTile_SBZ_Moving_Block_Short,1,0)
		dbug	nokopat,	noko_act,	1,	0,	make_art_tile(ArtTile_SBZ_Saw,2,0)
		dbug	dai4pat,	dai4_act,	$24,	1,	make_art_tile(ArtTile_SBZ_Moving_Block_Short,1,0)
		dbug	nokopat,	noko_act,	4,	2,	make_art_tile(ArtTile_SBZ_Saw,2,0)
		dbug	dai4pat,	dai4_act,	$34,	1,	make_art_tile(ArtTile_SBZ_Moving_Block_Short,1,0)
		dbug	yukaepat,	yukae_act, 0,	0,	make_art_tile(ArtTile_SBZ_Vanishing_Block,2,0)
		dbug	fire6pat,	fire6_act, $64,	0,	make_art_tile(ArtTile_SBZ_Flamethrower,0,1)
		dbug	fire6pat,	fire6_act, $64,	$B,	make_art_tile(ArtTile_SBZ_Flamethrower,0,1)
		dbug	elepat,	ele_act,	4,	0,	make_art_tile(ArtTile_SBZ_Electric_Orb,0,0)
		dbug	yukaipat,	yukai_act,	0,	0,	make_art_tile(ArtTile_SBZ_Girder,2,0)
		dbug	scolipat,	scoli_act, $11,	0,	make_art_tile(ArtTile_Monitor,0,1)
		dbug	butapat,	buta_act,	4,	0,	make_art_tile(ArtTile_Ball_Hog,1,0)
		dbug	savepat,	save_act,	1,	0,	make_art_tile(ArtTile_Lamppost,0,0)
	if CB_JunctionCenter
; The early SBZ list included mawaru. Preview the center, place the full junction.
		dbug	mawarupat,	mawaru_act,	0,	$11,	make_art_tile(ArtTile_SBZ_Junction,2,0)
	endif
.SBZend:

.Ending:
		dc.w (.Endingend-.Ending-2)/8

;			mappings	object		subtype	frame	VRAM setting
		dbug 	ringpat,	ring_act,	0,	0,	make_art_tile(ArtTile_Ring,1,0)
	if Revision=0
		dbug	bobinpat,	bobin_act,	0,	0,	make_art_tile(ArtTile_SYZ_Bumper,0,0)
		if FixBugs
			dbug	azarpat,	usagi_act,	$A,	0,	make_art_tile(ArtTile_Ending_Flicky,0,0)
			dbug	azarpat,	usagi_act,	$B,	0,	make_art_tile(ArtTile_Ending_Flicky,0,0)
			dbug	azarpat,	usagi_act,	$C,	0,	make_art_tile(ArtTile_Ending_Flicky,0,0)
		else
			dbug	azarpat,	usagi_act,	$A,	0,	make_art_tile(ArtTile_Ending_Flicky-5,0,0)
			dbug	azarpat,	usagi_act,	$B,	0,	make_art_tile(ArtTile_Ending_Flicky-5,0,0)
			dbug	azarpat,	usagi_act,	$C,	0,	make_art_tile(ArtTile_Ending_Flicky-5,0,0)
		endif
		dbug	pengpat,	usagi_act,	$D,	0,	make_art_tile(ArtTile_Ending_Rabbit,0,0)
		dbug	pengpat,	usagi_act,	$E,	0,	make_art_tile(ArtTile_Ending_Rabbit,0,0)
		dbug	pengpat,	usagi_act,	$F,	0,	make_art_tile(ArtTile_Ending_Penguin,0,0)
		dbug	pengpat,	usagi_act,	$10,	0,	make_art_tile(ArtTile_Ending_Penguin,0,0)
		dbug	azarpat,	usagi_act,	$11,	0,	make_art_tile(ArtTile_Ending_Seal,0,0)
		dbug	fbutapat,	usagi_act,	$12,	0,	make_art_tile(ArtTile_Ending_Pig,0,0)
		dbug	azarpat,	usagi_act,	$13,	0,	make_art_tile(ArtTile_Ending_Chicken,0,0)
		dbug	fbutapat,	usagi_act,	$14,	0,	make_art_tile(ArtTile_Ending_Squirrel,0,0)
	else
		dbug 	ringpat,	ring_act,	0,	8,	make_art_tile(ArtTile_Ring,1,0)
	endif
.Endingend:

		even

; ---- end _inc/DebugList.asm
