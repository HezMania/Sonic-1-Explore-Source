; ===========================================================================
; BOSS7.ASM
; Original file date 1991-05-15, ROM range 01A508-01AC03 (REV01)
; Layout per The Sonic Code Book, Appendix A (Module Map).
; ===========================================================================
; ---------------------------------------------------------------------------
; Translated developer comments from the original BOSS7.ASM
; (The Sonic Code Book, Appendices N/O). Line numbers are the original file's.
; Comments tied to a known label are placed inline above that label instead.
; ---------------------------------------------------------------------------
; [BOSS7.ASM:7-8] エンディングにいくのはここをサーチして下さい(Eが６こ) EEEEEE
;     "To find where it goes to the ending, please search for this (six E’s)."
;     (annotates: marker repeated at 511 before move.b #endingmd,gmmode)
; [BOSS7.ASM:18-19] 汎用フラグ１(主にOUT) / 汎用フラグ２(主に IN)
;     "General flag 1 (mainly OUT) / general flag 2 (mainly IN)"
;     (annotates: b7flag0/1 (out to the parts / in from them))
; [BOSS7.ASM:20-21] r_no1の代わり。 / 汎用ワーク
;     "Replaces r_no1 / general work (1 byte; B7ETC:25 says 4)"
;     (annotates: subr, bywork)
; [BOSS7.ASM:22-23] ランプのアドレス。下位 / ピストンのアドレス。下位
;     "Lamp / piston address, low word"
; [BOSS7.ASM:33-35] ピストン専用。 / ボスが乗っているかどうか。 / 00 == no ride ff == ride
;     "Piston only / whether the boss is riding"
;     (annotates: boss_ride)
; [BOSS7.ASM:37-41] ＣＧのロード状況。 + dco pistoncg ,$300*$20 ;$9c …
;     "Graphics load status (which art at which VRAM tile)"
;     (annotates: notes, commented)
; [BOSS7.ASM:51] 最後の大ボスだーっ！！
;     "It’s the last big boss!!"
; [BOSS7.ASM:61] 様々なステータスを確保。
;     "Allocate various statuses (slots)."
;     (annotates: b7init)
; [BOSS7.ASM:63-68] エッグマン本体。 / コンソールパネル。 / 待機している飛行機の脚。 / 飛行機に乗ってから。 / 待機している飛行機。 / 飛行機に乗ってから。
;     "Eggman himself / console panel / legs of the waiting aircraft / after boarding the aircraft (face) / the waiting aircraft / after boarding (flame)"
; [BOSS7.ASM:71-87] ok / OK
;     "checklist marks per part (b7oyaji row has none)"
;     (annotates: b7init_word)
; [BOSS7.ASM:97] スクロールを止める
;     "Stop the scroll."
;     (annotates: commented scralim_right write)
; [BOSS7.ASM:101] ６つのパートに分かれる。
;     "Splits into six parts."
; [BOSS7.ASM:105] 飛んだら好ましくない。
;     "Branching here is undesirable."
; [BOSS7.ASM:122] ピストン×４とランプを出す。
;     "Spawn pistons ×4 and the lamp."
; [BOSS7.ASM:132-133, 137, 140] ＩＤナンバー。 / ピストン４台。 / アドレスを記録。 / ピストンの番号。
;     ""
; [BOSS7.ASM:145-146] ＨＰ / *move.b #01,colicnt(a0) ;TEST
;     "HP 8; a TEST line with HP 1 left commented"
; [BOSS7.ASM:148] 初期化。
;     ""
;     (annotates: b7flag0 = -1)
; [BOSS7.ASM:169] 条件が揃うまで動かない。
;     "Doesn’t move until the conditions are met."
;     (annotates: tst.l divdevwk (art queue empty; disasm v_plc_buffer) + camera ≥ $2450; stirs ranum every frame)
; [BOSS7.ASM:183] 移動はピストンに任せる。
;     "Leave movement to the pistons."
; [BOSS7.ASM:186] ピストンで攻撃する。
;     "Attack with the pistons."
; [BOSS7.ASM:192] 組み合わせ番号を得る。0.4.8,c
;     "Get the combination number."
; [BOSS7.ASM:195] どっちに乗るか。
;     "Which one to ride."
;     (annotates: sign of the untouched high word of random)
; [BOSS7.ASM:200] この時点で、ｄ０の方にエッグマンは乗る。
;     "At this point, Eggman rides the d0 one."
; [BOSS7.ASM:205, 208] ナンバーを記録。 / ピストンのアドレス。
;     ""
; [BOSS7.ASM:209, 214] いくぜ！
;     "Here we go!"
;     (annotates: piston trigger flags)
; [BOSS7.ASM:210, 215] (乗ってる) / (乗ってない)
;     "(riding) / (not riding)"
; [BOSS7.ASM:216] ピストンカウンタ。
;     "Piston counter."
; [BOSS7.ASM:222] ダメージングと行動中かだけを見る。
;     "Only check damage and whether in action."
; [BOSS7.ASM:224-225] 終了 / ダメージ中 ???
;     "End / “damaged ???"
;     (annotates: label ?damaging)
; [BOSS7.ASM:233] コリジョンをとる。
;     "Do collision."
; [BOSS7.ASM:242, 256] ダメージングの最中か
;     "In the damage period?"
; [BOSS7.ASM:245] コリジョン発生。
;     "Collision occurred."
; [BOSS7.ASM:246] 適当。
;     "Arbitrary."
;     (annotates: addq.w #07,ranum (stir RNG on contact))
; [BOSS7.ASM:249-255] 右向きのスピード。 / どっちにいるのか。 / 左向きのスピード。 / スピードをセット
;     "Rightward speed / which side is he on / leftward speed / set the speed"
;     (annotates: knock Sonic back)
; [BOSS7.ASM:259-261] ＨＰ減算。 / 怒ってる時間。 / 爆発音。
;     "HP decrement / time spent angry (100) / explosion sound"
; [BOSS7.ASM:266, 269] 怒ってる / 笑ってる。
;     "Angry / laughing"
; [BOSS7.ASM:277, 298, 301] 鬼火で攻撃だ！！ / 鬼火で攻撃する。
;     "Attack with the will-o’-wisps!!"
;     (annotates: lamp phase)
; [BOSS7.ASM:284-287] やられた。 / 初期位置。 / 縦コリジョン用。
;     "Got beaten / initial position / for vertical collision"
; [BOSS7.ASM:290-294] 出てくるピストンの組み合わせ。 / 下２本 / 外２本 / 上２本 / 中２本
;     "Combinations of pistons that come out: bottom two / outer two / top two / middle two"
;     (annotates: consistent with B7ETC:74-77 (0 BL, 1 BR, 2 TL, 3 TR))
; [BOSS7.ASM:303, 309] アドレスを引き出す。 / ちょっと変更。
;     "Pull out the address / a small change"
; [BOSS7.ASM:317, 319] 終わったか？ / モードを戻す。
;     "Finished? / go back a mode"
; [BOSS7.ASM:330] ＯＨ ＭＹ ＧＯＤ！！
;     "(full-width English)"
;     (annotates: b7m_giveup)
; [BOSS7.ASM:335-337] 加速度に影響されない移動。 / 両手を広げたアクション。 / 加速だ！！
;     "Movement unaffected by gravity / arms-spread action / accelerate!!"
; [BOSS7.ASM:345, 366, 434, 437, 444, 445, 462] 5/1 wed
;     "dated edits (1991-05-01 was a Wednesday)"
;     (annotates: zone_flag advance moved from 462 (commented) to 345; collision disabled once flying (435-445); bra ?00 at 366)
; [BOSS7.ASM:350] 走って逃げる。
;     "Run away."
;     (annotates: b7m_run)
; [BOSS7.ASM:368-388] 14 … 19, $0300 … $0080
;     "cell distances and resulting speeds (no Japanese)"
; [BOSS7.ASM:394] ジャンプ用のスピード。
;     "Speed for the jump."
; [BOSS7.ASM:402] 飛行機に飛び乗る。
;     "Jump onto the aircraft."
; [BOSS7.ASM:423] 上昇速度。
;     "Rising speed."
; [BOSS7.ASM:424] なんと戦闘までするか！
;     "What — he’s even going to fight?!"
;     (annotates: colicnt = 1: the fleeing ship can still be hit)
; [BOSS7.ASM:448, 467] 鳥になって・・・① / ②
;     "Becoming a bird… ①/②"
;     (annotates: fly-away states)
; [BOSS7.ASM:450, 469] 飛んで逃げる。
;     "Fly away."
; [BOSS7.ASM:458] 横移動速度。
;     ""
; [BOSS7.ASM:472] カウンター
;     ""
; [BOSS7.ASM:484] 死んだらもうこりじょん取らない。
;     "Once dead, no more collision (こりじょん in hiragana)."
; [BOSS7.ASM:486] 落ちていく。
;     "Falling away."
; [BOSS7.ASM:493] ソニックのコントロール。
;     "Sonic’s control."
;     (annotates: plautoflag, swdata)
; [BOSS7.ASM:499] move.b #07,mstno+actwk00 ;上を見る
;     "Look up” — commented out"
;     (annotates: replaced by swdata = $0100 (fake Up press) at 500)
; [BOSS7.ASM:509] はみ出たら消す。
;     "Erase once it sticks out (off screen)."
; [BOSS7.ASM:512] エンディングだぜ！！
;     "It’s the ending, man!!” (だぜ = swaggering)"
; [BOSS7.ASM:527] 普段は出さない。
;     "Not shown normally."
;     (annotates: b7fire)
; [BOSS7.ASM:568, 603] 空なのかおやじ込みなのか。
;     "Is it empty, or with the old man in it?"
;     (annotates: cmpi.l #boss1pat,patbase(a1))
; [BOSS7.ASM:575] デフォルトのマスターナンバー
;     ""
; [BOSS7.ASM:590] ダメージ中のmstno
;     "mstno while damaged"
; [BOSS7.ASM:599] 引き込み脚のアクション。
;     "Action of the retracting legs."
;     (annotates: b7leg)
; [BOSS7.ASM:602, 643] 右向きだ！
;     "Facing right!"
; [BOSS7.ASM:608, 619] 位置をもらう。 / 引き込み終了。
;     "Take the position / retraction finished"
; [BOSS7.ASM:624] コントロールパネルのアクション。（いるだけ）
;     "Control panel action (it just sits there)."
;     (annotates: b7console)
; [BOSS7.ASM:638] えっぐまんを待つ飛行機（乗るまで）
;     "The aircraft waiting for Eggman (until he gets in)."
;     (annotates: b7ufo)
; [BOSS7.ASM:653] 新しい黒こげ。
;     "The new charred [sprites]."
;     (annotates: brokenchg, disasm FZ Damaged Eggmobile)
; [BOSS7.ASM:665, 675] 黒こげおやじ（大） / （小）
;     "Charred old man (large) / (small)"
; [BOSS7.ASM:671-673, 681-683] ぶち壊れライト / ぼろぼろエンジン / エンジンのケツ
;     "Smashed-up light / battered engine / the engine’s butt"
; [BOSS7.ASM:694] マップ テーブル 脚
;     "Map table: legs"
;     (annotates: b7legpat)


; ===========================================================================

boss7:	; disasm: BossFinal
		moveq	#0,d0
		move.b	r_no0(a0),d0
		move.w	BossFinal_Index(pc,d0.w),d0
		jmp	BossFinal_Index(pc,d0.w)
; ===========================================================================
BossFinal_Index:
		dc.w BossFinal_Main-BossFinal_Index
		dc.w BossFinal_Eggman-BossFinal_Index
		dc.w loc_1A38E-BossFinal_Index
		dc.w loc_1A346-BossFinal_Index
		dc.w b7oyaji-BossFinal_Index
		dc.w loc_1A3AC-BossFinal_Index
		dc.w loc_1A264-BossFinal_Index

BossFinal_ObjData:
		dc.w $100, $100, make_art_tile(ArtTile_FZ_Eggman_No_Vehicle,0,0)	; X pos, Y pos, VRAM setting
		dc.l boss7pat		; mappings pointer
		dc.w boss_fz_x+$160, boss_fz_y+$80, make_art_tile(ArtTile_FZ_Boss,0,0)
		dc.l pistonpat
		dc.w boss_fz_x+$290, boss_fz_y+$86, make_art_tile(ArtTile_FZ_Eggman_Fleeing,0,0)
		dc.l Map_FZLegs
		dc.w boss_fz_x+$290, boss_fz_y+$86, make_art_tile(ArtTile_FZ_Eggman_No_Vehicle,0,0)
		dc.l boss7pat
		dc.w boss_fz_x+$290, boss_fz_y+$86, make_art_tile(ArtTile_Eggman,0,0)
		dc.l boss1pat
		dc.w boss_fz_x+$290, boss_fz_y+$86, make_art_tile(ArtTile_Eggman,0,0)
		dc.l boss1pat

BossFinal_ObjData2:
		dc.b 2,	0, 4, $20, $19	; routine num, animation, sprite priority, width, height
		dc.b 4,	0, 1, $12, 8
		dc.b 6,	0, 3, 0, 0
		dc.b 8,	0, 3, 0, 0
		dc.b $A, 0, 3, $20, $20
		dc.b $C, 0, 3, 0, 0
; ===========================================================================

BossFinal_Main:	; Routine 0
		lea	BossFinal_ObjData(pc),a2
		lea	BossFinal_ObjData2(pc),a3
		movea.l	a0,a1
		moveq	#5,d1
		bra.s	BossFinal_LoadBoss
; ===========================================================================

BossFinal_Loop:
		jsr	(actwkchk2).l
		bne.s	loc_19E20

BossFinal_LoadBoss:
		move.b	#boss7_act,actno(a1)
		move.w	(a2)+,xposi(a1)
		move.w	(a2)+,yposi(a1)
		move.w	(a2)+,sproffset(a1)
		move.l	(a2)+,patbase(a1)
		move.b	(a3)+,r_no0(a1)
		move.b	(a3)+,mstno(a1)
		move.b	(a3)+,sprpri(a1)
	if Revision=0
		move.b	(a3)+,sprhs(a1)
	else
		move.b	(a3)+,sprhsize(a1)
	endif
		move.b	(a3)+,sprvs(a1)
		move.b	#4,actflg(a1)
		bset	#7,actflg(a0)
		move.l	a0,objoff_34(a1)
		dbf	d1,BossFinal_Loop

loc_19E20:
		lea	objoff_36(a0),a2
		jsr	(actwkchk).l
		bne.s	loc_19E5A
		move.b	#lamp_act,actno(a1) ; load energy ball object
		move.w	a1,(a2)
		move.l	a0,objoff_34(a1)
		lea	objoff_38(a0),a2
		moveq	#0,d2
		moveq	#3,d1

loc_19E3E:
		jsr	(actwkchk2).l
		bne.s	loc_19E5A
		move.w	a1,(a2)+
		move.b	#piston_act,actno(a1) ; load crushing cylinder object
		move.l	a0,objoff_34(a1)
		move.b	d2,userflag(a1)
		addq.w	#2,d2
		dbf	d1,loc_19E3E

loc_19E5A:
		move.w	#0,objoff_34(a0)
		move.b	#8,colicnt(a0) ; set number of hits to 8
		move.w	#-1,objoff_30(a0)

BossFinal_Eggman:	; Routine 2
		moveq	#0,d0
		move.b	objoff_34(a0),d0
		move.w	off_19E80(pc,d0.w),d0
		jsr	off_19E80(pc,d0.w)
		jmp	(actionsub).l
; ===========================================================================
off_19E80:	dc.w loc_19E90-off_19E80, loc_19EA8-off_19E80
		dc.w loc_19FE6-off_19E80, loc_1A02A-off_19E80
		dc.w loc_1A074-off_19E80, loc_1A112-off_19E80
		dc.w loc_1A192-off_19E80, loc_1A1D4-off_19E80
; ===========================================================================

loc_19E90:
		tst.l	(divdevwk).w
		bne.s	loc_19EA2
		cmpi.w	#boss_fz_x,(scra_h_posit).w
		blo.s	loc_19EA2
		addq.b	#2,objoff_34(a0)

loc_19EA2:
		addq.l	#1,(ranum).w
		rts
; ===========================================================================

loc_19EA8:
		tst.w	objoff_30(a0)
		bpl.s	loc_19F10
		clr.w	objoff_30(a0)
		jsr	(random).l
		andi.w	#$C,d0
		move.w	d0,d1
		addq.w	#2,d1
		tst.l	d0		; is random result negative?
		bpl.s	loc_19EC6	; if not, branch
		exg.l	d1,d0		; swap, Eggman's target cylinder

loc_19EC6:
		lea	BossFinal_CylinderPairs(pc),a1
		move.w	(a1,d0.w),d0
		move.w	(a1,d1.w),d1
		move.w	d0,objoff_30(a0)
		moveq	#-1,d2
		move.w	objoff_38(a0,d0.w),d2
		movea.l	d2,a1
		move.b	#-1,objoff_29(a1)
		move.w	#-1,objoff_30(a1)
		move.w	objoff_38(a0,d1.w),d2
		movea.l	d2,a1
		move.b	#1,objoff_29(a1)
		move.w	#0,objoff_30(a1)
		move.w	#1,objoff_32(a0)
		clr.b	objoff_35(a0)
		move.w	#sfx_Rumbling,d0
		jsr	(soundset).l	; play rumbling sound

loc_19F10:
		tst.w	objoff_32(a0)
		bmi.w	loc_19FA6
		bclr	#0,cddat(a0)
		move.w	(v_player+xposi).w,d0
		sub.w	xposi(a0),d0
		bcs.s	loc_19F2E
		bset	#0,cddat(a0)

loc_19F2E:
		move.w	#$2B,d1
		move.w	#$14,d2
		move.w	#$14,d3
		move.w	xposi(a0),d4
		jsr	(atariridesub).l
		tst.w	d4
		bgt.s	loc_19F50

loc_19F48:
		tst.b	objoff_35(a0)
		bne.s	loc_19F88
		bra.s	loc_19F96
; ===========================================================================

loc_19F50:
		addq.w	#7,(ranum).w
		cmpi.b	#id_Roll,(v_player+mstno).w
		bne.s	loc_19F48
		move.w	#$300,d0
		btst	#0,cddat(a0)
		bne.s	loc_19F6A
		neg.w	d0

loc_19F6A:
		move.w	d0,(v_player+xspeed).w
		tst.b	objoff_35(a0)
		bne.s	loc_19F88
		subq.b	#1,colicnt(a0)
		move.b	#$64,objoff_35(a0)
		move.w	#sfx_HitBoss,d0
		jsr	(soundset).l	; play boss damage sound

loc_19F88:
		subq.b	#1,objoff_35(a0)
		beq.s	loc_19F96
		move.b	#3,mstno(a0)
		bra.s	loc_19F9C
; ===========================================================================

loc_19F96:
		move.b	#1,mstno(a0)

loc_19F9C:
		lea	boss7chg(pc),a1
		jmp	(patchg).l
; ===========================================================================

loc_19FA6:
		tst.b	colicnt(a0)
		beq.s	loc_19FBC
		addq.b	#2,objoff_34(a0)
		move.w	#-1,objoff_30(a0)
		clr.w	objoff_32(a0)
		rts
; ===========================================================================

loc_19FBC:
	if Revision<>0
		moveq	#100,d0
		bsr.w	scoreup
	endif
		move.b	#6,objoff_34(a0)
		move.w	#boss_fz_x+$170,xposi(a0)
		move.w	#boss_fz_y+$2C,yposi(a0)
		move.b	#$14,sprvs(a0)
		rts

; ===========================================================================
; word_19FD6:
BossFinal_CylinderPairs:
		; Possible permutations of the two cylinders that are activated at once.
		; Two words per pair, first one is (normally) the cylinder Eggman is hiding in.
		; 0 = top-left -- 2 = top-right -- 4 = bottom-left -- 6 bottom-right
		dc.w 0, 2
		dc.w 2, 4
		dc.w 4, 6
		dc.w 6, 0
; ===========================================================================

loc_19FE6:
		moveq	#-1,d0
		move.w	objoff_36(a0),d0
		movea.l	d0,a1
		tst.w	objoff_30(a0)
		bpl.s	loc_1A000
		clr.w	objoff_30(a0)
		move.b	#-1,objoff_29(a1)
		bsr.s	loc_1A020

loc_1A000:
		moveq	#$F,d0
		and.w	(v_vbla_word).w,d0
		bne.s	loc_1A00A
		bsr.s	loc_1A020

loc_1A00A:
		tst.w	objoff_32(a0)
		beq.s	locret_1A01E
		subq.b	#2,objoff_34(a0)
		move.w	#-1,objoff_30(a0)
		clr.w	objoff_32(a0)

locret_1A01E:
		rts
; ===========================================================================

loc_1A020:
		move.w	#sfx_Electric,d0
		jmp	(soundset).l	; play electricity sound
; ===========================================================================

loc_1A02A:
	if Revision=0
		move.b	#$30,sprhs(a0)
	else
		move.b	#$30,sprhsize(a0)
	endif
		bset	#0,cddat(a0)
		jsr	(speedset2).l
		move.b	#6,patno(a0)
		addi.w	#$10,yspeed(a0)
		cmpi.w	#boss_fz_y+$8C,yposi(a0)
		blo.s	loc_1A070
		move.w	#boss_fz_y+$8C,yposi(a0)
		addq.b	#2,objoff_34(a0)
	if Revision=0
		move.b	#$20,sprhs(a0)
	else
		move.b	#$20,sprhsize(a0)
	endif
		move.w	#$100,xspeed(a0)
		move.w	#-$100,yspeed(a0)
		addq.b	#2,(zone_flag).w

loc_1A070:
		bra.w	loc_1A166
; ===========================================================================

loc_1A074:
		bset	#0,cddat(a0)
		move.b	#4,mstno(a0)
		jsr	(speedset2).l
		addi.w	#$10,yspeed(a0)
		cmpi.w	#boss_fz_y+$93,yposi(a0)
		blo.s	loc_1A09A
		move.w	#-$40,yspeed(a0)

loc_1A09A:
		move.w	#$400,xspeed(a0)
		move.w	xposi(a0),d0
		sub.w	(v_player+xposi).w,d0
		bpl.s	loc_1A0B4
		move.w	#$500,xspeed(a0)
		bra.w	loc_1A0F2
; ===========================================================================

loc_1A0B4:
		subi.w	#$70,d0
		bcs.s	loc_1A0F2
		subi.w	#$100,xspeed(a0)
		subq.w	#8,d0
		bcs.s	loc_1A0F2
		subi.w	#$100,xspeed(a0)
		subq.w	#8,d0
		bcs.s	loc_1A0F2
		subi.w	#$80,xspeed(a0)
		subq.w	#8,d0
		bcs.s	loc_1A0F2
		subi.w	#$80,xspeed(a0)
		subq.w	#8,d0
		bcs.s	loc_1A0F2
		subi.w	#$80,xspeed(a0)
		subi.w	#$38,d0
		bcs.s	loc_1A0F2
		clr.w	xspeed(a0)

loc_1A0F2:
		cmpi.w	#boss_fz_x+$250,xposi(a0)
		blo.s	loc_1A110
		move.w	#boss_fz_x+$250,xposi(a0)
		move.w	#$240,xspeed(a0)
		move.w	#-$4C0,yspeed(a0)
		addq.b	#2,objoff_34(a0)

loc_1A110:
		bra.s	loc_1A15C
; ===========================================================================

loc_1A112:
		jsr	(speedset2).l
		cmpi.w	#boss_fz_x+$290,xposi(a0)
		blo.s	loc_1A124
		clr.w	xspeed(a0)

loc_1A124:
		addi.w	#$34,yspeed(a0)
		tst.w	yspeed(a0)
		bmi.s	loc_1A142
		cmpi.w	#boss_fz_y+$82,yposi(a0)
		blo.s	loc_1A142
		move.w	#boss_fz_y+$82,yposi(a0)
		clr.w	yspeed(a0)

loc_1A142:
		move.w	xspeed(a0),d0
		or.w	yspeed(a0),d0
		bne.s	loc_1A15C
		addq.b	#2,objoff_34(a0)
		move.w	#-$180,yspeed(a0)
		move.b	#1,colicnt(a0)

loc_1A15C:
		lea	boss7chg(pc),a1
		jsr	(patchg).l

loc_1A166:
		cmpi.w	#boss_fz_end,(scralim_right).w
		bge.s	loc_1A172
		addq.w	#2,(scralim_right).w

loc_1A172:
		cmpi.b	#$C,objoff_34(a0)
		bge.s	locret_1A190
		move.w	#$1B,d1
		move.w	#$70,d2
		move.w	#$71,d3
		move.w	xposi(a0),d4
		jmp	(atariridesub).l
; ===========================================================================

locret_1A190:
		rts
; ===========================================================================

loc_1A192:
		move.l	#boss1pat,patbase(a0)
		move.w	#make_art_tile(ArtTile_Eggman,0,0),sproffset(a0)
		move.b	#0,mstno(a0)
		bset	#0,cddat(a0)
		jsr	(speedset2).l
		cmpi.w	#boss_fz_y+$34,yposi(a0)
		bhs.s	loc_1A1D0
		move.w	#$180,xspeed(a0)
		move.w	#-$18,yspeed(a0)
		move.b	#$F,colino(a0)
		addq.b	#2,objoff_34(a0)

loc_1A1D0:
		bra.w	loc_1A15C
; ===========================================================================

loc_1A1D4:
		bset	#0,cddat(a0)
		jsr	(speedset2).l
		tst.w	objoff_30(a0)
		bne.s	loc_1A1FC
		tst.b	colino(a0)
		bne.s	loc_1A216
		move.w	#$1E,objoff_30(a0)
		move.w	#sfx_HitBoss,d0
		jsr	(soundset).l	; play boss damage sound

loc_1A1FC:
		subq.w	#1,objoff_30(a0)
		bne.s	loc_1A216
		tst.b	cddat(a0)
		bpl.s	loc_1A210
		move.w	#$60,yspeed(a0)
		bra.s	loc_1A216
; ===========================================================================

loc_1A210:
		move.b	#$F,colino(a0)

loc_1A216:
		cmpi.w	#boss_fz_end+$90,(v_player+xposi).w
		blt.s	loc_1A23A
		move.b	#1,(plautoflag).w
		move.w	#0,(swdata).w
		clr.w	(v_player+mspeed).w
		tst.w	yspeed(a0)
		bpl.s	loc_1A248
		move.w	#btnUp<<8,(swdata).w

loc_1A23A:
		cmpi.w	#boss_fz_end+$E0,(v_player+xposi).w
		blt.s	loc_1A248
		move.w	#boss_fz_end+$E0,(v_player+xposi).w

loc_1A248:
		cmpi.w	#boss_fz_end+$200,xposi(a0)
		blo.s	loc_1A260
		tst.b	actflg(a0)
		bmi.s	loc_1A260
		move.b	#endingmd,(gmmode).w
		bra.w	BossFinal_Delete
; ===========================================================================

loc_1A260:
		bra.w	loc_1A15C
; ===========================================================================

loc_1A264:	; Routine 4
		movea.l	objoff_34(a0),a1
		move.b	(a1),d0
		cmp.b	(a0),d0
		bne.w	BossFinal_Delete
		move.b	#7,mstno(a0)
		cmpi.b	#$C,objoff_34(a1)
		bge.s	loc_1A280
		bra.s	loc_1A2A6
; ===========================================================================

loc_1A280:
		tst.w	xspeed(a1)
		beq.s	loc_1A28C
		move.b	#$B,mstno(a0)

loc_1A28C:
		lea	boss1chg(pc),a1
		jsr	(patchg).l

loc_1A296:
		movea.l	objoff_34(a0),a1
		move.w	xposi(a1),xposi(a0)
		move.w	yposi(a1),yposi(a0)

loc_1A2A6:
		movea.l	objoff_34(a0),a1
		move.b	cddat(a1),cddat(a0)
		moveq	#3,d0
		and.b	cddat(a0),d0
		andi.b	#$FC,actflg(a0)
		or.b	d0,actflg(a0)
		jmp	(actionsub).l
; ===========================================================================

; [BOSS7.ASM:560] おやじは、マスターナンバーと位置を操作。
;     "The old man manipulates the master number and position."
;     (annotates: b7oyaji)
b7oyaji:	; Routine 6 [disasm: loc_1A2C6]
		movea.l	objoff_34(a0),a1
		move.b	(a1),d0
		cmp.b	(a0),d0
		bne.w	BossFinal_Delete
		cmpi.l	#boss1pat,patbase(a1)
		beq.s	loc_1A2E4
		move.b	#$A,patno(a0)
		bra.s	loc_1A2A6
; ===========================================================================

loc_1A2E4:
		move.b	#1,mstno(a0)
		tst.b	colicnt(a1)
		ble.s	loc_1A312
		move.b	#6,mstno(a0)
		move.l	#boss1pat,patbase(a0)
		move.w	#make_art_tile(ArtTile_Eggman,0,0),sproffset(a0)
		lea	boss1chg(pc),a1
		jsr	(patchg).l
		bra.w	loc_1A296
; ===========================================================================

loc_1A312:
		tst.b	actflg(a0)
		bpl.w	BossFinal_Delete
		bsr.w	bossbomb
		move.b	#2,sprpri(a0)
		move.b	#0,mstno(a0)
		move.l	#Map_FZDamaged,patbase(a0)
		move.w	#make_art_tile(ArtTile_FZ_Eggman_Fleeing,0,0),sproffset(a0)
		lea	Ani_FZEgg(pc),a1
		jsr	(patchg).l
		bra.w	loc_1A296
; ===========================================================================

loc_1A346:	; Routine 8
		bset	#0,cddat(a0)
		movea.l	objoff_34(a0),a1
		cmpi.l	#boss1pat,patbase(a1)
		beq.s	loc_1A35E
		bra.w	loc_1A2A6
; ===========================================================================

loc_1A35E:
		move.w	xposi(a1),xposi(a0)
		move.w	yposi(a1),yposi(a0)
		tst.b	pattim(a0)
		bne.s	loc_1A376
		move.b	#$14,pattim(a0)

loc_1A376:
		subq.b	#1,pattim(a0)
		bgt.s	loc_1A38A
		addq.b	#1,patno(a0)
		cmpi.b	#2,patno(a0)
		bgt.w	BossFinal_Delete

loc_1A38A:
		bra.w	loc_1A296
; ===========================================================================

loc_1A38E:	; Routine $A
		move.b	#$B,patno(a0)
		move.w	(v_player+xposi).w,d0
		sub.w	xposi(a0),d0
		bcs.s	loc_1A3A6
		tst.b	actflg(a0)
		bpl.w	BossFinal_Delete

loc_1A3A6:
		jmp	(actionsub).l
; ===========================================================================

loc_1A3AC:	; Routine $C
		move.b	#0,patno(a0)
		bset	#0,cddat(a0)
		movea.l	objoff_34(a0),a1
		cmpi.b	#$C,objoff_34(a1)
		bne.s	loc_1A3D0
		cmpi.l	#boss1pat,patbase(a1)
		beq.w	BossFinal_Delete

loc_1A3D0:
		bra.w	loc_1A2A6

; ---- end _incObj/85 Boss - Final.asm
		include	"_anim/FZ Eggman in Ship.asm"
Map_FZDamaged:	include	"_maps/FZ Damaged Eggmobile.asm"
Map_FZLegs:	include	"_maps/FZ Eggmobile Legs.asm"
; ---- begin _incObj/84 FZ Eggman's Cylinders.asm
; ---------------------------------------------------------------------------
; Object 84 - cylinder Eggman hides in (FZ)
; ---------------------------------------------------------------------------

; B7ETC.ASM line 45 opens with EXIT (erase_status).
; Keep the six-byte stub here to preserve the Appendix A boundary.
EggmanCylinder_Delete:
		jmp	(frameout).l
