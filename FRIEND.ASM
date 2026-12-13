; ===========================================================================
; FRIEND.ASM
; Original file date 1991-04-29, ROM range 0095A0-009B6D (REV01)
; Layout per The Sonic Code Book, Appendix A (Module Map).
; ===========================================================================
; ---------------------------------------------------------------------------
; Translated developer comments from the original FRIEND.ASM
; (The Sonic Code Book, Appendices N/O). Line numbers are the original file's.
; Comments tied to a known label are placed inline above that label instead.
; ---------------------------------------------------------------------------
; [FRIEND.ASM:32-41] 0:イニシアル・種類を選ぶ。 ;1:落下中。 ;2:ウサギ ;3:ニワトリ ;4:ペンギン ;5:あざらし ;6:こぶた ;7:フリッキー ;8:リス ;9:マシンから逃げ出すとき。
;     "0: init, choose type. 1: falling. 2: rabbit. 3: chicken. 4: penguin. 5: seal. 6: piglet. 7: Flicky. 8: squirrel. 9: when escaping from the machine."
;     (annotates: usagi_move_tbl (machine = the capsule))
; [FRIEND.ASM:58] ＺＯＮＥ毎の動物のテーブル。
;     "Table of animals per ZONE."
;     (annotates: zonefriend)
; [FRIEND.ASM:59-64] 1 ウサギ・フリッキー ;2 ペンギン・あざらし ;3 リス・あざらし ;4 こぶた・フリッキー ;5 こぶた・鶏 ;6 ウサギ・鶏
;     "1 rabbit/Flicky, 2 penguin/seal, 3 squirrel/seal, 4 piglet/Flicky, 5 piglet/chicken, 6 rabbit/chicken"
;     (annotates: matches retail GHZ/LZ/MZ/SLZ/SYZ/SBZ. Lines 59-62 write chicken in katakana, 63-64 in kanji (鶏).)
; [FRIEND.ASM:65] スピードとマップテーブルアドレス。
;     "Speeds and mapping-table addresses."
;     (annotates: friendtbl)
; [FRIEND.ASM:73, 87] エンディング用。スピードテーブ。 / ;エンディング用。マップテーブルアドレス。
;     "For the ending. Speed tabl[e].” / “For the ending. Mapping-table addresses."
;     (annotates: endspdtbl, endmap (typo, §0 #22))
; [FRIEND.ASM:111-113] endspdtbl: ;2+2 エンディング用。スピードテーブ。 / ; endmap: ; 4 エンディング用。… / ; endcg_tbl: ; 2 sproffset 用。
;     "Layout doc: “endspdtbl 2+2 bytes, ending speed table; endmap 4, mapping address; endcg_tbl 2, for sproffset"
;     (annotates: comment-only)
; [FRIEND.ASM:115] patno == 2 は常に縦のパターン
;     "patno == 2 is always the upright (vertical) frame"
; [FRIEND.ASM:119] エンディング用。
;     "For the ending."
;     (annotates: tst.b userflag(a0))
; [FRIEND.ASM:125] 種類を設定。
;     "Set the type."
; [FRIEND.ASM:132-133] スピードを / ;設定。
;     "Set the speed."
; [FRIEND.ASM:136-137, 167] 全ての動物に共通な / ;ステータスをセット。
;     "Set the status common to all animals."
; [FRIEND.ASM:146] モードを進める。
;     "Advance the mode."
; [FRIEND.ASM:147-148] ＺＯＮＥごとの２匹から / ;どちらかを選択する。
;     "Pick one of this ZONE’s two animals."
;     (annotates: bsr random; andi.w #1)
; [FRIEND.ASM:150] ＺＯＮＥの番号を得る。
;     "Get the ZONE number."
; [FRIEND.ASM:156] 各動物ごとのステータスをセット
;     "Set each animal’s own status"
; [FRIEND.ASM:175-176] ボスを倒したのか？ / ;ボスを倒した場合。すぐに飛ぶ。
;     "Was a boss beaten? If a boss was beaten, branch (飛ぶ) straight away."
;     (annotates: tst.b bossflag; bne ?machine)
; [FRIEND.ASM:179-180] 普通のモンスターを倒した時は点数を / ;出す。
;     "When an ordinary monster is defeated, display the points."
;     (annotates: spawns tensuu_act (点数 = points))
; [FRIEND.ASM:189] 脱出待ちのアクション。
;     "Action: waiting to escape."
; [FRIEND.ASM:190] 縦も横もスピードを消す。
;     "Clear both vertical and horizontal speed."
;     (annotates: clr.w xspeed(a0) only (§0 #21))
; [FRIEND.ASM:193] 落下中の判定
;     "Falling-state handling"
;     (annotates: usagimove)
; [FRIEND.ASM:194] 表示範囲の判定。
;     "Display-range check."
; [FRIEND.ASM:196] yspeedに加速度を加えてから新位置を計算。
;     "Add the acceleration to yspeed, then compute the new position."
;     (annotates: speedset)
; [FRIEND.ASM:199] 地形とのコリジョン（地面を見ている）
;     "Collision with terrain (looking at the floor)"
;     (annotates: jsr emycol_d (= ObjFloorDist))
; [FRIEND.ASM:200] ｙ方向のスピードが入っている。
;     "[d1] holds the y-direction speed."
;     (annotates: Probably inaccurate: ObjFloorDist returns the floor distance in d1.)
; [FRIEND.ASM:203] 落下終了。
;     "Fall finished."
;     (annotates: usagisub)
; [FRIEND.ASM:204] 移動スピードをセット。
;     "Set the movement speed."
; [FRIEND.ASM:210] 動物ごとのr_no0をセット。
;     "Set the per-animal r_no0."
; [FRIEND.ASM:211, 213-214] ボスから助けられた者か？ / ;ボスから助けられた者は / ;たまに右に進む。
;     "Is it one rescued from a boss? Those rescued from a boss sometimes go right."
;     (annotates: btst #4,systemtimer+3)
; [FRIEND.ASM:215 / 216, 259] スピードを反転。 / ;方向フラグをセット。
;     "Reverse the speed.” / “Set the direction flag."
;     (annotates: bchg #af_lrrev (toggles))
; [FRIEND.ASM:221-225] ウサギ ５種類に共通のアクション。 ;ペンギン ;あざらし ;こぶた ;リス
;     "Rabbit — action shared by the 5 kinds: penguin, seal, piglet, squirrel"
;     (annotates: usagimove2/4/5/6/8)
; [FRIEND.ASM:227, 339, 375, 421 / 230, 342, 378, 424] ジャンプで上がっている間。 / ;ジャンプで落ちている間。
;     "While rising in the jump.” / “While falling in the jump."
;     (annotates: patno 1/0)
; [FRIEND.ASM:235, 352, 385, 406] ジャンプする。
;     "Jump."
; [FRIEND.ASM:243-244] ニワトリ / ;フリッキー
;     "Chicken” / “Flicky"
;     (annotates: usagimove3/7)
; [FRIEND.ASM:245, 317, 392] 自由落下をしない。
;     "No free fall."
;     (annotates: speedset2 (no gravity))
; [FRIEND.ASM:246, 318, 393] ここでゆっくり自由落下をさせる。 / ;ゆっくり自由落下をさせる。
;     "Make it free-fall slowly (here)."
;     (annotates: addi.w #$18,yspeed)
; [FRIEND.ASM:258] 方向変換
;     "Change direction"
; [FRIEND.ASM:261, 321, 408] 羽をパタパタ・パターンチェンジ。
;     "Flap-flap the wings — frame change."
; [FRIEND.ASM:273] エンディング専用のフレームアウト確認。
;     "Frame-out check used only in the ending."
;     (annotates: ending_fout_chk)
; [FRIEND.ASM:287] マシンから逃げ出すとき。
;     "When escaping from the machine."
;     (annotates: usagistay)
; [FRIEND.ASM:288] 表示範囲内に存在するか？
;     "Is it inside the display area?"
; [FRIEND.ASM:293] 通常の落下をさせる。
;     "Make it fall normally."
; [FRIEND.ASM:294] プライオリティーを上げる。
;     "Raise the priority."
;     (annotates: move.b #03,sprpri)
; [FRIEND.ASM:299-300] $0a+00 通常のフリッキー / ;…;こいつは、本当に普通のフリッキー。
;     "Normal Flicky” / (commented out) “This guy really is a normal Flicky."
;     (annotates: §0 #20)
; [FRIEND.ASM:302, 308] $0a+01 行ったり来たりのフリッキー / ;フリッキー
;     "Back-and-forth Flicky"
;     (annotates: ending subtypes)
; [FRIEND.ASM:312] $0a+02 垂直ジャンプ。フリッキー
;     "Vertical jump. Flicky"
; [FRIEND.ASM:329, 337, 389] $0a+03 ２回ジャンプのウサギ, ;$0a+10 ２回ジャンプのリス, ;$0a+09 ２回ジャンプのニワトリ
;     "Rabbit / squirrel / chicken that jumps twice [then turns]"
; [FRIEND.ASM:349, 383, 403, 438, 442] 反対を向く。
;     "Turn the other way."
;     (annotates: bchg/bset/bclr #af_lrrev)
; [FRIEND.ASM:357-359] $0a+04 垂直ジャンプのウサギ ;$0a+06 …ペンギン ;$0a+08 …アザラシ
;     "Vertical-jump rabbit / penguin / seal"
; [FRIEND.ASM:370-371] $0a+05 行ったり来たりのペンギン / ;$0a+07 行ったり来たりのブタ
;     "Back-and-forth penguin / pig"
; [FRIEND.ASM:417] 垂直ジャンプの共通部分。
;     "Shared part of the vertical jump."
; [FRIEND.ASM:434] ソニック・ザ・ヘッジホッグを見つめる。
;     "Gaze at Sonic the Hedgehog."
;     (annotates: look_sonic)



; ---- begin _incObj/28 Animals.asm
; ---------------------------------------------------------------------------
; Object 28 - animals
; ---------------------------------------------------------------------------

usagi:	; disasm: Animals
		moveq	#0,d0
		move.b	r_no0(a0),d0
		move.w	Anml_Index(pc,d0.w),d1
		jmp	Anml_Index(pc,d1.w)
; ===========================================================================
Anml_Index:	dc.w Anml_Ending-Anml_Index, loc_912A-Anml_Index
		dc.w loc_9184-Anml_Index, loc_91C0-Anml_Index
		dc.w loc_9184-Anml_Index, loc_9184-Anml_Index
		dc.w loc_9184-Anml_Index, loc_91C0-Anml_Index
		dc.w loc_9184-Anml_Index, loc_9240-Anml_Index
		dc.w loc_9260-Anml_Index, loc_9260-Anml_Index
		dc.w loc_9280-Anml_Index, loc_92BA-Anml_Index
		dc.w loc_9314-Anml_Index, loc_9332-Anml_Index
		dc.w loc_9314-Anml_Index, loc_9332-Anml_Index
		dc.w loc_9314-Anml_Index, loc_9370-Anml_Index
		dc.w loc_92D6-Anml_Index

Anml_VarIndex:	dc.b 0,	5 ; Green Hill Zone
		dc.b 2, 3 ; Labyrinth Zone
		dc.b 6, 3 ; Marble Zone
		dc.b 4, 5 ; Star Light Zone
		dc.b 4, 1 ; Spring Yard Zone
		dc.b 0, 1 ; Scrap Brain Zone

Anml_Variables:	dc.w -$200, -$400
		dc.l pengpat
		dc.w -$200, -$300	; horizontal speed, vertical speed
		dc.l azarpat	; mappings address
		dc.w -$180, -$300
		dc.l pengpat
		dc.w -$140, -$180
		dc.l azarpat
		dc.w -$1C0, -$300
		dc.l fbutapat
		dc.w -$300, -$400
		dc.l azarpat
		dc.w -$280, -$380
		dc.l fbutapat

Anml_EndSpeed:	dc.w -$440, -$400, -$440, -$400, -$440, -$400, -$300, -$400
		dc.w -$300, -$400, -$180, -$300, -$180, -$300, -$140, -$180
		dc.w -$1C0, -$300, -$200, -$300, -$280, -$380

Anml_EndMap:	dc.l azarpat, azarpat, azarpat, pengpat, pengpat
		dc.l pengpat, pengpat, azarpat, fbutapat, azarpat
		dc.l fbutapat

Anml_EndVram:	dc.w make_art_tile(ArtTile_Ending_Flicky,0,0)
		dc.w make_art_tile(ArtTile_Ending_Flicky,0,0)
		dc.w make_art_tile(ArtTile_Ending_Flicky,0,0)
		dc.w make_art_tile(ArtTile_Ending_Rabbit,0,0)
		dc.w make_art_tile(ArtTile_Ending_Rabbit,0,0)
		dc.w make_art_tile(ArtTile_Ending_Penguin,0,0)
		dc.w make_art_tile(ArtTile_Ending_Penguin,0,0)
		dc.w make_art_tile(ArtTile_Ending_Seal,0,0)
		dc.w make_art_tile(ArtTile_Ending_Pig,0,0)
		dc.w make_art_tile(ArtTile_Ending_Chicken,0,0)
		dc.w make_art_tile(ArtTile_Ending_Squirrel,0,0)
; ===========================================================================

Anml_Ending:	; Routine 0
		tst.b	userflag(a0)	; did animal come from a destroyed enemy?
		beq.w	Anml_FromEnemy	; if yes, branch
		moveq	#0,d0
		move.b	userflag(a0),d0 ; move object type to d0
		add.w	d0,d0		; multiply d0 by 2
		move.b	d0,r_no0(a0) ; move d0 to routine counter
		subi.w	#$14,d0
		move.w	Anml_EndVram(pc,d0.w),sproffset(a0)
		add.w	d0,d0
		move.l	Anml_EndMap(pc,d0.w),patbase(a0)
		lea	Anml_EndSpeed(pc),a1
		move.w	(a1,d0.w),objoff_32(a0) ; load horizontal speed
		move.w	(a1,d0.w),xspeed(a0)
		move.w	2(a1,d0.w),objoff_34(a0) ; load vertical speed
		move.w	2(a1,d0.w),yspeed(a0)
		move.b	#$C,sprvs(a0)
		move.b	#4,actflg(a0)
		bset	#0,actflg(a0)
		move.b	#6,sprpri(a0)
		move.b	#8,sprhsize(a0)
		move.b	#7,pattim(a0)
		bra.w	actionsub
; ===========================================================================

Anml_FromEnemy:
		addq.b	#2,r_no0(a0)
		bsr.w	random
		andi.w	#1,d0
		moveq	#0,d1
		move.b	(stageno).w,d1
		add.w	d1,d1
		add.w	d0,d1
		lea	Anml_VarIndex(pc),a1
		move.b	(a1,d1.w),d0
		move.b	d0,objoff_30(a0)
		lsl.w	#3,d0
		lea	Anml_Variables(pc),a1
		adda.w	d0,a1
		move.w	(a1)+,objoff_32(a0)	; load horizontal speed
		move.w	(a1)+,objoff_34(a0)	; load vertical speed
		move.l	(a1)+,patbase(a0)	; load mappings
		move.w	#make_art_tile(ArtTile_Animal_1,0,0),sproffset(a0)	; VRAM setting for 1st animal
		btst	#0,objoff_30(a0)	; is 1st animal used?
		beq.s	loc_90C0	; if yes, branch
		move.w	#make_art_tile(ArtTile_Animal_2,0,0),sproffset(a0)	; VRAM setting for 2nd animal

loc_90C0:
		move.b	#$C,sprvs(a0)
		move.b	#4,actflg(a0)
		bset	#0,actflg(a0)
		move.b	#6,sprpri(a0)
		move.b	#8,sprhsize(a0)
		move.b	#7,pattim(a0)
		move.b	#2,patno(a0)
		move.w	#-$400,yspeed(a0)
		tst.b	(bossflag).w
		bne.s	loc_911C
		bsr.w	actwkchk
		bne.s	Anml_Display
		_move.b	#tensuu_act,actno(a1) ; load points object
		move.w	xposi(a0),xposi(a1)
		move.w	yposi(a0),yposi(a1)
		move.w	objoff_3E(a0),d0
		lsr.w	#1,d0
		move.b	d0,patno(a1)

Anml_Display:
		bra.w	actionsub
; ===========================================================================

loc_911C:
		move.b	#$12,r_no0(a0)
		clr.w	xspeed(a0)
		bra.w	actionsub
; ===========================================================================

loc_912A:
		tst.b	actflg(a0)
		bpl.w	frameout
		bsr.w	ObjectFall
		tst.w	yspeed(a0)
		bmi.s	loc_9180
		jsr	(emycol_d).l
		tst.w	d1
		bpl.s	loc_9180
		add.w	d1,yposi(a0)
		move.w	objoff_32(a0),xspeed(a0)
		move.w	objoff_34(a0),yspeed(a0)
		move.b	#1,patno(a0)
		move.b	objoff_30(a0),d0
		add.b	d0,d0
		addq.b	#4,d0
		move.b	d0,r_no0(a0)
		tst.b	(bossflag).w
		beq.s	loc_9180
		btst	#4,(v_vbla_byte).w
		beq.s	loc_9180
		neg.w	xspeed(a0)
		bchg	#0,actflg(a0)

loc_9180:
		bra.w	actionsub
; ===========================================================================

loc_9184:
		bsr.w	ObjectFall
		move.b	#1,patno(a0)
		tst.w	yspeed(a0)
		bmi.s	loc_91AE
		move.b	#0,patno(a0)
		jsr	(emycol_d).l
		tst.w	d1
		bpl.s	loc_91AE
		add.w	d1,yposi(a0)
		move.w	objoff_34(a0),yspeed(a0)

loc_91AE:
		tst.b	userflag(a0)
		bne.s	loc_9224
		tst.b	actflg(a0)
		bpl.w	frameout
		bra.w	actionsub
; ===========================================================================

loc_91C0:
		bsr.w	speedset2
		addi.w	#$18,yspeed(a0)
		tst.w	yspeed(a0)
		bmi.s	loc_91FC
		jsr	(emycol_d).l
		tst.w	d1
		bpl.s	loc_91FC
		add.w	d1,yposi(a0)
		move.w	objoff_34(a0),yspeed(a0)
		tst.b	userflag(a0)
		beq.s	loc_91FC
		cmpi.b	#$A,userflag(a0)
		beq.s	loc_91FC
		neg.w	xspeed(a0)
		bchg	#0,actflg(a0)

loc_91FC:
		subq.b	#1,pattim(a0)
		bpl.s	loc_9212
		move.b	#1,pattim(a0)
		addq.b	#1,patno(a0)
		andi.b	#1,patno(a0)

loc_9212:
		tst.b	userflag(a0)
		bne.s	loc_9224
		tst.b	actflg(a0)
		bpl.w	frameout
		bra.w	actionsub
; ===========================================================================

loc_9224:
		move.w	xposi(a0),d0
		sub.w	(v_player+xposi).w,d0
		bcs.s	loc_923C
		subi.w	#$180,d0
		bpl.s	loc_923C
		tst.b	actflg(a0)
		bpl.w	frameout

loc_923C:
		bra.w	actionsub
; ===========================================================================

loc_9240:
		tst.b	actflg(a0)
		bpl.w	frameout
		subq.w	#1,objoff_36(a0)
		bne.w	loc_925C
		move.b	#2,r_no0(a0)
		move.b	#3,sprpri(a0)

loc_925C:
		bra.w	actionsub
; ===========================================================================

loc_9260:
		bsr.w	where_is_sonic
		bcc.s	loc_927C
		move.w	objoff_32(a0),xspeed(a0)
		move.w	objoff_34(a0),yspeed(a0)
		move.b	#$E,r_no0(a0)
		bra.w	loc_91C0
; ===========================================================================

loc_927C:
		bra.w	loc_9224
; ===========================================================================

loc_9280:
		bsr.w	where_is_sonic
		bpl.s	loc_92B6
		clr.w	xspeed(a0)
		clr.w	objoff_32(a0)
		bsr.w	speedset2
		addi.w	#$18,yspeed(a0)
		bsr.w	loc_93C4
		bsr.w	loc_93EC
		subq.b	#1,pattim(a0)
		bpl.s	loc_92B6
		move.b	#1,pattim(a0)
		addq.b	#1,patno(a0)
		andi.b	#1,patno(a0)

loc_92B6:
		bra.w	loc_9224
; ===========================================================================

loc_92BA:
		bsr.w	where_is_sonic
		bpl.s	loc_9310
		move.w	objoff_32(a0),xspeed(a0)
		move.w	objoff_34(a0),yspeed(a0)
		move.b	#4,r_no0(a0)
		bra.w	loc_9184
; ===========================================================================

loc_92D6:
		bsr.w	ObjectFall
		move.b	#1,patno(a0)
		tst.w	yspeed(a0)
		bmi.s	loc_9310
		move.b	#0,patno(a0)
		jsr	(emycol_d).l
		tst.w	d1
		bpl.s	loc_9310
		not.b	objoff_29(a0)
		bne.s	loc_9306
		neg.w	xspeed(a0)
		bchg	#0,actflg(a0)

loc_9306:
		add.w	d1,yposi(a0)
		move.w	objoff_34(a0),yspeed(a0)

loc_9310:
		bra.w	loc_9224
; ===========================================================================

loc_9314:
		bsr.w	where_is_sonic
		bpl.s	loc_932E
		clr.w	xspeed(a0)
		clr.w	objoff_32(a0)
		bsr.w	ObjectFall
		bsr.w	loc_93C4
		bsr.w	loc_93EC

loc_932E:
		bra.w	loc_9224
; ===========================================================================

loc_9332:
		bsr.w	where_is_sonic
		bpl.s	loc_936C
		bsr.w	ObjectFall
		move.b	#1,patno(a0)
		tst.w	yspeed(a0)
		bmi.s	loc_936C
		move.b	#0,patno(a0)
		jsr	(emycol_d).l
		tst.w	d1
		bpl.s	loc_936C
		neg.w	xspeed(a0)
		bchg	#0,actflg(a0)
		add.w	d1,yposi(a0)
		move.w	objoff_34(a0),yspeed(a0)

loc_936C:
		bra.w	loc_9224
; ===========================================================================

loc_9370:
		bsr.w	where_is_sonic
		bpl.s	loc_93C0
		bsr.w	speedset2
		addi.w	#$18,yspeed(a0)
		tst.w	yspeed(a0)
		bmi.s	loc_93AA
		jsr	(emycol_d).l
		tst.w	d1
		bpl.s	loc_93AA
		not.b	objoff_29(a0)
		bne.s	loc_93A0
		neg.w	xspeed(a0)
		bchg	#0,actflg(a0)

loc_93A0:
		add.w	d1,yposi(a0)
		move.w	objoff_34(a0),yspeed(a0)

loc_93AA:
		subq.b	#1,pattim(a0)
		bpl.s	loc_93C0
		move.b	#1,pattim(a0)
		addq.b	#1,patno(a0)
		andi.b	#1,patno(a0)

loc_93C0:
		bra.w	loc_9224
; ===========================================================================

loc_93C4:
		move.b	#1,patno(a0)
		tst.w	yspeed(a0)
		bmi.s	locret_93EA
		move.b	#0,patno(a0)
		jsr	(emycol_d).l
		tst.w	d1
		bpl.s	locret_93EA
		add.w	d1,yposi(a0)
		move.w	objoff_34(a0),yspeed(a0)

locret_93EA:
		rts
; ===========================================================================

loc_93EC:
		bset	#0,actflg(a0)
		move.w	xposi(a0),d0
		sub.w	(v_player+xposi).w,d0
		bcc.s	locret_9402
		bclr	#0,actflg(a0)

locret_9402:
		rts

; ||||||||||||||| S U B R O U T I N E |||||||||||||||||||||||||||||||||||||||


; [FRIEND.ASM:447] ソニック・ザ・ヘッジホッグの位置から移動開始を判断。
;     "Decide from Sonic the Hedgehog’s position whether to start moving."
;     (annotates: where_is_sonic (English: “Carry Set Go / Carry Clear Wait”))
where_is_sonic:	; disasm: sub_9404
		move.w	(v_player+xposi).w,d0
		sub.w	xposi(a0),d0
		subi.w	#$B8,d0
		rts
; End of function sub_9404

; ---- end _incObj/28 Animals.asm
; ---- begin _incObj/29 Points.asm
; ---------------------------------------------------------------------------
; Object 29 - points that appear when you destroy something
; ---------------------------------------------------------------------------

tensuu:	; disasm: Points
		moveq	#0,d0
		move.b	r_no0(a0),d0
		move.w	Poi_Index(pc,d0.w),d1
		jsr	Poi_Index(pc,d1.w)
		bra.w	actionsub
; ===========================================================================
Poi_Index:	dc.w Poi_Main-Poi_Index
		dc.w Poi_Slower-Poi_Index
; ===========================================================================

Poi_Main:	; Routine 0
		addq.b	#2,r_no0(a0)
		move.l	#Map_Poi,patbase(a0)
		move.w	#make_art_tile(ArtTile_Points,1,0),sproffset(a0)
		move.b	#4,actflg(a0)
		move.b	#1,sprpri(a0)
		move.b	#8,sprhsize(a0)
		move.w	#-$300,yspeed(a0) ; move object upwards

Poi_Slower:	; Routine 2
		tst.w	yspeed(a0)	; is object moving?
		bpl.w	frameout	; if not, delete
		bsr.w	speedset2
		addi.w	#$18,yspeed(a0)	; reduce object speed
		rts

; ---- end _incObj/29 Points.asm
pengpat:	include	"_maps/Animals 1.asm"	; disasm: Map_Animal1
azarpat:	include	"_maps/Animals 2.asm"	; disasm: Map_Animal2
fbutapat:	include	"_maps/Animals 3.asm"	; disasm: Map_Animal3
usagipat = pengpat
flicpat = azarpat
niwapat = azarpat
risupat = fbutapat
Map_Poi:	include	"_maps/Points.asm"
