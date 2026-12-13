; ===========================================================================
; BOSS4.ASM
; Original file date 1991-04-29, ROM range 019068-01989D (REV01)
; Layout per The Sonic Code Book, Appendix A (Module Map).
; ===========================================================================
; ---------------------------------------------------------------------------
; Translated developer comments from the original BOSS4.ASM
; (The Sonic Code Book, Appendices N/O). Line numbers are the original file's.
; Comments tied to a known label are placed inline above that label instead.
; ---------------------------------------------------------------------------
; [BOSS4.ASM:16-17] ワークアサイン / １．ボス専用
;     "Work assignment / 1. Boss only"
; [BOSS4.ASM:18] userflag+1 equ $29 ;1:良く使うワークだね。
;     "A work field that gets used a lot, huh."
;     (annotates: commented-out equ)
; [BOSS4.ASM:19-21] シーソーのワークアドレスの下位① / 〃② / 〃③
;     "Low word of the seesaw work addresses ①②③"
;     (annotates: b4siso0-2)
; [BOSS4.ASM:23] ２．ボスとパーツ共用。
;     "2. Shared by the boss and its parts."
; [BOSS4.ASM:24-25] 移動の基本になる横位置。 / 縦位置。
;     "Base horizontal / vertical position for movement."
; [BOSS4.ASM:26-28] 汎用のタイマー / 汎用のフラグ / 三角関数用ワーク。
;     "General timer / general flag / work for the trig functions"
; [BOSS4.ASM:30] ３．おやじ・バックファイア・ノズル用
;     "3. For the old man, the backfire and the nozzle."
;     (annotates: actwkadr)
; [BOSS4.ASM:33] ４．ソニック用。
;     "4. For Sonic."
;     (annotates: jumpflag equ $3c)
; [BOSS4.ASM:36] ５．シーソーの爆弾用。
;     "5. For the seesaw bomb."
; [BOSS4.ASM:37-39] xposi_m 相当 etc.
;     "equivalent to xposi_m / yposi_m / yspeed_m"
; [BOSS4.ASM:40-41] 左下０，水平１，右下２ / パターンナンバーとイコールになる。
;     "Down-left 0, level 1, down-right 2. Equals the pattern number."
;     (annotates: sisoo_flag)
; [BOSS4.ASM:47] ナンバーアサイン。
;     "Number assignment."
; [BOSS4.ASM:48] 左側スクロールの限界。
;     "Limit of the left-side scroll."
;     (annotates: screen_l $2000)
; [BOSS4.ASM:49-50] 移動時の左端と 右端のポジション。
;     "Left-end and right-end positions while moving."
; [BOSS4.ASM:51] 基準になる縦位置。
;     "Reference vertical position."
; [BOSS4.ASM:52] 1fc8
;     "(old value)"
;     (annotates: end_scr_limit $2160)
; [BOSS4.ASM:54] 通常の横スピード。今回は絶対１以下！！！
;     "Normal horizontal speed. This time, absolutely 1 or less!!!"
;     (annotates: horizon_V equ $0200 — contradicts the value (2 px/frame; disasm move.w #$200,obVelX). The attack test at 278-281 is an exact beq on X, which only can’t skip at ≤1 px/frame. It still works because the boss’s X stays even after the 1 px/frame entry (start $2188, entry ends on even X) — inference.)
; [BOSS4.ASM:55-57] 上昇するスピード。 / 降下するスピード。 / 攻撃中の停止時間。
;     "Rising speed / falling speed / stop time while attacking"
;     (annotates: rise_V, fall_V unused; fire_wait 40)
; [BOSS4.ASM:58-64] (no comment)
;     ""
;     (annotates: xs0..xs5 fixed seesaw-X constants, never used)
; [BOSS4.ASM:75] ＺＯＮＥ４（ＳＴＡＲ ＬＩＧＨＴ ＺＯＮＥ）のボス。
;     "ZONE 4 (STAR LIGHT ZONE) boss."
; [BOSS4.ASM:97] ボス４初期化。
;     ""
; [BOSS4.ASM:105-106] コリジョンの大きさ。 / ＨＰ
;     "Collision size / HP"
; [BOSS4.ASM:131] シーソーを捜せ！！ ３台あるはずだ！
;     "Find the seesaws!! There should be three!"
;     (annotates: object-list scan)
; [BOSS4.ASM:132] ワークの先頭。
;     "Start of the work table."
; [BOSS4.ASM:133] ばっふぁ。
;     "Buffah.” (バッファ written jokily in hiragana)"
; [BOSS4.ASM:137, 139] こいつはシーソーか？ / しかもボス用か？
;     "Is this guy a seesaw? / And is it a boss one?"
;     (annotates: userflag ≠ 0)
; [BOSS4.ASM:141, 143] 下位アドレスだけ保存。 / アドレスを進める。
;     "Save only the low address / advance the address"
; [BOSS4.ASM:148, 175, 188, 241, 295] ボス４のアクション。 / ボス４登場。 / ボス４の共通部分。 / ボス４左右に移動。 / ボス４攻撃。
;     "Boss 4’s action / enters / common part / moves left-right / attack"
; [BOSS4.ASM:166-171] 右端から出てくる。 / 左右に振る。 / 攻撃する。 / 爆発する。 / 落ちる。 / 逃げる。
;     "r_no1 table"
; [BOSS4.ASM:245-258] 横位置を得る。 / 左から右へ。 / どちらを向いているか？ / 右から左へ。 / 左端に来たかな？ / まだ。 / 方向転換。 / 右端へ着いたか？ / 方向を転換。
;     "Get X / left to right / which way is it facing? / right to left / reached the left end? / not yet / turn round / reached the right end? / change direction"
; [BOSS4.ASM:260] 位置をみて、ここで攻撃するかを判断。
;     "Look at the position and decide whether to attack here."
; [BOSS4.ASM:261-265] ボス横位置。 / 符号拡張用。 / シーソー３台。 / 格納元。 / 中心からのオフセット。
;     "Boss X / for sign extension / three seesaws / storage source / offset from centre"
; [BOSS4.ASM:273] シーソーのアドレスを取り出す。
;     "Fetch the seesaw’s address."
; [BOSS4.ASM:275-276] ソニックが乗っていたら 落とさない。
;     "If Sonic is on it, don’t drop [a bomb]."
; [BOSS4.ASM:278-279] シーソーの中心位置。 / シーソーの端。
;     "Seesaw centre / seesaw end"
; [BOSS4.ASM:285] ここにきたら攻撃は無しよ。
;     "If we get here, no attack, OK?"
; [BOSS4.ASM:288-290] どのシーソーの上か記録。 / モードを攻撃へ。 / 攻撃中は止まる。
;     "Record which seesaw it’s over / mode → attack / stop while attacking"
; [BOSS4.ASM:305] ここでジャンプは非常に困る。
;     "A jump (branch) here would be very troublesome."
; [BOSS4.ASM:311] シーソーのアドレス。
;     ""
; [BOSS4.ASM:312] ?Does_this_siso_have_a_ball??? (English)
;     ""
; [BOSS4.ASM:320] ?There_are_no_balls_Then_go_ATTACK!! 鉄球を作る。
;     "… make an iron ball."
; [BOSS4.ASM:322-323] ボスアドレスをプッシュ。 / シーソーアドレスをセット。
;     ""
; [BOSS4.ASM:325] movea は ccr が変化しない。
;     "movea doesn’t change the CCR."
;     (annotates: justifies bne after movea.l (sp)+,a0)
; [BOSS4.ASM:326] ワークがなけりゃしかたない。
;     "If there’s no work slot, it can’t be helped."
; [BOSS4.ASM:330] ボスのyposiを記録。
;     "Record the boss’s yposi."
;     (annotates: addi.w #$20,yposi(a1) — comment describes the previous line)
; [BOSS4.ASM:332] シーソーのアドレスを記録。
;     ""
; [BOSS4.ASM:360] なにかを伝える。
;     "Tells something."
;     (annotates: bossflag)
; [BOSS4.ASM:500] 飛行船のノズル。
;     ""
; [BOSS4.ASM:528] 横位置からフレームアウトを判断。
;     "Decide frame-out from the X position."
; [BOSS4.ASM:547] イニシアル。
;     "Initial."
; [BOSS4.ASM:551-558] マップアドレス。 / オフセットデータ。 / パターンナンバーをセット / スクロールに乗る。 / 内部的なプライオリティ。 / コリジョンのデータ。 / 横の大きさ。 / 本体になるシーソーのアドレス。
;     "Map address / offset data / set pattern number / ride the scroll / internal priority / collision data / horizontal size / address of the seesaw that is its “body"
; [BOSS4.ASM:562-563] 自分の位置。 / シーソーのどちら側にあるのか？
;     "My position / which side of the seesaw is it on?"
; [BOSS4.ASM:571] 堕ちていく・・・
;     "Falling, falling…” — written with 堕 (fall from grace), not 落: a mock-dramatic choice"
;     (annotates: b4sb_fall)
; [BOSS4.ASM:574] 落下。
;     "Fall."
; [BOSS4.ASM:586, 781] 基本縦位置にオフセットを加える。
;     "Add the offset to the base Y."
; [BOSS4.ASM:588] まだシーソーにとどかない。
;     "Hasn’t reached the seesaw yet."
; [BOSS4.ASM:590, 784] シーソーについた。
;     "Reached the seesaw."
; [BOSS4.ASM:593-595, 786-788] どちらを向いているのか。 / 左 / 右
;     "Which way is it facing / left / right"
; [BOSS4.ASM:597] 時限爆弾。
;     "Time bomb."
;     (annotates: #30*08 = 240 frames)
; [BOSS4.ASM:606, 610] シーソーに乗っている。 / 本体のワークアドレス。
;     "Sitting on the seesaw / the body’s work address"
;     (annotates: b4sb_wait)
; [BOSS4.ASM:612-616] 本体とシーソーフラグを比較 ①水平→傾き ②傾き→反転 ③変化せず ?jump4 を求める。
;     "Compare the body and the seesaw flag to find: ① level→tilted, ② tilted→flipped, ③ unchanged (?jump4)."
; [BOSS4.ASM:618-619] ①水平→傾きの場合のyspeed / 〃 xspeed
;     "yspeed / xspeed for case ①"
;     (annotates: -$818, -$114)
; [BOSS4.ASM:623-624] a10 以下②傾き→反転の場合 / 0de
;     "Old values $A10 / $0DE; “below: case ② tilted→flipped"
;     (annotates: current -$0960, -$00f4)
; [BOSS4.ASM:625] ソニックのyspeed。
;     "Sonic’s yspeed."
;     (annotates: reads sysp_m(a1) of the seesaw — the seesaw’s copy of the lander’s speed (inference))
; [BOSS4.ASM:627-628] -$e00 / -$096
;     "old values"
;     (annotates: current -$a20, -$080)
; [BOSS4.ASM:630] ①②の共通部分。
;     "Common part of ① and ②."
; [BOSS4.ASM:634-636] 横の位置を中心と比べて、必要ならば横向きのスピードを符号反転する。
;     "Compare X with the centre and, if needed, invert the sign of the horizontal speed."
; [BOSS4.ASM:637] gray (English)
;     ""
;     (annotates: patno 1)
; [BOSS4.ASM:641-642] アクションを進める。 / ジャンプに移行。
;     "Advance / go to the jump."
; [BOSS4.ASM:645] 本体と sisoo_flag が同じ場合。
;     "When the body and sisoo_flag are the same."
; [BOSS4.ASM:647-648] 傾き： 左 平 右 / 本体のpatno 0 , 1 & 2
;     "Tilt: left / flat / right ↔ body’s patno 0, 1 & 2"
; [BOSS4.ASM:649-659] 中心からの距離の大きさ。 / 中心からどちら側にいるのか。 / 左側の場合。 / 中心位置。 / 縦位置オフセット。 / 新縦位置。
;     "Distance from centre / which side of centre / left-side case / centre / Y offset / new Y"
; [BOSS4.ASM:662-663] ずれるのは困るので 小数点以下を切り捨てる。
;     "Drift would be a problem, so truncate the fraction."
; [BOSS4.ASM:664] 時限爆弾の処理。
;     "Time-bomb handling."
;     (annotates: blink speeds up at 120 and 60 (672-686))
; [BOSS4.ASM:689] 飛び上がっている。
;     "Flying up."
;     (annotates: b4sb_jump)
; [BOSS4.ASM:692-693] ボスとのコリジョン。 / ボスを探す。
;     "Collision with the boss / find the boss"
; [BOSS4.ASM:702] ここでジャンプはぜってーまじー。
;     "Jumping here would be seriously bad. (slang: ぜってー = 絶対 “absolutely”, まじー = まずい “bad”)"
;     (annotates: boss not found)
; [BOSS4.ASM:704, 706] ボス / 爆弾
;     "boss / bomb"
; [BOSS4.ASM:711-738] boss left edge … (English)
;     ""
;     (annotates: special_colision0/1 (sic))
; [BOSS4.ASM:747, 749, 753] 自分も爆発。 / ボスとコリジョン発生。 / 移動もしない。
;     "Explode myself too / collision with the boss / don’t move either"
;     (annotates: bomb hits boss: subq.b #1,colicnt(a1))
; [BOSS4.ASM:758, 768] 上昇 / 降下
;     "Rising / falling"
; [BOSS4.ASM:762] もとの位置から$30以上あがったか？
;     "Risen $30 or more from the original spot?"
;     (annotates: code uses $2f)
; [BOSS4.ASM:764] まだ上がってないからもう一回移動。
;     "Not up there yet, so move once more."
;     (annotates: double move = double speed)
; [BOSS4.ASM:790] 分裂しない。
;     "Doesn’t split."
;     (annotates: userflag ≠ “SP”)
; [BOSS4.ASM:793] sisoo_fjagを統一する。
;     "Unify the sisoo_fjag (typo for flag)."
; [BOSS4.ASM:795-796] パターンナンバーと比較。 / 同じならば問題はない。
;     "Compare with the pattern number / if same, no problem"
; [BOSS4.ASM:798-799] ソニックは乗っていたのか？？ / いなかった。
;     "Was Sonic on it?? / He wasn’t."
; [BOSS4.ASM:800-801] 本体のアクションを操作。① / ②
;     "Manipulate the body’s (seesaw’s) action ① ②"
; [BOSS4.ASM:803-805] ソニックを打ち上げる。 / 自分のＹスピードを反転して ソニックに入れてやる。
;     "Launch Sonic / invert my Y speed and give it to Sonic"
; [BOSS4.ASM:806] 今は水平か？
;     "Is it level now?"
;     (annotates: halve if level)
; [BOSS4.ASM:810-812] ソニックはジャンプ中だ。 / ソニックは何にも乗っていない。 / jumpflagをクリア。
;     "Sonic is mid-jump / Sonic is standing on nothing / clear jumpflag"
; [BOSS4.ASM:815] ここでボールにしてやる。
;     "Here we turn him into a ball."
;     (annotates: ballset)
; [BOSS4.ASM:817-823] アクションのモードを変更。 / サウンド。 / スピードを０クリア。 / ウエイトに変更。
;     "Change the action mode / sound / zero the speed / change to wait"
; [BOSS4.ASM:836] 爆発。
;     "Explosion."
;     (annotates: b4sb_bomb)
; [BOSS4.ASM:864] 画面内にいる。
;     "It’s on screen."
; [BOSS4.ASM:870] 飛び散るスピード。
;     "Scatter speeds."
;     (annotates: speedtbl)
; [BOSS4.ASM:883] 強引なパターンチェンジ。
;     "A brute-force pattern change."
;     (annotates: systemtimer bit → patno)



; ---- begin _incObj/7A Boss - Star Light.asm
; ---------------------------------------------------------------------------
; Object 7A - Eggman (SLZ)
; ---------------------------------------------------------------------------

boss4:	; disasm: BossStarLight
		moveq	#0,d0
		move.b	r_no0(a0),d0
		move.w	BossStarLight_Index(pc,d0.w),d1
		jmp	BossStarLight_Index(pc,d1.w)
; ===========================================================================
BossStarLight_Index:
		dc.w BossStarLight_Main-BossStarLight_Index
		dc.w BossStarLight_ShipMain-BossStarLight_Index
		dc.w BossStarLight_FaceMain-BossStarLight_Index
		dc.w boss4fire-BossStarLight_Index
		dc.w BossStarLight_TubeMain-BossStarLight_Index

BossStarLight_ObjData:	dc.b 2,	0, 4		; routine number, animation, priority
		dc.b 4,	1, 4
		dc.b 6,	7, 4
		dc.b 8,	0, 3
; ===========================================================================

BossStarLight_Main:
		move.w	#boss_slz_x+$188,xposi(a0)
		move.w	#boss_slz_y+$18,yposi(a0)
		move.w	xposi(a0),objoff_30(a0)
		move.w	yposi(a0),objoff_38(a0)
		move.b	#$F,colino(a0)
		move.b	#8,colicnt(a0) ; set number of hits to 8
		lea	BossStarLight_ObjData(pc),a2
		movea.l	a0,a1
		moveq	#3,d1
		bra.s	BossStarLight_LoadBoss
; ===========================================================================

BossStarLight_Loop:
		jsr	(actwkchk2).l
		bne.s	loc_1895C
		_move.b	#boss4_act,actno(a1)
		move.w	xposi(a0),xposi(a1)
		move.w	yposi(a0),yposi(a1)

BossStarLight_LoadBoss:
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
		dbf	d1,BossStarLight_Loop	; repeat sequence 3 more times

loc_1895C:
	if FixBugs
		lea	(v_lvlobjspace).w,a1
	else
		lea	(playerwk+actwide*1).w,a1 ; Nonsensical starting point, since dynamic object allocations begin at v_lvlobjspace.
	endif
		lea	objoff_2A(a0),a2
		moveq	#sisoo_act,d0
	if FixBugs
		moveq	#(v_lvlobjend-v_lvlobjspace)/actwide-1,d1
	else
		moveq	#(playerwk_end-(playerwk+actwide*1))/actwide/2-1,d1	; Nonsensical length, it only covers the first half of object RAM.
	endif

loc_18968:
		cmp.b	actno(a1),d0
		bne.s	loc_18974
		tst.b	userflag(a1)
		beq.s	loc_18974
		move.w	a1,(a2)+

loc_18974:
		adda.w	#actwide,a1
		dbf	d1,loc_18968

BossStarLight_ShipMain:	; Routine 2
		moveq	#0,d0
		move.b	r_no1(a0),d0
		move.w	BossStarLight_ShipIndex(pc,d0.w),d0
		jsr	BossStarLight_ShipIndex(pc,d0.w)
		lea	(boss1chg).l,a1
		jsr	(patchg).l
		moveq	#3,d0
		and.b	cddat(a0),d0
		andi.b	#$FC,actflg(a0)
		or.b	d0,actflg(a0)
		jmp	(actionsub).l
; ===========================================================================
BossStarLight_ShipIndex:
		dc.w loc_189B8-BossStarLight_ShipIndex
		dc.w loc_18A5E-BossStarLight_ShipIndex
		dc.w BossStarLight_MakeBall-BossStarLight_ShipIndex
		dc.w loc_18B48-BossStarLight_ShipIndex
		dc.w loc_18B80-BossStarLight_ShipIndex
		dc.w loc_18BC6-BossStarLight_ShipIndex
; ===========================================================================

loc_189B8:
		move.w	#-$100,xspeed(a0)
		cmpi.w	#boss_slz_x+$120,objoff_30(a0)
		bhs.s	loc_189CA
		addq.b	#2,r_no1(a0)

loc_189CA:
		bsr.w	speedset_m
		move.b	objoff_3F(a0),d0
		addq.b	#2,objoff_3F(a0)
		jsr	(sinset).l
		asr.w	#6,d0
		add.w	objoff_38(a0),d0
		move.w	d0,yposi(a0)
		move.w	objoff_30(a0),xposi(a0)
		bra.s	loc_189FE
; ===========================================================================

loc_189EE:
		bsr.w	speedset_m
		move.w	objoff_38(a0),yposi(a0)
		move.w	objoff_30(a0),xposi(a0)

loc_189FE:
		cmpi.b	#6,r_no1(a0)
		bhs.s	locret_18A44
		tst.b	cddat(a0)
		bmi.s	loc_18A46
		tst.b	colino(a0)
		bne.s	locret_18A44
		tst.b	objoff_3E(a0)
		bne.s	loc_18A28
		move.b	#$20,objoff_3E(a0)
		move.w	#sfx_HitBoss,d0
		jsr	(soundset).l	; play boss damage sound

loc_18A28:
		lea	(colorwk+$22).w,a1
		moveq	#0,d0
		tst.w	(a1)
		bne.s	loc_18A36
		move.w	#cWhite,d0

loc_18A36:
		move.w	d0,(a1)
		subq.b	#1,objoff_3E(a0)
		bne.s	locret_18A44
		move.b	#$F,colino(a0)

locret_18A44:
		rts
; ===========================================================================

loc_18A46:
		moveq	#100,d0
		bsr.w	scoreup
		move.b	#6,r_no1(a0)
		move.b	#$78,objoff_3C(a0)
		clr.w	xspeed(a0)
		rts
; ===========================================================================

loc_18A5E:
		move.w	objoff_30(a0),d0
		move.w	#$200,xspeed(a0)
		btst	#0,cddat(a0)
		bne.s	loc_18A7C
		neg.w	xspeed(a0)
		cmpi.w	#boss_slz_x+8,d0
		bgt.s	loc_18A88
		bra.s	loc_18A82
; ===========================================================================

loc_18A7C:
		cmpi.w	#boss_slz_x+$138,d0
		blt.s	loc_18A88

loc_18A82:
		bchg	#0,cddat(a0)

loc_18A88:
		move.w	xposi(a0),d0
		moveq	#-1,d1
		moveq	#2,d2
		lea	objoff_2A(a0),a2
		moveq	#$28,d4
		tst.w	xspeed(a0)
		bpl.s	loc_18A9E
		neg.w	d4

loc_18A9E:
		move.w	(a2)+,d1
		movea.l	d1,a3
		btst	#3,cddat(a3)
		bne.s	loc_18AB4
		move.w	xposi(a3),d3
		add.w	d4,d3
		sub.w	d0,d3
		beq.s	loc_18AC0

loc_18AB4:
		dbf	d2,loc_18A9E

		move.b	d2,userflag(a0)
		bra.w	loc_189CA
; ===========================================================================

loc_18AC0:
		move.b	d2,userflag(a0)
		addq.b	#2,r_no1(a0)
		move.b	#$28,objoff_3C(a0)
		bra.w	loc_189CA
; ===========================================================================

BossStarLight_MakeBall:
		cmpi.b	#$28,objoff_3C(a0)
		bne.s	loc_18B36
		moveq	#-1,d0
		move.b	userflag(a0),d0
		ext.w	d0
		bmi.s	loc_18B40
		subq.w	#2,d0
		neg.w	d0
		add.w	d0,d0
		lea	objoff_2A(a0),a1
		move.w	(a1,d0.w),d0
		movea.l	d0,a2
	if FixBugs
		lea	(v_lvlobjspace).w,a1
		moveq	#(v_lvlobjend-v_lvlobjspace)/actwide-1,d1
	else
		lea	(playerwk+actwide*1).w,a1 ; Nonsensical starting point, since dynamic object allocations begin at v_lvlobjspace.
		moveq	#(playerwk_end-(playerwk+actwide*1))/actwide/2-1,d1	; Nonsensical length, it only covers the first half of object RAM.
	endif

loc_18AFA:
		cmp.l	objoff_3C(a1),d0
		beq.s	loc_18B40
		adda.w	#actwide,a1
		dbf	d1,loc_18AFA

		move.l	a0,-(sp)
		lea	(a2),a0
		jsr	(actwkchk2).l
		movea.l	(sp)+,a0
		bne.s	loc_18B40
		move.b	#b4sball_act,actno(a1) ; load spiked ball object
		move.w	xposi(a0),xposi(a1)
		move.w	yposi(a0),yposi(a1)
		addi.w	#$20,yposi(a1)
		move.b	cddat(a2),cddat(a1)
		move.l	a2,objoff_3C(a1)

loc_18B36:
		subq.b	#1,objoff_3C(a0)
		beq.s	loc_18B40
		bra.w	loc_189FE
; ===========================================================================

loc_18B40:
		subq.b	#2,r_no1(a0)
		bra.w	loc_189CA
; ===========================================================================

loc_18B48:
		subq.b	#1,objoff_3C(a0)
		bmi.s	loc_18B52
		bra.w	bossbomb
; ===========================================================================

loc_18B52:
		addq.b	#2,r_no1(a0)
		clr.w	yspeed(a0)
		bset	#0,cddat(a0)
		bclr	#7,cddat(a0)
		clr.w	xspeed(a0)
		move.b	#-$18,objoff_3C(a0)
		tst.b	(bossflag).w
		bne.s	loc_18B7C
		move.b	#1,(bossflag).w

loc_18B7C:
		bra.w	loc_189FE
; ===========================================================================

loc_18B80:
		addq.b	#1,objoff_3C(a0)
		beq.s	loc_18B90
		bpl.s	loc_18B96
		addi.w	#$18,yspeed(a0)
		bra.s	loc_18BC2
; ===========================================================================

loc_18B90:
		clr.w	yspeed(a0)
		bra.s	loc_18BC2
; ===========================================================================

loc_18B96:
		cmpi.b	#$20,objoff_3C(a0)
		blo.s	loc_18BAE
		beq.s	loc_18BB4
		cmpi.b	#$2A,objoff_3C(a0)
		blo.s	loc_18BC2
		addq.b	#2,r_no1(a0)
		bra.s	loc_18BC2
; ===========================================================================

loc_18BAE:
		subq.w	#8,yspeed(a0)
		bra.s	loc_18BC2
; ===========================================================================

loc_18BB4:
		clr.w	yspeed(a0)
	if CB_Afterburner
		bsr.w	boss_ignition
	endif
		move.w	#bgm_SLZ,d0
		jsr	(bgmset).l		; play SLZ music

loc_18BC2:
		bra.w	loc_189EE
; ===========================================================================

loc_18BC6:
		move.w	#$400,xspeed(a0)
		move.w	#-$40,yspeed(a0)
		cmpi.w	#boss_slz_end,(scralim_right).w
		bhs.s	loc_18BE0
		addq.w	#2,(scralim_right).w
		bra.s	loc_18BE8
; ===========================================================================

loc_18BE0:
		tst.b	actflg(a0)
	if FixBugs
		bpl.s	BossStarLight_PopAndDelete
	else
		bpl.w	BossStarLight_Delete
	endif

loc_18BE8:
		bsr.w	speedset_m
		bra.w	loc_189CA

	if FixBugs
BossStarLight_PopAndDelete:
		; Avoid returning to BossStarLight_ShipMain to prevent a
		; display-and-delete bug.
		addq.l	#4,sp
		bra.w	BossStarLight_Delete
	endif
; ===========================================================================

BossStarLight_FaceMain:	; Routine 4
		moveq	#0,d0
		moveq	#1,d1
		movea.l	objoff_34(a0),a1
		move.b	r_no1(a1),d0
		cmpi.b	#6,d0
		bmi.s	loc_18C06
		moveq	#$A,d1
		bra.s	loc_18C1A
; ===========================================================================

loc_18C06:
		tst.b	colino(a1)
		bne.s	loc_18C10
		moveq	#5,d1
		bra.s	loc_18C1A
; ===========================================================================

loc_18C10:
		cmpi.b	#4,(v_player+r_no0).w
		blo.s	loc_18C1A
		moveq	#4,d1

loc_18C1A:
		move.b	d1,mstno(a0)
		cmpi.b	#$A,d0
		bne.s	loc_18C32
		move.b	#6,mstno(a0)
		tst.b	actflg(a0)
		bpl.w	BossStarLight_Delete

loc_18C32:
		bra.s	loc_18C6C
; ===========================================================================

; [BOSS4.ASM:473, 475] 爆発中？？ / 攻撃中？？
;     "Exploding?? / Attacking??"
;     (annotates: boss4fire — burner shown by default, hidden in attack/bomb/fall)
boss4fire:; Routine 6 [disasm: BossStarLight_FlameMain]
		move.b	#8,mstno(a0)
		movea.l	objoff_34(a0),a1
		cmpi.b	#$A,r_no1(a1)
		bne.s	loc_18C56
		tst.b	actflg(a0)
		bpl.w	BossStarLight_Delete
		move.b	#$B,mstno(a0)
		bra.s	loc_18C6C
; ===========================================================================

loc_18C56:
		cmpi.b	#8,r_no1(a1)
		bgt.s	loc_18C6C
		cmpi.b	#4,r_no1(a1)
		blt.s	loc_18C6C
		move.b	#7,mstno(a0)

loc_18C6C:
		lea	(boss1chg).l,a1
		jsr	(patchg).l

loc_18C78:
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

BossStarLight_TubeMain:	; Routine 8
		movea.l	objoff_34(a0),a1
		cmpi.b	#$A,r_no1(a1)
		bne.s	loc_18CB8
		tst.b	actflg(a0)
		bpl.w	BossStarLight_Delete

loc_18CB8:
		move.l	#boss2pat,patbase(a0)
		move.w	#make_art_tile(ArtTile_Eggman_Weapons,1,0),sproffset(a0)
		move.b	#3,patno(a0)
		bra.s	loc_18C78

; ---- end _incObj/7A Boss - Star Light.asm
; ---- begin _incObj/7B SLZ Boss Spikeball.asm
; ---------------------------------------------------------------------------
; Object 7B - exploding spikeys that Eggman drops (SLZ)
; ---------------------------------------------------------------------------

; [BOSS4.ASM:518] ボスがシーソーに落とす鉄球のアクション。
;     "Action of the iron ball the boss drops on the seesaw."
;     (annotates: b4sball (disasm BossSpikeball))
b4sball:	; disasm: BossSpikeball
		moveq	#0,d0
		move.b	r_no0(a0),d0
		move.w	BossSpikeball_Index(pc,d0.w),d0
		jsr	BossSpikeball_Index(pc,d0.w)
		move.w	objoff_30(a0),d0
		andi.w	#$FF80,d0
		move.w	(scra_h_posit).w,d1
		subi.w	#$80,d1
		andi.w	#$FF80,d1
		sub.w	d1,d0
		bmi.w	BossStarLight_Delete
		cmpi.w	#$280,d0
		bhi.w	BossStarLight_Delete
		jmp	(actionsub).l
; ===========================================================================
BossSpikeball_Index:
		dc.w BossSpikeball_Main-BossSpikeball_Index
		dc.w BossSpikeball_Fall-BossSpikeball_Index
		dc.w loc_18DC6-BossSpikeball_Index
		dc.w loc_18EAA-BossSpikeball_Index
		dc.w BossSpikeball_Explode-BossSpikeball_Index
		dc.w b4sb_mini-BossSpikeball_Index
; ===========================================================================

BossSpikeball_Main:	; Routine 0
		move.l	#sballpat,patbase(a0)
		move.w	#make_art_tile(ArtTile_Eggman_Spikeball,0,0),sproffset(a0)
		move.b	#1,patno(a0)
		ori.b	#4,actflg(a0)
		move.b	#4,sprpri(a0)
		move.b	#$8B,colino(a0)
		move.b	#$C,sprhsize(a0)
		movea.l	objoff_3C(a0),a1
		move.w	xposi(a1),objoff_30(a0)
		move.w	yposi(a1),objoff_34(a0)
		bset	#0,cddat(a0)
		move.w	xposi(a0),d0
		cmp.w	xposi(a1),d0
		bgt.s	loc_18D68
		bclr	#0,cddat(a0)
		move.b	#2,objoff_3A(a0)

loc_18D68:
		addq.b	#2,r_no0(a0)

BossSpikeball_Fall:	; Routine 2
		jsr	(ObjectFall).l
		movea.l	objoff_3C(a0),a1
		lea	(BossSpikeball_SeesawYOffset).l,a2
		moveq	#0,d0
		move.b	patno(a1),d0
		move.w	xposi(a0),d1
		sub.w	objoff_30(a0),d1
		bcc.s	loc_18D8E
		addq.w	#2,d0

loc_18D8E:
		add.w	d0,d0
		move.w	objoff_34(a0),d1
		add.w	(a2,d0.w),d1
		cmp.w	yposi(a0),d1
		bgt.s	locret_18DC4
		movea.l	objoff_3C(a0),a1
		moveq	#2,d1
		btst	#0,cddat(a0)
		beq.s	loc_18DAE
		moveq	#0,d1

loc_18DAE:
		move.w	#$F0,userflag(a0)
		move.b	#10,pattimm(a0)	; set frame duration to 10 frames
		move.b	pattimm(a0),pattim(a0)
		bra.w	loc_18FA2
; ===========================================================================

locret_18DC4:
		rts
; ===========================================================================

loc_18DC6:	; Routine 4
		movea.l	objoff_3C(a0),a1
		moveq	#0,d0
		move.b	objoff_3A(a0),d0
		sub.b	objoff_3A(a1),d0
		beq.s	loc_18E2A
		bcc.s	loc_18DDA
		neg.b	d0

loc_18DDA:
		move.w	#-$818,d1
		move.w	#-$114,d2
		cmpi.b	#1,d0
		beq.s	loc_18E00
		move.w	#-$960,d1
		move.w	#-$F4,d2
		cmpi.w	#$9C0,objoff_38(a1)
		blt.s	loc_18E00
		move.w	#-$A20,d1
		move.w	#-$80,d2

loc_18E00:
		move.w	d1,yspeed(a0)
		move.w	d2,xspeed(a0)
		move.w	xposi(a0),d0
		sub.w	objoff_30(a0),d0
		bcc.s	loc_18E16
		neg.w	xspeed(a0)

loc_18E16:
		move.b	#1,patno(a0)
		move.w	#$20,userflag(a0)
		addq.b	#2,r_no0(a0)
		bra.w	loc_18EAA
; ===========================================================================

loc_18E2A:
		lea	(BossSpikeball_SeesawYOffset).l,a2
		moveq	#0,d0
		move.b	patno(a1),d0
		move.w	#$28,d2
		move.w	xposi(a0),d1
		sub.w	objoff_30(a0),d1
		bcc.s	loc_18E48
		neg.w	d2
		addq.w	#2,d0

loc_18E48:
		add.w	d0,d0
		move.w	objoff_34(a0),d1
		add.w	(a2,d0.w),d1
		move.w	d1,yposi(a0)
		add.w	objoff_30(a0),d2
		move.w	d2,xposi(a0)
		clr.w	yposi+2(a0)
		clr.w	xposi+2(a0)
		subq.w	#1,userflag(a0)
		bne.s	loc_18E7A
		move.w	#$20,userflag(a0)
		move.b	#8,r_no0(a0)
		rts
; ===========================================================================

loc_18E7A:
		cmpi.w	#$78,userflag(a0)
		bne.s	loc_18E88
		move.b	#5,pattimm(a0)

loc_18E88:
		cmpi.w	#$3C,userflag(a0)
		bne.s	loc_18E96
		move.b	#2,pattimm(a0)

loc_18E96:
		subq.b	#1,pattim(a0)
		bgt.s	locret_18EA8
		bchg	#0,patno(a0)
		move.b	pattimm(a0),pattim(a0)

locret_18EA8:
		rts
; ===========================================================================

loc_18EAA:	; Routine 6
	if FixBugs
		lea	(v_lvlobjspace).w,a1
	else
		lea	(playerwk+actwide*1).w,a1 ; Nonsensical starting point, since dynamic object allocations begin at v_lvlobjspace.
	endif
		moveq	#boss4_act,d0
		moveq	#actwide,d1
	if FixBugs
		moveq	#(v_lvlobjend-v_lvlobjspace)/actwide-1,d2
	else
		moveq	#(playerwk_end-(playerwk+actwide*1))/actwide/2-1,d2	; Nonsensical length, it only covers the first half of object RAM.
	endif

loc_18EB4:
		cmp.b	actno(a1),d0
		beq.s	loc_18EC0
		adda.w	d1,a1
		dbf	d2,loc_18EB4

		bra.s	loc_18F38
; ===========================================================================

loc_18EC0:
		move.w	xposi(a1),d0
		move.w	yposi(a1),d1
		move.w	xposi(a0),d2
		move.w	yposi(a0),d3
		lea	BossSpikeball_BossHitbox(pc),a2
		lea	BossSpikeball_BallHitbox(pc),a3
		move.b	(a2)+,d4
		ext.w	d4
		add.w	d4,d0
		move.b	(a3)+,d4
		ext.w	d4
		add.w	d4,d2
		cmp.w	d0,d2
		blo.s	loc_18F38
		move.b	(a2)+,d4
		ext.w	d4
		add.w	d4,d0
		move.b	(a3)+,d4
		ext.w	d4
		add.w	d4,d2
		cmp.w	d2,d0
		blo.s	loc_18F38
		move.b	(a2)+,d4
		ext.w	d4
		add.w	d4,d1
		move.b	(a3)+,d4
		ext.w	d4
		add.w	d4,d3
		cmp.w	d1,d3
		blo.s	loc_18F38
		move.b	(a2)+,d4
		ext.w	d4
		add.w	d4,d1
		move.b	(a3)+,d4
		ext.w	d4
		add.w	d4,d3
		cmp.w	d3,d1
		blo.s	loc_18F38
		addq.b	#2,r_no0(a0)
		clr.w	userflag(a0)
		clr.b	colino(a1)
		subq.b	#1,colicnt(a1)
		bne.s	loc_18F38
		bset	#7,cddat(a1)
		clr.w	xspeed(a0)
		clr.w	yspeed(a0)

loc_18F38:
		tst.w	yspeed(a0)
		bpl.s	loc_18F5C
		jsr	(ObjectFall).l
		move.w	objoff_34(a0),d0
		subi.w	#$2F,d0
		cmp.w	yposi(a0),d0
		bgt.s	loc_18F58
		jsr	(ObjectFall).l

loc_18F58:
		bra.w	loc_18E7A
; ===========================================================================

loc_18F5C:
		jsr	(ObjectFall).l
		movea.l	objoff_3C(a0),a1
		lea	(BossSpikeball_SeesawYOffset).l,a2
		moveq	#0,d0
		move.b	patno(a1),d0
		move.w	xposi(a0),d1
		sub.w	objoff_30(a0),d1
		bcc.s	loc_18F7E
		addq.w	#2,d0

loc_18F7E:
		add.w	d0,d0
		move.w	objoff_34(a0),d1
		add.w	(a2,d0.w),d1
		cmp.w	yposi(a0),d1
		bgt.s	loc_18F58
		movea.l	objoff_3C(a0),a1
		moveq	#2,d1
		tst.w	xspeed(a0)
		bmi.s	loc_18F9C
		moveq	#0,d1

loc_18F9C:
		move.w	#0,userflag(a0)

loc_18FA2:
		move.b	d1,objoff_3A(a1)
		move.b	d1,objoff_3A(a0)
		cmp.b	patno(a1),d1
		beq.s	loc_19008
		bclr	#3,cddat(a1)
		beq.s	loc_19008
		clr.b	r_no1(a1)
		move.b	#2,r_no0(a1)
		lea	(v_player).w,a2
		move.w	yspeed(a0),yspeed(a2)
		neg.w	yspeed(a2)
		cmpi.b	#1,patno(a1)
		bne.s	loc_18FDC
		asr.w	yspeed(a2)

loc_18FDC:
		bset	#1,cddat(a2)
		bclr	#3,cddat(a2)
		clr.b	jumpflag(a2)
		move.l	a0,-(sp)
		lea	(a2),a0
		jsr	(ballset).l
		movea.l	(sp)+,a0
		move.b	#2,r_no0(a2)
		move.w	#sfx_Spring,d0
		jsr	(soundset).l	; play "spring" sound

loc_19008:
		clr.w	xspeed(a0)
		clr.w	yspeed(a0)
		addq.b	#2,r_no0(a0)
		bra.w	loc_18E7A

; ===========================================================================
BossSpikeball_SeesawYOffset:
		; Y offset between a falling spike ball and the target seesaw's side,
		; depending on the current slanting state of the seesaw.
		; Entries 1-3 are read if ball falls on left side, 3-5 if on right.
		dc.w -8				; left - seesaw is raised
		dc.w -$1C			; left - seesaw is flat
		dc.w -$2F			; shared - seesaw is lowered
		dc.w -$1C			; right - seesaw is flat
		dc.w -8				; right - seesaw is raised
		even

BossSpikeball_BossHitbox:
		dc.b -$18, $18+$18		; left to right
		dc.b -$18, $18+$18		; top to bottom
		even

BossSpikeball_BallHitbox:
		dc.b 8,	-8-8			; right to left
		dc.b 8, -8-8			; bottom to top
		even
; ===========================================================================

BossSpikeball_Explode:	; Routine 8
		move.b	#yarare2_act,actno(a0)
		clr.b	r_no0(a0)
		cmpi.w	#$20,userflag(a0)
		beq.s	BossSpikeball_MakeFrag
		rts
; ===========================================================================

BossSpikeball_MakeFrag:
		move.w	objoff_34(a0),yposi(a0)
		moveq	#3,d1
		lea	BossSpikeball_FragSpeed(pc),a2

BossSpikeball_Loop:
		jsr	(actwkchk).l
		bne.s	loc_1909A
		move.b	#b4sball_act,actno(a1) ; load shrapnel object
		move.b	#$A,r_no0(a1)
		move.l	#Map_BSBall,patbase(a1)
		move.b	#3,sprpri(a1)
		move.w	#make_art_tile(ArtTile_Eggman_Spikeball,0,0),sproffset(a1)
		move.w	xposi(a0),xposi(a1)
		move.w	yposi(a0),yposi(a1)
		move.w	(a2)+,xspeed(a1)
		move.w	(a2)+,yspeed(a1)
		move.b	#$98,colino(a1)
		ori.b	#4,actflg(a1)
		bset	#7,actflg(a1)
		move.b	#$C,sprhsize(a1)

loc_1909A:
		dbf	d1,BossSpikeball_Loop	; repeat sequence 3 more times

		rts
; ===========================================================================
BossSpikeball_FragSpeed:
		dc.w -$100, -$340	; horizontal, vertical
		dc.w -$A0, -$240
		dc.w $100, -$340
		dc.w $A0, -$240
; ===========================================================================

; [BOSS4.ASM:876] 爆発後の球。
;     "The ball after the explosion."
;     (annotates: b4sb_mini)
b4sb_mini:	; Routine $A [disasm: BossSpikeball_MoveFrag]
		jsr	(speedset2).l
		move.w	xposi(a0),objoff_30(a0)
		move.w	yposi(a0),objoff_34(a0)
		addi.w	#$18,yspeed(a0)
		moveq	#4,d0
		and.w	(v_vbla_word).w,d0
		lsr.w	#2,d0
		move.b	d0,patno(a0)
		tst.b	actflg(a0)
		bpl.w	BossStarLight_Delete
		rts

; ---- end _incObj/7B SLZ Boss Spikeball.asm
Map_BSBall:	include	"_maps/SLZ Boss Spikeball.asm"
