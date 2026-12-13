; ===========================================================================
; BOSS5.ASM
; Original file date 1991-04-29, ROM range 01989E-019FE1 (REV01)
; Layout per The Sonic Code Book, Appendix A (Module Map).
; ===========================================================================
; ---------------------------------------------------------------------------
; Translated developer comments from the original BOSS5.ASM
; (The Sonic Code Book, Appendices N/O). Line numbers are the original file's.
; Comments tied to a known label are placed inline above that label instead.
; ---------------------------------------------------------------------------
; [BOSS5.ASM:15] どのブロックの上にいるのか。
;     "Which block it’s above."
;     (annotates: boss_blk)
; [BOSS5.ASM:16] 壊れるブロックのアドレスの下位。
;     "Low word of the address of the block to be broken."
;     (annotates: b5blkadr)
; [BOSS5.ASM:18] 連続攻撃を避けるため。本体専用。
;     "To avoid consecutive attacks. Body only."
;     (annotates: attack_flag)
; [BOSS5.ASM:21] 針専用。本体からのＹオフセット。
;     "Needle only. Y offset from the body."
;     (annotates: needle_offset)
; [BOSS5.ASM:23] スクロールのリミット。
;     "Scroll limit."
;     (annotates: screen_l $2c00)
; [BOSS5.ASM:24-25] :移動の左端の限界。 / ;右端の限界。
;     "Left-end / right-end movement limit."
;     (annotates: note : instead of ; on 24 and 30-32; it assembles, so the 2500AD assembler apparently ignores text after the operand (inference))
; [BOSS5.ASM:26-28] 床の高さ。 / 最終的なスクロールのリミット。 / 高さのマックス
;     "Floor height / final scroll limit / height max"
; [BOSS5.ASM:30-32] :通常の横スピード。 / :上昇するスピード。 / :降下するスピード。
;     "Normal horizontal / rising / falling speed"
; [BOSS5.ASM:38] ＺＯＮＥ５（ＳＰＲＩＮＧ ＹＡＲＤ）用 ボスのアクション。
;     "Boss action for ZONE 5 (SPRING YARD)."
; [BOSS5.ASM:51, 57] 針 / 針 mstno はダミー。
;     "Needle / needle: mstno is a dummy"
;     (annotates: 5th part)
; [BOSS5.ASM:60, 63] ボス５初期化。 / 出現位置。
;     "Init / appearance position"
; [BOSS5.ASM:69] ＨＰ
;     "HP"
; [BOSS5.ASM:113-118] r_no1 table as BOSS4
;     ""
; [BOSS5.ASM:150-151] 床の上のどの部分にいるのか？ / ここにいる。
;     "Over which part of the floor is it? / It’s here."
;     (annotates: X/32 → boss_blk)
; [BOSS5.ASM:204] 攻撃していいよ。
;     "You can attack now."
;     (annotates: clr.b attack_flag on turnaround)
; [BOSS5.ASM:207] 攻撃位置にいるのか。
;     "At an attack position?"
; [BOSS5.ASM:210-211] 中心±１で攻撃 だからちょっとずれる。
;     "Attacks at centre ±1, so it’s a little off."
; [BOSS5.ASM:216] 攻撃したばっかりなのでダメ。
;     "Just attacked, so no."
; [BOSS5.ASM:217-220] ソニックの位置を得る。 / 1/32ブロックのナンバー。 / 同じブロックにいるのか？
;     "Get Sonic’s position / block number (X/32) / is he under the same block?"
; [BOSS5.ASM:221] いないっぴょーん。
;     "He’s not there~ (boing!)” — ぴょーん is a cartoon hop sound used as a jokey sentence-ender"
; [BOSS5.ASM:223] うまくいかなかったら消す。
;     "Delete this if it doesn’t work out."
;     (annotates: snap-to-block-centre code; still present)
; [BOSS5.ASM:229-232] 壊すブロックのアドレス。 / アクションを進める。 / r_no2相当。 / 横移動は無くなる。
;     "Address of the block to break / advance / equivalent of r_no2 / no more horizontal movement"
; [BOSS5.ASM:238] ボス５攻撃。
;     ""
; [BOSS5.ASM:247-250] 落ちる / 待つ / 上がる / 落とす
;     "Fall / wait / rise / drop"
;     (annotates: attack sub-states (also 532-538))
; [BOSS5.ASM:253] ソニックめがけて落ちる。
;     "Fall aiming at Sonic."
;     (annotates: atk_fall)
; [BOSS5.ASM:256-257] 降下スピードをセット。 / 高さを確認する。
;     ""
; [BOSS5.ASM:266] 壊れるブロックのアドレス。
;     ""
; [BOSS5.ASM:267-268] まず、ついてこい。
;     "First, follow me.” (imperative)"
;     (annotates: written to the block’s userflag+1 and to the boss’s own)
; [BOSS5.ASM:269-270] ボスのアドレス。 / 振動する時間。
;     "Boss address / vibration time (50)"
; [BOSS5.ASM:272] もう落ちたら困る。
;     "It’d be a problem if it fell any further."
;     (annotates: clr.w yspeed)
; [BOSS5.ASM:279] 落ちたところで揺れる。
;     "Shake where it landed."
;     (annotates: atk_wait)
; [BOSS5.ASM:286] 次のアクションの初期速度。
;     "Initial speed of the next action."
; [BOSS5.ASM:287-288] ブロックを持っていなければ ゆっくり上がる。
;     "If it isn’t holding a block, rise slowly."
; [BOSS5.ASM:291] もう振動しない。
;     "No more vibration."
; [BOSS5.ASM:298] 横の振幅。
;     "Horizontal amplitude."
;     (annotates: wrong axis: it’s added to yposi (cf. 377 縦の振幅))
; [BOSS5.ASM:299] 振動の方向。
;     "Vibration direction."
; [BOSS5.ASM:311, 314] 元の高さに戻る。 / 元の高さを取り出す。
;     "Return to / fetch the original height"
;     (annotates: atk_rise)
; [BOSS5.ASM:315-316] ブロックがある場合と無い場合では 高さの限界が違う。
;     "The height limit differs with and without a block."
; [BOSS5.ASM:322, 325] ブロックがない場合の待ち時間 / ブロックがある場合の待ち時間
;     "Wait time without (8) / with (45) a block"
; [BOSS5.ASM:327-328] アクションを進める。 / もう上昇しない。
;     ""
; [BOSS5.ASM:338] ブロックを振り落とす。
;     "Shake the block off."
;     (annotates: atk_drop)
; [BOSS5.ASM:348-349] ブロックのアドレス。 / 分裂のスイッチ。
;     "Block address / split switch"
;     (annotates: userflag+1 = 10)
; [BOSS5.ASM:351] 攻撃はおわった。
;     "The attack’s over."
; [BOSS5.ASM:356] ブロック持ってないぞー。
;     "Not holding a block anymore!"
;     (annotates: clr.b userflag+1(a0))
; [BOSS5.ASM:357-358] アクションを戻す。 / 攻撃したよ。
;     "Go back / “I attacked."
; [BOSS5.ASM:366] 基本の高さに戻す。
;     "Back to the base height."
; [BOSS5.ASM:374, 377] 初期化。 / 縦の振幅。
;     "Initialise / vertical amplitude"
; [BOSS5.ASM:390] ブロックをぶっこわす。
;     "Smash the block (rough: “bust it up”)."
;     (annotates: break_block)
; [BOSS5.ASM:394-397] English
;     ""
; [BOSS5.ASM:403] これが目的。
;     "This is the goal."
; [BOSS5.ASM:412, 433, 473] ボス５爆発 / ボス５落下 / ボス５逃避行
;     ""
; [BOSS5.ASM:425] 落ちるタイマー。
;     "Falling timer."
;     (annotates: value −1 (vs −38/−24 elsewhere))
; [BOSS5.ASM:466] BGM No.
;     ""
;     (annotates: #$85)
; [BOSS5.ASM:507] 画面外まで逃げ切ったのか？
;     "Got clean away off-screen?"
;     (annotates: misdescribes: the code compares actno of body and face (is the body slot still the boss))
; [BOSS5.ASM:519-524] 爆発中 / 落ちる / 黒こげエッグマン。 / 汗かきエッグマン。
;     "Exploding / falling / charred Eggman / sweating Eggman"
;     (annotates: nested face table mirroring the body state)
; [BOSS5.ASM:541] 汗かきエッグマン。
;     "Sweating Eggman."
;     (annotates: while vibrating on the block)
; [BOSS5.ASM:600-605] 飛行船の針。 攻撃時の本体 r_no1 == word * 2 降下中 userflag == word * 0 待機中 1 上昇中 2 振動中 3
;     "The airship’s needle. Body during attack: r_no1 == 2·word. Descending 0, standing by 1, rising 2, vibrating 3."
;     (annotates: state 3 is “drop” in the jt (250))
; [BOSS5.ASM:610-611] 針。 / 本体の状態。
;     ""
; [BOSS5.ASM:620-644] 本体からのオフセット。 / 攻撃中か？ / 振動中か？ / 振動中。 / 降下中か？ / ちがう。 / 降下中。 / 出きったか？ / まだ出す。 / 引っ込みきったか？ / まだ引き込む / 新オフセット。 / 突き出し位置。
;     "Offset from body / attacking? / vibrating? / vibrating / descending? / no / descending / fully out? / keep pushing it out / fully retracted? / keep pulling in / new offset / thrust position"
;     (annotates: bossneedle)
; [BOSS5.ASM:648, 655] コリジョンデータ。
;     "Collision data."
;     (annotates: needle hurts only when not damaged and not carrying a block)
; [BOSS5.ASM:679] 一気に１０個ブロックを置くぞ！
;     "Let’s place 10 blocks in one go!"
; [BOSS5.ASM:682-683] ブロックの番号 / 左端。
;     "Block number / left edge"
; [BOSS5.ASM:692-700] スプライト表示用。 / スクロールに乗る。 / 横の大きさ。 / 縦の大きさ。 / スプライトプライオリティ。 / 横位置。 / 縦位置。
;     ""
; [BOSS5.ASM:702-703] 二桁使うぞ！ / だから$0101だ。
;     "We’re using both digits!” / “That’s why it’s $0101."
;     (annotates: the index goes in both bytes of userflag; the boss writes the high one, so “bytes differ” = “boss touched me” (719))
; [BOSS5.ASM:704] 次の奴のポジション。
;     "Next guy’s position."
; [BOSS5.ASM:712-714] 通常のアクションだ。 ①プレイヤーとコリジョンをとる。 ②ボスからフラグを受け取って、アクションを進める。
;     "The normal action: ① do collision with the player; ② receive a flag from the boss and advance."
; [BOSS5.ASM:719] ボスに操作されたか？
;     "Has the boss operated on it?"
; [BOSS5.ASM:723, 732, 741] 分割。 / オフセット。 / コリジョンをとる。
;     "Split / offset / do collision"
; [BOSS5.ASM:751, 755] 分割された後のアクション。 / 画面外に出るまで、落下を続ける。
;     "Action after splitting / keep falling until off screen"
; [BOSS5.ASM:763] 分割してステータスを増やす。
;     "Split and multiply the statuses (object slots)."
;     (annotates: break_work)
; [BOSS5.ASM:799] パターンナンバーを進める
;     ""
; [BOSS5.ASM:802] b9,d0
;     "old sound $B9 (now $CB); same in BOSS6:484"
; [BOSS5.ASM:805, 807] バラけるスピード。 / h0 v0 h1 v1 h2 v2 h3 h3
;     "Scatter speeds (last header column should read v3)"
;     (annotates: 809 keeps an older -$200 speed row commented out)
; [BOSS5.ASM:811] オリジナルからのオフセット。
;     "Offset from the original."
; [BOSS5.ASM:821-825, 833-845] 完全 / 左上 / 右上 / 左下 / 右下
;     "Whole / top-left / top-right / bottom-left / bottom-right"
;     (annotates: b5blk_pat)


; ---- begin _incObj/75 Boss - Spring Yard.asm
; ---------------------------------------------------------------------------
; Object 75 - Eggman (SYZ)
; ---------------------------------------------------------------------------

boss5:	; disasm: BossSpringYard
		moveq	#0,d0
		move.b	r_no0(a0),d0
		move.w	BossSpringYard_Index(pc,d0.w),d1
		jmp	BossSpringYard_Index(pc,d1.w)
; ===========================================================================
BossSpringYard_Index:
		dc.w BossSpringYard_Main-BossSpringYard_Index
		dc.w BossSpringYard_ShipMain-BossSpringYard_Index
		dc.w BossSpringYard_FaceMain-BossSpringYard_Index
		dc.w BossSpringYard_FlameMain-BossSpringYard_Index
		dc.w BossSpringYard_SpikeMain-BossSpringYard_Index

BossSpringYard_ObjData:
		dc.b 2,	0, 5		; routine number, animation, priority
		dc.b 4,	1, 5
		dc.b 6,	7, 5
		dc.b 8,	0, 5
; ===========================================================================

BossSpringYard_Main:	; Routine 0
		move.w	#boss_syz_x+$1B0,xposi(a0)
		move.w	#boss_syz_y+$E,yposi(a0)
		move.w	xposi(a0),objoff_30(a0)
		move.w	yposi(a0),objoff_38(a0)
		move.b	#$F,colino(a0)
		move.b	#8,colicnt(a0) ; set number of hits to 8
		lea	BossSpringYard_ObjData(pc),a2
		movea.l	a0,a1
		moveq	#3,d1
		bra.s	BossSpringYard_LoadBoss
; ===========================================================================

BossSpringYard_Loop:
		jsr	(actwkchk2).l
		bne.s	BossSpringYard_ShipMain
		move.b	#boss5_act,actno(a1)
		move.w	xposi(a0),xposi(a1)
		move.w	yposi(a0),yposi(a1)

BossSpringYard_LoadBoss:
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
		dbf	d1,BossSpringYard_Loop	; repeat sequence 3 more times

BossSpringYard_ShipMain:	; Routine 2
		moveq	#0,d0
		move.b	r_no1(a0),d0
		move.w	BossSpringYard_ShipIndex(pc,d0.w),d1
		jsr	BossSpringYard_ShipIndex(pc,d1.w)
		lea	(boss1chg).l,a1
		jsr	(patchg).l
		moveq	#3,d0
		and.b	cddat(a0),d0
		andi.b	#$FC,actflg(a0)
		or.b	d0,actflg(a0)
		jmp	(actionsub).l
; ===========================================================================
BossSpringYard_ShipIndex:
		dc.w loc_191CC-BossSpringYard_ShipIndex
		dc.w loc_19270-BossSpringYard_ShipIndex
		dc.w loc_192EC-BossSpringYard_ShipIndex
		dc.w loc_19474-BossSpringYard_ShipIndex
		dc.w loc_194AC-BossSpringYard_ShipIndex
		dc.w loc_194F2-BossSpringYard_ShipIndex
; ===========================================================================

loc_191CC:
		move.w	#-$100,xspeed(a0)
		cmpi.w	#boss_syz_x+$138,objoff_30(a0)
		bhs.s	loc_191DE
		addq.b	#2,r_no1(a0)

loc_191DE:
		move.b	objoff_3F(a0),d0
		addq.b	#2,objoff_3F(a0)
		jsr	(sinset).l
		asr.w	#2,d0
		move.w	d0,yspeed(a0)

loc_191F2:
		bsr.w	speedset_m
		move.w	objoff_38(a0),yposi(a0)
		move.w	objoff_30(a0),xposi(a0)

loc_19202:
		move.w	xposi(a0),d0
		subi.w	#boss_syz_x,d0
		lsr.w	#5,d0
		move.b	d0,objoff_34(a0)
		cmpi.b	#6,r_no1(a0)
		bhs.s	locret_19256
		tst.b	cddat(a0)
		bmi.s	loc_19258
		tst.b	colino(a0)
		bne.s	locret_19256
		tst.b	objoff_3E(a0)
		bne.s	loc_1923A
		move.b	#$20,objoff_3E(a0)
		move.w	#sfx_HitBoss,d0
		jsr	(soundset).l	; play boss damage sound

loc_1923A:
		lea	(colorwk+$22).w,a1
		moveq	#0,d0
		tst.w	(a1)
		bne.s	loc_19248
		move.w	#cWhite,d0

loc_19248:
		move.w	d0,(a1)
		subq.b	#1,objoff_3E(a0)
		bne.s	locret_19256
		move.b	#$F,colino(a0)

locret_19256:
		rts
; ===========================================================================

loc_19258:
		moveq	#100,d0
		bsr.w	scoreup
		move.b	#6,r_no1(a0)
		move.w	#$B4,objoff_3C(a0)
		clr.w	xspeed(a0)
		rts
; ===========================================================================

loc_19270:
		move.w	objoff_30(a0),d0
		move.w	#$140,xspeed(a0)
		btst	#0,cddat(a0)
		bne.s	loc_1928E
		neg.w	xspeed(a0)
		cmpi.w	#boss_syz_x+8,d0
		bgt.s	loc_1929E
		bra.s	loc_19294
; ===========================================================================

loc_1928E:
		cmpi.w	#boss_syz_x+$138,d0
		blt.s	loc_1929E

loc_19294:
		bchg	#0,cddat(a0)
		clr.b	objoff_3D(a0)

loc_1929E:
		subi.w	#boss_syz_x+$10,d0
		andi.w	#$1F,d0
		subi.w	#$1F,d0
		bpl.s	loc_192AE
		neg.w	d0

loc_192AE:
		subq.w	#1,d0
		bgt.s	loc_192E8
		tst.b	objoff_3D(a0)
		bne.s	loc_192E8
		move.w	(v_player+xposi).w,d1
		subi.w	#boss_syz_x,d1
		asr.w	#5,d1
		cmp.b	objoff_34(a0),d1
		bne.s	loc_192E8
		moveq	#0,d0
		move.b	objoff_34(a0),d0
		asl.w	#5,d0
		addi.w	#boss_syz_x+$10,d0
		move.w	d0,objoff_30(a0)
		bsr.w	BossSpringYard_FindBlocks
		addq.b	#2,r_no1(a0)
		clr.w	userflag(a0)
		clr.w	xspeed(a0)

loc_192E8:
		bra.w	loc_191DE
; ===========================================================================

loc_192EC:
		moveq	#0,d0
		move.b	userflag(a0),d0
		move.w	off_192FA(pc,d0.w),d0
		jmp	off_192FA(pc,d0.w)
; ===========================================================================
off_192FA:	dc.w loc_19302-off_192FA
		dc.w loc_19348-off_192FA
		dc.w loc_1938E-off_192FA
		dc.w loc_193D0-off_192FA
; ===========================================================================

loc_19302:
		move.w	#$180,yspeed(a0)
		move.w	objoff_38(a0),d0
		cmpi.w	#boss_syz_y+$8A,d0
		blo.s	loc_19344
		move.w	#boss_syz_y+$8A,objoff_38(a0)
		clr.w	objoff_3C(a0)
		moveq	#-1,d0
		move.w	objoff_36(a0),d0
		beq.s	loc_1933C
		movea.l	d0,a1
		move.b	#-1,objoff_29(a1)
		move.b	#-1,objoff_29(a0)
		move.l	a0,objoff_34(a1)
		move.w	#$32,objoff_3C(a0)

loc_1933C:
		clr.w	yspeed(a0)
		addq.b	#2,userflag(a0)

loc_19344:
		bra.w	loc_191F2
; ===========================================================================

loc_19348:
		subq.w	#1,objoff_3C(a0)
		bpl.s	loc_19366
		addq.b	#2,userflag(a0)
		move.w	#-$800,yspeed(a0)
		tst.w	objoff_36(a0)
		bne.s	loc_19362
		asr.w	yspeed(a0)

loc_19362:
		moveq	#0,d0
		bra.s	loc_1937C
; ===========================================================================

loc_19366:
		moveq	#0,d0
		cmpi.w	#$1E,objoff_3C(a0)
		bgt.s	loc_1937C
		moveq	#2,d0
		btst	#1,objoff_3D(a0)
		beq.s	loc_1937C
		neg.w	d0

loc_1937C:
		add.w	objoff_38(a0),d0
		move.w	d0,yposi(a0)
		move.w	objoff_30(a0),xposi(a0)
		bra.w	loc_19202
; ===========================================================================

loc_1938E:
		move.w	#boss_syz_y+$E,d0
		tst.w	objoff_36(a0)
		beq.s	loc_1939C
		subi.w	#$18,d0

loc_1939C:
		cmp.w	objoff_38(a0),d0
		blt.s	loc_193BE
		move.w	#8,objoff_3C(a0)
		tst.w	objoff_36(a0)
		beq.s	loc_193B4
		move.w	#$2D,objoff_3C(a0)

loc_193B4:
		addq.b	#2,userflag(a0)
		clr.w	yspeed(a0)
		bra.s	loc_193CC
; ===========================================================================

loc_193BE:
		cmpi.w	#-$40,yspeed(a0)
		bge.s	loc_193CC
		addi.w	#$C,yspeed(a0)

loc_193CC:
		bra.w	loc_191F2
; ===========================================================================

loc_193D0:
		subq.w	#1,objoff_3C(a0)
		bgt.s	loc_19406
		bmi.s	loc_193EE
		moveq	#-1,d0
		move.w	objoff_36(a0),d0
		beq.s	loc_193E8
		movea.l	d0,a1
		move.b	#$A,objoff_29(a1)

loc_193E8:
		clr.w	objoff_36(a0)
		bra.s	loc_19406
; ===========================================================================

loc_193EE:
		cmpi.w	#-$1E,objoff_3C(a0)
		bne.s	loc_19406
		clr.b	objoff_29(a0)
		subq.b	#2,r_no1(a0)
		move.b	#-1,objoff_3D(a0)
		bra.s	loc_19446
; ===========================================================================

loc_19406:
		moveq	#1,d0
		tst.w	objoff_36(a0)
		beq.s	loc_19410
		moveq	#2,d0

loc_19410:
		cmpi.w	#boss_syz_y+$E,objoff_38(a0)
		beq.s	loc_19424
		blt.s	loc_1941C
		neg.w	d0

loc_1941C:
		tst.w	objoff_36(a0)
		add.w	d0,objoff_38(a0)

loc_19424:
		moveq	#0,d0
		tst.w	objoff_36(a0)
		beq.s	loc_19438
		moveq	#2,d0
		btst	#0,objoff_3D(a0)
		beq.s	loc_19438
		neg.w	d0

loc_19438:
		add.w	objoff_38(a0),d0
		move.w	d0,yposi(a0)
		move.w	objoff_30(a0),xposi(a0)

loc_19446:
		bra.w	loc_19202

; ||||||||||||||| S U B R O U T I N E |||||||||||||||||||||||||||||||||||||||


BossSpringYard_FindBlocks:
		clr.w	objoff_36(a0)
	if FixBugs
		lea	(v_lvlobjspace).w,a1
		moveq	#(v_lvlobjend-v_lvlobjspace)/actwide-1,d0
	else
		lea	(playerwk+actwide*1).w,a1 ; Nonsensical starting point, since dynamic object allocations begin at v_lvlobjspace.
		moveq	#(playerwk_end-(playerwk+actwide*1))/actwide/2-1,d0	; Nonsensical length, it only covers the first half of object RAM.
	endif
		moveq	#b5blk_act,d1
		move.b	objoff_34(a0),d2

BossSpringYard_FindLoop:
		cmp.b	actno(a1),d1		; is object a SYZ boss block?
		bne.s	loc_1946A	; if not, branch
		cmp.b	userflag(a1),d2
		bne.s	loc_1946A
		move.w	a1,objoff_36(a0)
		bra.s	locret_19472
; ===========================================================================

loc_1946A:
		lea	actwide(a1),a1	; next object RAM entry
		dbf	d0,BossSpringYard_FindLoop

locret_19472:
		rts
; End of function BossSpringYard_FindBlocks

; ===========================================================================

loc_19474:
		subq.w	#1,objoff_3C(a0)
		bmi.s	loc_1947E
		bra.w	bossbomb
; ===========================================================================

loc_1947E:
		addq.b	#2,r_no1(a0)
		clr.w	yspeed(a0)
		bset	#0,cddat(a0)
		bclr	#7,cddat(a0)
		clr.w	xspeed(a0)
		move.w	#-1,objoff_3C(a0)
		tst.b	(bossflag).w
		bne.s	loc_194A8
		move.b	#1,(bossflag).w

loc_194A8:
		bra.w	loc_19202
; ===========================================================================

loc_194AC:
		addq.w	#1,objoff_3C(a0)
		beq.s	loc_194BC
		bpl.s	loc_194C2
		addi.w	#$18,yspeed(a0)
		bra.s	loc_194EE
; ===========================================================================

loc_194BC:
		clr.w	yspeed(a0)
		bra.s	loc_194EE
; ===========================================================================

loc_194C2:
		cmpi.w	#$20,objoff_3C(a0)
		blo.s	loc_194DA
		beq.s	loc_194E0
		cmpi.w	#$2A,objoff_3C(a0)
		blo.s	loc_194EE
		addq.b	#2,r_no1(a0)
		bra.s	loc_194EE
; ===========================================================================

loc_194DA:
		subq.w	#8,yspeed(a0)
		bra.s	loc_194EE
; ===========================================================================

loc_194E0:
		clr.w	yspeed(a0)
	if CB_Afterburner
		bsr.w	boss_ignition
	endif
		move.w	#bgm_SYZ,d0
		jsr	(bgmset).l		; play SYZ music

loc_194EE:
		bra.w	loc_191F2
; ===========================================================================

loc_194F2:
		move.w	#$400,xspeed(a0)
		move.w	#-$40,yspeed(a0)
		cmpi.w	#boss_syz_end,(scralim_right).w
		bhs.s	loc_1950C
		addq.w	#2,(scralim_right).w
		bra.s	loc_19512
; ===========================================================================

loc_1950C:
		tst.b	actflg(a0)
		bpl.s	BossSpringYard_ShipDelete

loc_19512:
		bsr.w	speedset_m
		bra.w	loc_191DE
; ===========================================================================

BossSpringYard_ShipDelete:
	if FixBugs
		; Avoid returning to BossSpringYard_ShipMain to prevent a
		; display-and-delete bug.
		addq.l	#4,sp
	endif
		jmp	(frameout).l
; ===========================================================================

BossSpringYard_FaceMain:	; Routine 4
		moveq	#1,d1
		movea.l	objoff_34(a0),a1
		moveq	#0,d0
		move.b	r_no1(a1),d0
		move.w	off_19546(pc,d0.w),d0
		jsr	off_19546(pc,d0.w)
		move.b	d1,mstno(a0)
		move.b	(a0),d0
		cmp.b	(a1),d0
		bne.s	BossSpringYard_FaceDelete
		bra.s	loc_195BE
; ===========================================================================

BossSpringYard_FaceDelete:
		jmp	(frameout).l
; ===========================================================================
off_19546:	dc.w loc_19574-off_19546, loc_19574-off_19546
		dc.w loc_1955A-off_19546, loc_19552-off_19546
		dc.w loc_19552-off_19546, loc_19556-off_19546
; ===========================================================================

loc_19552:
		moveq	#$A,d1
		rts
; ===========================================================================

loc_19556:
		moveq	#6,d1
		rts
; ===========================================================================

loc_1955A:
		moveq	#0,d0
		move.b	userflag(a1),d0
		move.w	off_19568(pc,d0.w),d0
		jmp	off_19568(pc,d0.w)
; ===========================================================================
off_19568:	dc.w loc_19570-off_19568, loc_19572-off_19568
		dc.w loc_19570-off_19568, loc_19570-off_19568
; ===========================================================================

loc_19570:
		bra.s	loc_19574
; ===========================================================================

loc_19572:
		moveq	#6,d1

loc_19574:
		tst.b	colino(a1)
		bne.s	loc_1957E
		moveq	#5,d1
		rts
; ===========================================================================

loc_1957E:
		cmpi.b	#4,(v_player+r_no0).w
		blo.s	locret_19588
		moveq	#4,d1

locret_19588:
		rts
; ===========================================================================

BossSpringYard_FlameMain:; Routine 6
		move.b	#7,mstno(a0)
		movea.l	objoff_34(a0),a1
		cmpi.b	#$A,r_no1(a1)
		bne.s	loc_195AA
		move.b	#$B,mstno(a0)
		tst.b	actflg(a0)
		bpl.s	BossSpringYard_FlameDelete
		bra.s	loc_195B6
; ===========================================================================

loc_195AA:
		tst.w	xspeed(a1)
		beq.s	loc_195B6
		move.b	#8,mstno(a0)

loc_195B6:
		bra.s	loc_195BE
; ===========================================================================

BossSpringYard_FlameDelete:
		jmp	(frameout).l
; ===========================================================================

loc_195BE:
		lea	(boss1chg).l,a1
		jsr	(patchg).l
		movea.l	objoff_34(a0),a1
		move.w	xposi(a1),xposi(a0)
		move.w	yposi(a1),yposi(a0)

loc_195DA:
		move.b	cddat(a1),cddat(a0)
		moveq	#3,d0
		and.b	cddat(a0),d0
		andi.b	#$FC,actflg(a0)
		or.b	d0,actflg(a0)
		jmp	(actionsub).l
; ===========================================================================

BossSpringYard_SpikeMain:; Routine 8
		move.l	#boss2pat,patbase(a0)
		move.w	#make_art_tile(ArtTile_Eggman_Weapons,1,0),sproffset(a0)
		move.b	#5,patno(a0)
		movea.l	objoff_34(a0),a1
		cmpi.b	#$A,r_no1(a1)
		bne.s	loc_1961C
		tst.b	actflg(a0)
		bpl.s	BossSpringYard_SpikeDelete

loc_1961C:
		move.w	xposi(a1),xposi(a0)
		move.w	yposi(a1),yposi(a0)
		move.w	objoff_3C(a0),d0
		cmpi.b	#4,r_no1(a1)
		bne.s	loc_19652
		cmpi.b	#6,userflag(a1)
		beq.s	loc_1964C
		tst.b	userflag(a1)
		bne.s	loc_19658
		cmpi.w	#$94,d0
		bge.s	loc_19658
		addq.w	#7,d0
		bra.s	loc_19658
; ===========================================================================

loc_1964C:
		tst.w	objoff_3C(a1)
		bpl.s	loc_19658

loc_19652:
		tst.w	d0
		ble.s	loc_19658
		subq.w	#5,d0

loc_19658:
		move.w	d0,objoff_3C(a0)
		asr.w	#2,d0
		add.w	d0,yposi(a0)
		move.b	#8,sprhsize(a0)
		move.b	#$C,sprvs(a0)
		clr.b	colino(a0)
		movea.l	objoff_34(a0),a1
		tst.b	colino(a1)
		beq.s	loc_19688
		tst.b	objoff_29(a1)
		bne.s	loc_19688
		move.b	#$84,colino(a0)

loc_19688:
		bra.w	loc_195DA
; ===========================================================================

BossSpringYard_SpikeDelete:
		jmp	(frameout).l

; ---- end _incObj/75 Boss - Spring Yard.asm
; ---- begin _incObj/76 SYZ Boss Blocks.asm
; ---------------------------------------------------------------------------
; Object 76 - blocks that Eggman picks up (SYZ)
; ---------------------------------------------------------------------------

; [BOSS5.ASM:664] ボスのアタックで崩れるブロック。
;     "Blocks that crumble from the boss’s attack."
;     (annotates: b5blk (disasm BossBlock))
b5blk:	; disasm: BossBlock
		moveq	#0,d0
		move.b	r_no0(a0),d0
		move.w	BossBlock_Index(pc,d0.w),d1
		jmp	BossBlock_Index(pc,d1.w)
; ===========================================================================
BossBlock_Index:
		dc.w BossBlock_Main-BossBlock_Index
		dc.w BossBlock_Action-BossBlock_Index
		dc.w loc_19762-BossBlock_Index
; ===========================================================================

BossBlock_Main:	; Routine 0
		moveq	#0,d4
		move.w	#boss_syz_x+$10,d5
		moveq	#9,d6
		lea	(a0),a1
		bra.s	BossBlock_MakeBlock
; ===========================================================================

BossBlock_Loop:
		jsr	(actwkchk).l
		bne.s	BossBlock_ExitLoop

BossBlock_MakeBlock:
		move.b	#b5blk_act,actno(a1)
		move.l	#Map_BossBlock,patbase(a1)
		move.w	#make_art_tile(ArtTile_Level,2,0),sproffset(a1)
		move.b	#4,actflg(a1)
		move.b	#$10,sprhsize(a1)
		move.b	#$10,sprvs(a1)
		move.b	#3,sprpri(a1)
		move.w	d5,xposi(a1)	; set x-position
		move.w	#$582,yposi(a1)
		move.w	d4,userflag(a1)
		addi.w	#$101,d4
		addi.w	#$20,d5		; add $20 to next x-position
		addq.b	#2,r_no0(a1)
		dbf	d6,BossBlock_Loop	; repeat sequence 9 more times

BossBlock_ExitLoop:
		rts
; ===========================================================================

BossBlock_Action:	; Routine 2
		move.b	objoff_29(a0),d0
		cmp.b	userflag(a0),d0
		beq.s	BossBlock_Solid
		tst.b	d0
		bmi.s	loc_19718

loc_19712:
		bsr.w	BossBlock_Break
		bra.s	BossBlock_Display
; ===========================================================================

loc_19718:
		movea.l	objoff_34(a0),a1
		tst.b	colicnt(a1)
		beq.s	loc_19712
		move.w	xposi(a1),xposi(a0)
		move.w	yposi(a1),yposi(a0)
		addi.w	#$2C,yposi(a0)
		cmpa.w	a0,a1
		blo.s	BossBlock_Display
		move.w	yspeed(a1),d0
		ext.l	d0
		asr.l	#8,d0
		add.w	d0,yposi(a0)
		bra.s	BossBlock_Display
; ===========================================================================

BossBlock_Solid:
		move.w	#$1B,d1
		move.w	#$10,d2
		move.w	#$11,d3
		move.w	xposi(a0),d4
		jsr	(atariridesub).l

BossBlock_Display:
		jmp	(actionsub).l
; ===========================================================================

loc_19762:	; Routine 4
		tst.b	actflg(a0)
		bpl.s	BossBlock_Delete
		jsr	(ObjectFall).l
		jmp	(actionsub).l
; ===========================================================================

BossBlock_Delete:
		jmp	(frameout).l

; ||||||||||||||| S U B R O U T I N E |||||||||||||||||||||||||||||||||||||||


BossBlock_Break:
		lea	BossBlock_FragSpeed(pc),a4
		lea	BossBlock_FragPos(pc),a5
		moveq	#1,d4
		moveq	#3,d1
		moveq	#$38,d2
		addq.b	#2,r_no0(a0)
		move.b	#8,sprhsize(a0)
		move.b	#8,sprvs(a0)
		lea	(a0),a1
		bra.s	BossBlock_MakeFrag
; ===========================================================================

BossBlock_LoopFrag:
		jsr	(actwkchk2).l
		bne.s	loc_197D4

BossBlock_MakeFrag:
		lea	(a0),a2
		lea	(a1),a3
		moveq	#3,d3

loc_197AA:
		move.l	(a2)+,(a3)+
		move.l	(a2)+,(a3)+
		move.l	(a2)+,(a3)+
		move.l	(a2)+,(a3)+
		dbf	d3,loc_197AA

		move.w	(a4)+,xspeed(a1)
		move.w	(a4)+,yspeed(a1)
		move.w	(a5)+,d3
		add.w	d3,xposi(a1)
		move.w	(a5)+,d3
		add.w	d3,yposi(a1)
		move.b	d4,patno(a1)
		addq.w	#1,d4
		dbf	d1,BossBlock_LoopFrag ; repeat sequence 3 more times

loc_197D4:
		move.w	#sfx_WallSmash,d0
		jmp	(soundset).l	; play smashing sound
; End of function BossBlock_Break

; ===========================================================================
BossBlock_FragSpeed:
		dc.w -$180, -$200
		dc.w $180, -$200
		dc.w -$100, -$100
		dc.w $100, -$100
BossBlock_FragPos:
		dc.w -8, -8
		dc.w $10, 0
		dc.w 0,	$10
		dc.w $10, $10

; ---- end _incObj/76 SYZ Boss Blocks.asm
Map_BossBlock:	include	"_maps/SYZ Boss Blocks.asm"

; BOSS6.ASM line 26 opens with EXIT (erase_status).
; Keep the six-byte stub here to preserve the Appendix A boundary.
loc_1982C:
		jmp	(frameout).l
