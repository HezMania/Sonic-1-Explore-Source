; ===========================================================================
; SISOO.ASM
; Original file date 1991-04-15, ROM range 011D10-0120C9 (REV01)
; Layout per The Sonic Code Book, Appendix A (Module Map).
; ===========================================================================
; ---------------------------------------------------------------------------
; Translated developer comments from the original SISOO.ASM
; (The Sonic Code Book, Appendices N/O). Line numbers are the original file's.
; Comments tied to a known label are placed inline above that label instead.
; ---------------------------------------------------------------------------
; [SISOO.ASM:14-15] 1:左下０，水平１，右下２ / ; パターンナンバーとイコールになる。
;     "1 byte: left-down 0, level 1, right-down 2 — equal to the pattern number.” (sisoo_flag equ $3a)"
; [SISOO.ASM:28] 横位置からフレームアウトを判断。
;     "Decide frame-out from the horizontal position."
; [SISOO.ASM:38-44] 0 シーソーイニシアル。 ; 1 通常動作。 ; 2 ソニック搭載時の動作。 ; 3 スパイクイニシアル。 ; 4 止まっているとき。 ; 5 飛んでいるとき。
;     "0 seesaw init. 1 normal behaviour. 2 behaviour with Sonic aboard. 3 spike[ball] init. 4 while stationary. 5 while flying."
; [SISOO.ASM:46, 160, 210] アクションを進める。
;     "Advance the action."
; [SISOO.ASM:47 / 161] パターンベースアドレス。 / ;マップアドレス。
;     "Pattern base address” / “Map address"
; [SISOO.ASM:48 / 162] スプライトオフセット。 / ;オフセットデータ。
;     "Sprite offset” / “Offset data"
; [SISOO.ASM:49, 163] スクロールに乗る。
;     "Rides the scroll."
; [SISOO.ASM:50 / 164] プライオリティをセット。 / ;内部的なプライオリティ。
;     "Set priority” / “Internal priority"
; [SISOO.ASM:51 / 166] 横サイズ。 / ;横の大きさ。
;     "Horizontal size"
; [SISOO.ASM:52 / 167] 基本位置。 / ;中心ポジションを保持。
;     "Base position” / “Keep the centre position"
; [SISOO.ASM:54-55] ボス４用の物か？ / ;そうだ。
;     "Is this one for Boss 4?” / “Yes, it is.” (SLZ boss seesaws, no ball)"
; [SISOO.ASM:57] 鉄球を産む。
;     "Give birth to the iron ball.” (spawn)"
; [SISOO.ASM:59] 鉄球のステータス。
;     "Iron ball’s status."
; [SISOO.ASM:64] シーソーのアドレスを鉄球に記録。
;     "Record the seesaw’s address in the iron ball."
; [SISOO.ASM:66] 向きを設定する。
;     "Set the orientation."
; [SISOO.ASM:70, 171] パターンナンバーをセット。
;     "Set the pattern number."
; [SISOO.ASM:74] シーソーの動き。
;     "Seesaw movement."
; [SISOO.ASM:78] 傾いている方向を取り出す。
;     "Fetch the tilt direction."
; [SISOO.ASM:80-81] コリジョンテーブルのアドレス。 / ; 但し、横２ドットおき。
;     "Address of the collision table — at 2-pixel horizontal steps, though."
; [SISOO.ASM:83, 101] 水平の場合のコリジョンテーブル。 / ;水平の場合のコリジョン。
;     "Collision (table) for the level case."
; [SISOO.ASM:86] プレイヤーのスピードをコピー。
;     "Copy the player’s speed."
; [SISOO.ASM:87] コリジョンをとる横幅の大きさ。
;     "Width over which collision is taken."
; [SISOO.ASM:93] シーソーにプレイヤーが乗った。
;     "The player has got on the seesaw."
; [SISOO.ASM:98] コリジョンテーブル。
;     "Collision table."
; [SISOO.ASM:99] 傾いているのか？
;     "Is it tilted?"
; [SISOO.ASM:104] のってるか～い。
;     "Ya ridin’~?” (§0 #15)"
; [SISOO.ASM:112-113] シーソー共通部分。① / ; sisooride だけからコールされるのでプレイヤーは乗っている。
;     "Seesaw shared part ①. Called only from sisooride, so the player is on it.” (verified: only call is line 97)"
; [SISOO.ASM:116-117] デフォルトのsisoo_flag(右に傾いている) / ; ・・・・・
;     "Default sisoo_flag (tilted right)”. The dots on 117 are emphasis marks (傍点) placed under 右に傾いて."
; [SISOO.ASM:118] プレイヤーと横位置の差の大きさをとる。
;     "Take the magnitude of the horizontal offset to the player."
; [SISOO.ASM:124-125] シーソーの中心から、プレイヤーまでの距離が / ;８を越えなければ、d1=01
;     "If the distance from the seesaw’s centre to the player doesn’t exceed 8, d1 = 01."
; [SISOO.ASM:127-128] ここまでに、ソニックが乗っている場合の傾きが / ;決まる。
;     "By here, the tilt for when Sonic is on board has been decided."
; [SISOO.ASM:131] シーソー共通部分。②
;     "Seesaw shared part ②."
; [SISOO.ASM:133-134] sisoo_flag は、鉄球に操作される。・・・① / ;sisoo_flag は、patno と比較され、それより優先される。
;     "sisoo_flag is manipulated by the iron ball … (see ①). sisoo_flag is compared with patno and takes precedence over it."
; [SISOO.ASM:138-139] sisoo_flag と patno を比較する。 / ;同じならば問題ない。
;     "Compare sisoo_flag and patno. If equal, no problem."
; [SISOO.ASM:141] ここを通ると、0 か 1 になる。
;     "Coming through here it becomes 0 or 1."
; [SISOO.ASM:143] 新しい傾きを計算する。
;     "Compute the new tilt."
; [SISOO.ASM:145] sisoo_flag は 記録しておく。
;     "Keep a record of sisoo_flag."
; [SISOO.ASM:146] patno から左右反転を判断する。
;     "Decide the horizontal flip from patno."
; [SISOO.ASM:147 / 149] 左に傾いたのか？ / ;左に傾いた場合。
;     "Did it tilt left?” / “If it tilted left."
; [SISOO.ASM:156-157] シーソーに付随する鉄球のアクション。 / ; イニシャル。
;     "Action of the iron ball that comes with the seesaw. Initial."
; [SISOO.ASM:165] コリジョンのデータ。
;     "Collision data.” (colino #$8b)"
; [SISOO.ASM:172 / 174 / 175] 左に傾いているのか。 / ;左に傾いている。 / ;フラグも再設定。
;     "Is it tilted left?” / “Tilted left.” / “Reset the flag too."
; [SISOO.ASM:180] シーソーに乗っている。
;     "Sitting on the seesaw.” (ball waiting)"
; [SISOO.ASM:184] 本体のワークアドレス。
;     "Work address of the body (parent seesaw)."
; [SISOO.ASM:186-190] 本体とシーソーフラグを比較して、 ;①水平→傾き ;②傾き→反転 ;③変化せず ?jump4 ;を求める。
;     "Compare the body’s seesaw flag with ours to find ① level→tilted, ② tilted→reversed, ③ unchanged (?jump4)."
; [SISOO.ASM:192-193] ①水平→傾きの場合のＹスピード。 / ; 〃 Ｘ
;     "Y speed for case ① level→tilted; ditto for X."
; [SISOO.ASM:196] a10 以下②傾き→反転の場合。
;     "(old value a10) From here: case ② tilted→reversed.” (§0 #14)"
; [SISOO.ASM:198] 本体が持っているソニックのyspeed。
;     "Sonic’s yspeed as stored by the body."
; [SISOO.ASM:203] ①②の共通部分。
;     "Shared by ① and ②."
; [SISOO.ASM:207-208] 横の位置を中心と比べて、必要ならば / ;横向きのスピードを符号反転する。
;     "Compare horizontal position with the centre and, if needed, negate the horizontal speed."
; [SISOO.ASM:213] 本体と sisoo_flag が同じ場合。
;     "When body and sisoo_flag agree."
; [SISOO.ASM:216-217] 傾き： 左 平 右 / ;本体のpatno 0 , 1 & 2
;     "Tilt: left, level, right = body’s patno 0, 1 & 2."
; [SISOO.ASM:218] 中心からの距離の大きさ。
;     "Distance from the centre."
; [SISOO.ASM:220 / 222] 中心からみてどちら側にいるのか。 / ;左側の場合。
;     "Which side of the centre is it on?” / “Left-side case."
; [SISOO.ASM:226-228] 中心位置。 / ;縦位置オフセット。 / ;新縦位置。
;     "Centre position. / Vertical offset. / New vertical position."
; [SISOO.ASM:231-232] 小数点以下を切り捨てる。 / ;ずれるのは困る。
;     "Truncate the fraction. — It’d be a pain if it drifted."
; [SISOO.ASM:237] 飛び上がっている。
;     "Flying up."
; [SISOO.ASM:243 / 252] 上昇 / ;降下
;     "Ascent” / “Descent"
; [SISOO.ASM:247] もとの位置から$30以上あがったか？
;     "Has it risen $30 or more above where it started?"
; [SISOO.ASM:249] まだ上がってないからもう一回移動。
;     "Not up yet, so move once more."
; [SISOO.ASM:253] 移動。
;     "Move."
; [SISOO.ASM:254] シーソーのアドレス。
;     "Seesaw’s address."
; [SISOO.ASM:265] 基本縦位置にオフセットを加える。
;     "Add the offset to the base vertical position."
; [SISOO.ASM:267] まだシーソーにとどかない。
;     "Hasn’t reached the seesaw yet."
; [SISOO.ASM:273] シーソーについた。
;     "Reached the seesaw."
; [SISOO.ASM:275-277] どちらを向いているのか。 ;左 ;右
;     "Which way is it facing? Left / Right."
; [SISOO.ASM:279] sisoo_fjagを統一する。
;     "Unify sisoo_f[l]ag.” (typo)"
; [SISOO.ASM:281-282] パターンナンバーと比較。 / ;同じならば問題はない。
;     "Compare with the pattern number. If equal, no problem."
; [SISOO.ASM:284-285] ソニックは乗っていたのか？？ / ;いなかった。
;     "Was Sonic on it??” / “He wasn’t."
; [SISOO.ASM:286] 本体のアクションを操作。①
;     "Manipulate the body’s action. ①"
; [SISOO.ASM:289-291] ソニックを打ち上げる。 / ;自分のＹスピードを反転して / ;ソニックに入れてやる。
;     "Launch Sonic: negate our Y speed and give it to Sonic."
; [SISOO.ASM:292-294] ソニックはジャンプ中だ。 / ;ソニックは何にも乗っていない。 / ;jumpflagをクリア。
;     "Sonic is jumping. / Sonic isn’t standing on anything. / Clear jumpflag."
; [SISOO.ASM:295-297] ジャンプ時のmstno / ;アクションのモードを変更。 / ;サウンド。
;     "mstno for jumping. / Change the action mode. / Sound."
; [SISOO.ASM:300 / 302] スピードを０クリア。 / ;ウエイトに変更。
;     "Clear speed to 0.” / “Change to wait."



sisoo:	; disasm: Seesaw
		moveq	#0,d0
		move.b	r_no0(a0),d0
		move.w	See_Index(pc,d0.w),d1
		jsr	See_Index(pc,d1.w)
		move.w	see_origX(a0),d0
		andi.w	#$FF80,d0
		move.w	(scra_h_posit).w,d1
		subi.w	#$80,d1
		andi.w	#$FF80,d1
		sub.w	d1,d0
		bmi.w	frameout
		cmpi.w	#$280,d0
		bhi.w	frameout
		bra.w	actionsub
; ===========================================================================
See_Index:	dc.w See_Main-See_Index
		dc.w See_Slope-See_Index
		dc.w See_Slope2-See_Index
		dc.w See_Spikeball-See_Index
		dc.w See_MoveSpike-See_Index
		dc.w See_SpikeFall-See_Index

; ===========================================================================

See_Main:	; Routine 0
		addq.b	#2,r_no0(a0)
		move.l	#sisoopat,patbase(a0)
		move.w	#make_art_tile(ArtTile_SLZ_Seesaw,0,0),sproffset(a0)
		ori.b	#4,actflg(a0)
		move.b	#4,sprpri(a0)
		move.b	#$30,sprhsize(a0)
		move.w	xposi(a0),see_origX(a0)
		tst.b	userflag(a0)	; is object type 00 ?
		bne.s	.noball		; if not, branch

		bsr.w	actwkchk2
		bne.s	.noball
		_move.b	#sisoo_act,actno(a1) ; load spikeball object
		addq.b	#6,r_no0(a1) ; use See_Spikeball routine
		move.w	xposi(a0),xposi(a1)
		move.w	yposi(a0),yposi(a1)
		move.b	cddat(a0),cddat(a1)
		move.l	a0,see_parent(a1)

.noball:
		btst	#0,cddat(a0)	; is seesaw flipped?
		beq.s	.noflip		; if not, branch
		move.b	#2,patno(a0)	; use different frame

.noflip:
		move.b	patno(a0),see_frame(a0)

See_Slope:	; Routine 2
		move.b	see_frame(a0),d1
		bsr.w	See_ChgFrame
		lea	(See_DataSlope).l,a2
		btst	#0,patno(a0)	; is seesaw flat?
		beq.s	.notflat	; if not, branch
		lea	(See_DataFlat).l,a2

.notflat:
		lea	(v_player).w,a1
		move.w	yspeed(a1),see_speed(a0)
		move.w	#$30,d1
		jsr	(rideonchk_t).l
		rts
; ===========================================================================

See_Slope2:	; Routine 4
		bsr.w	See_ChkSide
		lea	(See_DataSlope).l,a2
		btst	#0,patno(a0)	; is seesaw flat?
		beq.s	.notflat	; if not, branch
		lea	(See_DataFlat).l,a2

.notflat:
		move.w	#$30,d1
		jsr	(ridechk).l
		move.w	#$30,d1
		move.w	xposi(a0),d2
		jsr	(rideplayset_t).l
		rts
; ===========================================================================

See_ChkSide:
		moveq	#2,d1
		lea	(v_player).w,a1
		move.w	xposi(a0),d0
		sub.w	xposi(a1),d0	; is Sonic on the left side of the seesaw?
		bcc.s	.leftside	; if yes, branch
		neg.w	d0
		moveq	#0,d1

.leftside:
		cmpi.w	#8,d0
		bhs.s	See_ChgFrame
		moveq	#1,d1

See_ChgFrame:
		move.b	patno(a0),d0
		cmp.b	d1,d0		; does frame need to change?
		beq.s	.noflip		; if not, branch
		bcc.s	.loc_11772
		addq.b	#2,d0

.loc_11772:
		subq.b	#1,d0
		move.b	d0,patno(a0)
		move.b	d1,see_frame(a0)
		bclr	#0,actflg(a0)
		btst	#1,patno(a0)
		beq.s	.noflip
		bset	#0,actflg(a0)

.noflip:
		rts
; ===========================================================================

See_Spikeball:	; Routine 6
		addq.b	#2,r_no0(a0)
		move.l	#sballpat,patbase(a0)
		move.w	#make_art_tile(ArtTile_SLZ_Spikeball,0,0),sproffset(a0)
		ori.b	#4,actflg(a0)
		move.b	#4,sprpri(a0)
		move.b	#$8B,colino(a0)
		move.b	#$C,sprhsize(a0)
		move.w	xposi(a0),see_origX(a0)
		addi.w	#$28,xposi(a0)
		move.w	yposi(a0),see_origY(a0)
		move.b	#1,patno(a0)
		btst	#0,cddat(a0)	; is seesaw flipped?
		beq.s	See_MoveSpike	; if not, branch
		subi.w	#$50,xposi(a0)	; move spikeball to the other side
		move.b	#2,see_frame(a0)

See_MoveSpike:	; Routine 8
		movea.l	see_parent(a0),a1
		moveq	#0,d0
		move.b	see_frame(a0),d0
		sub.b	see_frame(a1),d0
		beq.s	loc_1183E
		bcc.s	loc_117FC
		neg.b	d0

loc_117FC:
		move.w	#-$818,d1
		move.w	#-$114,d2
		cmpi.b	#1,d0
		beq.s	loc_11822
	if CB_Seesaw
		move.w	#-$A10,d1
	else
		move.w	#-$AF0,d1
	endif
	if CB_Seesaw
		move.w	#-$DE,d2
	else
		move.w	#-$CC,d2
	endif
		cmpi.w	#$A00,objoff_38(a1)
		blt.s	loc_11822
	if CB_Seesaw
		move.w	#-$EE0,d1
	else
		move.w	#-$E00,d1
	endif
		move.w	#-$A0,d2

loc_11822:
		move.w	d1,yspeed(a0)
		move.w	d2,xspeed(a0)
		move.w	xposi(a0),d0
		sub.w	see_origX(a0),d0
		bcc.s	loc_11838
		neg.w	xspeed(a0)

loc_11838:
		addq.b	#2,r_no0(a0)
		bra.s	See_SpikeFall
; ===========================================================================

loc_1183E:
		lea	(See_Speeds).l,a2
		moveq	#0,d0
		move.b	patno(a1),d0
		move.w	#$28,d2
		move.w	xposi(a0),d1
		sub.w	see_origX(a0),d1
		bcc.s	loc_1185C
		neg.w	d2
		addq.w	#2,d0

loc_1185C:
		add.w	d0,d0
		move.w	see_origY(a0),d1
		add.w	(a2,d0.w),d1
		move.w	d1,yposi(a0)
		add.w	see_origX(a0),d2
		move.w	d2,xposi(a0)
		clr.w	yposi+2(a0)
		clr.w	xposi+2(a0)
		rts
; ===========================================================================

See_SpikeFall:	; Routine $A
		tst.w	yspeed(a0)	; is spikeball falling down?
		bpl.s	loc_1189A	; if yes, branch
		bsr.w	ObjectFall
		move.w	see_origY(a0),d0
		subi.w	#$2F,d0
		cmp.w	yposi(a0),d0
		bgt.s	locret_11898
		bsr.w	ObjectFall

locret_11898:
		rts
; ===========================================================================

loc_1189A:
		bsr.w	ObjectFall
		movea.l	see_parent(a0),a1
		lea	(See_Speeds).l,a2
		moveq	#0,d0
		move.b	patno(a1),d0
		move.w	xposi(a0),d1
		sub.w	see_origX(a0),d1
		bcc.s	loc_118BA
		addq.w	#2,d0

loc_118BA:
		add.w	d0,d0
		move.w	see_origY(a0),d1
		add.w	(a2,d0.w),d1
		cmp.w	yposi(a0),d1
		bgt.s	locret_11938
		movea.l	see_parent(a0),a1
		moveq	#2,d1
		tst.w	xspeed(a0)
		bmi.s	See_Spring
		moveq	#0,d1

See_Spring:
		move.b	d1,objoff_3A(a1)
		move.b	d1,see_frame(a0)
		cmp.b	patno(a1),d1
		beq.s	loc_1192C
		bclr	#3,cddat(a1)
		beq.s	loc_1192C
		clr.b	r_no1(a1)
		move.b	#2,r_no0(a1)
		lea	(v_player).w,a2
		move.w	yspeed(a0),yspeed(a2)
		neg.w	yspeed(a2)
		bset	#1,cddat(a2)
		bclr	#3,cddat(a2)
		clr.b	jumpflag(a2)
		move.b	#id_Spring,mstno(a2) ; change Sonic's animation to "spring" ($10)
		move.b	#2,r_no0(a2)
		move.w	#sfx_Spring,d0
		jsr	(soundset).l	; play spring sound

loc_1192C:
		clr.w	xspeed(a0)
		clr.w	yspeed(a0)
		subq.b	#2,r_no0(a0)

locret_11938:
		rts
; ===========================================================================
See_Speeds:	dc.w -8, -$1C, -$2F, -$1C, -8

See_DataSlope:	binclude	"misc/slzssaw1.bin"
		even
See_DataFlat:	binclude	"misc/slzssaw2.bin"
		even

; ---- end _incObj/5E Seesaw.asm
sisoopat:	include	"_maps/Seesaw.asm"	; disasm: Map_Seesaw
sballpat:	include	"_maps/Seesaw Ball.asm"	; disasm: Map_SSawBall
