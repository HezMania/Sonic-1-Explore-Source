; ===========================================================================
; PLAYER.ASM
; Original file date 1991-05-01, ROM range 0132AC-01436B (REV01)
; Layout per The Sonic Code Book, Appendix A (Module Map).
; ===========================================================================
; ---------------------------------------------------------------------------
; Translated developer comments from the original PLAYER.ASM
; (The Sonic Code Book, Appendices N/O). Line numbers are the original file's.
; Comments tied to a known label are placed inline above that label instead.
; ---------------------------------------------------------------------------
; [PLAYER.ASM:1025] ジャンプ時の回転アタックチェック
;     "Spin-attack check during a jump"
;     (annotates: rollatackchk, dead (§0 #11))
; [PLAYER.ASM:1491] プレイヤー方向スプライトのデータセット
;     "Player-direction sprite data set"
;     (annotates: dirsprset, dead (§0 #12))
; [PLAYER.ASM:1679 / 1681] コリジョンチェンジ / *コリジョンテーブル
;     "Collision change” / “Collision table"
;     (annotates: commented-out vs hs hs2 table: normal 18,09,10, walk 18,09,18, ball 14,07,10)
; [PLAYER.ASM:1817] プレイヤーパターンチェンジ
;     "Player pattern change"
;     (annotates: playpatchg → Sonic_Animate)
; [PLAYER.ASM:1833] 走りパターン 高速走りパターン 回転パターン
;     "running / fast-running / rolling pattern” (bmi playrunchg)"
; [PLAYER.ASM:1834-1835, 1883-1884, 1955-1956, 1974-1975 (+ dead 2223-2224, 2231-2232, 2242-2243)] 現在のプレイヤーの方向は？ / * （右向きか左向きか）
;     "Which way is the player facing now? (right or left)"
; [PLAYER.ASM:1899] 0 = 0ﾟ 2 = 45ﾟ 4 = 90ﾟ 6 = 135ﾟ
;     "angle index → degrees (half-width ﾟ used as °)"
; [PLAYER.ASM:1900-1907] 走りパターン UDLR 0ﾟ 06-11 ０ … *高速走りパターン UDLR 0ﾟ 30-33 １ …
;     "Running pattern [anim 0]: 0° 06-11, 45° 12-17, 90° 18-23, 135° 24-29. Fast-running pattern [anim 1]: 0° 30-33, 45° 34-37, 90° 38-41, 135° 42-45.” UDLR = the four rotations."
; [PLAYER.ASM:1912 / 1915] 高速走りパターン / *走りパターン
;     "fast-running pattern” / “running pattern"
; [PLAYER.ASM:1937-1938] 回転パターン LR 46 47 48 49 50 ２ / *LR 46 47 50 48 49 50 ３
;     "Rolling pattern [2]; [3]"
; [PLAYER.ASM:1943 / 1946] 高速回転パターン / *回転パターン
;     "fast-rolling pattern” / “rolling pattern"
; [PLAYER.ASM:1962] 押し歩きパターン LR 69 70 71 72 ４
;     "Pushing-walk pattern [4]"
; [PLAYER.ASM:2218] パターンチェンジ
;     "Pattern change"
;     (annotates: old playpatchg, dead (comment \ 2178-2440))
; [PLAYER.ASM:2221 (dead), 2238 (dead twice)] 今はボールの状態？
;     "Is it in ball state now?"
; [PLAYER.ASM:2373-2397 (dead)] plchg02: ;nomal 0ﾟ … plchg09: ;fast 135ﾟ
;     "old per-angle normal/fast table labels"



; ===========================================================================

; ---- begin _incObj/01 Sonic.asm
; ---------------------------------------------------------------------------
; Object 01 - Sonic
; ---------------------------------------------------------------------------

	if CB_EarlyMotion
; PLAYER:14-20. Keep shoes and water as separate modes. Re-apply the
; chosen land values after shoes wear off and when leaving the water.
CBMotion_Land:
		move.w	#pladdspd,(pladdspdwk).w
		btst	#bitB,(cbStartKeys).w
		beq.s	.normal
		move.w	#$800,(plmaxspdwk).w
		move.w	#$40,(plretspdwk).w
		rts
.normal:
		move.w	#plmaxspd,(plmaxspdwk).w
		move.w	#plretspd,(plretspdwk).w
		rts
	endif

; Obj01:
play00:	; disasm: SonicPlayer
		tst.w	(editmode).w	; is debug mode being used?
		beq.s	Sonic_Normal	; if not, branch
		jmp	(edit).l
; ===========================================================================

; Obj01_Normal:
Sonic_Normal:
		moveq	#0,d0
		move.b	r_no0(a0),d0
		move.w	play00_move_tbl(pc,d0.w),d1
		jmp	play00_move_tbl(pc,d1.w)
; ===========================================================================
; Obj01_Index:
play00_move_tbl:	dc.w play00init-play00_move_tbl	; disasm: Sonic_Index
		dc.w play00move-play00_move_tbl
		dc.w play00damage-play00_move_tbl
		dc.w play00die-play00_move_tbl
		dc.w play00erase-play00_move_tbl
	if FixBugs
		; Fix drowning bugs
		; https://info.sonicretro.org/SCHG_How-to:Correct_Drowning_Bugs_in_Sonic_1
		dc.w Sonic_Drowned-play00_move_tbl
	endif
; ===========================================================================

; Obj01_Main:
play00init:	; Routine 0 [disasm: Sonic_Main]
		addq.b	#2,r_no0(a0)
		move.b	#$13,sprvs(a0)
		move.b	#9,sprhs(a0)
		move.l	#playpat,patbase(a0)
		move.w	#make_art_tile(ArtTile_Sonic,0,0),sproffset(a0)
		move.b	#2,sprpri(a0)
		move.b	#$18,sprhsize(a0)
		move.b	#4,actflg(a0)
	if CB_EarlyMotion
		bsr.w	CBMotion_Land
	else
		move.w	#plmaxspd,(plmaxspdwk).w ; Sonic's top speed
		move.w	#pladdspd,(pladdspdwk).w ; Sonic's acceleration
		move.w	#plretspd,(plretspdwk).w ; Sonic's deceleration
	endif

; Obj01_Control:
play00move:	; Routine 2 [disasm: Sonic_Control]
		tst.w	(debugflag).w	; is debug cheat enabled?
		beq.s	.nodebug	; if not, branch
		btst	#bitB,(v_jpadpress1).w ; is button B pressed?
		beq.s	.nodebug	; if not, branch
		move.w	#1,(editmode).w ; change Sonic into a ring/item
		clr.b	(plautoflag).w
		rts
; ===========================================================================

.nodebug:
		tst.b	(plautoflag).w	; are controls locked?
		bne.s	.ignorecontrols	; if yes, branch
		move.w	(swdata1).w,(swdata).w ; enable joypad control

.ignorecontrols:
	if CB_VictoryJump
		cmpi.b	#stclear_act,(actwk17).w
		bne.s	.noCard
		; Replace forced Right with only the real ABC held/edge bits.
		move.w	(swdata1).w,d0
		andi.w	#(btnABC<<8)+btnABC,d0
		move.w	d0,(swdata).w
.noCard:
	endif
		btst	#0,(playerflag).w ; are controls locked?
		bne.s	.ignoremodes	; if yes, branch
		moveq	#0,d0
		move.b	cddat(a0),d0
		andi.w	#6,d0
		move.w	play00move_tbl(pc,d0.w),d1
		jsr	play00move_tbl(pc,d1.w)

.ignoremodes:
		bsr.s	playpowercnt
		bsr.w	playposiwkset
		bsr.w	plwaterchk
		move.b	(dirstk).w,footdir(a0)
		move.b	(v_anglebuffer2).w,angleleft(a0)
		tst.b	(watercoliflag).w
		beq.s	.nowindtunnel
		tst.b	mstno(a0)
		bne.s	.nowindtunnel
		move.b	obPrevAni(a0),mstno(a0)

.nowindtunnel:
		bsr.w	patchgmain
		tst.b	(playerflag).w
		bmi.s	.ignoreobjcoll
		jsr	(pcol).l

.ignoreobjcoll:
		bsr.w	loopchk
		bsr.w	playwrt
		rts
; ===========================================================================
; Obj01_Modes:
play00move_tbl:	dc.w play00walk-play00move_tbl	; disasm: Sonic_Modes
		dc.w play00jump-play00move_tbl
		dc.w ball00walk-play00move_tbl
		dc.w ball00jump-play00move_tbl
; ---------------------------------------------------------------------------
; Music to play after invincibility wears off
; ---------------------------------------------------------------------------
soundtbl:	; disasm: MusicList2
		dc.b bgm_GHZ
		dc.b bgm_LZ
		dc.b bgm_MZ
		dc.b bgm_SLZ
		dc.b bgm_SYZ
		dc.b bgm_SBZ
		zonewarning soundtbl,1
		; The ending doesn't get an entry
		even

; ---------------------------------------------------------------------------
; Subroutine to display Sonic and set music
; ---------------------------------------------------------------------------

playpowercnt:	; disasm: Sonic_Display
		move.w	nocolitimer(a0),d0
		beq.s	.display
		subq.w	#1,nocolitimer(a0)
		lsr.w	#3,d0
		bcc.s	.chkinvincible

.display:
		jsr	(actionsub).l

.chkinvincible:
.plcnt_muteki:				; original name (disasm: Sonic_Display+$14)
		tst.b	(plpower_m).w	; does Sonic have invincibility?
		beq.s	.chkshoes	; if not, branch
		tst.w	mutekitimer(a0)	; check time remaining for invinciblity
		beq.s	.chkshoes	; if no time remains, branch
	if CB_InvincibilityTest
		tst.w	(debugflag).w
		beq.s	.countStars
		btst	#bitA,(swdata2).w
		bne.s	.chkshoes	; PLAYER:141, skip the invincibility countdown
.countStars:
	endif
		subq.w	#1,mutekitimer(a0)	; subtract 1 from time
		bne.s	.chkshoes
		tst.b	(bossstart).w
		bne.s	.removeinvincible
		cmpi.w	#$C,(pl_air).w
		blo.s	.removeinvincible
		moveq	#0,d0
		move.b	(stageno).w,d0
		cmpi.w	#(id_LZ<<8)+3,(stageno).w ; check if level is SBZ3
		bne.s	.music
		moveq	#5,d0		; play SBZ music

.music:
		lea	(soundtbl).l,a1
		move.b	(a1,d0.w),d0
		jsr	(bgmset).l	; play normal music

.removeinvincible:
		move.b	#0,(plpower_m).w ; cancel invincibility

.chkshoes:
.plcnt_speedup:				; original name (disasm: Sonic_Display+$5A)
		tst.b	(plpower_s).w	; does Sonic have speed shoes?
		beq.s	.exit		; if not, branch
		tst.w	speeduptimer(a0)	; check time remaining
		beq.s	.exit
		subq.w	#1,speeduptimer(a0)	; subtract 1 from time
		bne.s	.exit
	if CB_EarlyMotion
		bsr.w	CBMotion_Land
	else
		move.w	#plmaxspd,(plmaxspdwk).w ; restore Sonic's speed
		move.w	#pladdspd,(pladdspdwk).w ; restore Sonic's acceleration
		move.w	#plretspd,(plretspdwk).w ; restore Sonic's deceleration
	endif
		move.b	#0,(plpower_s).w	; cancel speed shoes
		move.w	#bgm_Slowdown,d0
		jmp	(bgmset).l	; run music at normal speed

.exit:
		rts

; ---------------------------------------------------------------------------
; Subroutine to record Sonic's previous positions for invincibility stars
; ---------------------------------------------------------------------------

; ||||||||||||||| S U B R O U T I N E |||||||||||||||||||||||||||||||||||||||

; Sonic_RecordPos:
playposiwkset:	; disasm: Sonic_RecordPosition
		move.w	(plposiwkadr).w,d0
		lea	(playposiwk).w,a1
		lea	(a1,d0.w),a1
		move.w	xposi(a0),(a1)+
		move.w	yposi(a0),(a1)+
		addq.b	#4,(v_trackbyte).w
		rts
; End of function Sonic_RecordPosition

; ---------------------------------------------------------------------------
; Subroutine for Sonic when he's underwater
; ---------------------------------------------------------------------------

; ||||||||||||||| S U B R O U T I N E |||||||||||||||||||||||||||||||||||||||


plwaterchk:	; disasm: Sonic_Water
		cmpi.b	#id_LZ,(stageno).w	; is level LZ?
		beq.s	.islabyrinth	; if yes, branch

.exit:
		rts
; ===========================================================================

; Obj01_InWater:
.islabyrinth:
		move.w	(waterposi).w,d0
		cmp.w	yposi(a0),d0	; is Sonic above the water?
		bge.s	.abovewater	; if yes, branch
		bset	#6,cddat(a0)
		bne.s	.exit
		bsr.w	plairset
		move.b	#plawa_act,(v_sonicbubbles).w ; load bubbles object from Sonic's mouth
		move.b	#$81,(v_sonicbubbles+userflag).w
		move.w	#$300,(plmaxspdwk).w ; change Sonic's top speed
		move.w	#6,(pladdspdwk).w ; change Sonic's acceleration
		move.w	#$40,(plretspdwk).w ; change Sonic's deceleration
		asr.w	xspeed(a0)
		asr.w	yspeed(a0)
		asr.w	yspeed(a0)	; slow Sonic
		beq.s	.exit		; branch if Sonic stops moving
		move.b	#mizuhane_act,(v_splash).w ; load splash object
		move.w	#sfx_Splash,d0
		jmp	(soundset).l	 ; play splash sound
; ===========================================================================

; Obj01_OutWater:
.abovewater:
		bclr	#6,cddat(a0)
		beq.s	.exit
		bsr.w	plairset
	if CB_EarlyMotion
		bsr.w	CBMotion_Land
	else
		move.w	#plmaxspd,(plmaxspdwk).w ; restore Sonic's speed
		move.w	#pladdspd,(pladdspdwk).w ; restore Sonic's acceleration
		move.w	#plretspd,(plretspdwk).w ; restore Sonic's deceleration
	endif
		asl.w	yspeed(a0)
		beq.w	.exit
		move.b	#mizuhane_act,(v_splash).w ; load splash object
		cmpi.w	#-$1000,yspeed(a0)
		bgt.s	.belowmaxspeed
		move.w	#-$1000,yspeed(a0) ; set maximum speed on leaving water

.belowmaxspeed:
		move.w	#sfx_Splash,d0
		jmp	(soundset).l	 ; play splash sound
; End of function Sonic_Water

; ===========================================================================
; ---------------------------------------------------------------------------
; Modes for controlling Sonic
; ---------------------------------------------------------------------------

; Obj01_MdNormal:
; [PLAYER.ASM:226] プレイヤーの歩き
;     "Player walking"
;     (annotates: play00walk → Sonic_MdNormal)
play00walk:	; disasm: Sonic_MdNormal
		bsr.w	jumpchk
		bsr.w	keispd
		bsr.w	levermove
		bsr.w	ballchk
		bsr.w	limitchk
		jsr	(speedset2).l
	if CB_HeadBump
		bsr.w	hedcolchk	; Code Book: restored call (PLAYER.ASM:233, "*	bsr.w	hedcolchk")
	endif
		bsr.w	fcol
		bsr.w	fallchk
		rts
; ===========================================================================

; Obj01_MdJump:
; [PLAYER.ASM:240] プレイヤーのジャンプ
;     "Player jumping"
;     (annotates: play00jump → Sonic_MdJump)
play00jump:	; disasm: Sonic_MdJump
		bsr.w	jumpchk2
		bsr.w	jumpmove
		bsr.w	limitchk
		jsr	(ObjectFall).l
		btst	#6,cddat(a0)
		beq.s	.notunderwater
		subi.w	#$28,yspeed(a0)

.notunderwater:
		bsr.w	direcchg
		bsr.w	jumpcolchk
	if CB_ApexCurl
		bsr.w	rollatackchk	; Code Book: restored call (PLAYER.ASM:252, "*	bsr.w	rollatackchk")
	endif
		rts
; ===========================================================================

; Obj01_MdRoll:
; [PLAYER.ASM:256] ボールのプレイヤーの歩き
;     "Ball-form player walking"
;     (annotates: ball00walk → Sonic_MdRoll)
ball00walk:	; disasm: Sonic_MdRoll
	if CB_RollCancel
		btst	#bitDn,(v_jpadpress2).w
		beq.s	.keepRolling
		moveq	#0,d0
		move.b	direc(a0),d0
		addi.b	#$80,d0
		bsr.w	dircol2
		cmpi.w	#10,d1		; five pixels of growth and a five-pixel lift
		blt.s	.keepRolling
		st	objoff_39(a0)	; wait for Down to be released before rolling again
		bclr	#cd_ball,cddat(a0)
		move.b	#19,sprvs(a0)
		move.b	#9,sprhs(a0)
		move.b	#id_Walk,mstno(a0)
		subq.w	#5,yposi(a0)
		rts
.keepRolling:
	endif
		bsr.w	jumpchk
		bsr.w	keispd2
		bsr.w	balllmove
		bsr.w	limitchk
		jsr	(speedset2).l
		bsr.w	fcol
		bsr.w	fallchk
		rts
; ===========================================================================

; Obj01_MdJump2:
; [PLAYER.ASM:268] ボールのプレイヤーのジャンプ
;     "Ball-form player jumping"
;     (annotates: ball00jump → Sonic_MdJump2)
ball00jump:	; disasm: Sonic_MdJump2
		bsr.w	jumpchk2
		bsr.w	jumpmove
		bsr.w	limitchk
		jsr	(ObjectFall).l
		btst	#6,cddat(a0)
		beq.s	.notunderwater
		subi.w	#$28,yspeed(a0)

.notunderwater:
		bsr.w	direcchg
		bsr.w	jumpcolchk
		rts

; ---------------------------------------------------------------------------
; Subroutine to make Sonic walk/run
; ---------------------------------------------------------------------------

; ||||||||||||||| S U B R O U T I N E |||||||||||||||||||||||||||||||||||||||

; [PLAYER.ASM:283] プレイヤーが歩き状態のレバーのチェック
;     "Lever (D-pad) check while the player is walking"
;     (annotates: levermove → Sonic_Move)
levermove:	; disasm: Sonic_Move
		move.w	(plmaxspdwk).w,d6
		move.w	(pladdspdwk).w,d5
		move.w	(plretspdwk).w,d4
		tst.b	(mizuflag).w
		bne.w	loc_12FEE
		tst.w	falltimer(a0)	; is Sonic's D-Pad input temporarily locked?
		bne.w	Sonic_ResetScr	; if yes, ignore D-Pad input
		btst	#bitL,(swdata).w ; is left being pressed?
		beq.s	.notleft	; if not, branch
		bsr.w	plwalk_l

.notleft:
		btst	#bitR,(swdata).w ; is right being pressed?
		beq.s	.notright	; if not, branch
		bsr.w	plwalk_r

.notright:
		move.b	direc(a0),d0
		addi.b	#$20,d0
		andi.b	#$C0,d0		; is Sonic on a slope?
		bne.w	Sonic_ResetScr	; if yes, branch
		tst.w	mspeed(a0)	; is Sonic moving?
		bne.w	Sonic_ResetScr	; if yes, branch
		bclr	#5,cddat(a0)
		move.b	#id_Wait,mstno(a0) ; use "standing" animation
		btst	#3,cddat(a0)
		beq.s	Sonic_Balance
		moveq	#0,d0
		move.b	rideactwkno(a0),d0
		lsl.w	#object_size_bits,d0
		lea	(playerwk).w,a1
		lea	(a1,d0.w),a1
		tst.b	cddat(a1)
		bmi.s	Sonic_LookUp
		moveq	#0,d1
		move.b	sprhsize(a1),d1
		move.w	d1,d2
		add.w	d2,d2
		subq.w	#4,d2
		add.w	xposi(a0),d1
		sub.w	xposi(a1),d1
		cmpi.w	#4,d1
		blt.s	loc_12F6A
		cmp.w	d2,d1
		bge.s	loc_12F5A
		bra.s	Sonic_LookUp
; ===========================================================================

Sonic_Balance:
		jsr	(emycol_d).l
		cmpi.w	#$C,d1
		blt.s	Sonic_LookUp
		cmpi.b	#3,footdir(a0)
		bne.s	loc_12F62

loc_12F5A:
		bclr	#0,cddat(a0)
		bra.s	loc_12F70
; ===========================================================================

loc_12F62:
		cmpi.b	#3,angleleft(a0)
		bne.s	Sonic_LookUp

loc_12F6A:
		bset	#0,cddat(a0)

loc_12F70:
		move.b	#id_Balance,mstno(a0) ; use "balancing" animation
		bra.s	Sonic_ResetScr
; ===========================================================================

Sonic_LookUp:
		btst	#bitUp,(swdata).w ; is up being pressed?
		beq.s	Sonic_Duck	; if not, branch
		move.b	#id_LookUp,mstno(a0) ; use "looking up" animation
		cmpi.w	#$C8,(scra_vline).w
		beq.s	loc_12FC2
		addq.w	#2,(scra_vline).w
		bra.s	loc_12FC2
; ===========================================================================

Sonic_Duck:
		btst	#bitDn,(swdata).w ; is down being pressed?
		beq.s	Sonic_ResetScr	; if not, branch
		move.b	#id_Duck,mstno(a0) ; use "ducking" animation
		cmpi.w	#8,(scra_vline).w
		beq.s	loc_12FC2
		subq.w	#2,(scra_vline).w
		bra.s	loc_12FC2
; ===========================================================================

; Obj01_ResetScr
Sonic_ResetScr:
		cmpi.w	#$60,(scra_vline).w ; is screen in its default position?
		beq.s	loc_12FC2	; if yes, branch
		bcc.s	loc_12FBE
		addq.w	#4,(scra_vline).w ; move screen back to default

loc_12FBE:
		subq.w	#2,(scra_vline).w ; move screen back to default

loc_12FC2:
		move.b	(swdata).w,d0
		andi.b	#btnL+btnR,d0	; is left/right pressed?
		bne.s	loc_12FEE	; if yes, branch
		move.w	mspeed(a0),d0
		beq.s	loc_12FEE
		bmi.s	loc_12FE2
		sub.w	d5,d0
		bcc.s	loc_12FDC
		move.w	#0,d0

loc_12FDC:
		move.w	d0,mspeed(a0)
		bra.s	loc_12FEE
; ===========================================================================

loc_12FE2:
		add.w	d5,d0
		bcc.s	loc_12FEA
		move.w	#0,d0

loc_12FEA:
		move.w	d0,mspeed(a0)

loc_12FEE:
		move.b	direc(a0),d0
		jsr	(sinset).l
		muls.w	mspeed(a0),d1
		asr.l	#8,d1
		move.w	d1,xspeed(a0)
		muls.w	mspeed(a0),d0
		asr.l	#8,d0
		move.w	d0,yspeed(a0)

lmovecol:	; disasm: loc_1300C
		move.b	direc(a0),d0
		addi.b	#$40,d0
		bmi.s	lmovecole
		move.b	#$40,d1
		tst.w	mspeed(a0)
		beq.s	lmovecole
		bmi.s	lmovecol1
		neg.w	d1

lmovecol1:	; disasm: loc_13024
		move.b	direc(a0),d0
		add.b	d1,d0
		move.w	d0,-(sp)
		bsr.w	dircol
		move.w	(sp)+,d0
		tst.w	d1
		bpl.s	lmovecole
		asl.w	#8,d1
		addi.b	#$20,d0
		andi.b	#$C0,d0
		beq.s	loc_13078
		cmpi.b	#$40,d0
		beq.s	loc_13066
		cmpi.b	#$80,d0
		beq.s	loc_13060
		add.w	d1,xspeed(a0)
		bset	#5,cddat(a0)
		move.w	#0,mspeed(a0)
		rts
; ===========================================================================

loc_13060:
		sub.w	d1,yspeed(a0)
		rts
; ===========================================================================

loc_13066:
		sub.w	d1,xspeed(a0)
		bset	#5,cddat(a0)
		move.w	#0,mspeed(a0)
		rts
; ===========================================================================

loc_13078:
		add.w	d1,yspeed(a0)

lmovecole:	; disasm: locret_1307C
		rts
; End of function Sonic_Move

; ||||||||||||||| S U B R O U T I N E |||||||||||||||||||||||||||||||||||||||

plwalk_l:	; disasm: Sonic_MoveLeft
		move.w	mspeed(a0),d0
		beq.s	loc_13086
		bpl.s	loc_130B2

loc_13086:
		bset	#0,cddat(a0)
		bne.s	loc_1309A
		bclr	#5,cddat(a0)
		move.b	#id_Run,obPrevAni(a0) ; restart Sonic's animation

loc_1309A:
		sub.w	d5,d0
		move.w	d6,d1
		neg.w	d1
		cmp.w	d1,d0
		bgt.s	loc_130A6
		move.w	d1,d0

loc_130A6:
		move.w	d0,mspeed(a0)
		move.b	#id_Walk,mstno(a0) ; use walking animation
		rts
; ===========================================================================

loc_130B2:
		sub.w	d4,d0
		bcc.s	loc_130BA
		move.w	#-$80,d0

loc_130BA:
		move.w	d0,mspeed(a0)
		move.b	direc(a0),d0
		addi.b	#$20,d0
		andi.b	#$C0,d0
		bne.s	locret_130E8
		cmpi.w	#$400,d0
		blt.s	locret_130E8
		move.b	#id_Stop,mstno(a0) ; use "stopping" animation
		bclr	#0,cddat(a0)
		move.w	#sfx_Skid,d0
		jsr	(soundset).l	; play stopping sound

locret_130E8:
		rts
; End of function Sonic_MoveLeft


; ||||||||||||||| S U B R O U T I N E |||||||||||||||||||||||||||||||||||||||


plwalk_r:	; disasm: Sonic_MoveRight
		move.w	mspeed(a0),d0
		bmi.s	loc_13118
		bclr	#0,cddat(a0)
		beq.s	loc_13104
		bclr	#5,cddat(a0)
		move.b	#id_Run,obPrevAni(a0) ; restart Sonic's animation

loc_13104:
		add.w	d5,d0
		cmp.w	d6,d0
		blt.s	loc_1310C
		move.w	d6,d0

loc_1310C:
		move.w	d0,mspeed(a0)
		move.b	#id_Walk,mstno(a0) ; use walking animation
		rts
; ===========================================================================

loc_13118:
		add.w	d4,d0
		bcc.s	loc_13120
		move.w	#$80,d0

loc_13120:
		move.w	d0,mspeed(a0)
		move.b	direc(a0),d0
		addi.b	#$20,d0
		andi.b	#$C0,d0
		bne.s	locret_1314E
		cmpi.w	#-$400,d0
		bgt.s	locret_1314E
		move.b	#id_Stop,mstno(a0) ; use "stopping" animation
		bset	#0,cddat(a0)
		move.w	#sfx_Skid,d0
		jsr	(soundset).l	; play stopping sound

locret_1314E:
		rts
; End of function Sonic_MoveRight

; ---------------------------------------------------------------------------
; Subroutine to change Sonic's speed as he rolls
; ---------------------------------------------------------------------------

; ||||||||||||||| S U B R O U T I N E |||||||||||||||||||||||||||||||||||||||


; [PLAYER.ASM:527] ボールが歩き状態のレバーのチェック
;     "Lever check while the ball is in walking state"
;     (annotates: balllmove → Sonic_RollSpeed)
balllmove:	; disasm: Sonic_RollSpeed
		move.w	(plmaxspdwk).w,d6
		asl.w	#1,d6
		move.w	(pladdspdwk).w,d5
		asr.w	#1,d5
		move.w	(plretspdwk).w,d4
		asr.w	#2,d4
		tst.b	(mizuflag).w
		bne.w	loc_131CC
		tst.w	falltimer(a0)	; is Sonic's D-Pad input temporarily locked?
		bne.s	.notright	; if yes, ignore D-Pad input
		btst	#bitL,(swdata).w ; is left being pressed?
		beq.s	.notleft	; if not, branch
		bsr.w	ballwalk_l

.notleft:
		btst	#bitR,(swdata).w ; is right being pressed?
		beq.s	.notright	; if not, branch
		bsr.w	ballwalk_r

.notright:
		move.w	mspeed(a0),d0
		beq.s	loc_131AA
		bmi.s	loc_1319E
		sub.w	d5,d0
		bcc.s	loc_13198
		move.w	#0,d0

loc_13198:
		move.w	d0,mspeed(a0)
		bra.s	loc_131AA
; ===========================================================================

loc_1319E:
		add.w	d5,d0
		bcc.s	loc_131A6
		move.w	#0,d0

loc_131A6:
		move.w	d0,mspeed(a0)

loc_131AA:
		tst.w	mspeed(a0)	; is Sonic moving?
		bne.s	loc_131CC	; if yes, branch
		bclr	#2,cddat(a0)
		move.b	#$13,sprvs(a0)
		move.b	#9,sprhs(a0)
		move.b	#id_Wait,mstno(a0) ; use "standing" animation
		subq.w	#5,yposi(a0)

loc_131CC:
		move.b	direc(a0),d0
		jsr	(sinset).l
		muls.w	mspeed(a0),d0
		asr.l	#8,d0
		move.w	d0,yspeed(a0)
		muls.w	mspeed(a0),d1
		asr.l	#8,d1
		cmpi.w	#$1000,d1
		ble.s	loc_131F0
		move.w	#$1000,d1

loc_131F0:
		cmpi.w	#-$1000,d1
		bge.s	loc_131FA
		move.w	#-$1000,d1

loc_131FA:
		move.w	d1,xspeed(a0)
		bra.w	lmovecol
; End of function Sonic_RollSpeed


; ||||||||||||||| S U B R O U T I N E |||||||||||||||||||||||||||||||||||||||


ballwalk_l:	; disasm: Sonic_RollLeft
		move.w	mspeed(a0),d0
		beq.s	loc_1320A
		bpl.s	loc_13218

loc_1320A:
		bset	#0,cddat(a0)
		move.b	#id_Roll,mstno(a0) ; use "rolling" animation
		rts
; ===========================================================================

loc_13218:
		sub.w	d4,d0
		bcc.s	loc_13220
		move.w	#-$80,d0

loc_13220:
		move.w	d0,mspeed(a0)
		rts
; End of function Sonic_RollLeft


; ||||||||||||||| S U B R O U T I N E |||||||||||||||||||||||||||||||||||||||


ballwalk_r:	; disasm: Sonic_RollRight
		move.w	mspeed(a0),d0
		bmi.s	loc_1323A
		bclr	#0,cddat(a0)
		move.b	#id_Roll,mstno(a0) ; use "rolling" animation
		rts
; ===========================================================================

loc_1323A:
		add.w	d4,d0
		bcc.s	loc_13242
		move.w	#$80,d0

loc_13242:
		move.w	d0,mspeed(a0)
		rts
; End of function Sonic_RollRight

; ---------------------------------------------------------------------------
; Subroutine to change Sonic's direction while jumping
; ---------------------------------------------------------------------------

; ||||||||||||||| S U B R O U T I N E |||||||||||||||||||||||||||||||||||||||

; Sonic_ChgJumpDir
; [PLAYER.ASM:632] プレイヤーがジャンプ状態のレバーのチェック
;     "Lever check while the player is jumping"
;     (annotates: jumpmove → Sonic_JumpDirection)
jumpmove:	; disasm: Sonic_JumpDirection
		move.w	(plmaxspdwk).w,d6
		move.w	(pladdspdwk).w,d5
		asl.w	#1,d5
		btst	#4,cddat(a0)
		bne.s	jumpmove2
		move.w	xspeed(a0),d0
		btst	#bitL,(swdata).w ; is left being pressed?
		beq.s	loc_13278	; if not, branch
		bset	#0,cddat(a0)
		sub.w	d5,d0
		move.w	d6,d1
		neg.w	d1
		cmp.w	d1,d0
		bgt.s	loc_13278
		move.w	d1,d0

loc_13278:
		btst	#bitR,(swdata).w ; is right being pressed?
		beq.s	Obj01_JumpMove	; if not, branch
		bclr	#0,cddat(a0)
		add.w	d5,d0
		cmp.w	d6,d0
		blt.s	Obj01_JumpMove
		move.w	d6,d0

Obj01_JumpMove:
		move.w	d0,xspeed(a0)	; change Sonic's horizontal speed

jumpmove2:	; disasm: Obj01_ResetScr2
		cmpi.w	#$60,(scra_vline).w ; is the screen in its default position?
		beq.s	loc_132A4	; if yes, branch
		bcc.s	loc_132A0
		addq.w	#4,(scra_vline).w

loc_132A0:
		subq.w	#2,(scra_vline).w

loc_132A4:
		cmpi.w	#-$400,yspeed(a0) ; is Sonic moving faster than -$400 upwards?
		blo.s	locret_132D2	; if yes, branch
		move.w	xspeed(a0),d0
		move.w	d0,d1
		asr.w	#5,d1
		beq.s	locret_132D2
		bmi.s	loc_132C6
		sub.w	d1,d0
		bcc.s	loc_132C0
		move.w	#0,d0

loc_132C0:
		move.w	d0,xspeed(a0)
		rts
; ===========================================================================

loc_132C6:
		sub.w	d1,d0
		bcs.s	loc_132CE
		move.w	#0,d0

loc_132CE:
		move.w	d0,xspeed(a0)

locret_132D2:
		rts
; End of function Sonic_JumpDirection

; ===========================================================================
; ---------------------------------------------------------------------------
; Unused subroutine to squash Sonic
; ---------------------------------------------------------------------------

; [PLAYER.ASM:692] プレイヤーの頭がつっかえるかどうかのチェック
;     "Check whether the player’s head gets stuck"
;     (annotates: hedcolchk → Sonic_SquashUnused (§0 #26))
hedcolchk:	; disasm: Sonic_SquashUnused
		move.b	direc(a0),d0
		addi.b	#$20,d0
		andi.b	#$C0,d0
		bne.s	.return
		bsr.w	dircol_u
		tst.w	d1
		bpl.s	.return
		move.w	#0,mspeed(a0) ; stop Sonic moving
		move.w	#0,xspeed(a0)
		move.w	#0,yspeed(a0)
		move.b	#id_Warp3,mstno(a0) ; use "warping" animation

.return:
		rts

	if CB_ApexCurl
; ---------------------------------------------------------------------------
; Code Book restoration: rollatackchk (PLAYER.ASM:1025-1043, in a comment block)
; [PLAYER.ASM:1025] ジャンプ時の回転アタックチェック
;     "Rolling-attack check during a jump"
; Curls Sonic into a ball only while he is rising between -$400 and 0
; (the unsigned compare), i.e. just before the top of the jump.
; ---------------------------------------------------------------------------
rollatackchk:
	if CB_VictoryJump
		cmpi.b	#id_Leap2,mstno(a0)
		beq.s	.end
	endif
		cmpi.w	#$FC00,yspeed(a0)
		bcs.s	.end		; unsigned: skip if yspeed < $FC00
		btst	#cd_ball,cddat(a0)
		bne.s	.end
		bset	#cd_ball,cddat(a0)
		move.b	#14,sprvs(a0)	; ball height
		move.b	#7,sprhs(a0)	; ;05
		move.b	#id_Roll,mstno(a0) ; rolling animation
		addq.w	#19-14,yposi(a0)
;		move.w	#$A1,d0		; roll sound, commented out in the original
;		jsr	(soundset).l
.end:
		rts
	endif

; ---------------------------------------------------------------------------
; Subroutine to prevent Sonic leaving the boundaries of a level
; ---------------------------------------------------------------------------

; ||||||||||||||| S U B R O U T I N E |||||||||||||||||||||||||||||||||||||||


; [PLAYER.ASM:709] スクロールのリミットチェック
;     "Scroll-limit check"
;     (annotates: limitchk → Sonic_LevelBound)
limitchk:	; disasm: Sonic_LevelBound
		move.l	xposi(a0),d1
		move.w	xspeed(a0),d0
		ext.l	d0
		asl.l	#8,d0
		add.l	d0,d1
		swap	d1
		move.w	(scralim_left).w,d0
		addi.w	#$10,d0
		cmp.w	d1,d0		; has Sonic touched the side boundary?
		bhi.s	.sides		; if yes, branch
		move.w	(scralim_right).w,d0
		addi.w	#$128,d0
	if CB_VictoryJump
		cmpi.b	#stclear_act,(actwk17).w
		beq.s	.screenlocked
	endif
		tst.b	(bossstart).w
		bne.s	.screenlocked
		addi.w	#$40,d0

.screenlocked:
		cmp.w	d1,d0		; has Sonic touched the side boundary?
		bls.s	.sides		; if yes, branch

.chkbottom:
		move.w	(scralim_down).w,d0
	if FixBugs
		; The original code does not consider that the camera boundary
		; may be in the middle of lowering itself, which is why going
		; down the S-tunnel in Green Hill Zone Act 1 fast enough can
		; kill Sonic.
		move.w	(scralim_n_down).w,d1
		cmp.w	d0,d1
		blo.s	.skip
		move.w	d1,d0
.skip:
	endif
		addi.w	#224,d0
		cmp.w	yposi(a0),d0	; has Sonic touched the bottom boundary?
		blt.s	.bottom		; if yes, branch
		rts
; ===========================================================================

; Boundary_Bottom
.bottom:
		cmpi.w	#(id_SBZ<<8)+1,(stageno).w ; is level SBZ2 ?
	if CodeBook
		bne.s	.kill
		cmpi.w	#$2000,(v_player+xposi).w
		bhs.s	.toSBZ3
.kill:
		jmp	(playdieset).l
.toSBZ3:
	else
		bne.w	playdieset	; if not, kill Sonic
		cmpi.w	#$2000,(v_player+xposi).w
		blo.w	playdieset
	endif
		clr.b	(plflag).w	; clear lamppost counter
		move.w	#1,(gameflag).w ; restart the level
		move.w	#(id_LZ<<8)+3,(stageno).w ; set level to SBZ3 (LZ4)
		rts
; ===========================================================================

; Boundary_Sides
.sides:
		move.w	d0,xposi(a0)
		move.w	#0,xposi+2(a0)
		move.w	#0,xspeed(a0)	; stop Sonic moving
		move.w	#0,mspeed(a0)
		bra.s	.chkbottom
; End of function Sonic_LevelBound

; ---------------------------------------------------------------------------
; Subroutine allowing Sonic to roll when he's moving
; ---------------------------------------------------------------------------

; ||||||||||||||| S U B R O U T I N E |||||||||||||||||||||||||||||||||||||||


; [PLAYER.ASM:753] ボールのチェック
;     "Ball check"
;     (annotates: ballchk → Sonic_Roll)
ballchk:	; disasm: Sonic_Roll
	if CB_RollCancel
		tst.b	objoff_39(a0)
		beq.s	.ready
		btst	#bitDn,(swdata).w
		bne.s	.noroll
		clr.b	objoff_39(a0)
.ready:
	endif
		tst.b	(mizuflag).w
		bne.s	.noroll
		move.w	mspeed(a0),d0
		bpl.s	.ispositive
		neg.w	d0

.ispositive:
		cmpi.w	#$80,d0		; is Sonic moving at $80 speed or faster?
		blo.s	.noroll		; if not, branch
		move.b	(swdata).w,d0
		andi.b	#btnL+btnR,d0	; is left/right being pressed?
		bne.s	.noroll		; if yes, branch
		btst	#bitDn,(swdata).w ; is down being pressed?
		bne.s	ballset	; if yes, branch

; Obj01_NoRoll
.noroll:
		rts
; ===========================================================================

; Obj01_ChkRoll
ballset:	; disasm: Sonic_ChkRoll
		btst	#2,cddat(a0)	; is Sonic already rolling?
		beq.s	.roll		; if not, branch
		rts
; ===========================================================================

; Obj01_DoRoll
.roll:
		bset	#2,cddat(a0)
		move.b	#$E,sprvs(a0)
		move.b	#7,sprhs(a0)
		move.b	#id_Roll,mstno(a0) ; use "rolling" animation
		addq.w	#5,yposi(a0)
		move.w	#sfx_Roll,d0
		jsr	(soundset).l	; play rolling sound
		tst.w	mspeed(a0)
		bne.s	.ismoving
		move.w	#$200,mspeed(a0) ; set inertia if 0

.ismoving:
		rts
; End of function Sonic_Roll

; ---------------------------------------------------------------------------
; Subroutine allowing Sonic to jump
; ---------------------------------------------------------------------------

; ||||||||||||||| S U B R O U T I N E |||||||||||||||||||||||||||||||||||||||


; [PLAYER.ASM:805] ジャンプのチェック
;     "Jump check"
;     (annotates: jumpchk → Sonic_Jump)
jumpchk:	; disasm: Sonic_Jump
		move.b	(v_jpadpress2).w,d0
		andi.b	#btnABC,d0	; is A, B or C pressed?
		beq.w	.return	; if not, branch
		moveq	#0,d0
		move.b	direc(a0),d0
		addi.b	#$80,d0
		bsr.w	dircol2
		cmpi.w	#6,d1
		blt.w	.return
	if CB_EarlyMotion
		btst	#bitB,(cbStartKeys).w
		beq.s	.normalJump
		move.w	#$700,d2	; same force on land and underwater
		bra.s	.notunderwater
.normalJump:
	endif
		move.w	#pljump,d2	; set initial jump force.
		btst	#6,cddat(a0)	; is Sonic underwater?
		beq.s	.notunderwater	; if not, continue.
		move.w	#pljump_w,d2	; set underwater jump force.

.notunderwater:
		moveq	#0,d0
		move.b	direc(a0),d0
		subi.b	#$40,d0
		jsr	(sinset).l	; find the direction Sonic should jump.
		muls.w	d2,d1	; apply jump force to the cosine angle.
		asr.l	#8,d1
		add.w	d1,xspeed(a0)	; apply to X speed.
		muls.w	d2,d0	; apply jump force to the sine angle.
		asr.l	#8,d0
		add.w	d0,yspeed(a0)	; apply to Y speed.
		bset	#1,cddat(a0)	; set in-air flag.
		bclr	#5,cddat(a0)	; clear pushing flag.
		addq.l	#4,sp	; Run in-air subroutines when we return.
		move.b	#1,jumpflag(a0)	; set jump flag.
		clr.b	fcolflag(a0)
		move.w	#sfx_Jump,d0
		jsr	(soundset).l	; play jumping sound
		move.b	#$13,sprvs(a0)	; set Sonic's hitbox to standing size. This is a leftover from the victory animation in prototypes.
		move.b	#9,sprhs(a0)
	if CB_VictoryJump
		; Code Book: PLAYER.ASM:864-877 tested actwk17 (the act-clear card)
		cmpi.b	#stclear_act,(actwk17).w ; is the act-clear card up?
		bne.s	.novictory
		btst	#2,cddat(a0)	; already a ball?
		bne.s	.novictory
		move.b	#id_Leap2,mstno(a0) ; ";zone clear" victory leap
		rts

.novictory:
	endif
		btst	#2,cddat(a0)	; is Sonic already in a ball state?
		bne.s	.rolljump	; if so, branch.
	if CB_ApexCurl
		move.b	#id_StandJump,mstno(a0) ; ";stand jump": take off upright, rollatackchk curls him later
		rts
	endif
		move.b	#$E,sprvs(a0)	; set Sonic's hitbox to ball size.
		move.b	#7,sprhs(a0)
		move.b	#id_Roll,mstno(a0) ; use "jumping" animation
		bset	#2,cddat(a0)
		addq.w	#5,yposi(a0)

.return:
		rts

.rolljump:
	if CB_ApexCurl
		; Code Book: jumping out of a roll un-curled Sonic (PLAYER.ASM:853-861)
		bclr	#2,cddat(a0)	; clear ball flag (size is already standing, above)
		bset	#4,cddat(a0)	; set roll-jump flag.
		move.b	#id_Walk,mstno(a0) ; animation 0
		rts
	else
		bset	#4,cddat(a0)	; set roll-jump flag.
		rts
	endif
; End of function Sonic_Jump

; ---------------------------------------------------------------------------
; Subroutine controlling Sonic's jump height/duration
; ---------------------------------------------------------------------------

; ||||||||||||||| S U B R O U T I N E |||||||||||||||||||||||||||||||||||||||


jumpchk2:	; disasm: Sonic_JumpHeight
		tst.b	jumpflag(a0)	; has Sonic jumped?
		beq.s	.capyvel		; if not, just cap Y speed normally.
		move.w	#-$400,d1		; set max jump height.
	if CB_EarlyMotion
		btst	#bitB,(cbStartKeys).w
		bne.s	.notunderwater	; earlier fixed -$400 release cap
	endif
		btst	#6,cddat(a0)	; is Sonic underwater?
		beq.s	.notunderwater	; if not, continue.
		move.w	#-$200,d1		; set underwater jump height.

.notunderwater:
		cmp.w	yspeed(a0),d1	; get current y speed.
		ble.s	.return
		move.b	(swdata).w,d0
		andi.b	#btnABC,d0	; is A, B or C pressed?
		bne.s	.return	; if yes, branch
		move.w	d1,yspeed(a0)

.return:
		rts

.capyvel:
		cmpi.w	#-$FC0,yspeed(a0)
		bge.s	.return2
		move.w	#-$FC0,yspeed(a0)

.return2:
		rts
; End of function Sonic_JumpHeight

; ---------------------------------------------------------------------------
; Subroutine to slow Sonic walking up a slope
; ---------------------------------------------------------------------------

; ||||||||||||||| S U B R O U T I N E |||||||||||||||||||||||||||||||||||||||


; [PLAYER.ASM:908] 傾斜スピードのセット
;     "Set slope speed"
;     (annotates: keispd (傾斜 keisha) → Sonic_SlopeResist)
keispd:	; disasm: Sonic_SlopeResist
	if CB_SlopeTest
		tst.w	(debugflag).w
		beq.s	.gravity
		btst	#bitA,(swdata1).w
		bne.s	locret_13508
.gravity:
	endif
		move.b	direc(a0),d0
		addi.b	#$60,d0
		cmpi.b	#$C0,d0
		bhs.s	locret_13508
		move.b	direc(a0),d0
		jsr	(sinset).l
	if CB_EarlyMotion
		btst	#bitB,(cbStartKeys).w
		beq.s	.regular
		muls.w	#$2A,d0
		asr.l	#8,d0
		bra.s	.apply
.regular:
	endif
		muls.w	#$20,d0
		asr.l	#8,d0
.apply:
		tst.w	mspeed(a0)
		beq.s	locret_13508
		bmi.s	loc_13504
		tst.w	d0
		beq.s	locret_13502
		add.w	d0,mspeed(a0) ; change Sonic's inertia

locret_13502:
		rts
; ===========================================================================

loc_13504:
		add.w	d0,mspeed(a0)

locret_13508:
		rts
; End of function Sonic_SlopeResist

; ---------------------------------------------------------------------------
; Subroutine to push Sonic down a slope while he's rolling
; ---------------------------------------------------------------------------

; ||||||||||||||| S U B R O U T I N E |||||||||||||||||||||||||||||||||||||||


keispd2:	; disasm: Sonic_RollRepel
	if CB_SlopeTest
		tst.w	(debugflag).w
		beq.s	.gravity
		btst	#bitA,(swdata1).w
		bne.s	locret_13544
.gravity:
	endif
		move.b	direc(a0),d0
		addi.b	#$60,d0
		cmpi.b	#-$40,d0
		bhs.s	locret_13544
		move.b	direc(a0),d0
		jsr	(sinset).l
	if CB_EarlyMotion
		btst	#bitB,(cbStartKeys).w
		beq.s	.regular
		muls.w	#$20,d0
		asr.l	#7,d0
		bra.s	.apply
.regular:
	endif
		muls.w	#$50,d0
		asr.l	#8,d0
.apply:
		tst.w	mspeed(a0)
		bmi.s	loc_1353A
		tst.w	d0
		bpl.s	loc_13534
		asr.l	#2,d0

loc_13534:
		add.w	d0,mspeed(a0)
		rts
; ===========================================================================

loc_1353A:
		tst.w	d0
		bmi.s	loc_13540
		asr.l	#2,d0

loc_13540:
		add.w	d0,mspeed(a0)

locret_13544:
		rts
; End of function Sonic_RollRepel

; ---------------------------------------------------------------------------
; Subroutine to push Sonic down a slope
; ---------------------------------------------------------------------------

; ||||||||||||||| S U B R O U T I N E |||||||||||||||||||||||||||||||||||||||


; [PLAYER.ASM:972] プレイヤーが落下するかのチェック
;     "Check whether the player falls [off the wall/ceiling]"
;     (annotates: fallchk → Sonic_SlopeRepel)
fallchk:	; disasm: Sonic_SlopeRepel
		nop	
		tst.b	fcolflag(a0)
		bne.s	locret_13580
		tst.w	falltimer(a0)
		bne.s	loc_13582
		move.b	direc(a0),d0
		addi.b	#$20,d0
		andi.b	#$C0,d0
		beq.s	locret_13580
		move.w	mspeed(a0),d0
		bpl.s	loc_1356A
		neg.w	d0

loc_1356A:
		cmpi.w	#$280,d0
		bhs.s	locret_13580
		clr.w	mspeed(a0)
		bset	#1,cddat(a0)
		move.w	#30,falltimer(a0)

locret_13580:
		rts
; ===========================================================================

loc_13582:
		subq.w	#1,falltimer(a0)
		rts
; End of function Sonic_SlopeRepel

; ---------------------------------------------------------------------------
; Subroutine to return Sonic's angle to 0 as he jumps
; ---------------------------------------------------------------------------

; ||||||||||||||| S U B R O U T I N E |||||||||||||||||||||||||||||||||||||||


; [PLAYER.ASM:1005] ジャンプ中にディレクションを０に戻す
;     "Return the direction (angle) to 0 during a jump"
;     (annotates: direcchg → Sonic_JumpAngle)
direcchg:	; disasm: Sonic_JumpAngle
		move.b	direc(a0),d0	; get Sonic's angle
		beq.s	.return	; if already 0, branch
		bpl.s	.decrease	; if higher than 0, branch
		addq.b	#2,d0		; increase angle
		bcc.s	.dontclear	; if the angle's still below 0, dont clear the angle.
		moveq	#0,d0

.dontclear:
		bra.s	.applyangle

.decrease:
		subq.b	#2,d0		; decrease angle
		bcc.s	.applyangle	; if the angle's still above 0, don't clear the angle.
		moveq	#0,d0

.applyangle:
		move.b	d0,direc(a0)

.return:
		rts
; End of function Sonic_JumpAngle

; ---------------------------------------------------------------------------
; Subroutine for Sonic to interact with the floor after jumping/falling
; ---------------------------------------------------------------------------

; ||||||||||||||| S U B R O U T I N E |||||||||||||||||||||||||||||||||||||||


; [PLAYER.ASM:1045] ジャンプ時のコリジョンチェック
;     "Collision check during a jump"
;     (annotates: jumpcolchk → Sonic_Floor)
jumpcolchk:	; disasm: Sonic_Floor
		move.w	xspeed(a0),d1
		move.w	yspeed(a0),d2
		jsr	(atan).l
		move.b	d0,(debugwork).w
		subi.b	#$20,d0
		move.b	d0,(v_unused4).w
		andi.b	#$C0,d0
		move.b	d0,(v_unused5).w
		cmpi.b	#$40,d0
		beq.w	jumpcol_l
		cmpi.b	#$80,d0
		beq.w	jumpcol_u
		cmpi.b	#$C0,d0
		beq.w	jumpcol_r
.jumpcol_d:				; original name (disasm: Sonic_Floor+$3A)
		bsr.w	dircol_l2
		tst.w	d1
		bpl.s	loc_135F0
		sub.w	d1,xposi(a0)
	if CB_BallBounce
		bsr.w	jumpcolchk2_x
	else
		move.w	#0,xspeed(a0)
	endif

loc_135F0:
		bsr.w	dircol_r2
		tst.w	d1
		bpl.s	loc_13602
		add.w	d1,xposi(a0)
	if CB_BallBounce
		bsr.w	jumpcolchk2_x
	else
		move.w	#0,xspeed(a0)
	endif

loc_13602:
		bsr.w	dircol_d
		move.b	d1,(v_unused6).w
		tst.w	d1
		bpl.s	locret_1367E
		move.b	yspeed(a0),d2
		addq.b	#8,d2
		neg.b	d2
		cmp.b	d2,d1
		bge.s	loc_1361E
		cmp.b	d2,d0
		blt.s	locret_1367E

loc_1361E:
		add.w	d1,yposi(a0)
	if CB_NormalBounce
		jsr	(CBTestBounce).l
		beq.s	*+4
		rts
	endif
		move.b	d3,direc(a0)
		bsr.w	jumpcolsub
		move.b	#id_Walk,mstno(a0)
		move.b	d3,d0
		addi.b	#$20,d0
		andi.b	#$40,d0
		bne.s	loc_1365C
		move.b	d3,d0
		addi.b	#$10,d0
		andi.b	#$20,d0
		beq.s	loc_1364E
		asr.w	yspeed(a0)
		bra.s	loc_13670
; ===========================================================================

loc_1364E:
		move.w	#0,yspeed(a0)
		move.w	xspeed(a0),mspeed(a0)
		rts
; ===========================================================================

loc_1365C:
		move.w	#0,xspeed(a0)
		cmpi.w	#$FC0,yspeed(a0)
		ble.s	loc_13670
		move.w	#$FC0,yspeed(a0)

loc_13670:
		move.w	yspeed(a0),mspeed(a0)
		tst.b	d3
		bpl.s	locret_1367E
		neg.w	mspeed(a0)

locret_1367E:
		rts
; ===========================================================================

jumpcol_l:	; disasm: loc_13680
		bsr.w	dircol_l2
		tst.w	d1
		bpl.s	loc_1369A
		sub.w	d1,xposi(a0)
	if CB_BallBounce
		bsr.w	jumpcolchk2_x
	else
		move.w	#0,xspeed(a0)
	endif
		move.w	yspeed(a0),mspeed(a0)
		rts
; ===========================================================================

loc_1369A:
		bsr.w	dircol_u
		tst.w	d1
		bpl.s	loc_136B4
		sub.w	d1,yposi(a0)
		tst.w	yspeed(a0)
		bpl.s	locret_136B2
	if CB_BallBounce
		bsr.w	jumpcolchk2_y
	else
		move.w	#0,yspeed(a0)
	endif

locret_136B2:
		rts
; ===========================================================================

loc_136B4:
		tst.w	yspeed(a0)
		bmi.s	locret_136E0
		bsr.w	dircol_d
		tst.w	d1
		bpl.s	locret_136E0
		add.w	d1,yposi(a0)
	if CB_NormalBounce
		jsr	(CBTestBounce).l
		beq.s	*+4
		rts
	endif
		move.b	d3,direc(a0)
		bsr.w	jumpcolsub
		move.b	#id_Walk,mstno(a0)
		move.w	#0,yspeed(a0)
		move.w	xspeed(a0),mspeed(a0)

locret_136E0:
		rts
; ===========================================================================

jumpcol_u:	; disasm: loc_136E2
		bsr.w	dircol_l2
		tst.w	d1
		bpl.s	loc_136F4
		sub.w	d1,xposi(a0)
	if CB_BallBounce
		bsr.w	jumpcolchk2_x
	else
		move.w	#0,xspeed(a0)
	endif

loc_136F4:
		bsr.w	dircol_r2
		tst.w	d1
		bpl.s	loc_13706
		add.w	d1,xposi(a0)
	if CB_BallBounce
		bsr.w	jumpcolchk2_x
	else
		move.w	#0,xspeed(a0)
	endif

loc_13706:
		bsr.w	dircol_u
		tst.w	d1
		bpl.s	locret_1373C
		sub.w	d1,yposi(a0)
		move.b	d3,d0
		addi.b	#$20,d0
		andi.b	#$40,d0
		bne.s	loc_13726
	if CB_BallBounce
		bsr.w	jumpcolchk2_y
	else
		move.w	#0,yspeed(a0)
	endif
		rts
; ===========================================================================

loc_13726:
	if CB_NormalBounce
		jsr	(CBTestBounce).l
		beq.s	*+4
		rts
	endif
		move.b	d3,direc(a0)
		bsr.w	jumpcolsub
		move.w	yspeed(a0),mspeed(a0)
		tst.b	d3
		bpl.s	locret_1373C
		neg.w	mspeed(a0)

locret_1373C:
		rts
; ===========================================================================

jumpcol_r:	; disasm: loc_1373E
		bsr.w	dircol_r2
		tst.w	d1
		bpl.s	loc_13758
		add.w	d1,xposi(a0)
	if CB_BallBounce
		bsr.w	jumpcolchk2_x
	else
		move.w	#0,xspeed(a0)
	endif
		move.w	yspeed(a0),mspeed(a0)
		rts
; ===========================================================================

loc_13758:
		bsr.w	dircol_u
		tst.w	d1
		bpl.s	loc_13772
		sub.w	d1,yposi(a0)
		tst.w	yspeed(a0)
		bpl.s	locret_13770
	if CB_BallBounce
		bsr.w	jumpcolchk2_y
	else
		move.w	#0,yspeed(a0)
	endif

locret_13770:
		rts
; ===========================================================================

loc_13772:
		tst.w	yspeed(a0)
		bmi.s	locret_1379E
		bsr.w	dircol_d
		tst.w	d1
		bpl.s	locret_1379E
		add.w	d1,yposi(a0)
	if CB_NormalBounce
		jsr	(CBTestBounce).l
		beq.s	*+4
		rts
	endif
		move.b	d3,direc(a0)
		bsr.w	jumpcolsub
		move.b	#id_Walk,mstno(a0)
		move.w	#0,yspeed(a0)
		move.w	xspeed(a0),mspeed(a0)

locret_1379E:
		rts
; End of function Sonic_Floor

; ---------------------------------------------------------------------------
; Subroutine to reset Sonic's mode when he lands on the floor
; ---------------------------------------------------------------------------

; ||||||||||||||| S U B R O U T I N E |||||||||||||||||||||||||||||||||||||||


jumpcolsub:	; disasm: Sonic_ResetOnFloor
		btst	#4,cddat(a0)	; is Sonic roll-jumping?
		beq.s	.notrolljump	; if not, skip.
		nop	; Unknown removed code.
		nop	
		nop	

.notrolljump:
		bclr	#5,cddat(a0)	; clear push flag.
		bclr	#1,cddat(a0)	; clear in-air flag.
		bclr	#4,cddat(a0)	; clear roll-jump flag.
		btst	#2,cddat(a0)	; check if Sonic is in a ball state.
		beq.s	.notball	; if not, skip.
		bclr	#2,cddat(a0)	; clear ball flag.
		move.b	#$13,sprvs(a0)	; set Sonic's hitbox to standing.
		move.b	#9,sprhs(a0)
		move.b	#id_Walk,mstno(a0) ; use running/walking animation
		subq.w	#5,yposi(a0)	; raise Sonic up 5 pixels so he's not inside the ground.

.notball:
	if CB_ApexCurl|CB_VictoryJump
		if CB_ApexCurl
		cmpi.b	#id_Leap2,mstno(a0) ; Code Book: landing from an upright/victory jump
		beq.s	.uprightland
		cmpi.b	#id_StandJump,mstno(a0)
		bne.s	.notupright
		else
		cmpi.b	#id_Leap2,mstno(a0)
		bne.s	.notupright
		endif
.uprightland:
		move.b	#id_Walk,mstno(a0)
.notupright:
	endif
		move.b	#0,jumpflag(a0)	; clear jump flag.
	if CB_RollingBall
		cmpi.b	#ball_act,actno(a0)
		beq.s	.done
	endif
		move.w	#0,(emyscorecnt).w	; clear enemy score chain.
.done:
		rts
; End of function Sonic_ResetOnFloor

	if CB_BallBounce
; Axis-aligned part of jumpcolchk2. Reflect half the incoming normal
; component. The tangent, slope attachment and ordinary landings survive.
jumpcolchk2_x:
		lea	xspeed(a0),a1
		bra.s	jumpcolchk2
jumpcolchk2_y:
		lea	yspeed(a0),a1
jumpcolchk2:
	if CB_NormalBounce
		btst	#cd_ball,cddat(a0)
		beq.s	.stop
		jmp	(CBReflect).l
	else
		btst	#cd_ball,cddat(a0)
		beq.s	.stop
		asr.w	(a1)
		neg.w	(a1)
		rts
	endif
.stop:
		clr.w	(a1)
		rts
	endif

; ---------------------------------------------------------------------------
; Sonic when he gets hurt
; ---------------------------------------------------------------------------

; Obj01_Hurt:
play00damage:	; Routine 4 [disasm: Sonic_Hurt]
		jsr	(speedset2).l
		addi.w	#$30,yspeed(a0)
		btst	#6,cddat(a0)
		beq.s	.notunderwater
		subi.w	#$20,yspeed(a0)

.notunderwater:
		bsr.w	Sonic_HurtStop
		bsr.w	limitchk
		bsr.w	playposiwkset
		bsr.w	patchgmain
		bsr.w	playwrt
		jmp	(actionsub).l

; ---------------------------------------------------------------------------
; Subroutine to stop Sonic falling after he's been hurt
; ---------------------------------------------------------------------------

; ||||||||||||||| S U B R O U T I N E |||||||||||||||||||||||||||||||||||||||


Sonic_HurtStop:
		move.w	(scralim_down).w,d0
	if FixBugs
		; The original code does not consider that the camera boundary
		; may be in the middle of lowering itself, which is why going
		; down the S-tunnel in Green Hill Zone Act 1 fast enough can
		; kill Sonic.
		move.w	(scralim_n_down).w,d1
		cmp.w	d0,d1
		blo.s	.skip
		move.w	d1,d0
.skip:
	endif
		addi.w	#224,d0
		cmp.w	yposi(a0),d0
		blo.w	playdieset
		bsr.w	jumpcolchk
		btst	#1,cddat(a0)
		bne.s	locret_13860
		moveq	#0,d0
		move.w	d0,yspeed(a0)
		move.w	d0,xspeed(a0)
		move.w	d0,mspeed(a0)
		move.b	#id_Walk,mstno(a0)
		subq.b	#2,r_no0(a0)
		move.w	#120,nocolitimer(a0)	; set flash time to 2 seconds

locret_13860:
		rts
; End of function Sonic_HurtStop

; ---------------------------------------------------------------------------
; Sonic when he dies
; ---------------------------------------------------------------------------

; Obj01_Death:
play00die:	; Routine 6 [disasm: Sonic_Death]
	if CB_DebugRevive
		tst.w	(debugflag).w	; debug cheat on?
		bne.w	play00die_old	; then the old two-stage death
	endif
		bsr.w	GameOver
		jsr	(ObjectFall).l
		bsr.w	playposiwkset
		bsr.w	patchgmain
		bsr.w	playwrt
		jmp	(actionsub).l

; ||||||||||||||| S U B R O U T I N E |||||||||||||||||||||||||||||||||||||||


GameOver:
	if FixBugs
		; Fix the death boundary bug
		; https://info.sonicretro.org/SCHG_How-to:Fix_the_death_boundary_bug
		move.w	(scra_v_posit).w,d0
		addi.w	#$100,d0
		cmp.w	yposi(a0),d0
		bge.w	locret_13900
	else
		move.w	(scralim_down).w,d0
		addi.w	#$100,d0
		cmp.w	yposi(a0),d0
		bhs.w	locret_13900
	endif
		move.w	#-$38,yspeed(a0)
		addq.b	#2,r_no0(a0)
		clr.b	(pltime_f).w	; stop time counter
		addq.b	#1,(pl_suu_f).w ; update lives counter
		subq.b	#1,(pl_suu).w	; subtract 1 from number of lives
		bne.s	loc_138D4
		move.w	#0,dietimer(a0)
		move.b	#gameover_act,(v_gameovertext1).w ; load GAME object
		move.b	#gameover_act,(v_gameovertext2).w ; load OVER object
		move.b	#1,(v_gameovertext2+patno).w ; set OVER object to correct frame
		clr.b	(pltimeover_f).w

loc_138C2:
		move.w	#bgm_GameOver,d0
		jsr	(bgmset).l	; play game over music
		moveq	#plcid_GameOver,d0
		jmp	(divdevset).l	; load game over patterns
; ===========================================================================

loc_138D4:
		move.w	#60,dietimer(a0)	; set time delay to 1 second
		tst.b	(pltimeover_f).w	; is TIME OVER tag set?
		beq.s	locret_13900	; if not, branch
		move.w	#0,dietimer(a0)
		move.b	#gameover_act,(v_gameovertext1).w ; load TIME object
		move.b	#gameover_act,(v_gameovertext2).w ; load OVER object
		move.b	#2,(v_gameovertext1+patno).w
		move.b	#3,(v_gameovertext2+patno).w
		bra.s	loc_138C2
; ===========================================================================

locret_13900:
		rts
; End of function GameOver

	if CB_DebugRevive
; ---------------------------------------------------------------------------
; Code Book restoration: the old two-stage death and debug revive
; (PLAYER.ASM:1608-1612, :1654-1668, post-end play00die :2463-2507).
; Sonic hops, and when he falls back to the height he died at (yposi_m,
; written by KillSonic) he hops again on animation 25, "死にパターン"
; (death pattern), shrinking away. Then the game waits for a button:
;	A	-> title screen (advamd)
;	B or C	-> revive at the death height, 2 s of invulnerability
; Second hop and sound are given explicitly in the post-end listing.
play00die_old:
		cmpi.b	#id_Shrink,mstno(a0)
		beq.s	.shrinking
		jsr	(ObjectFall).l
		tst.w	yspeed(a0)
		bmi.w	.show
		move.w	yposi_m(a0),d0
		cmp.w	yposi(a0),d0
		bhi.w	.show
		move.b	#id_Shrink,mstno(a0)
		move.w	#-$800,yspeed(a0)
		move.w	#30,dietimer(a0)
		move.w	#sfx_HitSpikes,d0
		jsr	(soundset).l
		bra.w	.show
.shrinking:
		tst.w	dietimer(a0)
		beq.s	.wait
		jsr	(ObjectFall).l
		subq.w	#1,dietimer(a0)
		bra.s	.show
.wait:
		; The copy in swdata is only refreshed by play00move.
		move.b	(v_jpadpress1).w,d0
		andi.b	#btnABC,d0
		beq.s	.show
		btst	#bitA,d0
		bne.s	.totitle
		move.w	yposi_m(a0),d0
		sub.w	(scra_v_posit).w,d0
		cmpi.w	#224,d0
		blo.s	.visible
		moveq	#32,d0		; return above the screen bottom after a pit
.visible:
		add.w	(scra_v_posit).w,d0
		move.w	d0,yposi(a0)
		clr.w	yposi_m(a0)	; also clears fcolflag and the roll latch
		clr.w	yspeed(a0)
		clr.b	(playerflag).w
		clr.b	(plautoflag).w
		clr.b	(scroll_start).w
		move.b	#1,(pltime_f).w
		move.b	#id_Walk,mstno(a0)
		move.b	#2,r_no0(a0)
		move.w	#120,nocolitimer(a0)
		bclr	#7,sproffset(a0)
		bra.s	.show
.totitle:
		move.b	#advamd,(gmmode).w
.show:
		bsr.w	playposiwkset
		bsr.w	patchgmain
		bsr.w	playwrt
		jmp	(actionsub).l
	endif

; ---------------------------------------------------------------------------
; Sonic when the level is restarted
; ---------------------------------------------------------------------------

; Obj01_ResetLevel:
play00erase:; Routine 8 [disasm: Sonic_ResetLevel]
		tst.w	dietimer(a0)
		beq.s	.return
		subq.w	#1,dietimer(a0)	; subtract 1 from time delay
		bne.s	.return
		move.w	#1,(gameflag).w ; restart the level

.return:
		rts
; End of function Sonic_ResetLevel

	if FixBugs
		; Fix drowning bugs
		; https://info.sonicretro.org/SCHG_How-to:Correct_Drowning_Bugs_in_Sonic_1
; ---------------------------------------------------------------------------
; Sonic when he's drowning
; ---------------------------------------------------------------------------
Sonic_Drowned:
		bsr.w	speedset2		; Make Sonic able to move
		addi.w	#$10,yspeed(a0)		; Apply gravity
		bsr.w	playposiwkset	; Record position
		bsr.w	patchgmain		; Animate Sonic
		bsr.w	playwrt		; Load Sonic's DPLCs
		bra.w	actionsub		; And finally, display Sonic
; End of function Sonic_Drowned
	endif

; ---------------------------------------------------------------------------
; Subroutine to make Sonic run around loops (GHZ/SLZ)
; ---------------------------------------------------------------------------

; ||||||||||||||| S U B R O U T I N E |||||||||||||||||||||||||||||||||||||||


; [PLAYER.ASM:1694] プレイヤーがループを通過出来るようにコリジョンをチェンジする
;     "Change the collision so the player can get through loops"
;     (annotates: loopchk → Sonic_Loops)
loopchk:	; disasm: Sonic_Loops
		cmpi.b	#id_SLZ,(stageno).w ; is level SLZ ?
		beq.s	.isstarlight	; if yes, branch
		tst.b	(stageno).w	; is level GHZ ?
		bne.w	.noloops	; if not, branch

.isstarlight:
		move.w	yposi(a0),d0
		lsr.w	#1,d0
		andi.w	#$380,d0
		move.b	xposi(a0),d1
		andi.w	#$7F,d1
		add.w	d1,d0
		lea	(mapwka).w,a1
		move.b	(a1,d0.w),d1	; d1 is the 256x256 tile Sonic is currently on

		cmp.b	(ballmapno).w,d1 ; is Sonic on a "roll tunnel" tile?
		beq.w	ballset	; if yes, branch
		cmp.b	(ballmapno2).w,d1
		beq.w	ballset

		cmp.b	(loopmapno).w,d1 ; is Sonic on a loop tile?
		beq.s	.chkifleft	; if yes, branch
		cmp.b	(loopmapno2).w,d1
		beq.s	.chkifinair
		bclr	#6,actflg(a0) ; return Sonic to high plane
		rts
; ===========================================================================

.chkifinair:
		btst	#1,cddat(a0)	; is Sonic in the air?
		beq.s	.chkifleft	; if not, branch

		bclr	#6,actflg(a0)	; return Sonic to high plane
		rts
; ===========================================================================

.chkifleft:
		move.w	xposi(a0),d2
		cmpi.b	#$2C,d2
		bhs.s	.chkifright

		bclr	#6,actflg(a0)	; return Sonic to high plane
		rts
; ===========================================================================

.chkifright:
		cmpi.b	#$E0,d2
		blo.s	.chkangle1

		bset	#6,actflg(a0)	; send Sonic to low plane
		rts
; ===========================================================================

.chkangle1:
		btst	#6,actflg(a0) ; is Sonic on low plane?
		bne.s	.chkangle2	; if yes, branch

		move.b	direc(a0),d1
		beq.s	.done
		cmpi.b	#$80,d1		; is Sonic upside-down?
		bhi.s	.done		; if yes, branch
		bset	#6,actflg(a0)	; send Sonic to low plane
		rts
; ===========================================================================

.chkangle2:
		move.b	direc(a0),d1
		cmpi.b	#$80,d1		; is Sonic upright?
		bls.s	.done		; if yes, branch
		bclr	#6,actflg(a0)	; send Sonic to high plane

.noloops:
.done:
		rts
; End of function Sonic_Loops

; ---------------------------------------------------------------------------
; Subroutine to animate Sonic's sprites
; ---------------------------------------------------------------------------

; ||||||||||||||| S U B R O U T I N E |||||||||||||||||||||||||||||||||||||||


patchgmain:	; disasm: Sonic_Animate
playpatchg = patchgmain
	if CB_OldAnimations
		btst	#bitB,(cbStartKeys).w
		beq.s	CBRegularAnim
		cmpa.w	#v_player&$FFFF,a0
		bne.s	CBRegularAnim
		jmp	(CBOldAnim).l
CBRegularAnim:
	endif
		lea	(playchg).l,a1
		moveq	#0,d0
		move.b	mstno(a0),d0
		cmp.b	obPrevAni(a0),d0 ; has animation changed?
		beq.s	.do		; if not, branch
		move.b	d0,obPrevAni(a0)
		move.b	#0,patcnt(a0) ; reset animation
		move.b	#0,pattim(a0) ; reset frame duration

; SAnim_Do:
.do:
		add.w	d0,d0
		adda.w	(a1,d0.w),a1	; jump to appropriate animation script
		move.b	(a1),d0
		bmi.s	.walkrunroll	; if animation is walk/run/roll/jump, branch
		move.b	cddat(a0),d1
		andi.b	#1,d1
		andi.b	#$FC,actflg(a0)
		or.b	d1,actflg(a0)
		subq.b	#1,pattim(a0) ; subtract 1 from frame duration
		bpl.s	.delay		; if time remains, branch
		move.b	d0,pattim(a0) ; load frame duration

; SAnim_Do2:
.loadframe:
.patchgmain2:				; original name (disasm: Sonic_Animate+$48)
		moveq	#0,d1
		move.b	patcnt(a0),d1 ; load current frame number
		move.b	1(a1,d1.w),d0	; read sprite number from script
		bmi.s	.end_FF		; if animation is complete, branch

; SAnim_Next:
.next:
.patchgsubend:				; original name (disasm: Sonic_Animate+$54)
		move.b	d0,patno(a0)	; load sprite number
		addq.b	#1,patcnt(a0) ; next frame number

; SAnim_Delay:
.delay:
.patchgend:				; original name (disasm: Sonic_Animate+$5C)
		rts
; ===========================================================================

; SAnim_End_FF:
.end_FF:
.patchgsub:				; original name (disasm: Sonic_Animate+$5E)
		addq.b	#1,d0		; is the end flag = $FF ?
		bne.s	.end_FE		; if not, branch
		move.b	#0,patcnt(a0) ; restart the animation
		move.b	1(a1),d0	; read sprite number
		bra.s	.next
; ===========================================================================

; SAnim_End_FE
.end_FE:
		addq.b	#1,d0		; is the end flag = $FE ?
		bne.s	.end_FD		; if not, branch
		move.b	2(a1,d1.w),d0	; read the next byte in the script
		sub.b	d0,patcnt(a0) ; jump back d0 bytes in the script
		sub.b	d0,d1
		move.b	1(a1,d1.w),d0	; read sprite number
		bra.s	.next
; ===========================================================================

; SAnim_End_FD:
.end_FD:
		addq.b	#1,d0		; is the end flag = $FD ?
		bne.s	.end		; if not, branch
		move.b	2(a1,d1.w),mstno(a0) ; read next byte, run that animation

; SAnim_End:
.end:
		rts
; ===========================================================================

; SAnim_WalkRun:
.walkrunroll:
.playrunchg:				; original name (disasm: Sonic_Animate+$8E)
		subq.b	#1,pattim(a0) ; subtract 1 from frame duration
		bpl.s	.delay		; if time remains, branch
		addq.b	#1,d0		; is animation walking/running?
		bne.w	.rolljump	; if not, branch
		moveq	#0,d1
		move.b	direc(a0),d0	; get Sonic's angle
		move.b	cddat(a0),d2
		andi.b	#1,d2		; is Sonic mirrored horizontally?
		bne.s	.flip		; if yes, branch
		not.b	d0		; reverse angle

.flip:
		addi.b	#$10,d0		; add $10 to angle
		bpl.s	.noinvert	; if angle is $0-$7F, branch
		moveq	#3,d1

.noinvert:
		andi.b	#$FC,actflg(a0)
		eor.b	d1,d2
		or.b	d2,actflg(a0)
		btst	#5,cddat(a0)	; is Sonic pushing something?
		bne.w	.push		; if yes, branch

		lsr.b	#4,d0		; divide angle by $10
		andi.b	#6,d0		; angle must be 0, 2, 4 or 6
		move.w	mspeed(a0),d2 ; get Sonic's speed
		bpl.s	.nomodspeed
		neg.w	d2		; modulus speed

.nomodspeed:
		lea	(plchg01).l,a1 ; use running animation
		cmpi.w	#$600,d2	; is Sonic at running speed?
		bhs.s	.running	; if yes, branch

		lea	(plchg00).l,a1 ; use walking animation
		move.b	d0,d1
		lsr.b	#1,d1
		add.b	d1,d0

.running:
		add.b	d0,d0
		move.b	d0,d3
		neg.w	d2
		addi.w	#$800,d2
		bpl.s	.belowmax
		moveq	#0,d2		; max animation speed

.belowmax:
		lsr.w	#8,d2
		move.b	d2,pattim(a0) ; modify frame duration
		bsr.w	.loadframe
		add.b	d3,patno(a0)	; modify frame number
		rts
; ===========================================================================

; SAnim_RollJump:
.rolljump:
.playrunchg2:				; original name (disasm: Sonic_Animate+$10E)
		addq.b	#1,d0		; is animation rolling/jumping?
		bne.s	.push		; if not, branch
		move.w	mspeed(a0),d2 ; get Sonic's speed
		bpl.s	.nomodspeed2
		neg.w	d2

.nomodspeed2:
		lea	(plchg03).l,a1 ; use fast animation
		cmpi.w	#$600,d2	; is Sonic moving fast?
		bhs.s	.rollfast	; if yes, branch
		lea	(plchg02).l,a1 ; use slower animation

.rollfast:
		neg.w	d2
		addi.w	#$400,d2
		bpl.s	.belowmax2
		moveq	#0,d2

.belowmax2:
		lsr.w	#8,d2
		move.b	d2,pattim(a0) ; modify frame duration
		move.b	cddat(a0),d1
		andi.b	#1,d1
		andi.b	#$FC,actflg(a0)
		or.b	d1,actflg(a0)
		bra.w	.loadframe
; ===========================================================================

; SAnim_Push:
.push:
.playrunchg3:				; original name (disasm: Sonic_Animate+$152)
		move.w	mspeed(a0),d2 ; get Sonic's speed
		bmi.s	.negspeed
		neg.w	d2

.negspeed:
		addi.w	#$800,d2
		bpl.s	.belowmax3	
		moveq	#0,d2

.belowmax3:
		lsr.w	#6,d2
		move.b	d2,pattim(a0) ; modify frame duration
		lea	(plchg04).l,a1
		move.b	cddat(a0),d1
		andi.b	#1,d1
		andi.b	#$FC,actflg(a0)
		or.b	d1,actflg(a0)
		bra.w	.loadframe

; End of function Sonic_Animate

		include	"_anim/Sonic.asm"

; ---------------------------------------------------------------------------
; Sonic graphics loading subroutine
; ---------------------------------------------------------------------------

; ||||||||||||||| S U B R O U T I N E |||||||||||||||||||||||||||||||||||||||

; LoadSonicDynPLC:
playwrt:	; disasm: Sonic_LoadGfx
		moveq	#0,d0
		move.b	patno(a0),d0	; load frame number
		cmp.b	(playpatno).w,d0 ; has frame changed?
		beq.s	.nochange	; if not, branch

		move.b	d0,(playpatno).w
		lea	(playwrtpat).l,a2 ; load PLC script
		add.w	d0,d0
		adda.w	(a2,d0.w),a2
		moveq	#0,d1
		move.b	(a2)+,d1	; read "number of entries" value
		subq.b	#1,d1
		bmi.s	.nochange	; if zero, branch
		lea	(playcgwk).w,a3
		move.b	#1,(playwrtflag).w ; set flag for Sonic graphics DMA

; SPLC_ReadEntry:
.readentry:
		moveq	#0,d2
		move.b	(a2)+,d2
		move.w	d2,d0
		lsr.b	#4,d0
		lsl.w	#8,d2
		move.b	(a2)+,d2
		lsl.w	#5,d2
		lea	(playcg).l,a1
		adda.l	d2,a1

; SPLC_LoadTile:
.loadtile:
		movem.l	(a1)+,d2-d6/a4-a6
		movem.l	d2-d6/a4-a6,(a3)
		lea	$20(a3),a3	; next tile
		dbf	d0,.loadtile	; repeat for number of tiles

		dbf	d1,.readentry	; repeat for number of entries

.nochange:
.playwrtend:				; original name (disasm: Sonic_LoadGfx+$58)
		rts
; End of function Sonic_LoadGfx

; ---- end _incObj/01 Sonic.asm
