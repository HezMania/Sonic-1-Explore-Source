; ===========================================================================
; ENDING.ASM
; Original file date 1991-05-14, ROM range 0050F2-0057D1 (REV01)
; Layout per The Sonic Code Book, Appendix A (Module Map).
; ===========================================================================


; ===========================================================================
; ---------------------------------------------------------------------------
; Ending sequence in Green Hill Zone
; ---------------------------------------------------------------------------

ending:	; disasm: GM_Ending
		move.b	#bgm_Stop,d0
		bsr.w	soundset ; stop music
		bsr.w	fadeout

		clearRAM playerwk
		clearRAM v_misc_variables
		clearRAM v_levelvariables
		clearRAM v_timingandscreenvariables

		disable_ints
		disable_display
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
		move.w	#30,(pl_air).w
		move.w	#id_EndZ<<8,(stageno).w ; set level number to 0600 (extra flowers)
		cmpi.b	#6,(chaoscnt).w ; do you have all 6 emeralds?
		beq.s	End_LoadData	; if yes, branch
		move.w	#(id_EndZ<<8)+1,(stageno).w ; set level number to 0601 (no flowers)

End_LoadData:
		moveq	#plcid_Ending,d0
		bsr.w	alldevset	; load ending sequence patterns
		jsr	(scoreinit).l
		bsr.w	scr_set
		bsr.w	scroll
		bset	#2,(scrflaga).w
		bsr.w	mapinit
		bsr.w	mapwrt
		move.l	#zone1scd,(scdadr).w ; load collision index
		enable_ints
		lea	(endhanacg).l,a0 ; load extra flower patterns
		lea	(workram+$4A*chunk_size).w,a1 ; RAM address to buffer the patterns (overwriting unused chunk RAM)
		bsr.w	unlze
		moveq	#palid_Sonic,d0
		bsr.w	colorset	; load Sonic's palette
		move.w	#bgm_Ending,d0
		bsr.w	bgmset	; play ending sequence music
		btst	#bitA,(swdata1).w ; is button A pressed?
		beq.s	End_LoadSonic	; if not, branch
		move.b	#1,(debugflag).w ; enable debug mode

End_LoadSonic:
		move.b	#play00_act,(v_player).w ; load Sonic object
		bset	#0,(v_player+cddat).w ; make Sonic face left
		move.b	#1,(plautoflag).w ; lock controls
		move.w	#(btnL<<8),(swdata).w ; move Sonic to the left
		move.w	#-$800,(v_player+mspeed).w ; set Sonic's speed
		move.b	#score_act,(v_hud).w ; load HUD object
		jsr	(actsetchk).l
		jsr	(action).l
		jsr	(patset).l
		moveq	#0,d0
		move.w	d0,(plring).w
		move.l	d0,(pltime).w
		move.b	d0,(plring_f2).w
		move.b	d0,(plpower_b).w
		move.b	d0,(plpower_m).w
		move.b	d0,(plpower_s).w
		move.b	d0,(plpower_a).w
		move.w	d0,(editmode).w
		move.w	d0,(gameflag).w
		move.w	d0,(gametimer).w
		bsr.w	sysdirinit
		move.b	#1,(plscore_f).w
		move.b	#1,(plring_f).w
		move.b	#0,(pltime_f).w
		move.w	#1800,(waittimer).w
		move.b	#$18,(int_flg).w
		bsr.w	sync
		enable_display
		move.w	#$3F,(startcolor).w
		bsr.w	fadein

; ---------------------------------------------------------------------------
; Main ending sequence loop
; ---------------------------------------------------------------------------

End_MainLoop:
		bsr.w	pause
		move.b	#$18,(int_flg).w
		bsr.w	sync
		addq.w	#1,(gametimer).w
		bsr.w	End_MoveSonic
		jsr	(action).l
		bsr.w	scroll
		jsr	(patset).l
		jsr	(actsetchk).l
		bsr.w	clchgctr
		bsr.w	sysdircnt
		bsr.w	SynchroAnimate
		cmpi.b	#endingmd,(gmmode).w ; is game mode $18 (ending)?
		beq.s	End_ChkEmerald	; if yes, branch

		move.b	#enddemomd,(gmmode).w ; goto credits
		move.b	#bgm_Credits,d0
		bsr.w	soundset ; play credits music
		move.w	#0,(enddemono).w ; set credits index number to 0
		rts
; ===========================================================================

End_ChkEmerald:
		tst.w	(gameflag).w	; has Sonic released the emeralds?
		beq.w	End_MainLoop	; if not, branch

		clr.w	(gameflag).w
		move.w	#$3F,(startcolor).w
		clr.w	(fouttimer).w

End_AllEmlds:
		bsr.w	pause
		move.b	#$18,(int_flg).w
		bsr.w	sync
		addq.w	#1,(gametimer).w
		bsr.w	End_MoveSonic
		jsr	(action).l
		bsr.w	scroll
		jsr	(patset).l
		jsr	(actsetchk).l
		bsr.w	sysdircnt
		bsr.w	SynchroAnimate
		subq.w	#1,(fouttimer).w
		bpl.s	End_SlowFade
		move.w	#2,(fouttimer).w
		bsr.w	flashout1

End_SlowFade:
		tst.w	(gameflag).w
		beq.w	End_AllEmlds
		clr.w	(gameflag).w
		move.w	#$2E2F,(mapwka+$80).w ; modify level layout
		lea	(vdp_control_port).l,a5
		lea	(vdp_data_port).l,a6
		lea	(scra_h_posit).w,a3
		lea	(mapwka).w,a4
		move.w	#$4000,d2
		bsr.w	mapwrt2
		moveq	#palid_Ending,d0
		bsr.w	colorset	; load ending palette
		bsr.w	flashin
		bra.w	End_MainLoop

; ---------------------------------------------------------------------------
; Subroutine controlling Sonic on the ending sequence
; ---------------------------------------------------------------------------

; ||||||||||||||| S U B R O U T I N E |||||||||||||||||||||||||||||||||||||||


End_MoveSonic:
		move.b	(edplayflag).w,d0
		bne.s	End_MoveSon2
		cmpi.w	#$90,(v_player+xposi).w ; has Sonic passed $90 on x-axis?
		bhs.s	End_MoveSonExit	; if not, branch

		addq.b	#2,(edplayflag).w
		move.b	#1,(plautoflag).w ; lock player's controls
		move.w	#(btnR<<8),(swdata).w ; move Sonic to the right
		rts
; ===========================================================================

End_MoveSon2:
		subq.b	#2,d0
		bne.s	End_MoveSon3
		cmpi.w	#$A0,(v_player+xposi).w ; has Sonic passed $A0 on x-axis?
		blo.s	End_MoveSonExit	; if not, branch

		addq.b	#2,(edplayflag).w
		moveq	#0,d0
		move.b	d0,(plautoflag).w
		move.w	d0,(swdata).w ; stop Sonic moving
		move.w	d0,(v_player+mspeed).w
		move.b	#$81,(playerflag).w ; lock controls and disable object interaction
		move.b	#fr_Wait2,(v_player+patno).w
		move.w	#(id_Wait<<8)+id_Wait,(v_player+mstno).w ; use "standing" animation
		move.b	#3,(v_player+pattim).w
		rts
; ===========================================================================

End_MoveSon3:
		subq.b	#2,d0
		bne.s	End_MoveSonExit
		addq.b	#2,(edplayflag).w
		move.w	#$A0,(v_player+xposi).w
		move.b	#endpl_act,(v_player).w ; load Sonic ending sequence object
		clr.w	(v_player+r_no0).w

End_MoveSonExit:
		rts
; End of function End_MoveSonic

; ===========================================================================

; ---- begin _incObj/87 Ending Sequence Sonic.asm
; ---------------------------------------------------------------------------
; Object 87 - Sonic on ending sequence
; ---------------------------------------------------------------------------

endpl:	; disasm: EndSonic
		moveq	#0,d0
		move.b	r_no1(a0),d0
		move.w	ESon_Index(pc,d0.w),d1
		jsr	ESon_Index(pc,d1.w)
		jmp	(actionsub).l
; ===========================================================================
ESon_Index:	dc.w ESon_Main-ESon_Index, ESon_MakeEmeralds-ESon_Index
		dc.w Obj87_Animate-ESon_Index,	Obj87_LookUp-ESon_Index
		dc.w Obj87_ClrObjRam-ESon_Index, Obj87_Animate-ESon_Index
		dc.w Obj87_MakeLogo-ESon_Index, Obj87_Animate-ESon_Index
		dc.w Obj87_Leap-ESon_Index, Obj87_Animate-ESon_Index

eson_time = objoff_30	; time to wait between events
; ===========================================================================

ESon_Main:	; Routine 0
		cmpi.b	#6,(chaoscnt).w ; do you have all 6 emeralds?
		beq.s	ESon_Main2	; if yes, branch
		addi.b	#$10,r_no1(a0) ; else, skip emerald sequence
		move.w	#216,eson_time(a0)
		rts
; ===========================================================================

ESon_Main2:
		addq.b	#2,r_no1(a0)
		move.l	#Map_ESon,patbase(a0)
		move.w	#make_art_tile(ArtTile_Ending_Sonic,0,0),sproffset(a0)
		move.b	#4,actflg(a0)
		clr.b	cddat(a0)
		move.b	#2,sprpri(a0)
		move.b	#0,patno(a0)
		move.w	#80,eson_time(a0) ; set duration for Sonic to pause

ESon_MakeEmeralds:
		; Routine 2
		subq.w	#1,eson_time(a0) ; subtract 1 from duration
		bne.s	ESon_Wait
		addq.b	#2,r_no1(a0)
		move.w	#1,mstno(a0)
		move.b	#edchaos_act,(v_endemeralds).w ; load chaos emeralds objects

ESon_Wait:
		rts
; ===========================================================================

; [ENDING.ASM:259] カオスエメラルドが開ききったらフラッシュアウトする
;     “Once the Chaos Emeralds have fully spread out, flash out [to white]”
Obj87_LookUp:	; Routine 6
		cmpi.w	#$2000,((v_endemeralds+echa_radius)&$FFFFFF).l
		bne.s	locret_5480
		move.w	#1,(gameflag).w ; set level to restart (causes flash)
		move.w	#90,eson_time(a0)
		addq.b	#2,r_no1(a0)

locret_5480:
		rts
; ===========================================================================

; [ENDING.ASM:268] フラッシュアウトが終わったら画面を書き換える
;     “When the flash-out is over, rewrite the screen”
Obj87_ClrObjRam:
		; Routine 8
		subq.w	#1,eson_time(a0)
		bne.s	ESon_Wait2
		lea	(v_endemeralds).w,a1
		move.w	#(v_endemeralds_end-v_endemeralds)/4-1,d1

Obj87_ClrLoop:
		clr.l	(a1)+
		dbf	d1,Obj87_ClrLoop ; clear the object RAM
		move.w	#1,(gameflag).w
		addq.b	#2,r_no1(a0)
		move.b	#1,mstno(a0)
		move.w	#60,eson_time(a0)

ESon_Wait2:
		rts
; ===========================================================================

Obj87_MakeLogo:	; Routine $C
		subq.w	#1,eson_time(a0)
		bne.s	ESon_Wait3
		addq.b	#2,r_no1(a0)
		move.w	#180,eson_time(a0)
		move.b	#2,mstno(a0)
		move.b	#rogo_act,(v_endlogo).w ; load "SONIC THE HEDGEHOG" object

ESon_Wait3:
		rts
; ===========================================================================

Obj87_Animate:	; Rountine 4, $A, $E, $12
		lea	(AniScript_ESon).l,a1
		jmp	(patchg).l
; ===========================================================================

; [ENDING.ASM:295] カオスエメラルドを６個持っていないとき
;     “When [the player] doesn’t have all 6 Chaos Emeralds”
Obj87_Leap:	; Routine $10
		subq.w	#1,eson_time(a0)
		bne.s	ESon_Wait4
		addq.b	#2,r_no1(a0)
		move.l	#Map_ESon,patbase(a0)
		move.w	#make_art_tile(ArtTile_Ending_Sonic,0,0),sproffset(a0)
		move.b	#4,actflg(a0)
		clr.b	cddat(a0)
		move.b	#2,sprpri(a0)
		move.b	#5,patno(a0)
		move.b	#2,mstno(a0)	; use "leaping" animation
		move.b	#rogo_act,(v_endlogo).w ; load "SONIC THE HEDGEHOG" object
		bra.s	Obj87_Animate
; ===========================================================================

ESon_Wait4:
		rts

; ---- end _incObj/87 Ending Sequence Sonic.asm
		include "_anim/Ending Sequence Sonic.asm"
; ---- begin _incObj/88 Ending Sequence Emeralds.asm
; ---------------------------------------------------------------------------
; Object 88 - chaos emeralds on the ending sequence
; ---------------------------------------------------------------------------

edchaos:	; disasm: EndChaos
		moveq	#0,d0
		move.b	r_no0(a0),d0
		move.w	ECha_Index(pc,d0.w),d1
		jsr	ECha_Index(pc,d1.w)
		jmp	(actionsub).l
; ===========================================================================
ECha_Index:	dc.w ECha_Main-ECha_Index
		dc.w ECha_Move-ECha_Index

echa_origX = objoff_38	; x-axis centre of emerald circle (2 bytes)
echa_origY = objoff_3A	; y-axis centre of emerald circle (2 bytes)
echa_radius = objoff_3C	; radius (2 bytes)
echa_angle = objoff_3E	; angle for rotation (2 bytes)
; ===========================================================================

ECha_Main:	; Routine 0
		cmpi.b	#2,(v_player+patno).w ; this isn't `fr_Wait1`: `v_player` is Object 88, which has its own frames
		beq.s	ECha_CreateEms
		addq.l	#4,sp
		rts
; ===========================================================================

ECha_CreateEms:
		move.w	(v_player+xposi).w,xposi(a0) ; match X position with Sonic
		move.w	(v_player+yposi).w,yposi(a0) ; match Y position with Sonic
		movea.l	a0,a1
		moveq	#0,d3
		moveq	#1,d2
		moveq	#5,d1

ECha_LoadLoop:
		move.b	#edchaos_act,actno(a1) ; load chaos emerald object
		addq.b	#2,r_no0(a1)
		move.l	#edchaospat,patbase(a1)
		move.w	#make_art_tile(ArtTile_Ending_Emeralds,0,0),sproffset(a1)
		move.b	#4,actflg(a1)
		move.b	#1,sprpri(a1)
		move.w	xposi(a0),echa_origX(a1)
		move.w	yposi(a0),echa_origY(a1)
		move.b	d2,mstno(a1)
		move.b	d2,patno(a1)
		addq.b	#1,d2
		move.b	d3,direc(a1)
		addi.b	#$100/6,d3	; angle between each emerald
		lea	actwide(a1),a1
		dbf	d1,ECha_LoadLoop ; repeat 5 more times

ECha_Move:	; Routine 2
		move.w	echa_angle(a0),d0
		add.w	d0,direc(a0)
		move.b	direc(a0),d0
		jsr	(sinset).l
		moveq	#0,d4
		move.b	echa_radius(a0),d4
		muls.w	d4,d1
		asr.l	#8,d1
		muls.w	d4,d0
		asr.l	#8,d0
		add.w	echa_origX(a0),d1
		add.w	echa_origY(a0),d0
		move.w	d1,xposi(a0)
		move.w	d0,yposi(a0)

ECha_Expand:
		cmpi.w	#$2000,echa_radius(a0)
		beq.s	ECha_Rotate
		addi.w	#$20,echa_radius(a0) ; expand circle of emeralds

ECha_Rotate:
		cmpi.w	#$2000,echa_angle(a0)
		beq.s	ECha_Rise
		addi.w	#$20,echa_angle(a0) ; move emeralds around the centre

ECha_Rise:
		cmpi.w	#$140,echa_origY(a0)
		beq.s	ECha_End
		subq.w	#1,echa_origY(a0) ; make circle rise

ECha_End:
		rts

; ---- end _incObj/88 Ending Sequence Emeralds.asm
; ---- begin _incObj/89 Ending Sequence STH.asm
; ---------------------------------------------------------------------------
; Object 89 - "SONIC THE HEDGEHOG" text on the ending sequence
; ---------------------------------------------------------------------------

rogo:	; disasm: EndSTH
		moveq	#0,d0
		move.b	r_no0(a0),d0
		move.w	ESth_Index(pc,d0.w),d1
	if Revision=0
		jmp	ESth_Index(pc,d1.w)
	else
		jsr	ESth_Index(pc,d1.w)
		jmp	(actionsub).l
	endif
; ===========================================================================
ESth_Index:	dc.w ESth_Main-ESth_Index
		dc.w ESth_Move-ESth_Index
		dc.w ESth_GotoCredits-ESth_Index

esth_time = objoff_30		; time until exit
; ===========================================================================

ESth_Main:	; Routine 0
		addq.b	#2,r_no0(a0)
		move.w	#-$20,xposi(a0)	; object starts outside the level boundary
		move.w	#$D8,vposi(a0)
		move.l	#Map_ESth,patbase(a0)
		move.w	#make_art_tile(ArtTile_Ending_STH,0,0),sproffset(a0)
		move.b	#0,actflg(a0)
		move.b	#0,sprpri(a0)

ESth_Move:	; Routine 2
		cmpi.w	#$C0,xposi(a0)	; has object reached $C0?
		beq.s	ESth_Delay	; if yes, branch
		addi.w	#$10,xposi(a0)	; move object to the right
	if Revision=0
		if CodeBook
			jmp	(actionsub).l
		else
			bra.w	actionsub
		endif
	else
		rts
	endif

ESth_Delay:
		addq.b	#2,r_no0(a0)
	if Revision=0
		move.w	#120,esth_time(a0) ; set duration for delay (2 seconds)
	else
		move.w	#300,esth_time(a0) ; set duration for delay (5 seconds)
	endif

ESth_GotoCredits:
		; Routine 4
	if CB_EndWait
		move.b	(v_jpadpress1).w,d0	; ENDING:439-441
		andi.b	#btnABC,d0
		beq.s	ESth_Wait
	else
		subq.w	#1,esth_time(a0) ; subtract 1 from duration
		bpl.s	ESth_Wait
	endif
		move.b	#enddemomd,(gmmode).w ; exit to credits

ESth_Wait:
	if Revision=0
		if CodeBook
			jmp	(actionsub).l
		else
			bra.w	actionsub
		endif
	else
		rts
	endif

; ---- end _incObj/89 Ending Sequence STH.asm
Map_ESon:	include	"_maps/Ending Sequence Sonic.asm"
edchaospat:	include	"_maps/Ending Sequence Emeralds.asm"	; disasm: Map_ECha
Map_ESth:	include	"_maps/Ending Sequence STH.asm"
