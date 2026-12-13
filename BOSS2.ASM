; ===========================================================================
; BOSS2.ASM
; Original file date 1991-05-15, ROM range 0185E2-0189DF (REV01)
; Layout per The Sonic Code Book, Appendix A (Module Map).
; ===========================================================================
; ---------------------------------------------------------------------------
; Translated developer comments from the original BOSS2.ASM
; (The Sonic Code Book, Appendices N/O). Line numbers are the original file's.
; Comments tied to a known label are placed inline above that label instead.
; ---------------------------------------------------------------------------
; [BOSS2.ASM:11] ワークアサイン。
;     "Work assignment (RAM field layout)."
; [BOSS2.ASM:12-13] 基本になるＸ位置。 / Ｙ位置。
;     "Base X / Y position."
;     (annotates: xposi_m, yposi_m)
; [BOSS2.ASM:15] 汎用タイマー。
;     "General-purpose timer."
;     (annotates: boss_time)
; [BOSS2.ASM:16] 爆発用タイマー。
;     "Timer for the explosion."
;     (annotates: bomb_flag — used as a flag (set to −1 at 181, tested non-zero), not a timer)
; [BOSS2.ASM:17] 汎用(主にダメージングカウント)。
;     "General purpose (mainly the damage count)."
;     (annotates: boss_flag)
; [BOSS2.ASM:18] ｓｉｎ関数用。
;     "For the sin function."
;     (annotates: boss_angle)
; [BOSS2.ASM:20] ヴァリューアサイン。
;     "Value assignment (constants)."
; [BOSS2.ASM:22] 初期位置
;     "Initial position."
;     (annotates: init_H $1e10, init_V $05c0)
; [BOSS2.ASM:24-25] 移動先① dH=$026( 38) dV=$0a0(160)
;     "Destination ①, dH = $26 (38), dV = $A0 (160)"
;     (annotates: h_01 $1e48, v_01 $0500. Stale: actual deltas from init are $38 (56) and $C0 (192), so init was presumably $1e22/$05a0 when written (inference).)
; [BOSS2.ASM:26-27] 移動先② dH=$028( 40) dV=$040( 64)
;     "Destination ②"
;     (annotates: correct ($1e70−$1e48, $500−$4c0))
; [BOSS2.ASM:28-29] 移動先③Ｈは、ダミー。 dH=$000( 0) dV=$3c0(960)
;     "Destination ③: the H is a dummy."
;     (annotates: h_03 (defined, never referenced — matches “dummy”))
; [BOSS2.ASM:30-31] 最終移動先。 dH=$0dc(220) dV=$07e(126)
;     "Final destination."
;     (annotates: h_04 $1f4c, v_04 $00c0; dV is stale (actual $40 = 64; would fit v_04 = $82))
; [BOSS2.ASM:33] 移動を始めるきっかけ。
;     "The trigger to start moving."
;     (annotates: waitposi_H0 $1da0 (Sonic X))
; [BOSS2.ASM:35] 画面外に逃げるきっかけ。
;     "The trigger to escape off screen."
;     (annotates: waitposi_H1/V1)
; [BOSS2.ASM:53-56] 初期化 / 飛行船 / エッグマン / バックファイア
;     "jt entries"
; [BOSS2.ASM:58] 初期化用のテーブル。
;     "Table for initialisation."
;     (annotates: init_tbl)
; [BOSS2.ASM:67] ボス２初期化。
;     "Boss 2 initialisation."
; [BOSS2.ASM:104] ボス２のアクション。
;     "Boss 2’s action."
; [BOSS2.ASM:108] ソニックのアドレス。
;     "Sonic’s address."
;     (annotates: lea actwk,a1)
; [BOSS2.ASM:121-128] 待ち① / 逃げ① / 逃げ② / 逃げ③ くねくね / 逃げ④ / 待ち② / 逃げ⑤ / 逃げ⑥
;     "Wait ① / escape ① / escape ② / escape ③ “wiggly” / escape ④ / wait ② / escape ⑤ / escape ⑥"
;     (annotates: r_no1 table. Section headers call the same routines 移動①–⑥ “movement ①–⑥” (185, 209, 233, 289, 339, 356).)
; [BOSS2.ASM:132] ソニックを待つ。
;     "Wait for Sonic."
;     (annotates: b2_wait0)
; [BOSS2.ASM:135, 317] プレイヤーポジション。
;     "Player position."
; [BOSS2.ASM:138, 140] 速度をセット。 / アクションを進める。
;     "Set the speed / advance the action"
; [BOSS2.ASM:145] ボス本体の共通部分。
;     "Common part of the boss body."
;     (annotates: boss2move_common)
; [BOSS2.ASM:177] in boss1.asm (English)
;     ""
;     (annotates: bra.w bossbomb)
; [BOSS2.ASM:202-203, 226, 239-240] 移動スピード。
;     "Movement speed."
; [BOSS2.ASM:246] モードを進める。
;     "Advance the mode."
; [BOSS2.ASM:249, 255] 右を向く。 / 左を向く。
;     "Face right / left."
; [BOSS2.ASM:250] 左右に揺れるはず。
;     "Should sway left and right. (はず = “supposedly”)"
;     (annotates: sine sway in b2_goup2)
; [BOSS2.ASM:265] ソニックの縦位置。
;     "Sonic’s vertical position."
; [BOSS2.ASM:268] 9 cells distance. (English)
;     ""
; [BOSS2.ASM:270, 273] スピードを半分に。 / さらにスピードを半分に。
;     "Halve the speed / halve it again."
;     (annotates: rubber-banding: >9 cells, >14 cells)
; [BOSS2.ASM:276] 止まってていいよ
;     "You can just stay stopped.” (casual)"
;     (annotates: >19 cells → climb speed 0)
; [BOSS2.ASM:312] 再びソニックを待つ。
;     "Wait for Sonic again."
;     (annotates: b2_wait1)
; [BOSS2.ASM:321] ウエイトタイマー。
;     "Wait timer."
; [BOSS2.ASM:339] 移動⑤ 止まってる。
;     "Movement ⑤: stopped."
;     (annotates: b2_goup4)
; [BOSS2.ASM:350] 爆発終わり
;     "Explosion over."
; [BOSS2.ASM:383] デフォルとのマスタナンバー。
;     "Default master number. (typo デフォルと for デフォルト)"
; [BOSS2.ASM:418] デフォルト
;     "Default."


; ---- begin _incObj/77 Boss - Labyrinth.asm
; ---------------------------------------------------------------------------
; Object 77 - Eggman (LZ)
; ---------------------------------------------------------------------------

; [BOSS2.ASM:44] ＺＯＮＥ２（ＬＡＢＹＲＩＮＴＨ ＺＯＮＥ）のボスのアクション。
;     "Boss action for ZONE 2 (LABYRINTH ZONE)."
;     (annotates: boss2)
boss2:	; disasm: BossLabyrinth
		moveq	#0,d0
		move.b	r_no0(a0),d0
		move.w	BossLabyrinth_Index(pc,d0.w),d1
		jmp	BossLabyrinth_Index(pc,d1.w)
; ===========================================================================
BossLabyrinth_Index:
		dc.w BossLabyrinth_Main-BossLabyrinth_Index
		dc.w BossLabyrinth_ShipMain-BossLabyrinth_Index
		dc.w BossLabyrinth_FaceMain-BossLabyrinth_Index
		dc.w BossLabyrinth_FlameMain-BossLabyrinth_Index

BossLabyrinth_ObjData:
		dc.b 2,	0		; routine number, animation
		dc.b 4,	1
		dc.b 6,	7
; ===========================================================================

BossLabyrinth_Main:	; Routine 0
		move.w	#boss_lz_x+$30,xposi(a0)
		move.w	#boss_lz_y+$500,yposi(a0)
		move.w	xposi(a0),objoff_30(a0)
		move.w	yposi(a0),objoff_38(a0)
		move.b	#$F,colino(a0)
		move.b	#8,colicnt(a0) ; set number of hits to 8
		move.b	#4,sprpri(a0)
		lea	BossLabyrinth_ObjData(pc),a2
		movea.l	a0,a1
		moveq	#2,d1
		bra.s	BossLabyrinth_LoadBoss
; ===========================================================================

BossLabyrinth_Loop:
		jsr	(actwkchk2).l
		bne.s	BossLabyrinth_ShipMain
		_move.b	#boss2_act,actno(a1)
		move.w	xposi(a0),xposi(a1)
		move.w	yposi(a0),yposi(a1)

BossLabyrinth_LoadBoss:
		bclr	#0,cddat(a0)
		clr.b	r_no1(a1)
		move.b	(a2)+,r_no0(a1)
		move.b	(a2)+,mstno(a1)
		move.b	sprpri(a0),sprpri(a1)
		move.l	#boss1pat,patbase(a1)
		move.w	#make_art_tile(ArtTile_Eggman,0,0),sproffset(a1)
		move.b	#4,actflg(a1)
		move.b	#$20,sprhsize(a1)
		move.l	a0,objoff_34(a1)
		dbf	d1,BossLabyrinth_Loop

BossLabyrinth_ShipMain:	; Routine 2
		lea	(v_player).w,a1
		moveq	#0,d0
		move.b	r_no1(a0),d0
		move.w	BossLabyrinth_ShipIndex(pc,d0.w),d1
		jsr	BossLabyrinth_ShipIndex(pc,d1.w)
		lea	(boss1chg).l,a1
		jsr	(patchg).l
		moveq	#3,d0
		and.b	cddat(a0),d0
		andi.b	#$FC,actflg(a0)
		or.b	d0,actflg(a0)
		jmp	(actionsub).l
; ===========================================================================
BossLabyrinth_ShipIndex:
		dc.w loc_17F1E-BossLabyrinth_ShipIndex,	loc_17FA0-BossLabyrinth_ShipIndex
		dc.w loc_17FE0-BossLabyrinth_ShipIndex,	loc_1801E-BossLabyrinth_ShipIndex
		dc.w loc_180BC-BossLabyrinth_ShipIndex,	loc_180F6-BossLabyrinth_ShipIndex
		dc.w loc_1812A-BossLabyrinth_ShipIndex,	loc_18152-BossLabyrinth_ShipIndex
; ===========================================================================

loc_17F1E:
		move.w	xposi(a1),d0
		cmpi.w	#boss_lz_x-$40,d0
		blo.s	loc_17F38
		move.w	#-$180,yspeed(a0)
		move.w	#$60,xspeed(a0)
		addq.b	#2,r_no1(a0)

loc_17F38:
		bsr.w	speedset_m
		move.w	objoff_38(a0),yposi(a0)
		move.w	objoff_30(a0),xposi(a0)

loc_17F48:
		tst.b	objoff_3D(a0)
		bne.s	loc_17F8E
		tst.b	cddat(a0)
		bmi.s	loc_17F92
		tst.b	colino(a0)
		bne.s	locret_17F8C
		tst.b	objoff_3E(a0)
		bne.s	loc_17F70
		move.b	#$20,objoff_3E(a0)
		move.w	#sfx_HitBoss,d0
		jsr	(soundset).l

loc_17F70:
		lea	(colorwk+$22).w,a1
		moveq	#0,d0
		tst.w	(a1)
		bne.s	loc_17F7E
		move.w	#cWhite,d0

loc_17F7E:
		move.w	d0,(a1)
		subq.b	#1,objoff_3E(a0)
		bne.s	locret_17F8C
		move.b	#$F,colino(a0)

locret_17F8C:
		rts
; ===========================================================================

loc_17F8E:
		bra.w	bossbomb
; ===========================================================================

loc_17F92:
		moveq	#100,d0
		bsr.w	scoreup
		move.b	#-1,objoff_3D(a0)
		rts
; ===========================================================================

loc_17FA0:
		moveq	#-2,d0
		cmpi.w	#boss_lz_x+$68,objoff_30(a0)
		blo.s	loc_17FB6
		move.w	#boss_lz_x+$68,objoff_30(a0)
		clr.w	xspeed(a0)
		addq.w	#1,d0

loc_17FB6:
		cmpi.w	#boss_lz_y+$440,objoff_38(a0)
		bgt.s	loc_17FCA
		move.w	#boss_lz_y+$440,objoff_38(a0)
		clr.w	yspeed(a0)
		addq.w	#1,d0

loc_17FCA:
		bne.s	loc_17FDC
		move.w	#$140,xspeed(a0)
		move.w	#-$200,yspeed(a0)
		addq.b	#2,r_no1(a0)

loc_17FDC:
		bra.w	loc_17F38
; ===========================================================================

loc_17FE0:
		moveq	#-2,d0
		cmpi.w	#boss_lz_x+$90,objoff_30(a0)
		blo.s	loc_17FF6
		move.w	#boss_lz_x+$90,objoff_30(a0)
		clr.w	xspeed(a0)
		addq.w	#1,d0

loc_17FF6:
		cmpi.w	#boss_lz_y+$400,objoff_38(a0)
		bgt.s	loc_1800A
		move.w	#boss_lz_y+$400,objoff_38(a0)
		clr.w	yspeed(a0)
		addq.w	#1,d0

loc_1800A:
		bne.s	loc_1801A
		move.w	#-$180,yspeed(a0)
		addq.b	#2,r_no1(a0)
		clr.b	objoff_3F(a0)

loc_1801A:
		bra.w	loc_17F38
; ===========================================================================

loc_1801E:
		cmpi.w	#boss_lz_y+$40,objoff_38(a0)
		bgt.s	loc_1804E
		move.w	#boss_lz_y+$40,objoff_38(a0)
		move.w	#$140,xspeed(a0)
		move.w	#-$80,yspeed(a0)
		tst.b	objoff_3D(a0)
		beq.s	loc_18046
		asl.w	xspeed(a0)
		asl.w	yspeed(a0)

loc_18046:
		addq.b	#2,r_no1(a0)
		bra.w	loc_17F38
; ===========================================================================

loc_1804E:
		bset	#0,cddat(a0)
		addq.b	#2,objoff_3F(a0)
		move.b	objoff_3F(a0),d0
		jsr	(sinset).l
		tst.w	d1
		bpl.s	loc_1806C
		bclr	#0,cddat(a0)

loc_1806C:
		asr.w	#4,d0
		swap	d0
		clr.w	d0
		add.l	objoff_30(a0),d0
		swap	d0
		move.w	d0,xposi(a0)
		move.w	yspeed(a0),d0
		move.w	(v_player+yposi).w,d1
		sub.w	yposi(a0),d1
		bcs.s	loc_180A2
		subi.w	#$48,d1
		bcs.s	loc_180A2
		asr.w	#1,d0
		subi.w	#$28,d1
		bcs.s	loc_180A2
		asr.w	#1,d0
		subi.w	#$28,d1
		bcs.s	loc_180A2
		moveq	#0,d0

loc_180A2:
		ext.l	d0
		asl.l	#8,d0
		tst.b	objoff_3D(a0)
		beq.s	loc_180AE
		add.l	d0,d0

loc_180AE:
		add.l	d0,objoff_38(a0)
		move.w	objoff_38(a0),yposi(a0)
		bra.w	loc_17F48
; ===========================================================================

loc_180BC:
		moveq	#-2,d0
		cmpi.w	#boss_lz_x+$16C,objoff_30(a0)
		blo.s	loc_180D2
		move.w	#boss_lz_x+$16C,objoff_30(a0)
		clr.w	xspeed(a0)
		addq.w	#1,d0

loc_180D2:
		cmpi.w	#boss_lz_y,objoff_38(a0)
		bgt.s	loc_180E6
		move.w	#boss_lz_y,objoff_38(a0)
		clr.w	yspeed(a0)
		addq.w	#1,d0

loc_180E6:
		bne.s	loc_180F2
		addq.b	#2,r_no1(a0)
		bclr	#0,cddat(a0)

loc_180F2:
		bra.w	loc_17F38
; ===========================================================================

loc_180F6:
		tst.b	objoff_3D(a0)
		bne.s	loc_18112
		cmpi.w	#boss_lz_x+$E8,xposi(a1)
		blt.s	loc_18126
		cmpi.w	#boss_lz_y+$30,yposi(a1)
		bgt.s	loc_18126
		move.b	#$32,objoff_3C(a0)

loc_18112:
		move.w	#bgm_LZ,d0
		jsr	(bgmset).l		; play LZ music
	if Revision<>0
		clr.b	(bossstart).w
	endif
		bset	#0,cddat(a0)
		addq.b	#2,r_no1(a0)

loc_18126:
		bra.w	loc_17F38
; ===========================================================================

loc_1812A:
		tst.b	objoff_3D(a0)
		bne.s	loc_18136
		subq.b	#1,objoff_3C(a0)
		bne.s	loc_1814E

loc_18136:
	if CB_Afterburner
		bsr.w	boss_ignition
	endif
		clr.b	objoff_3C(a0)
		move.w	#$400,xspeed(a0)
		move.w	#-$40,yspeed(a0)
		clr.b	objoff_3D(a0)
		addq.b	#2,r_no1(a0)

loc_1814E:
		bra.w	loc_17F38
; ===========================================================================

loc_18152:
		cmpi.w	#boss_lz_end,(scralim_right).w
		bhs.s	loc_18160
		addq.w	#2,(scralim_right).w
		bra.s	loc_18166
; ===========================================================================

loc_18160:
		tst.b	actflg(a0)
		bpl.s	BossLabyrinth_ShipDel

loc_18166:
		bra.w	loc_17F38
; ===========================================================================

BossLabyrinth_ShipDel:
	if FixBugs
		; Avoid returning to BossLabyrinth_ShipMain to prevent a
		; display-and-delete bug.
		addq.l	#4,sp
	endif
		jmp	(frameout).l
; ===========================================================================

BossLabyrinth_FaceMain:	; Routine 4
		movea.l	objoff_34(a0),a1
		move.b	(a1),d0
		cmp.b	(a0),d0
		bne.s	BossLabyrinth_FaceDel
		moveq	#0,d0
		move.b	r_no1(a1),d0
		moveq	#1,d1
	if CB_LabyrinthBoss
		tst.b	objoff_3D(a1)	; damage flag belongs to the ship
	else
		tst.b	objoff_3D(a0)
	endif
		beq.s	loc_1818C
		moveq	#$A,d1
		bra.s	loc_181A0
; ===========================================================================

loc_1818C:
		tst.b	colino(a1)
		bne.s	loc_18196
		moveq	#5,d1
		bra.s	loc_181A0
; ===========================================================================

loc_18196:
		cmpi.b	#4,(v_player+r_no0).w
		blo.s	loc_181A0
		moveq	#4,d1

loc_181A0:
		move.b	d1,mstno(a0)
		cmpi.b	#$E,d0
		bne.s	loc_181B6
		move.b	#6,mstno(a0)
		tst.b	actflg(a0)
		bpl.s	BossLabyrinth_FaceDel

loc_181B6:
		bra.s	BossLabyrinth_Display
; ===========================================================================

BossLabyrinth_FaceDel:
		jmp	(frameout).l
; ===========================================================================

BossLabyrinth_FlameMain:; Routine 6
		move.b	#7,mstno(a0)
		movea.l	objoff_34(a0),a1
		move.b	(a1),d0
		cmp.b	(a0),d0
		bne.s	BossLabyrinth_FlameDel
		cmpi.b	#$E,r_no1(a1)
	if CB_LabyrinthBoss
		bne.s	.moving
	else
		bne.s	loc_181F0
	endif
		move.b	#$B,mstno(a0)
		tst.b	actflg(a0)
		bpl.s	BossLabyrinth_FlameDel
		bra.s	loc_181F0
; ===========================================================================
.moving:
		tst.w	xspeed(a1)
		beq.s	loc_181F0
		move.b	#8,mstno(a0)

loc_181F0:
		bra.s	BossLabyrinth_Display
; ===========================================================================

BossLabyrinth_FlameDel:
		jmp	(frameout).l
; ===========================================================================

BossLabyrinth_Display:
		lea	(boss1chg).l,a1
		jsr	(patchg).l
		movea.l	objoff_34(a0),a1
		move.w	xposi(a1),xposi(a0)
		move.w	yposi(a1),yposi(a0)
		move.b	cddat(a1),cddat(a0)
		moveq	#3,d0
		and.b	cddat(a0),d0
		andi.b	#$FC,actflg(a0)
		or.b	d0,actflg(a0)
		jmp	(actionsub).l

; ---- end _incObj/77 Boss - Labyrinth.asm
