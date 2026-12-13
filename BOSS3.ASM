; ===========================================================================
; BOSS3.ASM
; Original file date 1991-04-29, ROM range 0189E0-019067 (REV01)
; Layout per The Sonic Code Book, Appendix A (Module Map).
; ===========================================================================
; ---------------------------------------------------------------------------
; Translated developer comments from the original BOSS3.ASM
; (The Sonic Code Book, Appendices N/O). Line numbers are the original file's.
; Comments tied to a known label are placed inline above that label instead.
; ---------------------------------------------------------------------------
; [BOSS3.ASM:16] ワークアサイン
;     "Work assignment."
; [BOSS3.ASM:17, 19] 基本になるポジション。 / 〃
;     "Base position (ditto)."
;     (annotates: xposi_m, yposi_m)
; [BOSS3.ASM:20-22] 汎用タイマー。 / ダメージングカウント用。 / ＳＩＮムーブ用。
;     "General timer / for the damage count / for the SIN move"
; [BOSS3.ASM:24] 沸き上がる火の玉用のタイマー。
;     "Timer for the welling-up fireballs."
;     (annotates: canon_cnt equ $34 (same offset as actwkadr; only the body uses it))
; [BOSS3.ASM:26-27] $19f0,xposi(a1) ;ボス３出現位置。
;     "Boss 3 appearance position."
;     (annotates: commented note)
; [BOSS3.ASM:28-29] 振動時の右端と 左端のポジション。
;     "Right-end and left-end positions during the oscillation."
;     (annotates: x_stop_right $1910, x_stop_left $1830)
; [BOSS3.ASM:31] 左右の振幅 224($e0)dots.
;     "Left-right amplitude 224 ($E0) dots."
;     (annotates: correct)
; [BOSS3.ASM:33] 左右の振幅の中心 $18a0
;     "Centre of the swing, $18A0."
;     (annotates: x_center (unused))
; [BOSS3.ASM:34] 火の球を消す位置。
;     "Position at which the fireball is erased."
;     (annotates: right_edge)
; [BOSS3.ASM:36] 左右の端で上昇する高さ。(偶数の事！)
;     "Height it rises at the left/right ends. (Must be even!)"
;     (annotates: go_up_hight (sic) — only feeds y_stop_lower, which is never used: dead constant)
; [BOSS3.ASM:37-38] 上限 / 下限
;     "Upper / lower limit."
; [BOSS3.ASM:39] 振動時の上向きの加速度の大きさ。
;     "Size of the upward acceleration during the swing."
;     (annotates: up_G)
; [BOSS3.ASM:40] 〃 下向きの速度の大きさ。
;     "(ditto) size of the downward velocity."
;     (annotates: down_V)
; [BOSS3.ASM:41] 振動時の横向きの速度の大きさ。
;     "Size of the horizontal velocity during the swing."
;     (annotates: horizon_V)
; [BOSS3.ASM:42] 端で上昇する速度。
;     "Speed of rising at the ends."
;     (annotates: edge_sp)
; [BOSS3.ASM:43-44] 沸き上がり火の玉の左の限界。 / 下の限界。
;     "Left / bottom limit of the welling-up fireballs."
;     (annotates: canon_left, canon_btm)
; [BOSS3.ASM:45] ボスが落ちる限界。
;     "Limit to which the boss falls."
;     (annotates: b3_fall_limit)
; [BOSS3.ASM:49] ＺＯＮＥ３（Ｍａｒｂｌｅ Ｚｏｎｅ）ボスのアクション。
;     "Boss action for ZONE 3 (Marble Zone)."
; [BOSS3.ASM:63, 70] ノズル / ノズル mstno はダミー。
;     "Nozzle / nozzle: mstno is a dummy."
;     (annotates: 5th part)
; [BOSS3.ASM:74, 107] ボス３初期化。 / ボス３のアクション。
;     ""
; [BOSS3.ASM:123-127] 右端から出てくる。 / 左右に振る。 / 爆発する。 / 落ちる。 / 逃げる。
;     "Comes out from the right edge / swings left-right / explodes / falls / flees"
;     (annotates: r_no1 table)
; [BOSS3.ASM:130] ボス３登場。
;     "Boss 3 enters."
; [BOSS3.ASM:138-139] 縦スピードを設定。 / 横スピードを設定。
;     "Set the vertical / horizontal speed."
; [BOSS3.ASM:141-142] 所定の位置まで 移動したか？
;     "Has it moved to the set position?"
; [BOSS3.ASM:144] 次のアクション（振り子）用。
;     "For the next action (pendulum)."
;     (annotates: clr.b r_no2)
; [BOSS3.ASM:145] スピードをクリア。
;     "Clear the speed."
; [BOSS3.ASM:148] 飛び上がる火の玉発生用。
;     "For spawning the leaping fireballs."
;     (annotates: random canon_cnt)
; [BOSS3.ASM:151] ボス３の共通部分。
;     "Boss 3’s common part."
;     (annotates: (166: blink time 40, not 32))
; [BOSS3.ASM:192-198] 振り子の動き。 / 右から左へ。 / 上昇する。 / 左から右へ。 / 上昇する。
;     "Pendulum motion / right to left / rise / left to right / rise"
;     (annotates: r_no2 sub-states)
; [BOSS3.ASM:205] 要らないかもしれない。
;     "Might not be needed."
;     (annotates: andi.b #word*3,r_no2(a0) — it is needed: go_up_edge advances r_no2 from 6 to 8 and the AND wraps it to 0)
; [BOSS3.ASM:214] 左右に振る
;     "Swing left and right."
;     (annotates: swing)
; [BOSS3.ASM:218] 初回か？
;     "First time?"
; [BOSS3.ASM:221] 調整用スピード。（下向き）
;     "Adjustment speed (downward)."
; [BOSS3.ASM:226] スピードは上向き。
;     "Speed is upward."
; [BOSS3.ASM:229] 位置補正用の移動。
;     "Movement for position correction."
; [BOSS3.ASM:231-232] 初めてのスピード設定。(右) / 基本になる降下スピード。
;     "First speed setting (right) / base descent speed"
; [BOSS3.ASM:235] 左向きスピード。
;     "Leftward speed."
; [BOSS3.ASM:238-239] ダメージ中か？ / ダメージ中。
;     "Damaged? / Damaged."
;     (annotates: cmpi.b #40-16,boss3_flag — freezes for the first 16 of the 40 blink frames)
; [BOSS3.ASM:240-241] アクションの移動。 / 加速度をセット。
;     "Action movement / set the acceleration"
; [BOSS3.ASM:244-245] ここで下の溶岩から 火の玉を発生させる。
;     "Here, spawn fireballs from the lava below."
;     (annotates: fire_act)
; [BOSS3.ASM:256] get 00 or 01 (English)
;     ""
;     (annotates: lsr.b #07,d1 — result never used (userflag is then set to a fixed $00ff))
; [BOSS3.ASM:262] 次回発生用。
;     "For the next spawn."
; [BOSS3.ASM:264] 方向を判断。
;     "Judge the direction."
; [BOSS3.ASM:268, 274] 右端に到達したのか。 / 左端に到達したのか。
;     "Reached the right / left end?"
; [BOSS3.ASM:278] 到達したので次のモードへ。
;     "Reached it, so to the next mode."
; [BOSS3.ASM:280] 通りすぎたか？
;     "Overshot?"
; [BOSS3.ASM:284] 速度設定。
;     "Speed setting."
;     (annotates: on addq.b #word,r_no2 (misplaced comment))
; [BOSS3.ASM:289-298] 上昇する / 上昇しきったか？ / 上昇しきった。
;     "Rise / fully risen? / fully risen"
;     (annotates: go_up_edge)
; [BOSS3.ASM:301-303] 静止する。 / 静止する時間。 / 向きを反転。
;     "Hold still / time to hold still (80) / reverse direction"
; [BOSS3.ASM:306] 火の玉を落とす。
;     "Drop a fireball."
;     (annotates: spawns b3fire_act)
; [BOSS3.ASM:316] タイマー減算。
;     "Timer decrement."
; [BOSS3.ASM:324, 346, 390] ボス３爆発 / ボス３落下 / ボス３逃避行
;     "Boss 3 explosion / fall / escape (逃避行 = “flight”, a literary word, as in an elopement)"
; [BOSS3.ASM:328] ?die で設定してある。
;     "It’s set in ?die."
; [BOSS3.ASM:339] なにかを伝える。
;     "Tells [someone] something."
;     (annotates: move.b #1,bossflag — the author doesn’t say what (level events unlock the camera on it). Repeated in BOSS4:360, BOSS5:428.)
; [BOSS3.ASM:340] 落下のため。
;     "For the fall."
; [BOSS3.ASM:354] 落ちる限界か？
;     "At the fall limit?"
; [BOSS3.ASM:382] BGM No.
;     ""
;     (annotates: #$83)
; [BOSS3.ASM:421] 移動中か？
;     "Moving?"
;     (annotates: face logic)
; [BOSS3.ASM:423] 端で上昇中か？
;     "Rising at an end?"
; [BOSS3.ASM:425] しかも最上位点で待っているのか？
;     "And waiting at the very top, too?"
;     (annotates: → laughing face while it drops the fireball)
; [BOSS3.ASM:500] 飛行船のノズル。
;     "The airship’s nozzle."
;     (annotates: boss3nozzle)
; [BOSS3.ASM:511] スプライト表示用。
;     "For the sprite display."
;     (annotates: boss2pat, patno 4)
; [BOSS3.ASM:531-534] 初期設定。 0 / 走る炎。 2 / 燃え移る炎。 4 / 消滅 5
;     "Initial setup / running flame / spreading flame (fire that “catches” onto things) / vanish"
;     (annotates: index comment 5 should be 6)
; [BOSS3.ASM:536-537] 発生 / ステータスセット。
;     "Spawn / set status"
; [BOSS3.ASM:539] パターンベースアドレス。
;     "Pattern base address."
; [BOSS3.ASM:543] 恐らく要らない。
;     "Probably not needed."
;     (annotates: yposi_m set at init (it is overwritten in b3f_dupe, so true))
; [BOSS3.ASM:544] 横のサイズ。
;     "Horizontal size."
; [BOSS3.ASM:546, 551] for r_no0 of mother / of child (English)
;     ""
; [BOSS3.ASM:554] ちろちろ用。
;     "For the flickering. (ちろちろ = small flame flickering)"
;     (annotates: initial 30-frame delay)
; [BOSS3.ASM:555] シュボッ。
;     "Shubo!” (whoosh of ignition)"
;     (annotates: sound $AE)
; [BOSS3.ASM:565] 加速度に影響されない移動。
;     "Movement not affected by acceleration (gravity)."
;     (annotates: speedset2)
; [BOSS3.ASM:568] フレームアウトのチェック。
;     "Frame-out check."
; [BOSS3.ASM:576] b3f == "boss 3 fire". (English)
;     ""
; [BOSS3.ASM:577-580] 落ちる。 / 左右に分かれる。 / 子を生みながら走る。 / 再び落ちる。そして消える
;     "Fall / split left and right / run while giving birth to children / fall again, and then vanish"
;     (annotates: r_no1 table)
; [BOSS3.ASM:587, 593] 上向きだ！！ / 下向きだ！！
;     "It’s facing up!! / facing down!!"
;     (annotates: bset #cd_up / bclr #cd_down)
; [BOSS3.ASM:590] コリジョン発生。
;     "Collision on."
; [BOSS3.ASM:592, 678] 加速だ！！
;     "Accelerate!!"
; [BOSS3.ASM:594, 647, 688] 地面とのコリジョンだ / コリジョンだ
;     "Collision with the ground!"
;     (annotates: emycol_d)
; [BOSS3.ASM:597, 627, 668] モードチェンジ。
;     "Mode change."
; [BOSS3.ASM:607, 696, 707] プライオリティを上げる。
;     "Raise the priority."
;     (annotates: bset #7,sproffset)
; [BOSS3.ASM:608, 624] 横の移動速度 ＋ / －
;     "Horizontal speed + / −"
; [BOSS3.ASM:610] 基本位置を保持。
;     "Keep the base position."
; [BOSS3.ASM:612] ３回落ちる。
;     "Falls 3 times."
; [BOSS3.ASM:613] 分身を発生させる。
;     "Spawn a double (分身 = ninja-style clone)."
; [BOSS3.ASM:619-621] ステータスを そっくり コピーする。
;     "Copy the status exactly."
; [BOSS3.ASM:625] 分身もモードチェンジ。
;     "The double changes mode too."
; [BOSS3.ASM:631, 634] 子どもを作る。 / 火の玉を残す。
;     "Make a child / leave a fireball behind"
;     (annotates: make_child)
; [BOSS3.ASM:639] 上位$00 下位$34
;     "Upper $00, lower $34."
;     (annotates: move.w #103,userflag(a1) — stale: 103 = $0067, lower byte is $67 (disasm move.w #$67,obSubtype(a1)); the child’s burn time was presumably retuned from $34 (inference))
; [BOSS3.ASM:644] 子を生みながら走る。
;     "Run while giving birth to children."
;     (annotates: b3f_walk)
; [BOSS3.ASM:649] ブロックの上から落ちた。
;     "Fell off the block."
; [BOSS3.ASM:651] 画面外に出たかを判断。
;     "Judge whether it went off screen."
; [BOSS3.ASM:656-658] 基本ポジションと現在のポジションを比較して、違っていて、かつ16ドットの倍数ならば落とす。
;     "Compare the base and current positions; if they differ and it’s a multiple of 16 dots, drop [a child]."
;     (annotates: tests bit 4 change)
; [BOSS3.ASM:663] 最落下用。
;     "For the re-fall (最 is a typo for 再)."
; [BOSS3.ASM:671] こいつは子供と同じになる。
;     "This guy becomes the same as a child."
; [BOSS3.ASM:686] プライオリティを戻す。
;     "Restore the priority."
; [BOSS3.ASM:691] もう何回落ちたかな？
;     "How many times has it fallen now, I wonder?"
; [BOSS3.ASM:693] 縦には動かさない。
;     "Don’t move it vertically."
; [BOSS3.ASM:697] もう一度落ちろ！
;     "Fall once more!"
; [BOSS3.ASM:704] 子のアクション。
;     "The child’s action."
; [BOSS3.ASM:710] 燃えつきの後 r_no0+=2
;     "After it burns out, r_no0 += 2."
; [BOSS3.ASM:711-712] 位置の調整。 / コリジョンを無くす。
;     "Adjust position / remove collision"
; [BOSS3.ASM:717] 消滅。
;     "Vanish."


; ---- begin _incObj/73 Boss - Marble.asm
; ---------------------------------------------------------------------------
; Object 73 - Eggman (MZ)
; ---------------------------------------------------------------------------

boss3:	; disasm: BossMarble
		moveq	#0,d0
		move.b	r_no0(a0),d0
		move.w	BossMarble_Index(pc,d0.w),d1
		jmp	BossMarble_Index(pc,d1.w)
; ===========================================================================
BossMarble_Index:
		dc.w BossMarble_Main-BossMarble_Index
		dc.w BossMarble_ShipMain-BossMarble_Index
		dc.w BossMarble_FaceMain-BossMarble_Index
		dc.w BossMarble_FlameMain-BossMarble_Index
		dc.w BossMarble_TubeMain-BossMarble_Index

BossMarble_ObjData:
		dc.b 2,	0, 4		; routine number, animation, priority
		dc.b 4,	1, 4
		dc.b 6,	7, 4
		dc.b 8,	0, 3
; ===========================================================================

BossMarble_Main:	; Routine 0
		move.w	xposi(a0),objoff_30(a0)
		move.w	yposi(a0),objoff_38(a0)
		move.b	#$F,colino(a0)
		move.b	#8,colicnt(a0) ; set number of hits to 8
		lea	BossMarble_ObjData(pc),a2
		movea.l	a0,a1
		moveq	#3,d1
		bra.s	BossMarble_LoadBoss
; ===========================================================================

BossMarble_Loop:
		jsr	(actwkchk2).l
		bne.s	BossMarble_ShipMain
		_move.b	#boss3_act,actno(a1)
		move.w	xposi(a0),xposi(a1)
		move.w	yposi(a0),yposi(a1)

BossMarble_LoadBoss:
		bclr	#0,cddat(a0)
		clr.b	r_no1(a1)
		move.b	(a2)+,r_no0(a1)
		move.b	(a2)+,mstno(a1)
		move.b	(a2)+,sprpri(a1)
		move.l	#boss1pat,patbase(a1)
		move.w	#make_art_tile(ArtTile_Eggman,0,0),sproffset(a1)
		move.b	#4,actflg(a1)
		move.b	#$20,sprhsize(a1)
		move.l	a0,objoff_34(a1)
		dbf	d1,BossMarble_Loop	; repeat sequence 3 more times

BossMarble_ShipMain:	; Routine 2
		moveq	#0,d0
		move.b	r_no1(a0),d0
		move.w	BossMarble_ShipIndex(pc,d0.w),d1
		jsr	BossMarble_ShipIndex(pc,d1.w)
		lea	(boss1chg).l,a1
		jsr	(patchg).l
		moveq	#3,d0
		and.b	cddat(a0),d0
		andi.b	#$FC,actflg(a0)
		or.b	d0,actflg(a0)
		jmp	(actionsub).l
; ===========================================================================
BossMarble_ShipIndex:
		dc.w loc_18302-BossMarble_ShipIndex
		dc.w loc_183AA-BossMarble_ShipIndex
		dc.w loc_184F6-BossMarble_ShipIndex
		dc.w loc_1852C-BossMarble_ShipIndex
		dc.w loc_18582-BossMarble_ShipIndex
; ===========================================================================

loc_18302:
		move.b	objoff_3F(a0),d0
		addq.b	#2,objoff_3F(a0)
		jsr	(sinset).l
		asr.w	#2,d0
		move.w	d0,yspeed(a0)
		move.w	#-$100,xspeed(a0)
		bsr.w	speedset_m
		cmpi.w	#boss_mz_x+$110,objoff_30(a0)
		bne.s	loc_18334
		addq.b	#2,r_no1(a0)
		clr.b	userflag(a0)
		clr.l	xspeed(a0)

loc_18334:
		jsr	(random).l
		move.b	d0,objoff_34(a0)

loc_1833E:
		move.w	objoff_38(a0),yposi(a0)
		move.w	objoff_30(a0),xposi(a0)
		cmpi.b	#4,r_no1(a0)
		bhs.s	locret_18390
		tst.b	cddat(a0)
		bmi.s	loc_18392
		tst.b	colino(a0)
		bne.s	locret_18390
		tst.b	objoff_3E(a0)
		bne.s	loc_18374
		move.b	#$28,objoff_3E(a0)
		move.w	#sfx_HitBoss,d0
		jsr	(soundset).l	; play boss damage sound

loc_18374:
		lea	(colorwk+$22).w,a1
		moveq	#0,d0
		tst.w	(a1)
		bne.s	loc_18382
		move.w	#cWhite,d0

loc_18382:
		move.w	d0,(a1)
		subq.b	#1,objoff_3E(a0)
		bne.s	locret_18390
		move.b	#$F,colino(a0)

locret_18390:
		rts
; ===========================================================================

loc_18392:
		moveq	#100,d0
		bsr.w	scoreup
		move.b	#4,r_no1(a0)
		move.w	#$B4,objoff_3C(a0)
		clr.w	xspeed(a0)
		rts
; ===========================================================================

loc_183AA:
		moveq	#0,d0
		move.b	userflag(a0),d0
		move.w	off_183C2(pc,d0.w),d0
		jsr	off_183C2(pc,d0.w)
		andi.b	#6,userflag(a0)
		bra.w	loc_1833E
; ===========================================================================
off_183C2:	dc.w loc_183CA-off_183C2
		dc.w BossMarble_MakeLava2-off_183C2
		dc.w loc_183CA-off_183C2
		dc.w BossMarble_MakeLava2-off_183C2
; ===========================================================================

loc_183CA:
		tst.w	xspeed(a0)
		bne.s	loc_183FE
		moveq	#$40,d0
		cmpi.w	#boss_mz_y+$1C,objoff_38(a0)
		beq.s	loc_183E6
		bcs.s	loc_183DE
		neg.w	d0

loc_183DE:
		move.w	d0,yspeed(a0)
		bra.w	speedset_m
; ===========================================================================

loc_183E6:
		move.w	#$200,xspeed(a0)
		move.w	#$100,yspeed(a0)
		btst	#0,cddat(a0)
		bne.s	loc_183FE
		neg.w	xspeed(a0)

loc_183FE:
		cmpi.b	#$18,objoff_3E(a0)
		bhs.s	BossMarble_MakeLava
		bsr.w	speedset_m
		subq.w	#4,yspeed(a0)

BossMarble_MakeLava:
		subq.b	#1,objoff_34(a0)
		bcc.s	loc_1845C
		jsr	(actwkchk).l
		bne.s	loc_1844A
		_move.b	#fire_act,actno(a1) ; load lava ball object
		move.w	#boss_mz_y+$D8,yposi(a1)	; set Y position
		jsr	(random).l
		andi.l	#$FFFF,d0
		divu.w	#$50,d0
		swap	d0
		addi.w	#boss_mz_x+$78,d0
		move.w	d0,xposi(a1)
		lsr.b	#7,d1
		move.w	#$FF,userflag(a1)

loc_1844A:
		jsr	(random).l
		andi.b	#$1F,d0
		addi.b	#$40,d0
		move.b	d0,objoff_34(a0)

loc_1845C:
		btst	#0,cddat(a0)
		beq.s	loc_18474
		cmpi.w	#boss_mz_x+$110,objoff_30(a0)
		blt.s	locret_1849C
		move.w	#boss_mz_x+$110,objoff_30(a0)
		bra.s	loc_18482
; ===========================================================================

loc_18474:
		cmpi.w	#boss_mz_x+$30,objoff_30(a0)
		bgt.s	locret_1849C
		move.w	#boss_mz_x+$30,objoff_30(a0)

loc_18482:
		clr.w	xspeed(a0)
		move.w	#-$180,yspeed(a0)
		cmpi.w	#boss_mz_y+$1C,objoff_38(a0)
		bhs.s	loc_18498
		neg.w	yspeed(a0)

loc_18498:
		addq.b	#2,userflag(a0)

locret_1849C:
		rts
; ===========================================================================

BossMarble_MakeLava2:
		bsr.w	speedset_m
		move.w	objoff_38(a0),d0
		subi.w	#boss_mz_y+$1C,d0
		bgt.s	locret_184F4
		move.w	#boss_mz_y+$1C,d0
		tst.w	yspeed(a0)
		beq.s	loc_184EA
		clr.w	yspeed(a0)
		move.w	#$50,objoff_3C(a0)
		bchg	#0,cddat(a0)
		jsr	(actwkchk).l
		bne.s	loc_184EA
		move.w	objoff_30(a0),xposi(a1)
		move.w	objoff_38(a0),yposi(a1)
		addi.w	#$18,yposi(a1)
		move.b	#b3fire_act,actno(a1)	; load lava ball object
		move.b	#1,userflag(a1)

loc_184EA:
		subq.w	#1,objoff_3C(a0)
		bne.s	locret_184F4
		addq.b	#2,userflag(a0)

locret_184F4:
		rts
; ===========================================================================

loc_184F6:
		subq.w	#1,objoff_3C(a0)
		bmi.s	loc_18500
		bra.w	bossbomb
; ===========================================================================

loc_18500:
		bset	#0,cddat(a0)
		bclr	#7,cddat(a0)
		clr.w	xspeed(a0)
		addq.b	#2,r_no1(a0)
		move.w	#-$26,objoff_3C(a0)
		tst.b	(bossflag).w
		bne.s	locret_1852A
		move.b	#1,(bossflag).w
		clr.w	yspeed(a0)

locret_1852A:
		rts
; ===========================================================================

loc_1852C:
		addq.w	#1,objoff_3C(a0)
		beq.s	loc_18544
		bpl.s	loc_1854E
		cmpi.w	#boss_mz_y+$60,objoff_38(a0)
		bhs.s	loc_18544
		addi.w	#$18,yspeed(a0)
		bra.s	loc_1857A
; ===========================================================================

loc_18544:
		clr.w	yspeed(a0)
		clr.w	objoff_3C(a0)
		bra.s	loc_1857A
; ===========================================================================

loc_1854E:
		cmpi.w	#$30,objoff_3C(a0)
		blo.s	loc_18566
		beq.s	loc_1856C
		cmpi.w	#$38,objoff_3C(a0)
		blo.s	loc_1857A
		addq.b	#2,r_no1(a0)
		bra.s	loc_1857A
; ===========================================================================

loc_18566:
		subq.w	#8,yspeed(a0)
		bra.s	loc_1857A
; ===========================================================================

loc_1856C:
		clr.w	yspeed(a0)
	if CB_Afterburner
		bsr.w	boss_ignition
	endif
		move.w	#bgm_MZ,d0
		jsr	(bgmset).l		; play MZ music

loc_1857A:
		bsr.w	speedset_m
		bra.w	loc_1833E
; ===========================================================================

loc_18582:
		move.w	#$500,xspeed(a0)
		move.w	#-$40,yspeed(a0)
		cmpi.w	#boss_mz_end,(scralim_right).w
		bhs.s	loc_1859C
		addq.w	#2,(scralim_right).w
		bra.s	loc_185A2
; ===========================================================================

loc_1859C:
		tst.b	actflg(a0)
		bpl.s	BossMarble_ShipDel

loc_185A2:
		bsr.w	speedset_m
		bra.w	loc_1833E
; ===========================================================================

BossMarble_ShipDel:
	if FixBugs
		addq.l	#4,sp
	endif
		jmp	(frameout).l
; ===========================================================================

BossMarble_FaceMain:	; Routine 4
		moveq	#0,d0
		moveq	#1,d1
		movea.l	objoff_34(a0),a1
		move.b	r_no1(a1),d0
		subq.w	#2,d0
		bne.s	loc_185D2
		btst	#1,userflag(a1)
		beq.s	loc_185DA
		tst.w	yspeed(a1)
		bne.s	loc_185DA
		moveq	#4,d1
		bra.s	loc_185EE
; ===========================================================================

loc_185D2:
		subq.b	#2,d0
		bmi.s	loc_185DA
		moveq	#$A,d1
		bra.s	loc_185EE
; ===========================================================================

loc_185DA:
		tst.b	colino(a1)
		bne.s	loc_185E4
		moveq	#5,d1
		bra.s	loc_185EE
; ===========================================================================

loc_185E4:
		cmpi.b	#4,(v_player+r_no0).w
		blo.s	loc_185EE
		moveq	#4,d1

loc_185EE:
		move.b	d1,mstno(a0)
		subq.b	#4,d0
		bne.s	loc_18602
		move.b	#6,mstno(a0)
		tst.b	actflg(a0)
		bpl.s	BossMarble_FaceDel

loc_18602:
		bra.s	BossMarble_Display
; ===========================================================================

BossMarble_FaceDel:
		jmp	(frameout).l
; ===========================================================================

BossMarble_FlameMain:; Routine 6
		move.b	#7,mstno(a0)
		movea.l	objoff_34(a0),a1
		cmpi.b	#8,r_no1(a1)
		blt.s	loc_1862A
		move.b	#$B,mstno(a0)
		tst.b	actflg(a0)
		bpl.s	BossMarble_FlameDel
		bra.s	loc_18636
; ===========================================================================

loc_1862A:
		tst.w	xspeed(a1)
		beq.s	loc_18636
		move.b	#8,mstno(a0)

loc_18636:
		bra.s	BossMarble_Display
; ===========================================================================

BossMarble_FlameDel:
		jmp	(frameout).l
; ===========================================================================

BossMarble_Display:
		lea	(boss1chg).l,a1
		jsr	(patchg).l

loc_1864A:
		movea.l	objoff_34(a0),a1
		move.w	xposi(a1),xposi(a0)
		move.w	yposi(a1),yposi(a0)
		move.b	cddat(a1),cddat(a0)
		moveq	#3,d0
		and.b	cddat(a0),d0
		andi.b	#$FC,actflg(a0)
		or.b	d0,actflg(a0)
		jmp	(actionsub).l
; ===========================================================================

BossMarble_TubeMain:	; Routine 8
		movea.l	objoff_34(a0),a1
		cmpi.b	#8,r_no1(a1)
		bne.s	loc_18688
		tst.b	actflg(a0)
		bpl.s	BossMarble_TubeDel

loc_18688:
		move.l	#boss2pat,patbase(a0)
		move.w	#make_art_tile(ArtTile_Eggman_Weapons,1,0),sproffset(a0)
		move.b	#4,patno(a0)
		bra.s	loc_1864A
; ===========================================================================

BossMarble_TubeDel:
		jmp	(frameout).l

; ---- end _incObj/73 Boss - Marble.asm
; ---- begin _incObj/74 MZ Boss Fire.asm
; ---------------------------------------------------------------------------
; Object 74 - lava that Eggman drops (MZ)
; ---------------------------------------------------------------------------

; [BOSS3.ASM:520] ＺＯＮＥ３（Ｍａｒｂｌｅ Ｚｏｎｅ）ボスの落とす火の玉。
;     "The fireball the Zone 3 boss drops."
;     (annotates: b3fire (disasm BossFire, 74 MZ Boss Fire))
b3fire:	; disasm: BossFire
		moveq	#0,d0
		move.b	r_no0(a0),d0
		move.w	BossFire_Index(pc,d0.w),d0
	if FixBugs
		; DisplaySprite has been moved to avoid a display-after-free bug.
		jmp	BossFire_Index(pc,d0.w)
	else
		jsr	BossFire_Index(pc,d0.w)
		jmp	(actionsub).l
	endif
; ===========================================================================
BossFire_Index:	dc.w BossFire_Main-BossFire_Index
		dc.w BossFire_Action-BossFire_Index
		dc.w loc_18886-BossFire_Index
		dc.w BossFire_Delete3-BossFire_Index
; ===========================================================================

BossFire_Main:	; Routine 0
		move.b	#8,sprvs(a0)
		move.b	#8,sprhs(a0)
		move.l	#firepat,patbase(a0)
		move.w	#make_art_tile(ArtTile_MZ_Fireball,0,0),sproffset(a0)
		move.b	#4,actflg(a0)
		move.b	#5,sprpri(a0)
		move.w	yposi(a0),objoff_38(a0)
		move.b	#8,sprhsize(a0)
		addq.b	#2,r_no0(a0)
		tst.b	userflag(a0)
		bne.s	loc_1870A
		move.b	#$8B,colino(a0)
		addq.b	#2,r_no0(a0)
		bra.w	loc_18886
; ===========================================================================

loc_1870A:
		move.b	#$1E,objoff_29(a0)
		move.w	#sfx_Fireball,d0
		jsr	(soundset).l	; play lava sound

BossFire_Action:	; Routine 2
		moveq	#0,d0
		move.b	r_no1(a0),d0
		move.w	BossFire_Index2(pc,d0.w),d0
		jsr	BossFire_Index2(pc,d0.w)
		jsr	(speedset2).l
		lea	(firechg).l,a1
		jsr	(patchg).l
		cmpi.w	#boss_mz_y+$D8,yposi(a0)
		bhi.s	BossFire_Delete
	if FixBugs
		; DisplaySprite has been moved to avoid a display-after-free bug.
		jmp	(actionsub).l
	else
		rts
	endif
; ===========================================================================

BossFire_Delete:
		jmp	(frameout).l
; ===========================================================================
BossFire_Index2:	dc.w BossFire_Drop-BossFire_Index2
		dc.w BossFire_MakeFlame-BossFire_Index2
		dc.w BossFire_Duplicate-BossFire_Index2
		dc.w BossFire_FallEdge-BossFire_Index2
; ===========================================================================

BossFire_Drop:
		bset	#1,cddat(a0)
		subq.b	#1,objoff_29(a0)
		bpl.s	locret_18780
		move.b	#$8B,colino(a0)
		clr.b	userflag(a0)
		addi.w	#$18,yspeed(a0)
		bclr	#1,cddat(a0)
		bsr.w	emycol_d
		tst.w	d1
		bpl.s	locret_18780
		addq.b	#2,r_no1(a0)

locret_18780:
		rts
; ===========================================================================

BossFire_MakeFlame:
		subq.w	#2,yposi(a0)
		bset	#7,sproffset(a0)
		move.w	#$A0,xspeed(a0)
		clr.w	yspeed(a0)
		move.w	xposi(a0),objoff_30(a0)
		move.w	yposi(a0),objoff_38(a0)
		move.b	#3,objoff_29(a0)
		jsr	(actwkchk2).l
		bne.s	loc_187CA
		lea	(a1),a3
		lea	(a0),a2
		moveq	#3,d0

BossFire_Loop:
		move.l	(a2)+,(a3)+
		move.l	(a2)+,(a3)+
		move.l	(a2)+,(a3)+
		move.l	(a2)+,(a3)+
		dbf	d0,BossFire_Loop

		neg.w	xspeed(a1)
		addq.b	#2,r_no1(a1)

loc_187CA:
		addq.b	#2,r_no1(a0)
		rts

; ||||||||||||||| S U B R O U T I N E |||||||||||||||||||||||||||||||||||||||


BossFire_Duplicate2:
		jsr	(actwkchk2).l
		bne.s	locret_187EE
		move.w	xposi(a0),xposi(a1)
		move.w	yposi(a0),yposi(a1)
		move.b	#b3fire_act,actno(a1)
		move.w	#$67,userflag(a1)

locret_187EE:
		rts
; End of function BossFire_Duplicate2

; ===========================================================================

BossFire_Duplicate:
		bsr.w	emycol_d
		tst.w	d1
		bpl.s	loc_18826
		move.w	xposi(a0),d0
		cmpi.w	#boss_mz_x+$140,d0
		bgt.s	loc_1882C
		move.w	objoff_30(a0),d1
		cmp.w	d0,d1
		beq.s	loc_1881E
		andi.w	#$10,d0
		andi.w	#$10,d1
		cmp.w	d0,d1
		beq.s	loc_1881E
		bsr.s	BossFire_Duplicate2
		move.w	xposi(a0),objoff_32(a0)

loc_1881E:
		move.w	xposi(a0),objoff_30(a0)
		rts
; ===========================================================================

loc_18826:
		addq.b	#2,r_no1(a0)
		rts
; ===========================================================================

loc_1882C:
		addq.b	#2,r_no0(a0)
		rts
; ===========================================================================

BossFire_FallEdge:
		bclr	#1,cddat(a0)
		addi.w	#$24,yspeed(a0)	; make flame fall
		move.w	xposi(a0),d0
		sub.w	objoff_32(a0),d0
		bpl.s	loc_1884A
		neg.w	d0

loc_1884A:
		cmpi.w	#$12,d0
		bne.s	loc_18856
		bclr	#7,sproffset(a0)

loc_18856:
		bsr.w	emycol_d
		tst.w	d1
		bpl.s	locret_1887E
		subq.b	#1,objoff_29(a0)
		beq.s	BossFire_Delete2
		clr.w	yspeed(a0)
		move.w	objoff_32(a0),xposi(a0)
		move.w	objoff_38(a0),yposi(a0)
		bset	#7,sproffset(a0)
		subq.b	#2,r_no1(a0)

locret_1887E:
		rts
; ===========================================================================

BossFire_Delete2:
	if FixBugs
		; Do not return to BossFire_Action, to avoid double-delete
		; and display-and-delete bugs.
		addq.l	#4,sp
	endif
		jmp	(frameout).l
; ===========================================================================

loc_18886:	; Routine 4
		bset	#7,sproffset(a0)
		subq.b	#1,objoff_29(a0)
		bne.s	BossFire_Animate
		move.b	#1,mstno(a0)
		subq.w	#4,yposi(a0)
		clr.b	colino(a0)

BossFire_Animate:
		lea	(firechg).l,a1
	if FixBugs
		; DisplaySprite has been moved to avoid a display-after-free bug.
		jsr	(patchg).l
		jmp	(actionsub).l
	else
		jmp	(patchg).l
	endif
; ===========================================================================

BossFire_Delete3:	; Routine 6
		jmp	(frameout).l

; ---- end _incObj/74 MZ Boss Fire.asm

; BOSS4.ASM line 68 opens with EXIT (erase_status).
; Keep the six-byte stub here to preserve the Appendix A boundary.
BossStarLight_Delete:
		jmp	(frameout).l
