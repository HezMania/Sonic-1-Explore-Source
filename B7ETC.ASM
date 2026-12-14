; ===========================================================================
; B7ETC.ASM
; Original file date 1991-04-29, ROM range 01AC04-01B2D7 (REV01)
; Layout per The Sonic Code Book, Appendix A (Module Map).
; ===========================================================================
; ---------------------------------------------------------------------------
; Translated developer comments from the original B7ETC.ASM
; (The Sonic Code Book, Appendices N/O). Line numbers are the original file's.
; Comments tied to a known label are placed inline above that label instead.
; ---------------------------------------------------------------------------
; [B7ETC.ASM:21-30] BOSS7 assign + same field comments as BOSS7:18-26
;     ""
;     (annotates: bywork equ $35 ;4: (BOSS7 says 1))
; [B7ETC.ASM:32-33] Piston & Lamp Status. / ボスが乗っているかどうか。
;     "… whether the boss is riding"
; [B7ETC.ASM:37] ピストン用移動量。
;     "Movement amount for the pistons."
;     (annotates: y_offset)
; [B7ETC.ASM:39-41] ランプ専用 / 鬼火の数。 / 鬼火の数。バックアップ
;     "Lamp only / number of wisps / number of wisps, backup"
; [B7ETC.ASM:70] ピストンのイニシアル。
;     "Piston initial."
; [B7ETC.ASM:73-77] 基本位置。 / 左下 / 右下 / 左上 / 右上
;     "Base position: bottom-left / bottom-right / top-left / top-right"
;     (annotates: init_table)
; [B7ETC.ASM:79, 100] データテーブル / モードを進める。
;     ""
; [B7ETC.ASM:104] アクションを待つ。
;     "Wait for the action."
;     (annotates: piston_sleep)
; [B7ETC.ASM:111-112] 移動無し。 / ボスからのフラグを見る。
;     "No movement / look at the flag from the boss"
; [B7ETC.ASM:119-123] ピストンの共通部分。 ① 移動 ② ボスの移動 ③ コリジョン ④ 表示枚数設定
;     "Piston common part: ① movement, ② moving the boss, ③ collision, ④ set the number of sprite pieces shown"
; [B7ETC.ASM:126-127] 新しい縦位置を 計算する。
;     "Compute the new Y."
; [B7ETC.ASM:132-133] 上下に動いているのか？ / 動いていない。
;     "Moving up/down? / Not moving."
; [B7ETC.ASM:136] えっぐまんは乗っていない。
;     "Eggman isn’t riding (hiragana)."
; [B7ETC.ASM:138, 141] 床側のピストン / 天井側のピストン
;     "Floor-side / ceiling-side piston"
; [B7ETC.ASM:145] ボスの位置を操作する。
;     "Drive the boss’s position."
; [B7ETC.ASM:149, 155, 174] コリジョンをとる。 / パターンナンバー。 / ここでセット。
;     ""
; [B7ETC.ASM:161, 169] まだ大丈夫。
;     "Still OK."
; [B7ETC.ASM:188, 191] ピストンの移動。 / 移動量を求める。
;     "Piston movement / work out the movement amount"
; [B7ETC.ASM:204, 240] 床のピストン。 / 天井のピストン。
;     "Floor / ceiling piston"
; [B7ETC.ASM:207, 244] $00 == go_back, $ff == come_out (English)
;     ""
; [B7ETC.ASM:208-209, 224] 出てくる。 / 引っ込む
;     "Come out / retract"
; [B7ETC.ASM:210, 219] ボス本体
;     "Boss body"
; [B7ETC.ASM:220] 終了コード
;     "End code."
;     (annotates: subq.w #1,b7flag1(a1))
; [B7ETC.ASM:222] モードを進める。
;     "Advance the mode” — it actually goes back (subq)"
; [B7ETC.ASM:234, 271] 今度は引っ込むよ。
;     "Now it retracts."
; [B7ETC.ASM:401-404] ランプ発生 / フラグ待ち / 鬼火発生 / 攻撃終了待ち。
;     "Lamp spawn / wait for flag / spawn wisps / wait for the attack to end"
; [B7ETC.ASM:416] (no Japanese) ;move.b #$80+11,colino(a0)
;     "lamp collision commented out"
; [B7ETC.ASM:430, 459] 探る。
;     "Probe (check the flag)."
; [B7ETC.ASM:434-435] 攻撃用 / パターンチェンジ用
;     "For the attack / for the pattern change"
; [B7ETC.ASM:464] ４飛び
;     "In steps of 4."
;     (annotates: andi.w #$1e on index — feeds a2, whose lea ?positbl (466) is commented out: dead arithmetic)
; [B7ETC.ASM:469] 鬼火の数。
;     ""
; [B7ETC.ASM:475-476] 全てに共通。
;     "Common to all."
; [B7ETC.ASM:482, 484] 初めはコリジョン無し。 / 初めの点滅の時間。
;     "No collision at first / initial blink time"
; [B7ETC.ASM:494] 左端
;     "Left edge."
;     (annotates: $2578, with muls #-79 spacing (492-493: commented lsl #6/neg version))
; [B7ETC.ASM:499-500] 鬼火が増えた。 / バックアップ。
;     "One more wisp / backup"
; [B7ETC.ASM:509] ?positbl: ;12 箇所
;     "12 locations"
;     (annotates: commented table of 16 X values in 4 rows “A type, B, C, D”: cut fixed-position patterns)
; [B7ETC.ASM:522] 終了。
;     "End."
; [B7ETC.ASM:543-545] 移動先までの距離が出る。 / 1/16 / 移動スピードを設定。
;     "Gives the distance to the target / 1/16 (×16 in 8.8 = 1/16 of the distance per frame) / set speed"
;     (annotates: onibi_birth)
; [B7ETC.ASM:555-557] 加速度に依らない移動。 / 現在位置。 / 移動先。
;     ""
; [B7ETC.ASM:617, 621, 625, 629] 赤ランプ / 白ランプ / 輝くランプ① / ②
;     "Red lamp / white lamp / shining lamp ① ②"
;     (annotates: disasm .red .white .sparking1 .sparking2)
; [B7ETC.ASM:634] 鬼火
;     "Will-o’-wisp"
;     (annotates: onibichg)


; ===========================================================================

; [B7ETC.ASM:51-54] ＥＮＴＲＡＮＣＥ box / ピストンのアクション。
;     "Entrance / piston action"
;     (annotates: piston (disasm EggmanCylinder))
piston:	; disasm: EggmanCylinder
		moveq	#0,d0
		move.b	r_no0(a0),d0
		move.w	EggmanCylinder_Index(pc,d0.w),d0
		jmp	EggmanCylinder_Index(pc,d0.w)
; ===========================================================================
EggmanCylinder_Index:
		dc.w EggmanCylinder_Main-EggmanCylinder_Index
		dc.w loc_1A4CE-EggmanCylinder_Index
		dc.w loc_1A57E-EggmanCylinder_Index

EggmanCylinder_PosData:
		dc.w boss_fz_x+$80,  boss_fz_y+$110
		dc.w boss_fz_x+$100, boss_fz_y+$110
		dc.w boss_fz_x+$40,  boss_fz_y-$50
		dc.w boss_fz_x+$C0,  boss_fz_y-$50
; ===========================================================================

EggmanCylinder_Main:	; Routine
		lea	EggmanCylinder_PosData(pc),a1
		moveq	#0,d0
		move.b	userflag(a0),d0
		add.w	d0,d0
		adda.w	d0,a1
		move.b	#4,actflg(a0)
		bset	#7,actflg(a0)
		bset	#4,actflg(a0)
		move.w	#make_art_tile(ArtTile_FZ_Boss,0,0),sproffset(a0)
		move.l	#pistonpat,patbase(a0)
		move.w	(a1)+,xposi(a0)
		move.w	(a1),yposi(a0)
		move.w	(a1)+,objoff_38(a0)
		move.b	#$20,sprvs(a0)
		move.b	#$60,sprhs(a0)
		move.b	#$20,sprhsize(a0)
		move.b	#$60,sprvs(a0)
		move.b	#3,sprpri(a0)
		addq.b	#2,r_no0(a0)

loc_1A4CE:	; Routine 2
		cmpi.b	#2,userflag(a0)
		ble.s	loc_1A4DC
		bset	#1,actflg(a0)

loc_1A4DC:
		clr.l	objoff_3C(a0)
		tst.b	objoff_29(a0)
		beq.s	loc_1A4EA
		addq.b	#2,r_no0(a0)

loc_1A4EA:
		move.l	objoff_3C(a0),d0
		move.l	objoff_38(a0),d1
		add.l	d0,d1
		swap	d1
		move.w	d1,yposi(a0)
		cmpi.b	#4,r_no0(a0)
		bne.s	loc_1A524
		tst.w	objoff_30(a0)
		bpl.s	loc_1A524
		moveq	#-$A,d0
		cmpi.b	#2,userflag(a0)
		ble.s	loc_1A514
		moveq	#$E,d0

loc_1A514:
		add.w	d0,d1
		movea.l	objoff_34(a0),a1
		move.w	d1,yposi(a1)
		move.w	xposi(a0),xposi(a1)

loc_1A524:
		move.w	#$2B,d1
		move.w	#$60,d2
		move.w	#$61,d3
		move.w	xposi(a0),d4
		jsr	(atariridesub).l
		moveq	#0,d0
		move.w	objoff_3C(a0),d1
		bpl.s	loc_1A550
		neg.w	d1
		subq.w	#8,d1
		bcs.s	loc_1A55C
		addq.b	#1,d0
		asr.w	#4,d1
		add.w	d1,d0
		bra.s	loc_1A55C
; ===========================================================================

loc_1A550:
		subi.w	#$27,d1
		bcs.s	loc_1A55C
		addq.b	#1,d0
		asr.w	#4,d1
		add.w	d1,d0

loc_1A55C:
		move.b	d0,patno(a0)
		move.w	(v_player+xposi).w,d0
		sub.w	xposi(a0),d0
		bmi.s	loc_1A578
		subi.w	#$140,d0
		bmi.s	loc_1A578
		tst.b	actflg(a0)
		bpl.w	EggmanCylinder_Delete

loc_1A578:
		jmp	(actionsub).l
; ===========================================================================

loc_1A57E:	; Routine 4
		moveq	#0,d0
		move.b	userflag(a0),d0
		move.w	off_1A590(pc,d0.w),d0
		jsr	off_1A590(pc,d0.w)
		bra.w	loc_1A4EA
; ===========================================================================
off_1A590:	dc.w loc_1A598-off_1A590
		dc.w loc_1A598-off_1A590
		dc.w loc_1A604-off_1A590
		dc.w loc_1A604-off_1A590
; ===========================================================================

loc_1A598:
		tst.b	objoff_29(a0)
		bne.s	loc_1A5D4
		movea.l	objoff_34(a0),a1
		tst.b	colicnt(a1)
		bne.s	loc_1A5B4
		bsr.w	bossbomb
		subi.l	#$10000,objoff_3C(a0)

loc_1A5B4:
		addi.l	#$20000,objoff_3C(a0)
		bcc.s	locret_1A602
		clr.l	objoff_3C(a0)
		movea.l	objoff_34(a0),a1
		subq.w	#1,objoff_32(a1)
		clr.w	objoff_30(a1)
		subq.b	#2,r_no0(a0)
		rts
; ===========================================================================

loc_1A5D4:
		cmpi.w	#-$10,objoff_3C(a0)
		bge.s	loc_1A5E4
		subi.l	#$28000,objoff_3C(a0)

loc_1A5E4:
		subi.l	#$8000,objoff_3C(a0)
		cmpi.w	#-$A0,objoff_3C(a0)
		bgt.s	locret_1A602
		clr.w	objoff_3E(a0)
		move.w	#-$A0,objoff_3C(a0)
		clr.b	objoff_29(a0)

locret_1A602:
		rts
; ===========================================================================

loc_1A604:
		bset	#1,actflg(a0)
		tst.b	objoff_29(a0)
		bne.s	loc_1A646
		movea.l	objoff_34(a0),a1
		tst.b	colicnt(a1)
		bne.s	loc_1A626
		bsr.w	bossbomb
		addi.l	#$10000,objoff_3C(a0)

loc_1A626:
		subi.l	#$20000,objoff_3C(a0)
		bcc.s	locret_1A674
		clr.l	objoff_3C(a0)
		movea.l	objoff_34(a0),a1
		subq.w	#1,objoff_32(a1)
		clr.w	objoff_30(a1)
		subq.b	#2,r_no0(a0)
		rts
; ===========================================================================

loc_1A646:
		cmpi.w	#$10,objoff_3C(a0)
		blt.s	loc_1A656
		addi.l	#$28000,objoff_3C(a0)

loc_1A656:
		addi.l	#$8000,objoff_3C(a0)
		cmpi.w	#$A0,objoff_3C(a0)
		blt.s	locret_1A674
		clr.w	objoff_3E(a0)
		move.w	#$A0,objoff_3C(a0)
		clr.b	objoff_29(a0)

locret_1A674:
		rts

; ---- end _incObj/84 FZ Eggman's Cylinders.asm
; [B7ETC.ASM:280-385] ピストン (×6 on piece counts) / コンソール
;     "Piston / console"
;     (annotates: pistonpat, console_smp)
pistonpat:	include	"_maps/FZ Eggman's Cylinders.asm"	; disasm: Map_EggCyl
; ---- begin _incObj/86 FZ Plasma Ball Launcher.asm
; ---------------------------------------------------------------------------
; Object 86 - energy balls (FZ)
; ---------------------------------------------------------------------------

; [B7ETC.ASM:393] ランプのアクション
;     "Lamp action."
;     (annotates: lamp (disasm BossPlasma))
lamp:	; disasm: BossPlasma
		moveq	#0,d0
		move.b	r_no0(a0),d0
		move.w	BossPlasma_Index(pc,d0.w),d0
		jmp	BossPlasma_Index(pc,d0.w)
; ===========================================================================
BossPlasma_Index:
		dc.w BossPlasma_Main-BossPlasma_Index
		dc.w BossPlasma_Generator-BossPlasma_Index
		dc.w lamp_fire-BossPlasma_Index
		dc.w loc_1A962-BossPlasma_Index
		dc.w onibi-BossPlasma_Index
; ===========================================================================

BossPlasma_Main:	; Routine 0
	if CB_LampTouch
		move.b	#$8B,colino(a0)
	endif
		move.w	#boss_fz_x+$138,xposi(a0)
		move.w	#boss_fz_y+$2C,yposi(a0)
		move.w	#make_art_tile(ArtTile_FZ_Boss,0,0),sproffset(a0)
		move.l	#lamppat,patbase(a0)
		move.b	#0,mstno(a0)
		move.b	#3,sprpri(a0)
		move.b	#8,sprhs(a0)
		move.b	#8,sprvs(a0)
		move.b	#4,actflg(a0)
		bset	#7,actflg(a0)
		addq.b	#2,r_no0(a0)

BossPlasma_Generator:; Routine 2
		movea.l	objoff_34(a0),a1
		cmpi.b	#6,objoff_34(a1)
		bne.s	loc_1A850
	if CB_LampTouch
		clr.b	colino(a0)
	endif
		move.b	#yarare2_act,actno(a0)
		move.b	#0,r_no0(a0)
		jmp	(actionsub).l
; ===========================================================================

loc_1A850:
		move.b	#0,mstno(a0)
		tst.b	objoff_29(a0)
		beq.s	loc_1A86C
		addq.b	#2,r_no0(a0)
		move.b	#1,mstno(a0)
		move.b	#$3E,userflag(a0)

loc_1A86C:
		move.w	#$13,d1
		move.w	#8,d2
		move.w	#$11,d3
		move.w	xposi(a0),d4
		jsr	(atariridesub).l
		move.w	(v_player+xposi).w,d0
		sub.w	xposi(a0),d0
		bmi.s	loc_1A89A
		subi.w	#$140,d0
		bmi.s	loc_1A89A
		tst.b	actflg(a0)
		bpl.w	EggmanCylinder_Delete

loc_1A89A:
		lea	Ani_PLaunch(pc),a1
		jsr	(patchg).l
		jmp	(actionsub).l
; ===========================================================================

lamp_fire:; Routine 4 [disasm: BossPlasma_MakeBalls]
		tst.b	objoff_29(a0)
		beq.w	loc_1A954
		clr.b	objoff_29(a0)
	if CB_PlasmaTable
; The old counter advances four entries per volley. Convert its entry
; index to a byte offset for the four rows of four absolute X words.
		move.w	objoff_30(a0),d0
		andi.w	#$0C,d0
		add.w	d0,d0
		lea	(CBFZTargets).l,a2
	else
		add.w	objoff_30(a0),d0
		andi.w	#$1E,d0
	endif
		adda.w	d0,a2
		addq.w	#4,objoff_30(a0)
		clr.w	objoff_32(a0)
		moveq	#3,d2

BossPlasma_Loop:
		jsr	(actwkchk2).l
		bne.w	loc_1A954
		move.b	#lamp_act,actno(a1)
		move.w	xposi(a0),xposi(a1)
		move.w	#boss_fz_y+$2C,yposi(a1)
		move.b	#8,r_no0(a1)
		move.w	#make_art_tile(ArtTile_FZ_Boss,1,0),sproffset(a1)
		move.l	#onibipat,patbase(a1)
		move.b	#$C,sprvs(a1)
		move.b	#$C,sprhs(a1)
		move.b	#0,colino(a1)
		move.b	#3,sprpri(a1)
		move.w	#$3E,userflag(a1)
		move.b	#4,actflg(a1)
		bset	#7,actflg(a1)
		move.l	a0,objoff_34(a1)
	if CB_PlasmaTable
		move.w	(a2)+,d0
	else
		jsr	(random).l
		move.w	objoff_32(a0),d1
		muls.w	#-$4F,d1
		addi.w	#boss_fz_x+$128,d1
		andi.w	#$1F,d0
		subi.w	#$10,d0
		add.w	d1,d0
	endif
		move.w	d0,objoff_30(a1)
		addq.w	#1,objoff_32(a0)
		move.w	objoff_32(a0),objoff_38(a0)
		dbf	d2,BossPlasma_Loop	; repeat sequence 3 more times

loc_1A954:
		tst.w	objoff_32(a0)
		bne.s	loc_1A95E
		addq.b	#2,r_no0(a0)

loc_1A95E:
		bra.w	loc_1A86C
; ===========================================================================

loc_1A962:	; Routine 6
		move.b	#2,mstno(a0)
		tst.w	objoff_38(a0)
		bne.s	loc_1A97E
		move.b	#2,r_no0(a0)
		movea.l	objoff_34(a0),a1
		move.w	#-1,objoff_32(a1)

loc_1A97E:
		bra.w	loc_1A86C
; ===========================================================================

onibi:	; Routine 8 [disasm: loc_1A982]
		moveq	#0,d0
		move.b	r_no1(a0),d0
		move.w	BossPlasma_Index2(pc,d0.w),d0
		jsr	BossPlasma_Index2(pc,d0.w)
		lea	onibichg(pc),a1
		jsr	(patchg).l
		jmp	(actionsub).l
; ===========================================================================
BossPlasma_Index2:
		dc.w loc_1A9A6-BossPlasma_Index2
		dc.w loc_1A9C0-BossPlasma_Index2
		dc.w loc_1AA1E-BossPlasma_Index2
; ===========================================================================

loc_1A9A6:
		move.w	objoff_30(a0),d0
		sub.w	xposi(a0),d0
		asl.w	#4,d0
		move.w	d0,xspeed(a0)
		move.w	#$B4,userflag(a0)
		addq.b	#2,r_no1(a0)
		rts
; ===========================================================================

loc_1A9C0:
		tst.w	xspeed(a0)
		beq.s	loc_1A9E6
		jsr	(speedset2).l
		move.w	xposi(a0),d0
		sub.w	objoff_30(a0),d0
		bcc.s	loc_1A9E6
		clr.w	xspeed(a0)
		add.w	d0,xposi(a0)
		movea.l	objoff_34(a0),a1
		subq.w	#1,objoff_32(a1)

loc_1A9E6:
		move.b	#0,mstno(a0)
		subq.w	#1,userflag(a0)
		bne.s	locret_1AA1C
		addq.b	#2,r_no1(a0)
		move.b	#1,mstno(a0)
		move.b	#$9A,colino(a0)
		move.w	#$B4,userflag(a0)
		moveq	#0,d0
		move.w	(v_player+xposi).w,d0
		sub.w	xposi(a0),d0
		move.w	d0,xspeed(a0)
		move.w	#$140,yspeed(a0)

locret_1AA1C:
		rts
; ===========================================================================

loc_1AA1E:
		jsr	(speedset2).l
		cmpi.w	#boss_fz_y+$D0,yposi(a0)
		bhs.s	loc_1AA34
		subq.w	#1,userflag(a0)
		beq.s	loc_1AA34
		rts
; ===========================================================================

loc_1AA34:
		movea.l	objoff_34(a0),a1
		subq.w	#1,objoff_38(a1)
	if FixBugs
		; Avoid returning to loc_1A982 to prevent a display-and-delete bug.
		addq.l	#4,sp
	endif
		bra.w	EggmanCylinder_Delete

; ---- end _incObj/86 FZ Plasma Ball Launcher.asm
		include	"_anim/Plasma Ball Launcher.asm"
; [B7ETC.ASM:610-613] 赤 / 白 / 稲妻 / 逆さ稲妻
;     "Red / white / lightning / upside-down lightning"
;     (annotates: lamppat)
lamppat:	include	"_maps/Plasma Ball Launcher.asm"	; disasm: Map_PLaunch
		include	"_anim/Plasma Balls.asm"
; [B7ETC.ASM:655-657] 00の左右反転 / 01の左右反転 / 表示せず。
;     "L-R flip of 00 / of 01 / not displayed"
;     (annotates: onibipat)
onibipat:	include	"_maps/Plasma Balls.asm"	; disasm: Map_Plasma
