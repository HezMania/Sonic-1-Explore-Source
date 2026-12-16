; ===========================================================================
; PLAYSUB.ASM
; Original file date 1991-05-15, ROM range 01436C-014D55 (REV01)
; Layout per The Sonic Code Book, Appendix A (Module Map).
; ===========================================================================

; ---- begin _incObj/0A Drowning Countdown.asm
; ---------------------------------------------------------------------------
; Object 0A - drowning countdown numbers and small bubbles that float out of
; Sonic's mouth (LZ)
; ---------------------------------------------------------------------------

plawa:	; disasm: DrownCount
		moveq	#0,d0
		move.b	r_no0(a0),d0
		move.w	Drown_Index(pc,d0.w),d1
		jmp	Drown_Index(pc,d1.w)
; ===========================================================================
Drown_Index:
ptr_Drown_Main:		dc.w Drown_Main-Drown_Index
ptr_Drown_Animate:	dc.w Drown_Animate-Drown_Index
ptr_Drown_ChkWater:	dc.w Drown_ChkWater-Drown_Index
ptr_Drown_Display:	dc.w Drown_Display-Drown_Index
ptr_Drown_Delete:	dc.w Drown_Delete-Drown_Index
ptr_Drown_Countdown:	dc.w Drown_Countdown-Drown_Index
ptr_Drown_AirLeft:	dc.w Drown_AirLeft-Drown_Index
			dc.w Drown_Display-Drown_Index
			dc.w Drown_Delete-Drown_Index

drown_origX = objoff_30		; original x-axis position
drown_time = objoff_38		; time between each number changes

id_Drown_Main = ptr_Drown_Main-Drown_Index		; 0
id_Drown_Animate = ptr_Drown_Animate-Drown_Index		; 2
id_Drown_ChkWater = ptr_Drown_ChkWater-Drown_Index	; 4
id_Drown_Display = ptr_Drown_Display-Drown_Index		; 6
id_Drown_Delete = ptr_Drown_Delete-Drown_Index		; 8
id_Drown_Countdown = ptr_Drown_Countdown-Drown_Index	; $A
id_Drown_AirLeft = ptr_Drown_AirLeft-Drown_Index		; $C
; ===========================================================================

Drown_Main:	; Routine 0
		addq.b	#2,r_no0(a0)
		move.l	#awapat,patbase(a0)
		move.w	#make_art_tile(ArtTile_LZ_Bubbles,0,1),sproffset(a0)
		move.b	#$84,actflg(a0)
		move.b	#$10,sprhsize(a0)
		move.b	#1,sprpri(a0)
		move.b	userflag(a0),d0 ; get bubble type
		bpl.s	.smallbubble	; branch if $00-$7F

		addq.b	#8,r_no0(a0) ; goto Drown_Countdown next
		move.l	#Map_Drown,patbase(a0)
		move.w	#make_art_tile(ArtTile_LZ_Sonic_Drowning,0,0),sproffset(a0)
		andi.w	#$7F,d0
		move.b	d0,objoff_33(a0)
		bra.w	Drown_Countdown
; ===========================================================================

.smallbubble:
		move.b	d0,mstno(a0)
		move.w	xposi(a0),drown_origX(a0)
		move.w	#-$88,yspeed(a0)

Drown_Animate:	; Routine 2
		lea	(Ani_Drown).l,a1
		jsr	(patchg).l

Drown_ChkWater:	; Routine 4
		move.w	(waterposi).w,d0
		cmp.w	yposi(a0),d0	; has bubble reached the water surface?
		blo.s	.wobble		; if not, branch

		move.b	#id_Drown_Display,r_no0(a0) ; goto Drown_Display next
		addq.b	#7,mstno(a0)
		cmpi.b	#$D,mstno(a0)
		beq.s	Drown_Display
		bra.s	Drown_Display
; ===========================================================================

.wobble:
		tst.b	(watercoliflag).w ; is Sonic in a water tunnel?
		beq.s	.notunnel	; if not, branch
		addq.w	#4,drown_origX(a0)

.notunnel:
		move.b	direc(a0),d0
		addq.b	#1,direc(a0)
		andi.w	#$7F,d0
		lea	(awasintbl).l,a1
		move.b	(a1,d0.w),d0
		ext.w	d0
		add.w	drown_origX(a0),d0
		move.w	d0,xposi(a0)
		bsr.s	Drown_ShowNumber
		jsr	(speedset2).l
		tst.b	actflg(a0)
		bpl.s	.delete
		jmp	(actionsub).l

.delete:
		jmp	(frameout).l
; ===========================================================================

Drown_Display:	; Routine 6, Routine $E
		bsr.s	Drown_ShowNumber
		lea	(Ani_Drown).l,a1
		jsr	(patchg).l
		jmp	(actionsub).l
; ===========================================================================

Drown_Delete:	; Routine 8, Routine $10
		jmp	(frameout).l
; ===========================================================================

Drown_AirLeft:	; Routine $C
		cmpi.w	#$C,(pl_air).w	; check air remaining
		bhi.s	Drown_AirLeft_Delete		; if higher than $C, branch
		subq.w	#1,drown_time(a0)
		bne.s	.display
		move.b	#id_Drown_Display+8,r_no0(a0) ; goto Drown_Display next
		addq.b	#7,mstno(a0)
		bra.s	Drown_Display
; ===========================================================================

.display:
		lea	(Ani_Drown).l,a1
		jsr	(patchg).l
		tst.b	actflg(a0)
		bpl.s	Drown_AirLeft_Delete
		jmp	(actionsub).l

Drown_AirLeft_Delete:	
		jmp	(frameout).l
; ===========================================================================

Drown_ShowNumber:
		tst.w	drown_time(a0)
		beq.s	.nonumber
		subq.w	#1,drown_time(a0)	; decrement timer
		bne.s	.nonumber	; if time remains, branch
		cmpi.b	#7,mstno(a0)
		bhs.s	.nonumber

		move.w	#15,drown_time(a0)
		clr.w	yspeed(a0)
		move.b	#$80,actflg(a0)
		move.w	xposi(a0),d0
		sub.w	(scra_h_posit).w,d0
		addi.w	#$80,d0
		move.w	d0,xposi(a0)
		move.w	yposi(a0),d0
		sub.w	(scra_v_posit).w,d0
		addi.w	#$80,d0
		move.w	d0,vposi(a0)
		move.b	#id_Drown_AirLeft,r_no0(a0) ; goto Drown_AirLeft next

.nonumber:
		rts
; ===========================================================================
awasintbl:	; disasm: Drown_WobbleData
	if Revision=0
		dc.b 0, 0, 0, 0, 0, 0, 1, 1, 1, 1, 1, 2, 2, 2, 2, 2
		dc.b 2, 2, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3
		dc.b 4, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 2
		dc.b 2, 2, 2, 2, 2, 2, 1, 1, 1, 1, 1, 0, 0, 0, 0, 0
		dc.b 0, -1, -1, -1, -1, -1, -2, -2, -2, -2, -2, -3, -3, -3, -3, -3
		dc.b -3, -3, -4, -4, -4, -4, -4, -4, -4, -4, -4, -4, -4, -4, -4, -4
		dc.b -4, -4, -4, -4, -4, -4, -4, -4, -4, -4, -4, -4, -4, -4, -4, -3
		dc.b -3, -3, -3, -3, -3, -3, -2, -2, -2, -2, -2, -1, -1, -1, -1, -1
	else
		dc.b 0, 0, 0, 0, 0, 0, 1, 1, 1, 1, 1, 2, 2, 2, 2, 2
		dc.b 2, 2, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3
		dc.b 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 2
		dc.b 2, 2, 2, 2, 2, 2, 1, 1, 1, 1, 1, 0, 0, 0, 0, 0
		dc.b 0, -1, -1, -1, -1, -1, -2, -2, -2, -2, -2, -3, -3, -3, -3, -3
		dc.b -3, -3, -4, -4, -4, -4, -4, -4, -4, -4, -4, -4, -4, -4, -4, -4
		dc.b -4, -4, -4, -4, -4, -4, -4, -4, -4, -4, -4, -4, -4, -4, -4, -3
		dc.b -3, -3, -3, -3, -3, -3, -2, -2, -2, -2, -2, -1, -1, -1, -1, -1
		dc.b 0, 0, 0, 0, 0, 0, 1, 1, 1, 1, 1, 2, 2, 2, 2, 2
		dc.b 2, 2, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3
		dc.b 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 2
		dc.b 2, 2, 2, 2, 2, 2, 1, 1, 1, 1, 1, 0, 0, 0, 0, 0
		dc.b 0, -1, -1, -1, -1, -1, -2, -2, -2, -2, -2, -3, -3, -3, -3, -3
		dc.b -3, -3, -4, -4, -4, -4, -4, -4, -4, -4, -4, -4, -4, -4, -4, -4
		dc.b -4, -4, -4, -4, -4, -4, -4, -4, -4, -4, -4, -4, -4, -4, -4, -3
		dc.b -3, -3, -3, -3, -3, -3, -2, -2, -2, -2, -2, -1, -1, -1, -1, -1
	endif
; ===========================================================================

Drown_Countdown:; Routine $A
	if CB_Aqualung
		tst.b	(plpower_a).w
		bne.w	.nocountdown	; air stays full until the next hit
	endif
		tst.w	objoff_2C(a0)
		bne.w	.loc_13F86
		cmpi.b	#6,(v_player+r_no0).w
		bhs.w	.nocountdown
		btst	#6,(v_player+cddat).w ; is Sonic underwater?
		beq.w	.nocountdown	; if not, branch

		subq.w	#1,drown_time(a0)	; decrement timer
		bpl.w	.nochange	; branch if time remains
		move.w	#59,drown_time(a0)
		move.w	#1,objoff_36(a0)
		jsr	(random).l
		andi.w	#1,d0
		move.b	d0,objoff_34(a0)
		move.w	(pl_air).w,d0	; check air remaining
		cmpi.w	#25,d0
		beq.s	.warnsound	; play sound if air is 25
		cmpi.w	#20,d0
		beq.s	.warnsound
		cmpi.w	#15,d0
		beq.s	.warnsound
		cmpi.w	#12,d0
		bhi.s	.reduceair	; if air is above 12, branch

		bne.s	.skipmusic	; if air is less than 12, branch
		move.w	#bgm_Drowning,d0
		jsr	(bgmset).l	; play countdown music

.skipmusic:
		subq.b	#1,objoff_32(a0)
		bpl.s	.reduceair
		move.b	objoff_33(a0),objoff_32(a0)
		bset	#7,objoff_36(a0)
		bra.s	.reduceair
; ===========================================================================

.warnsound:
		move.w	#sfx_Warning,d0
		jsr	(soundset).l	; play "ding-ding" warning sound

.reduceair:
		subq.w	#1,(pl_air).w	; subtract 1 from air remaining
		bcc.w	.gotomakenum	; if air is above 0, branch

		; Sonic drowns here
		bsr.w	plairset
		move.b	#$81,(playerflag).w ; lock controls and disable object interaction
		move.w	#sfx_Drown,d0
		jsr	(soundset).l	; play drowning sound
		move.b	#$A,objoff_34(a0)
		move.w	#1,objoff_36(a0)
		move.w	#$78,objoff_2C(a0)
		move.l	a0,-(sp)
		lea	(v_player).w,a0
		bsr.w	jumpcolsub
		move.b	#id_Drown,mstno(a0)	; use Sonic's drowning animation
		bset	#1,cddat(a0)
		bset	#7,sproffset(a0)
		move.w	#0,yspeed(a0)
		move.w	#0,xspeed(a0)
		move.w	#0,mspeed(a0)
		move.b	#1,(scroll_start).w
	if FixBugs
		; Correct Drowning Bugs
		; https://info.sonicretro.org/SCHG_How-to:Correct_Drowning_Bugs_in_Sonic_1
		move.b	#$A,r_no0(a0)	; Force the character to drown
		move.b	#0,(pltime_f).w	; Stop the timer immediately 
	endif
		movea.l	(sp)+,a0
		rts
; ===========================================================================

.loc_13F86:
		subq.w	#1,objoff_2C(a0)
	if FixBugs
		; Correct Drowning Bugs
		; https://info.sonicretro.org/SCHG_How-to:Correct_Drowning_Bugs_in_Sonic_1
		bne.s	.nochange
	else
		bne.s	.loc_13F94
	endif
	if CB_DebugRevive
		move.w	(v_player+yposi).w,(v_player+yposi_m).w
	endif
		move.b	#6,(v_player+r_no0).w
		rts
; ===========================================================================

.loc_13F94:
		move.l	a0,-(sp)
		lea	(v_player).w,a0
		jsr	(speedset2).l
		addi.w	#$10,yspeed(a0)
		movea.l	(sp)+,a0
		bra.s	.nochange
; ===========================================================================

.gotomakenum:
		bra.s	.makenum
; ===========================================================================

.nochange:
		tst.w	objoff_36(a0)
		beq.w	.nocountdown
		subq.w	#1,objoff_3A(a0)
		bpl.w	.nocountdown

.makenum:
		jsr	(random).l
		andi.w	#$F,d0
		move.w	d0,objoff_3A(a0)
		jsr	(actwkchk).l
		bne.w	.nocountdown
		_move.b	#plawa_act,actno(a1) ; load object
		move.w	(v_player+xposi).w,xposi(a1) ; match X position to Sonic
		moveq	#6,d0
		btst	#0,(v_player+cddat).w
		beq.s	.noflip
		neg.w	d0
		move.b	#$40,direc(a1)

.noflip:
		add.w	d0,xposi(a1)
		move.w	(v_player+yposi).w,yposi(a1)
		move.b	#6,userflag(a1)
		tst.w	objoff_2C(a0)
		beq.w	.loc_1403E
		andi.w	#7,objoff_3A(a0)
		addi.w	#0,objoff_3A(a0)
		move.w	(v_player+yposi).w,d0
		subi.w	#$C,d0
		move.w	d0,yposi(a1)
		jsr	(random).l
		move.b	d0,direc(a1)
		move.w	(gametimer).w,d0
		andi.b	#3,d0
		bne.s	.loc_14082
		move.b	#$E,userflag(a1)
		bra.s	.loc_14082
; ===========================================================================

.loc_1403E:
		btst	#7,objoff_36(a0)
		beq.s	.loc_14082
		move.w	(pl_air).w,d2
		lsr.w	#1,d2
		jsr	(random).l
		andi.w	#3,d0
		bne.s	.loc_1406A
		bset	#6,objoff_36(a0)
		bne.s	.loc_14082
		move.b	d2,userflag(a1)
		move.w	#$1C,drown_time(a1)

.loc_1406A:
		tst.b	objoff_34(a0)
		bne.s	.loc_14082
		bset	#6,objoff_36(a0)
		bne.s	.loc_14082
		move.b	d2,userflag(a1)
		move.w	#$1C,drown_time(a1)

.loc_14082:
		subq.b	#1,objoff_34(a0)
		bpl.s	.nocountdown
		clr.w	objoff_36(a0)

.nocountdown:
	if CB_DrownSprite
		; Code Book: PLAYSUB.ASM:329-338. Below 30 s of air (that is, from the
		; first second underwater), the master sits on Sonic and displays its
		; own mapping, plawapat "S01": Sonic holding his breath.
		cmpi.w	#30,(pl_air).w
		bhs.s	.nodisplay
		cmpi.b	#6,(v_player+r_no0).w ; not once he is dying
		bhs.s	.nodisplay
		move.w	(v_player+xposi).w,xposi(a0)
		move.w	(v_player+yposi).w,yposi(a0)
		jmp	(actionsub).l

.nodisplay:
	endif
		rts

; ---- end _incObj/0A Drowning Countdown.asm


; ---------------------------------------------------------------------------
; Subroutine to play music for LZ/SBZ3 after a countdown
; ---------------------------------------------------------------------------

; ||||||||||||||| S U B R O U T I N E |||||||||||||||||||||||||||||||||||||||


plairset:	; disasm: ResumeMusic
		cmpi.w	#12,(pl_air).w	; more than 12 seconds of air left?
		bhi.s	.over12		; if yes, branch
		move.w	#bgm_LZ,d0	; play LZ music
		cmpi.w	#(id_LZ<<8)+3,(stageno).w ; check if level is 0103 (SBZ3)
		bne.s	.notsbz
		move.w	#bgm_SBZ,d0	; play SBZ music

.notsbz:
	if Revision<>0
		tst.b	(plpower_m).w ; is Sonic invincible?
		beq.s	.notinvinc ; if not, branch
		move.w	#bgm_Invincible,d0
.notinvinc:
		tst.b	(bossstart).w ; is Sonic at a boss?
		beq.s	.playselected ; if not, branch
		move.w	#bgm_Boss,d0
.playselected:
	endif

		jsr	(bgmset).l

.over12:
		move.w	#30,(pl_air).w	; reset air to 30 seconds
		clr.b	(v_sonicbubbles+objoff_32).w
		rts
; End of function ResumeMusic

; ===========================================================================

		include	"_anim/Drowning Countdown.asm"
Map_Drown:	include	"_maps/Drowning Countdown.asm"

; ---- begin _incObj/38 Shield and Invincibility.asm
; ---------------------------------------------------------------------------
; Object 38 - shield and invincibility stars
; ---------------------------------------------------------------------------

baria:	; disasm: ShieldItem
		moveq	#0,d0
		move.b	r_no0(a0),d0
		move.w	Shi_Index(pc,d0.w),d1
		jmp	Shi_Index(pc,d1.w)
; ===========================================================================
Shi_Index:	dc.w Shi_Main-Shi_Index
		dc.w Shi_Shield-Shi_Index
		dc.w Shi_Stars-Shi_Index
; ===========================================================================

Shi_Main:	; Routine 0
		addq.b	#2,r_no0(a0)
		move.l	#Map_Shield,patbase(a0)
		move.b	#4,actflg(a0)
		move.b	#1,sprpri(a0)
		move.b	#$10,sprhsize(a0)
		tst.b	mstno(a0)	; is object a shield?
		bne.s	.stars		; if not, branch
		move.w	#make_art_tile(ArtTile_Shield,0,0),sproffset(a0)	; shield specific code
		rts
; ===========================================================================

.stars:
		addq.b	#2,r_no0(a0) ; goto Shi_Stars next
		move.w	#make_art_tile(ArtTile_Invincibility,0,0),sproffset(a0)
		rts
; ===========================================================================

Shi_Shield:	; Routine 2
		tst.b	(plpower_m).w	; does Sonic have invincibility?
		bne.s	.remove		; if yes, branch
		tst.b	(plpower_b).w	; does Sonic have shield?
		beq.s	.delete		; if not, branch
		move.w	(v_player+xposi).w,xposi(a0)
		move.w	(v_player+yposi).w,yposi(a0)
		move.b	(v_player+cddat).w,cddat(a0)
		lea	(Ani_Shield).l,a1
		jsr	(patchg).l
		jmp	(actionsub).l

.remove:
		rts

.delete:
		jmp	(frameout).l
; ===========================================================================

Shi_Stars:	; Routine 4
		tst.b	(plpower_m).w	; does Sonic have invincibility?
		beq.s	Shi_Start_Delete		; if not, branch
		move.w	(plposiwkadr).w,d0 ; get index value for tracking data
		move.b	mstno(a0),d1
		subq.b	#1,d1
	if CB_ShortStars=0
		bra.s	.trail
	endif
; ===========================================================================

.trail_unused:	;	unused older trailing code that makes a much shorter trail
		lsl.b	#4,d1		; multiply animation number by 16
		addq.b	#4,d1
		sub.b	d1,d0
		move.b	objoff_30(a0),d1
		sub.b	d1,d0		; use earlier tracking data to create trail
		addq.b	#4,d1
		andi.b	#$F,d1
		move.b	d1,objoff_30(a0)
		bra.s	.b
; ===========================================================================

.trail:
		lsl.b	#3,d1		; multiply animation number by 8
		move.b	d1,d2
		add.b	d1,d1
		add.b	d2,d1		; multiply by 3
		addq.b	#4,d1
		sub.b	d1,d0
		move.b	objoff_30(a0),d1
		sub.b	d1,d0		; use earlier tracking data to create trail
		addq.b	#4,d1
		cmpi.b	#$18,d1
		blo.s	.a
		moveq	#0,d1

.a:
		move.b	d1,objoff_30(a0)

.b:
		lea	(playposiwk).w,a1
		lea	(a1,d0.w),a1
		move.w	(a1)+,xposi(a0)
		move.w	(a1)+,yposi(a0)
		move.b	(v_player+cddat).w,cddat(a0)
		lea	(Ani_Shield).l,a1
		jsr	(patchg).l
		jmp	(actionsub).l
; ===========================================================================

Shi_Start_Delete:	
		jmp	(frameout).l

; ---- end _incObj/38 Shield and Invincibility.asm
; ---- begin _incObj/4A Special Stage Entry (Unused).asm
; ---------------------------------------------------------------------------
; Object 4A - special stage entry from beta
; ---------------------------------------------------------------------------

backto:	; disasm: VanishSonic
		moveq	#0,d0
		move.b	r_no0(a0),d0
		move.w	Van_Index(pc,d0.w),d1
		jmp	Van_Index(pc,d1.w)
; ===========================================================================
Van_Index:	dc.w Van_Main-Van_Index
		dc.w Van_RmvSonic-Van_Index
		dc.w Van_LoadSonic-Van_Index

van_time = objoff_30		; time for Sonic to disappear
; ===========================================================================

Van_Main:	; Routine 0
		tst.l	(divdevwk).w ; are pattern load cues empty?
		beq.s	.isempty	; if yes, branch
		rts

.isempty:
		addq.b	#2,r_no0(a0)
		move.l	#Map_Vanish,patbase(a0)
		move.b	#4,actflg(a0)
		move.b	#1,sprpri(a0)
		move.b	#$38,sprhsize(a0)
		move.w	#make_art_tile(ArtTile_Warp,0,0),sproffset(a0)
		move.w	#120,van_time(a0) ; set time for Sonic's disappearance to 2 seconds

Van_RmvSonic:	; Routine 2
		move.w	(v_player+xposi).w,xposi(a0)
		move.w	(v_player+yposi).w,yposi(a0)
		move.b	(v_player+cddat).w,cddat(a0)
		lea	(Ani_Vanish).l,a1
		jsr	(patchg).l
		cmpi.b	#2,patno(a0)
		bne.s	.display
		tst.b	(v_player).w
		beq.s	.display
		move.b	#0,(v_player).w	; remove Sonic
		move.w	#sfx_SSGoal,d0
		jsr	(soundset).l	; play Special Stage "GOAL" sound

.display:
		jmp	(actionsub).l
; ===========================================================================

Van_LoadSonic:	; Routine 4
		subq.w	#1,van_time(a0)	; subtract 1 from time
		bne.s	.wait		; if time remains, branch
		move.b	#play00_act,(v_player).w ; load Sonic object
		jmp	(frameout).l

.wait:
		rts

; ---- end _incObj/4A Special Stage Entry (Unused).asm
; ---- begin _incObj/08 Water Splash.asm
; ---------------------------------------------------------------------------
; Object 08 - water splash (LZ)
; ---------------------------------------------------------------------------

mizuhane:	; disasm: Splash
		moveq	#0,d0
		move.b	r_no0(a0),d0
		move.w	Spla_Index(pc,d0.w),d1
		jmp	Spla_Index(pc,d1.w)
; ===========================================================================
Spla_Index:	dc.w Spla_Main-Spla_Index
		dc.w Spla_Display-Spla_Index
		dc.w Spla_Delete-Spla_Index
; ===========================================================================

Spla_Main:	; Routine 0
		addq.b	#2,r_no0(a0)
		move.l	#Map_Splash,patbase(a0)
		ori.b	#4,actflg(a0)
		move.b	#1,sprpri(a0)
		move.b	#$10,sprhsize(a0)
		move.w	#make_art_tile(ArtTile_LZ_Splash,2,0),sproffset(a0)
		move.w	(v_player+xposi).w,xposi(a0) ; copy x-position from Sonic

Spla_Display:	; Routine 2
		move.w	(waterposi).w,yposi(a0) ; copy y-position from water height
		lea	(Ani_Splash).l,a1
		jsr	(patchg).l
		jmp	(actionsub).l
; ===========================================================================

Spla_Delete:	; Routine 4
		jmp	(frameout).l	; delete when animation is complete

; ---- end _incObj/08 Water Splash.asm
		include	"_anim/Shield and Invincibility.asm"
Map_Shield:	include	"_maps/Shield and Invincibility.asm"
		include	"_anim/Special Stage Entry (Unused).asm"
Map_Vanish:	include	"_maps/Special Stage Entry (Unused).asm"
		include	"_anim/Water Splash.asm"
Map_Splash:	include	"_maps/Water Splash.asm"
