; ===========================================================================
; BOSS6.ASM
; Original file date 1991-04-29, ROM range 019FE2-01A507 (REV01)
; Layout per The Sonic Code Book, Appendix A (Module Map).
; ===========================================================================
; ---------------------------------------------------------------------------
; Translated developer comments from the original BOSS6.ASM
; (The Sonic Code Book, Appendices N/O). Line numbers are the original file's.
; Comments tied to a known label are placed inline above that label instead.
; ---------------------------------------------------------------------------
; [BOSS6.ASM:13-14] スイッチのＸ位置。 / Ｙ
;     "Switch X / Y position"
; [BOSS6.ASM:19-22] 汎用のタイマー / 汎用のフラグ / 三角関数用ワーク。 / 本体のワークのアドレス。
;     ""
; [BOSS6.ASM:33] ＺＯＮＥ６（ＳＣＲＡＰ ＢＲＡＩＮ）用 ボス１のアクション。
;     "Action of boss 1 for ZONE 6 (SCRAP BRAIN)."
;     (annotates: SBZ has two boss files: this is the first, BOSS7 the last)
; [BOSS6.ASM:42-44] 初期化 00 / エッグマン 04 / スイッチ 06
;     "Init / Eggman / switch"
;     (annotates: offsets written wrong (actual 00/02/04))
; [BOSS6.ASM:48-49] エッグマン / スイッチ
;     ""
;     (annotates: boss6_tbl)
; [BOSS6.ASM:52] ボス６初期化。
;     ""
; [BOSS6.ASM:60] ＨＰ
;     "HP"
;     (annotates: 16 — never read; this Eggman can’t be hit)
; [BOSS6.ASM:74] 本体を覚える
;     "Remember the body."
; [BOSS6.ASM:76] 位置を設定。
;     "Set position."
; [BOSS6.ASM:78] ステータスをセット。
;     ""
;     (annotates: clr.b r_no1(a0) — clears the body’s, not the switch’s (a1) (copy-paste slip, harmless))
; [BOSS6.ASM:87] 来たからパターンを変える。
;     "It has arrived, so change the pattern."
;     (annotates: stale copy of 195; here it just sets patno 0 at init)
; [BOSS6.ASM:91] ボス６のアクション。
;     ""
; [BOSS6.ASM:107-110] ソニックを待つ。 / 笑う。 / 飛ぶ。 / 終わる。
;     "Wait for Sonic / laugh / jump / finish"
;     (annotates: r_no1 table)
; [BOSS6.ASM:116-117] ソニックは来たか？ / 移動したか？
;     "Has Sonic come? / Has it moved? (second is a stale copy)"
;     (annotates: within $80 px)
; [BOSS6.ASM:119] カウンター
;     "Counter (180 frames)"
; [BOSS6.ASM:125, 130] ボス６の共通部分。 / マスタポジションで移動。
;     "Common part / “move by master position"
;     (annotates: stale: the code is speedset2)
; [BOSS6.ASM:137-138] しゃがむ / ウエイトカウンタ。
;     "Crouch / wait counter"
; [BOSS6.ASM:146] 次回移動速度をセット。
;     "Set the next movement speed."
;     (annotates: jump onto the switch)
; [BOSS6.ASM:158] スイッチにスイッチ（？？）
;     "Switch to the switch (??)” — pun on setting "SW" in userflag"
; [BOSS6.ASM:168] ブロックをさがせ！
;     "Find the block!"
; [BOSS6.ASM:176] 落ちろ！！
;     "Fall!!"
;     (annotates: move.w #"GO",userflag(a1))
; [BOSS6.ASM:183] スイッチ
;     "Switch"
;     (annotates: boss6swtch)
; [BOSS6.ASM:192] ボスは所定の位置に来たのか？
;     "Has the boss come to the set position?"
; [BOSS6.ASM:195-196] 来たからパターンを変える。 / アクションも進める。
;     "It’s arrived, so change the pattern / advance the action too"
; [BOSS6.ASM:203-209, 211-229] 立っているおやじ / 立って笑っているおやじ / しゃがんでジャンプするおやじ / 立って怒っているおやじ / 逃げるおやじ / 飛び乗るおやじ / 両手を広げたおやじ; 229 どっひゃー
;     "Standing old man / standing laughing / crouching and jumping / standing angry / fleeing / jumping aboard / with both arms spread; “Dohyaa!” (cry of shock)"
;     (annotates: boss7chg (disasm Ani_SEgg))
; [BOSS6.ASM:246] いっとくが、全部のパターンは左向きだ。
;     "Just so you know, all the patterns face left."
; [BOSS6.ASM:318] 立ち怒りボス②
;     "Standing angry boss ②"
;     (annotates: same frame the index (243) calls “surprised ②”; b7chg03 “angry” = frames 5+9)
; [BOSS6.ASM:324] 白ベタ
;     "Solid white (fill)."
;     (annotates: 4 pieces of frame 9 (disasm .intube))
; [BOSS6.ASM:330, 333] 風防 / 背もたれ
;     "Windshield / seat-back"
;     (annotates: b7pat10 (disasm .cockpit))
; [BOSS6.ASM:345, 350-351] マスター / 個別。 / ばらける。
;     "Master / individual / scatter"
; [BOSS6.ASM:358, 361-362] スクロールに乗る。 / 左端。 / ブロックは８個。
;     "Ride scroll / left edge / eight blocks"
; [BOSS6.ASM:367, 379-380] 子のアドレス。 / 次の奴のＸポジション。 / アクションを変える。
;     "Child’s address / next guy’s X / change action"
; [BOSS6.ASM:389] ブロックのインデックス。
;     "Block index."
; [BOSS6.ASM:400-404] x16/2, H size, center X position. (English)
;     ""
; [BOSS6.ASM:436-437] 個別のブロック。 / ボスに操作されたか？
;     "Individual block / operated on by the boss?"
; [BOSS6.ASM:488-495] バラけるスピード。 / オリジナルからのオフセット。
;     ""
; [BOSS6.ASM:503-507] 完全 / 左上 / 右上 / 左下 / 右下
;     ""
;     (annotates: b6blk_pat)
; [BOSS6.ASM:511] H 16 V 16 右上
;     "top-right"
;     (annotates: on b6blk01, which the index (504) calls 左上 top-left — mismatch)



; ---- begin _incObj/82 Eggman - Scrap Brain 2.asm
; ---------------------------------------------------------------------------
; Object 82 - Eggman (SBZ2)
; ---------------------------------------------------------------------------

boss6:	; disasm: ScrapEggman
		moveq	#0,d0
		move.b	r_no0(a0),d0
		move.w	SEgg_Index(pc,d0.w),d1
		jmp	SEgg_Index(pc,d1.w)
; ===========================================================================
SEgg_Index:	dc.w SEgg_Main-SEgg_Index
		dc.w SEgg_Eggman-SEgg_Index
		dc.w SEgg_Switch-SEgg_Index

SEgg_ObjData:	dc.b 2,	0, 3		; routine number, animation, priority
		dc.b 4,	0, 3
; ===========================================================================

SEgg_Main:	; Routine 0
		lea	SEgg_ObjData(pc),a2
		move.w	#boss_sbz2_x+$110,xposi(a0)
		move.w	#boss_sbz2_y+$94,yposi(a0)
		move.b	#$F,colino(a0)
		move.b	#$10,colicnt(a0)
		bclr	#0,cddat(a0)
		clr.b	r_no1(a0)
		move.b	(a2)+,r_no0(a0)
		move.b	(a2)+,mstno(a0)
		move.b	(a2)+,sprpri(a0)
		move.l	#boss7pat,patbase(a0)
		move.w	#make_art_tile(ArtTile_Eggman,0,0),sproffset(a0)
		move.b	#4,actflg(a0)
		bset	#7,actflg(a0)
		move.b	#$20,sprhsize(a0)
		jsr	(actwkchk2).l
		bne.s	SEgg_Eggman
		move.l	a0,objoff_34(a1)
		move.b	#boss6_act,actno(a1) ; load switch object
		move.w	#boss_sbz2_x+$E0,xposi(a1)
		move.w	#boss_sbz2_y+$AC,yposi(a1)
		clr.b	r_no1(a0)
		move.b	(a2)+,r_no0(a1)
		move.b	(a2)+,mstno(a1)
		move.b	(a2)+,sprpri(a1)
		move.l	#switch2pat,patbase(a1)
		move.w	#make_art_tile(ArtTile_Eggman_Button,0,0),sproffset(a1)
		move.b	#4,actflg(a1)
		bset	#7,actflg(a1)
		move.b	#$10,sprhsize(a1)
		move.b	#0,patno(a1)

SEgg_Eggman:	; Routine 2
		moveq	#0,d0
		move.b	r_no1(a0),d0
		move.w	SEgg_EggIndex(pc,d0.w),d1
		jsr	SEgg_EggIndex(pc,d1.w)
		lea	boss7chg(pc),a1
		jsr	(patchg).l
		jmp	(actionsub).l
; ===========================================================================
SEgg_EggIndex:	dc.w SEgg_ChkSonic-SEgg_EggIndex
		dc.w SEgg_PreLeap-SEgg_EggIndex
		dc.w SEgg_Leap-SEgg_EggIndex
		dc.w loc_19934-SEgg_EggIndex
; ===========================================================================

SEgg_ChkSonic:
		move.w	xposi(a0),d0
		sub.w	(v_player+xposi).w,d0
		cmpi.w	#128,d0		; is Sonic within 128 pixels of Eggman?
		bhs.s	loc_19934	; if not, branch
		addq.b	#2,r_no1(a0)
		move.w	#180,objoff_3C(a0)	; set delay to 3 seconds
		move.b	#1,mstno(a0)

loc_19934:
		jmp	(speedset2).l
; ===========================================================================

SEgg_PreLeap:
		subq.w	#1,objoff_3C(a0)	; subtract 1 from time delay
		bne.s	loc_19954	; if time remains, branch
		addq.b	#2,r_no1(a0)
		move.b	#2,mstno(a0)
		addq.w	#4,yposi(a0)
		move.w	#15,objoff_3C(a0)

loc_19954:
		bra.s	loc_19934
; ===========================================================================

SEgg_Leap:
		subq.w	#1,objoff_3C(a0)
		bgt.s	loc_199D0
		bne.s	loc_1996A
		move.w	#-$FC,xspeed(a0) ; make Eggman leap
		move.w	#-$3C0,yspeed(a0)

loc_1996A:
		cmpi.w	#boss_sbz2_x+$E2,xposi(a0)
		bgt.s	loc_19976
		clr.w	xspeed(a0)

loc_19976:
		addi.w	#$24,yspeed(a0)
		tst.w	yspeed(a0)
		bmi.s	SEgg_FindBlocks
		cmpi.w	#boss_sbz2_y+$85,yposi(a0)
		blo.s	SEgg_FindBlocks
		move.w	#"SW",userflag(a0)
		cmpi.w	#boss_sbz2_y+$8B,yposi(a0)
		blo.s	SEgg_FindBlocks
		move.w	#boss_sbz2_y+$8B,yposi(a0)
		clr.w	yspeed(a0)

SEgg_FindBlocks:
		move.w	xspeed(a0),d0
		or.w	yspeed(a0),d0
		bne.s	loc_199D0

	if FixBugs
		lea	(v_lvlobjspace-actwide).w,a1
		moveq	#(v_lvlobjend-v_lvlobjspace)/actwide-1,d0
	else
		lea	(playerwk).w,a1 ; Nonsensical starting point, since dynamic object allocations begin at v_lvlobjspace.
		moveq	#(playerwk_end-(playerwk+actwide*1))/actwide/2-1,d0	; Nonsensical length, it only covers the first half of object RAM.
	endif
		moveq	#actwide,d1

SEgg_FindLoop:
		adda.w	d1,a1		; jump to next object RAM
		cmpi.b	#b6blk_act,actno(a1) ; is object a block? (object $83)
		dbeq	d0,SEgg_FindLoop ; if not, repeat (max $3E times)

		bne.s	loc_199D0
		move.w	#"GO",userflag(a1) ; set block to disintegrate
		addq.b	#2,r_no1(a0)
		move.b	#1,mstno(a0)

loc_199D0:
		bra.w	loc_19934
; ===========================================================================

SEgg_Switch:	; Routine 4
		moveq	#0,d0
		move.b	r_no1(a0),d0
		move.w	SEgg_SwIndex(pc,d0.w),d0
		jmp	SEgg_SwIndex(pc,d0.w)
; ===========================================================================
SEgg_SwIndex:	dc.w loc_199E6-SEgg_SwIndex
		dc.w SEgg_SwDisplay-SEgg_SwIndex
; ===========================================================================

loc_199E6:
		movea.l	objoff_34(a0),a1
		cmpi.w	#"SW",userflag(a1)
		bne.s	SEgg_SwDisplay
		move.b	#1,patno(a0)
		addq.b	#2,r_no1(a0)

SEgg_SwDisplay:
		jmp	(actionsub).l

; ---- end _incObj/82 Eggman - Scrap Brain 2.asm
		include	"_anim/Eggman - Scrap Brain 2 & Final.asm"
; [BOSS6.ASM:234-244] 立ちボス。 / 立ち笑いボス① / ② / しゃがみボス。 / 飛びボス。 / 立ち驚きボス。① / どっひゃー と驚くボス。 / 走り① / 走り② / 立ち驚きボス。② / 風防・背もたれ
;     "Standing boss / standing-laughing ① ② / crouching / jumping / standing-surprised ① / boss surprised with a “Dohyaa!” / running ① ② / standing-surprised ② / windshield & seat-back"
;     (annotates: boss7pat (disasm Map_SEgg: .stand .laugh1 .laugh2 .jump1 .jump2 .surprise .starjump .running1 .running2 .intube .cockpit))
boss7pat:	include	"_maps/Eggman - Scrap Brain 2.asm"	; disasm: Map_SEgg
; ---- begin _incObj/83 SBZ Eggman's Crumbling Floor.asm
; ---------------------------------------------------------------------------
; Object 83 - blocks that disintegrate Eggman presses a switch (SBZ2)
; ---------------------------------------------------------------------------

; [BOSS6.ASM:337] ＺＯＮＥ６（ＳＣＲＡＰ ＢＲＡＩＮ）用 ブロック。
;     "Block for ZONE 6."
;     (annotates: b6blk (disasm FalseFloor))
b6blk:	; disasm: FalseFloor
		moveq	#0,d0
		move.b	r_no0(a0),d0
		move.w	FFloor_Index(pc,d0.w),d1
		jmp	FFloor_Index(pc,d1.w)
; ===========================================================================
FFloor_Index:	dc.w FFloor_Main-FFloor_Index
		dc.w FFloor_ChkBreak-FFloor_Index
		dc.w loc_19C36-FFloor_Index
		dc.w loc_19C62-FFloor_Index
		dc.w loc_19C72-FFloor_Index
		dc.w loc_19C80-FFloor_Index
; ===========================================================================

FFloor_Main:	; Routine 0
		move.w	#boss_sbz2_x+$30,xposi(a0)
		move.w	#boss_sbz2_y+$C0,yposi(a0)
		move.b	#$80,sprhsize(a0)
		move.b	#$10,sprvs(a0)
		move.b	#4,actflg(a0)
		bset	#7,actflg(a0)
		moveq	#0,d4
		move.w	#boss_sbz2_x-$40,d5
		moveq	#7,d6
		lea	objoff_30(a0),a2

FFloor_MakeBlock:
		jsr	(actwkchk).l
		bne.s	FFloor_ExitMake
		move.w	a1,(a2)+
		move.b	#b6blk_act,actno(a1) ; load block object
		move.l	#Map_FFloor,patbase(a1)
		move.w	#make_art_tile(ArtTile_Eggman_Trap_Floor,2,0),sproffset(a1)
		move.b	#4,actflg(a1)
		move.b	#$10,sprhsize(a1)
		move.b	#$10,sprvs(a1)
		move.b	#3,sprpri(a1)
		move.w	d5,xposi(a1)	; set X position
		move.w	#boss_sbz2_y+$C0,yposi(a1)
		addi.w	#$20,d5		; add $20 for next X position
		move.b	#8,r_no0(a1)
		dbf	d6,FFloor_MakeBlock ; repeat sequence 7 more times

FFloor_ExitMake:
		addq.b	#2,r_no0(a0)
		rts
; ===========================================================================

FFloor_ChkBreak:; Routine 2
		cmpi.w	#"GO",userflag(a0) ; is object set to disintegrate?
		bne.s	FFloor_Solid	; if not, branch
		clr.b	patno(a0)
		addq.b	#2,r_no0(a0) ; next subroutine

FFloor_Solid:
		moveq	#0,d0
		move.b	patno(a0),d0
		neg.b	d0
		ext.w	d0
		addq.w	#8,d0
		asl.w	#4,d0
		move.w	#boss_sbz2_x+$B0,d4
		sub.w	d0,d4
		move.b	d0,sprhsize(a0)
		move.w	d4,xposi(a0)
		moveq	#$B,d1
		add.w	d0,d1
		moveq	#$10,d2
		moveq	#$11,d3
		jmp	(atariridesub).l
; ===========================================================================

loc_19C36:	; Routine 4
		subi.b	#$E,pattim(a0)
		bcc.s	FFloor_Solid2
		moveq	#-1,d0
		move.b	patno(a0),d0
		ext.w	d0
		add.w	d0,d0
		move.w	objoff_30(a0,d0.w),d0
		movea.l	d0,a1
		move.w	#"GO",userflag(a1)
		addq.b	#1,patno(a0)
		cmpi.b	#8,patno(a0)
		beq.s	loc_19C62

FFloor_Solid2:
		bra.s	FFloor_Solid
; ===========================================================================

loc_19C62:	; Routine 6
		bclr	#3,cddat(a0)
		bclr	#3,(v_player+cddat).w
		bra.w	loc_1982C
; ===========================================================================

loc_19C72:	; Routine 8
		cmpi.w	#"GO",userflag(a0) ; is object set to disintegrate?
		beq.s	FFloor_Break	; if yes, branch
		jmp	(actionsub).l
; ===========================================================================

loc_19C80:	; Routine $A
		tst.b	actflg(a0)
		bpl.w	loc_1982C
		jsr	(ObjectFall).l
		jmp	(actionsub).l
; ===========================================================================

FFloor_Break:
		lea	FFloor_FragSpeed(pc),a4
		lea	FFloor_FragPos(pc),a5
		moveq	#1,d4
		moveq	#3,d1
		moveq	#$38,d2
		addq.b	#2,r_no0(a0)
		move.b	#8,sprhsize(a0)
		move.b	#8,sprvs(a0)
		lea	(a0),a1
		bra.s	FFloor_MakeFrag
; ===========================================================================

FFloor_LoopFrag:
		jsr	(actwkchk2).l
		bne.s	FFloor_BreakSnd

FFloor_MakeFrag:
		lea	(a0),a2
		lea	(a1),a3
		moveq	#3,d3

loc_19CC4:
		move.l	(a2)+,(a3)+
		move.l	(a2)+,(a3)+
		move.l	(a2)+,(a3)+
		move.l	(a2)+,(a3)+
		dbf	d3,loc_19CC4

		move.w	(a4)+,yspeed(a1)
		move.w	(a5)+,d3
		add.w	d3,xposi(a1)
		move.w	(a5)+,d3
		add.w	d3,yposi(a1)
		move.b	d4,patno(a1)
		addq.w	#1,d4
		dbf	d1,FFloor_LoopFrag ; repeat sequence 3 more times

FFloor_BreakSnd:
		move.w	#sfx_WallSmash,d0
		jsr	(soundset).l	; play smashing sound
		jmp	(actionsub).l
; ===========================================================================
FFloor_FragSpeed:dc.w $80, 0
		dc.w $120, $C0
FFloor_FragPos:	dc.w -8, -8
		dc.w $10, 0
		dc.w 0,	$10
		dc.w $10, $10

; ---- end _incObj/83 SBZ Eggman's Crumbling Floor.asm
Map_FFloor:	include	"_maps/SBZ Eggman's Crumbling Floor.asm"
; ---- begin _incObj/85 Boss - Final.asm
; ---------------------------------------------------------------------------
; Object 85 - Eggman (FZ)
; ---------------------------------------------------------------------------

; BOSS7.ASM line 44 opens with EXIT (erase_status).
; Keep the six-byte stub here to preserve the Appendix A boundary.
BossFinal_Delete:
		jmp	(frameout).l
