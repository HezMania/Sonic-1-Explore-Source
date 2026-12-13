; ===========================================================================
; BOSS1.ASM
; Original file date 1991-04-29, ROM range 017EAC-0185E1 (REV01)
; Layout per The Sonic Code Book, Appendix A (Module Map).
; ===========================================================================
; ---------------------------------------------------------------------------
; Translated developer comments from the original BOSS1.ASM
; (The Sonic Code Book, Appendices N/O). Line numbers are the original file's.
; Comments tied to a known label are placed inline above that label instead.
; ---------------------------------------------------------------------------
; [BOSS1.ASM:14, 55] 本体のワークのアドレス。
;     "Address of the body’s work slot."
;     (annotates: actwkadr equ $34)
; [BOSS1.ASM:27] r_no0 で選択。
;     "Selected by r_no0."
;     (annotates: boss1_move_tbl)
; [BOSS1.ASM:28-31] 初期化 / 飛行船 / エッグマン / バックファイア
;     "Initialise / airship / Eggman / backfire"
;     (annotates: jump-table entries)
; [BOSS1.ASM:32] r_no0 mstno を操作する。
;     "Manipulates r_no0 and mstno."
;     (annotates: boss1tbl)
; [BOSS1.ASM:75-81] 上からゆっくり降りてくる。 / 定位置に進む。 / 待っている。 / 左右に動く。 / 爆発する。 / 落ちる。 / 逃げる。
;     "Slowly comes down from above / advances to its set position / is waiting / moves left and right / explodes / falls / flees"
;     (annotates: boss1move_tbl, r_no1 $00–$0c)
; [BOSS1.ASM:85] 指定の高さに来たか？
;     "Reached the specified height?"
;     (annotates: cmpi.w #$338,yposi_m)
; [BOSS1.ASM:87-88] 指定の高さまでの降下が終了したので、次のルーチンへ（r_no1を更新）。
;     "The descent to the specified height is done, so on to the next routine (update r_no1)."
; [BOSS1.ASM:138-139] ８イントごとに、１つ爆発を発生する。
;     "Spawn one explosion every 8 ints (frames)."
;     (annotates: systemtimer+3 & 7)
; [BOSS1.ASM:176-177] スピードを設定。 〃
;     "Set the speed. (ditto)"
; [BOSS1.ASM:179] 所定の位置に着いたか？
;     "Arrived at the designated position?"
;     (annotates: cmpi.w #$2a00,xposi_m — line 180 keeps *cmpi.w #$0200,xposi_m(a0) (test position))
; [BOSS1.ASM:184] 次のモードへ。
;     "To the next mode."
; [BOSS1.ASM:191] 本体のワークを格納。
;     "Store the body’s work [address]."
; [BOSS1.ASM:196] 待っている。
;     "Waiting."
;     (annotates: boss1_2)
; [BOSS1.ASM:205-206] １番最初だけは、ゆっくりと左に向かう。
;     "Only the very first time, head left slowly."
;     (annotates: #64*2-1, #$040 (line 203: *cmpi.w #$0200, test position again))
; [BOSS1.ASM:208-210] 方向を確認して、スピードの符号を変える。
;     "Check the direction and change the sign of the speed."
; [BOSS1.ASM:215] 移動カウントダウン。
;     "Movement countdown."
; [BOSS1.ASM:226] 端で待つモードへ。
;     "To the wait-at-the-edge mode."
;     (annotates: subq.b #word,r_no1)
; [BOSS1.ASM:236, 238, 239] 右を向く。 / 横移動停止。 / モードを進める。
;     "Face right / stop horizontal movement / advance the mode"
;     (annotates: boss1_4)
; [BOSS1.ASM:291] リミッターの方を先に進める。
;     "Advance the limiter first."
;     (annotates: line 289 keeps *cmpi.w #$02c0,scralim_right (test value))
; [BOSS1.ASM:306] マスタナンバー。
;     "Master number."
;     (annotates: moveq #01,d1)
; [BOSS1.ASM:310] 玉が出るのを待っているのか？？
;     "Is it waiting for the ball to come out??"
;     (annotates: r_no1 == 4)
; [BOSS1.ASM:312] １ステージの場合。
;     "In the case of stage 1."
;     (annotates: cmpi.w #$2a00,xposi_m(a1) → laughing face only at GHZ’s spot. Implies the routine was meant to be shared by several stages.)
; [BOSS1.ASM:366] 飛行船とＭｒ．エッグマン・砲丸・鎖を同調させる。
;     "Synchronise the airship with Mr. Eggman, the cannonball and the chain."
;     (annotates: boss1sub — comment over-claims: only the face and flame call boss1sub; ball and chain use btamasub (486-501))
; [BOSS1.ASM:417, 418] r_no0 = 06 は鎖のアクション。 / 鎖のパターン
;     "r_no0 = 06 is the chain action / chain pattern"
;     (annotates: burankopat (buranko = swing))
; [BOSS1.ASM:423, 427] 自分のアドレス。 / 本体のワークに自分をプッシュ。
;     "My own address / push myself into the body’s work"
;     (annotates: slot index list at kusarisuu (“chain count”))
; [BOSS1.ASM:431] 本体のアドレスをプッシュ。
;     "Push the body’s address."
; [BOSS1.ASM:435-436] r_no0 = 08は鉄球。 / 鉄球のパターン。
;     "r_no0 = 08 is the iron ball / iron-ball pattern"
;     (annotates: ballpat)
; [BOSS1.ASM:443] 本体からの距離のテーブル。
;     "Table of distances from the body."
;     (annotates: btamalentbl)
; [BOSS1.ASM:447] 鎖を降ろす。
;     "Lower the chain."
;     (annotates: btamamove)
; [BOSS1.ASM:453] ワークアドレスの再生。
;     "Rebuild the work address (from the stored slot number)."
; [BOSS1.ASM:458, 466] 鎖を伸ばす。 / 鎖が伸びきった。
;     "Extend the chain / the chain is fully extended"
; [BOSS1.ASM:477, 483] 初回に呼ぶ。 / レギュラーで呼ぶ
;     "Called the first time / called regularly"
;     (annotates: burankoposiset2 / burankoposiset)
; [BOSS1.ASM:486, 489, 493, 495, 498] 飛行船のアドレス / 点滅 / 支点のオフセットを足す。 / 本体のcddatをコピー。 / 死んでいたら爆発する。
;     "Airship address / blink / add the pivot’s offset / copy the body’s cddat / if it’s dead, explode"
;     (annotates: btamasub)
; [BOSS1.ASM:504-508] 鎖のアクション / 本体は死んでいるのか？それしか見ていない。移動などの処理は本体に依って行われている。
;     "Chain action / Is the body dead? That’s all it looks at. Movement and the like is done by the body."
;     (annotates: btamakusari)
; [BOSS1.ASM:514, 524] 鉄球のアクション / やられちゃった場合の処理。
;     "Iron-ball action / handling for when it’s been beaten"
;     (annotates: btamatama)
; [BOSS1.ASM:526-527] lengthと重なっているので流用してバイトで使う。
;     "It overlaps length, so it’s borrowed and used as a byte."
;     (annotates: subq.b #1,boss1_time(a0) — boss1_time ($3c, declared 2 bytes) = length ($3c))
; [BOSS1.ASM:533] mstno で選ぶ。
;     "Selected by mstno."
;     (annotates: boss1chg (disasm Ani_Eggman))
; [BOSS1.ASM:558] 汗かきエッグマン。
;     "Sweating Eggman."
;     (annotates: boss1chg6 (disasm .facepanic))
; [BOSS1.ASM:561] 表示せず（バーナー用）
;     "Not displayed (for the burner)."
;     (annotates: boss1chg7)
; [BOSS1.ASM:564, 567, 573] バーナー① / ② / ③
;     "Burner 1 / 2 / 3"
; [BOSS1.ASM:570] 黒こげ
;     "Charred."
;     (annotates: boss1chg10)
; [BOSS1.ASM:578-590] ノーマルな飛行船①。 / ノーマルなエッグマン②。 / ノーマルエッグマン。 / 笑うエッグマン① / 笑うエッグマン② / 驚くエッグマン③ / 汗とノーマルエッグマン。 / 黒こげ / バーナー① / バーナー② / 無表示 / バーナー③ / バーナー④
;     "Normal airship ① / normal Eggman ② / normal Eggman / laughing Eggman ① / laughing ② / surprised Eggman ③ / sweat and normal Eggman / charred / burner ① / burner ② / no display / burner ③ / burner ④"
;     (annotates: frames 0–12. The ①②③ suffixes don’t index anything consistently.)
; [BOSS1.ASM:647] 汗！！
;     "Sweat!!"
;     (annotates: sweat piece of boss1sp6)
; [BOSS1.ASM:656] 黒こげ
;     "Charred."
;     (annotates: soot piece of boss1sp7 (count written $01+3))
; [BOSS1.ASM:678] 追加のバックファイア
;     "Additional backfire."
;     (annotates: boss1sp11/12 (disasm .escapeflame1/2))



; ---- begin _incObj/3D Boss - Green Hill (part 1).asm
; ---------------------------------------------------------------------------
; Object 3D - Eggman (GHZ)
; ---------------------------------------------------------------------------

boss1:	; disasm: BossGreenHill
		moveq	#0,d0
		move.b	r_no0(a0),d0
		move.w	BGHZ_Index(pc,d0.w),d1
		jmp	BGHZ_Index(pc,d1.w)
; ===========================================================================
BGHZ_Index:	dc.w BGHZ_Main-BGHZ_Index
		dc.w BGHZ_ShipMain-BGHZ_Index
		dc.w boss1oyaji-BGHZ_Index
		dc.w boss1fire-BGHZ_Index

BGHZ_ObjData:	dc.b 2,	0		; routine counter, animation
		dc.b 4,	1
		dc.b 6,	7
; ===========================================================================

BGHZ_Main:	; Routine 0
		lea	(BGHZ_ObjData).l,a2
		movea.l	a0,a1
		moveq	#2,d1
		bra.s	BGHZ_LoadBoss
; ===========================================================================

BGHZ_Loop:
		jsr	(actwkchk2).l
		bne.s	loc_17772

BGHZ_LoadBoss:
		move.b	(a2)+,r_no0(a1)
		_move.b	#boss1_act,actno(a1)
		move.w	xposi(a0),xposi(a1)
		move.w	yposi(a0),yposi(a1)
		move.l	#boss1pat,patbase(a1)
		move.w	#make_art_tile(ArtTile_Eggman,0,0),sproffset(a1)
		move.b	#4,actflg(a1)
		move.b	#$20,sprhsize(a1)
		move.b	#3,sprpri(a1)
		move.b	(a2)+,mstno(a1)
		move.l	a0,objoff_34(a1)
		dbf	d1,BGHZ_Loop	; repeat sequence 2 more times

loc_17772:
		move.w	xposi(a0),objoff_30(a0)
		move.w	yposi(a0),objoff_38(a0)
		move.b	#$F,colino(a0)
		move.b	#8,colicnt(a0) ; set number of hits to 8

BGHZ_ShipMain:	; Routine 2
		moveq	#0,d0
		move.b	r_no1(a0),d0
		move.w	BGHZ_ShipIndex(pc,d0.w),d1
		jsr	BGHZ_ShipIndex(pc,d1.w)
		lea	(boss1chg).l,a1
		jsr	(patchg).l
		move.b	cddat(a0),d0
		andi.b	#3,d0
		andi.b	#$FC,actflg(a0)
		or.b	d0,actflg(a0)
		jmp	(actionsub).l
; ===========================================================================
BGHZ_ShipIndex:	dc.w BGHZ_ShipStart-BGHZ_ShipIndex
		dc.w BGHZ_MakeBall-BGHZ_ShipIndex
		dc.w BGHZ_ShipMove-BGHZ_ShipIndex
		dc.w loc_17954-BGHZ_ShipIndex
		dc.w loc_1797A-BGHZ_ShipIndex
		dc.w loc_179AC-BGHZ_ShipIndex
		dc.w loc_179F6-BGHZ_ShipIndex
; ===========================================================================

BGHZ_ShipStart:
		move.w	#$100,yspeed(a0) ; move ship down
		bsr.w	speedset_m
		cmpi.w	#boss_ghz_y+$38,objoff_38(a0)
		bne.s	boss_ysub
		move.w	#0,yspeed(a0)	; stop ship
		addq.b	#2,r_no1(a0) ; goto next routine

boss_ysub:	; disasm: loc_177E6
		move.b	objoff_3F(a0),d0
		jsr	(sinset).l
		asr.w	#6,d0
		add.w	objoff_38(a0),d0
		move.w	d0,yposi(a0)
		move.w	objoff_30(a0),xposi(a0)
		addq.b	#2,objoff_3F(a0)
		cmpi.b	#8,r_no1(a0)
		bhs.s	locret_1784A
		tst.b	cddat(a0)
		bmi.s	loc_1784C
		tst.b	colino(a0)
		bne.s	locret_1784A
		tst.b	objoff_3E(a0)
		bne.s	BGHZ_ShipFlash
		move.b	#$20,objoff_3E(a0)	; set number of times for ship to flash
		move.w	#sfx_HitBoss,d0
		jsr	(soundset).l	; play boss damage sound

BGHZ_ShipFlash:
		lea	(colorwk+$22).w,a1 ; load 2nd palette, 2nd entry
		moveq	#0,d0		; move 0 (black) to d0
		tst.w	(a1)
		bne.s	loc_1783C
		move.w	#cWhite,d0	; move 0EEE (white) to d0

loc_1783C:
		move.w	d0,(a1)		; load colour stored in d0
		subq.b	#1,objoff_3E(a0)
		bne.s	locret_1784A
		move.b	#$F,colino(a0)

locret_1784A:
		rts
; ===========================================================================

loc_1784C:
		moveq	#100,d0
		bsr.w	scoreup
		move.b	#8,r_no1(a0)
		move.w	#$B3,objoff_3C(a0)
		rts

; ---- end _incObj/3D Boss - Green Hill (part 1).asm

; ---------------------------------------------------------------------------
; Defeated boss subroutine
; ---------------------------------------------------------------------------

; ||||||||||||||| S U B R O U T I N E |||||||||||||||||||||||||||||||||||||||


; [BOSS1.ASM:137] 飛行船の上にランダムに爆発を起こす。
;     "Set off explosions at random over the airship."
;     (annotates: bossbomb (disasm BossDefeated))
; [BOSS1.ASM:234] （上にある）
;     "(It’s above.)"
;     (annotates: bra.w bossbomb — routine is earlier in the file)
bossbomb:	; disasm: BossDefeated
		move.b	(v_vbla_byte).w,d0
		andi.b	#7,d0
		bne.s	locret_178A2
		jsr	(actwkchk).l
		bne.s	locret_178A2
		_move.b	#yarare2_act,actno(a1)	; load explosion object
		move.w	xposi(a0),xposi(a1)
		move.w	yposi(a0),yposi(a1)
		jsr	(random).l
		move.w	d0,d1
		moveq	#0,d1
		move.b	d0,d1
		lsr.b	#2,d1
		subi.w	#$20,d1
		add.w	d1,xposi(a1)
		lsr.w	#8,d0
		lsr.b	#3,d0
		add.w	d0,yposi(a1)

locret_178A2:
		rts
; End of function BossDefeated

; ---------------------------------------------------------------------------
; Subroutine to move a boss
; ---------------------------------------------------------------------------

; ||||||||||||||| S U B R O U T I N E |||||||||||||||||||||||||||||||||||||||


; [BOSS1.ASM:160] xposi_m & yposi_m を使った移動。
;     "Movement using xposi_m & yposi_m."
;     (annotates: speedset_m (disasm BossMove))
speedset_m:	; disasm: BossMove
		move.l	objoff_30(a0),d2
		move.l	objoff_38(a0),d3
		move.w	xspeed(a0),d0
		ext.l	d0
		asl.l	#8,d0
		add.l	d0,d2
		move.w	yspeed(a0),d0
		ext.l	d0
		asl.l	#8,d0
		add.l	d0,d3
		move.l	d2,objoff_30(a0)
		move.l	d3,objoff_38(a0)
		rts
; End of function BossMove

; ===========================================================================

; ---- begin _incObj/3D Boss - Green Hill (part 2).asm

BGHZ_MakeBall:
		move.w	#-$100,xspeed(a0)
		move.w	#-$40,yspeed(a0)
		bsr.w	speedset_m
		cmpi.w	#boss_ghz_x+$A0,objoff_30(a0)
		bne.s	loc_17916
		move.w	#0,xspeed(a0)
		move.w	#0,yspeed(a0)
		addq.b	#2,r_no1(a0)
		jsr	(actwkchk2).l
		bne.s	loc_17910
		_move.b	#btama_act,actno(a1) ; load swinging ball object
		move.w	objoff_30(a0),xposi(a1)
		move.w	objoff_38(a0),yposi(a1)
		move.l	a0,objoff_34(a1)

loc_17910:
		move.w	#$77,objoff_3C(a0)

loc_17916:
		bra.w	boss_ysub
; ===========================================================================

BGHZ_ShipMove:
		subq.w	#1,objoff_3C(a0)
		bpl.s	BGHZ_Reverse
		addq.b	#2,r_no1(a0)
		move.w	#$40-1,objoff_3C(a0)
		move.w	#$100,xspeed(a0) ; move the ship sideways
		cmpi.w	#boss_ghz_x+$A0,objoff_30(a0)
		bne.s	BGHZ_Reverse
		move.w	#($40*2)-1,objoff_3C(a0)
		move.w	#$40,xspeed(a0)

BGHZ_Reverse:
		btst	#0,cddat(a0)
		bne.s	loc_17950
		neg.w	xspeed(a0)	; reverse direction of the ship

loc_17950:
		bra.w	boss_ysub
; ===========================================================================

loc_17954:
		subq.w	#1,objoff_3C(a0)
		bmi.s	loc_17960
		bsr.w	speedset_m
		bra.s	loc_17976
; ===========================================================================

loc_17960:
		bchg	#0,cddat(a0)
		move.w	#$40-1,objoff_3C(a0)
		subq.b	#2,r_no1(a0)
		move.w	#0,xspeed(a0)

loc_17976:
		bra.w	boss_ysub
; ===========================================================================

loc_1797A:
		subq.w	#1,objoff_3C(a0)
		bmi.s	loc_17984
		bra.w	bossbomb
; ===========================================================================

loc_17984:
		bset	#0,cddat(a0)
		bclr	#7,cddat(a0)
		clr.w	xspeed(a0)
		addq.b	#2,r_no1(a0)
		move.w	#-$26,objoff_3C(a0)
		tst.b	(bossflag).w
		bne.s	locret_179AA
		move.b	#1,(bossflag).w

locret_179AA:
		rts
; ===========================================================================

loc_179AC:
		addq.w	#1,objoff_3C(a0)
		beq.s	loc_179BC
		bpl.s	loc_179C2
		addi.w	#$18,yspeed(a0)
		bra.s	loc_179EE
; ===========================================================================

loc_179BC:
		clr.w	yspeed(a0)
		bra.s	loc_179EE
; ===========================================================================

loc_179C2:
		cmpi.w	#$30,objoff_3C(a0)
		blo.s	loc_179DA
		beq.s	loc_179E0
		cmpi.w	#$38,objoff_3C(a0)
		blo.s	loc_179EE
		addq.b	#2,r_no1(a0)
		bra.s	loc_179EE
; ===========================================================================

loc_179DA:
		subq.w	#8,yspeed(a0)
		bra.s	loc_179EE
; ===========================================================================

loc_179E0:
		clr.w	yspeed(a0)
	if CB_Afterburner
		bsr.w	boss_ignition
	endif
		move.w	#bgm_GHZ,d0
		jsr	(bgmset).l		; play GHZ music

loc_179EE:
		bsr.w	speedset_m
		bra.w	boss_ysub
; ===========================================================================

loc_179F6:
		move.w	#$400,xspeed(a0)
		move.w	#-$40,yspeed(a0)
		cmpi.w	#boss_ghz_end,(scralim_right).w
		beq.s	loc_17A10
		addq.w	#2,(scralim_right).w
		bra.s	loc_17A16
; ===========================================================================

loc_17A10:
		tst.b	actflg(a0)
		bpl.s	BGHZ_ShipDel

loc_17A16:
		bsr.w	speedset_m
		bra.w	boss_ysub
; ===========================================================================

BGHZ_ShipDel:
	if FixBugs
		; We do not want to return to BGHZ_ShipMain, as objects
		; should not queue themselves for display while also being
		; deleted.
		addq.l	#4,sp
	endif
		jmp	(frameout).l
; ===========================================================================

boss1oyaji:	; Routine 4 [disasm: BGHZ_FaceMain]
		moveq	#0,d0
		moveq	#1,d1
		movea.l	objoff_34(a0),a1
		move.b	r_no1(a1),d0
		subq.b	#4,d0
		bne.s	loc_17A3E
		cmpi.w	#boss_ghz_x+$A0,objoff_30(a1)
		bne.s	loc_17A46
		moveq	#4,d1

loc_17A3E:
		subq.b	#6,d0
		bmi.s	loc_17A46
		moveq	#$A,d1
		bra.s	loc_17A5A
; ===========================================================================

loc_17A46:
		tst.b	colino(a1)
		bne.s	loc_17A50
		moveq	#5,d1
		bra.s	loc_17A5A
; ===========================================================================

loc_17A50:
		cmpi.b	#4,(v_player+r_no0).w
		blo.s	loc_17A5A
		moveq	#4,d1

loc_17A5A:
		move.b	d1,mstno(a0)
		subq.b	#2,d0
		bne.s	BGHZ_FaceDisp
		move.b	#6,mstno(a0)
		tst.b	actflg(a0)
		bpl.s	BGHZ_FaceDel

BGHZ_FaceDisp:
		bra.s	BGHZ_Display
; ===========================================================================

BGHZ_FaceDel:
		jmp	(frameout).l
; ===========================================================================

boss1fire:	; Routine 6 [disasm: BGHZ_FlameMain]
		move.b	#7,mstno(a0)
		movea.l	objoff_34(a0),a1
		cmpi.b	#$C,r_no1(a1)
		bne.s	loc_17A96
		move.b	#$B,mstno(a0)
		tst.b	actflg(a0)
		bpl.s	BGHZ_FlameDel
		bra.s	BGHZ_FlameDisp
; ===========================================================================

loc_17A96:
		move.w	xspeed(a1),d0
		beq.s	BGHZ_FlameDisp
		move.b	#8,mstno(a0)

BGHZ_FlameDisp:
		bra.s	BGHZ_Display
; ===========================================================================

BGHZ_FlameDel:
		jmp	(frameout).l
; ===========================================================================

BGHZ_Display:
		movea.l	objoff_34(a0),a1
		move.w	xposi(a1),xposi(a0)
		move.w	yposi(a1),yposi(a0)
		move.b	cddat(a1),cddat(a0)
		lea	(boss1chg).l,a1
		jsr	(patchg).l
		move.b	cddat(a0),d0
		andi.b	#3,d0
		andi.b	#$FC,actflg(a0)
		or.b	d0,actflg(a0)
		jmp	(actionsub).l

; ---- end _incObj/3D Boss - Green Hill (part 2).asm
; ---- begin _incObj/48 Eggman's Swinging Ball.asm
; ---------------------------------------------------------------------------
; Object 48 - ball on a chain that Eggman swings (GHZ)
; ---------------------------------------------------------------------------

; [BOSS1.ASM:185-186] 玉を出す / 玉用のワークを確保。
;     "Put out the ball / Secure a work slot for the ball."
;     (annotates: spawn btama)
; [BOSS1.ASM:389] ボス用の球のアクション。
;     "Action of the boss’s ball."
;     (annotates: btama (disasm BossBall))
; [BOSS1.ASM:401-402] これが鎖の本体になる / 飛行船とのジョイント。
;     "This becomes the main body of the chain / the joint with the airship."
;     (annotates: the btama object itself is the anchor)
btama:	; disasm: BossBall
		moveq	#0,d0
		move.b	r_no0(a0),d0
		move.w	GBall_Index(pc,d0.w),d1
		jmp	GBall_Index(pc,d1.w)
; ===========================================================================
GBall_Index:	dc.w GBall_Main-GBall_Index
		dc.w GBall_Base-GBall_Index
		dc.w GBall_Display2-GBall_Index
		dc.w loc_17C68-GBall_Index
		dc.w GBall_ChkVanish-GBall_Index
; ===========================================================================

GBall_Main:	; Routine 0
		addq.b	#2,r_no0(a0)
		move.w	#$4080,direc(a0)
		move.w	#-$200,objoff_3E(a0)
		move.l	#boss2pat,patbase(a0)
		move.w	#make_art_tile(ArtTile_Eggman_Weapons,0,0),sproffset(a0)
		lea	userflag(a0),a2
		move.b	#0,(a2)+
		moveq	#5,d1
		movea.l	a0,a1
		bra.s	loc_17B60
; ===========================================================================

GBall_MakeLinks:
		jsr	(actwkchk2).l
		bne.s	GBall_MakeBall
		move.w	xposi(a0),xposi(a1)
		move.w	yposi(a0),yposi(a1)
		_move.b	#btama_act,actno(a1) ; load chain link object
		move.b	#6,r_no0(a1)
		move.l	#burankopat,patbase(a1)
		move.w	#make_art_tile(ArtTile_GHZ_MZ_Swing,0,0),sproffset(a1)
		move.b	#1,patno(a1)
		addq.b	#1,userflag(a0)

loc_17B60:
		move.w	a1,d5
		subi.w	#playerwk&$FFFF,d5
		lsr.w	#object_size_bits,d5
		andi.w	#$7F,d5
		move.b	d5,(a2)+
		move.b	#4,actflg(a1)
		move.b	#8,sprhsize(a1)
		move.b	#6,sprpri(a1)
		move.l	objoff_34(a0),objoff_34(a1)
		dbf	d1,GBall_MakeLinks ; repeat sequence 5 more times

GBall_MakeBall:
		move.b	#8,r_no0(a1)
		move.l	#ballpat,patbase(a1) ; load different mappings for final link
		move.w	#make_art_tile(ArtTile_GHZ_Giant_Ball,2,0),sproffset(a1) ; use different graphics
		move.b	#1,patno(a1)
		move.b	#5,sprpri(a1)
		move.b	#$81,colino(a1) ; make object hurt Sonic
		rts
; ===========================================================================

GBall_PosData:	dc.b 0,	$10, $20, $30, $40, $60	; y-position data for links and giant ball

; ===========================================================================

GBall_Base:	; Routine 2
		lea	(GBall_PosData).l,a3
		lea	userflag(a0),a2
		moveq	#0,d6
		move.b	(a2)+,d6

loc_17BC6:
		moveq	#0,d4
		move.b	(a2)+,d4
		lsl.w	#object_size_bits,d4
		addi.l	#playerwk&$FFFFFF,d4
		movea.l	d4,a1
		move.b	(a3)+,d0
		cmp.b	objoff_3C(a1),d0
		beq.s	loc_17BE0
		addq.b	#1,objoff_3C(a1)

loc_17BE0:
		dbf	d6,loc_17BC6

		cmp.b	objoff_3C(a1),d0
		bne.s	loc_17BFA
		movea.l	objoff_34(a0),a1
		cmpi.b	#6,r_no1(a1)
		bne.s	loc_17BFA
		addq.b	#2,r_no0(a0)

loc_17BFA:
		cmpi.w	#$20,objoff_32(a0)
		beq.s	GBall_Display
		addq.w	#1,objoff_32(a0)

GBall_Display:
		bsr.w	sub_17C2A
		move.b	direc(a0),d0
		jsr	(burankoposiset2).l
		jmp	(actionsub).l
; ===========================================================================

GBall_Display2:	; Routine 4
		bsr.w	sub_17C2A
		jsr	(burankoposiset).l
		jmp	(actionsub).l

; ||||||||||||||| S U B R O U T I N E |||||||||||||||||||||||||||||||||||||||


sub_17C2A:
		movea.l	objoff_34(a0),a1
		addi.b	#$20,patcnt(a0)
		bcc.s	loc_17C3C
		bchg	#0,patno(a0)

loc_17C3C:
		move.w	xposi(a1),objoff_3A(a0)
		move.w	yposi(a1),d0
		add.w	objoff_32(a0),d0
		move.w	d0,objoff_38(a0)
		move.b	cddat(a1),cddat(a0)
		tst.b	cddat(a1)
		bpl.s	locret_17C66
		_move.b	#yarare2_act,actno(a0)
		move.b	#0,r_no0(a0)

locret_17C66:
		rts
; End of function sub_17C2A

; ===========================================================================

loc_17C68:	; Routine 6
		movea.l	objoff_34(a0),a1
		tst.b	cddat(a1)
		bpl.s	GBall_Display3
		_move.b	#yarare2_act,actno(a0)
		move.b	#0,r_no0(a0)

GBall_Display3:
		jmp	(actionsub).l
; ===========================================================================

GBall_ChkVanish:; Routine 8
		moveq	#0,d0
		tst.b	patno(a0)
		bne.s	GBall_Vanish
		addq.b	#1,d0

GBall_Vanish:
		move.b	d0,patno(a0)
		movea.l	objoff_34(a0),a1
		tst.b	cddat(a1)
		bpl.s	GBall_Display4
		move.b	#0,colino(a0)
		bsr.w	bossbomb
		subq.b	#1,objoff_3C(a0)
		bpl.s	GBall_Display4
		move.b	#yarare2_act,actno(a0)
		move.b	#0,r_no0(a0)

GBall_Display4:
		jmp	(actionsub).l

; ---- end _incObj/48 Eggman's Swinging Ball.asm
		include	"_anim/Eggman.asm"
; [BOSS1.ASM:577] 解説
;     "Commentary (column heading)."
;     (annotates: boss1pat (disasm Map_Eggman))
boss1pat:	include	"_maps/Eggman.asm"	; disasm: Map_Eggman
boss1sp3 = Map_Eggman_internal.facelaugh1
boss1sp4 = Map_Eggman_internal.facelaugh2
; [BOSS1.ASM:693-700] 鎖のジョイント ① / ② / 絆創膏。 / シーソー爆弾のノズル。 / 火の玉のノズル。 / 針。 / 脚のつけね。 / 脚。
;     "Chain joint ① / ② / sticking plaster (band-aid) / seesaw-bomb nozzle / fireball nozzle / needle / base of the leg / leg"
;     (annotates: boss2pat = disasm Map_BossItems (.chainanchor1/2, .cross, .widepipe, .pipe, .spike, .legmask, .legs). 702-742 repeat these names as frame labels.)
boss2pat:	include	"_maps/Boss Items.asm"	; disasm: Map_BossItems

	if CB_Afterburner
; One ignition burst on the transition to the escape state.
boss_ignition:
		jsr	(actwkchk).l
		bne.s	.full
		move.b	#yarare2_act,actno(a1)
		move.w	xposi(a0),xposi(a1)
		subi.w	#34,xposi(a1)
		move.w	yposi(a0),yposi(a1)
		addq.w	#7,yposi(a1)
.full:
		rts
	endif
