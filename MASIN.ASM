; ===========================================================================
; MASIN.ASM
; Original file date 1991-04-21, ROM range 01B2D8-01B599 (REV01)
; Layout per The Sonic Code Book, Appendix A (Module Map).
; ===========================================================================
; ---------------------------------------------------------------------------
; Translated developer comments from the original MASIN.ASM
; (The Sonic Code Book, Appendices N/O). Line numbers are the original file's.
; Comments tied to a known label are placed inline above that label instead.
; ---------------------------------------------------------------------------
; [MASIN.ASM:11] see friend.asm (English)
;     ""
;     (annotates: runaway_tm)
; [MASIN.ASM:12] 初めにマシンに乗っている動物の数。
;     "Number of animals riding in the machine at the start."
;     (annotates: animal_num defl 08)
; [MASIN.ASM:22-27] スクロールＡに対する相対ポジションを計算する。１度セットされた後にソニックが逆に移動してフレームアウトした場合は、２重にセットされないように、セットを取り消す。
;     "Compute the position relative to scroll A. If, after it has been set once, Sonic moves back the other way and it frames out, cancel the set so it doesn’t get set twice."
;     (annotates: standard frame-out check)
; [MASIN.ASM:28] xposi > $280+scra_h_posit ??
;     ""
; [MASIN.ASM:34-41] イニシアル。 / 製造機本体。 / 爆破スイッチ。 / 以下の３つは同一。 / 製造機を爆発させる。 / 〃 / ウサギ等を出す。 / ラウンドクリア。
;     "Initial / the manufacturing machine itself / detonation switch / the following three are identical / make the machine explode / (ditto) / release the rabbits etc. / round clear"
;     (annotates: r_no0 table. “Identical”: masincenter and masincenter2 are labels on masinbomb (112-115))
; [MASIN.ASM:43-46] 本体 / スイッチ / 爆発 / 爆発
;     "Body / switch / explosion / explosion"
;     (annotates: masintbl; entries 3–4 reachable only via userflag 2/3)
; [MASIN.ASM:47] ここには本体と爆破スイッチしか来ない。
;     "Only the body and the detonation switch come here."
;     (annotates: yet 60-63 still handle userflag == 2)
; [MASIN.ASM:48-51] マップテーブルのベースアドレス。 / ＣＧオフセット。 / スクロールＡに乗る。 / 基本になる初期位置を設定。
;     ""
; [MASIN.ASM:52-53] userflagから自分が本体なのか スイッチなのかを見分ける。
;     "Tell from userflag whether I’m the body or the switch."
; [MASIN.ASM:56] ４つのデータをセット。
;     "Set the four data."
; [MASIN.ASM:60, 62-63] userflagが２か？？ / userflagが２の場合。
;     "Is userflag 2?? / The case where userflag is 2."
;     (annotates: sets colino 6, colicnt 8: a hittable 8-HP part (see post-end masincenter, 283-312))
; [MASIN.ASM:68] エネミー製造機のアクション（居るだけ）
;     "Enemy-factory action (it just sits there)."
;     (annotates: masinmove)
; [MASIN.ASM:69] 爆発が終わったか？
;     "Explosion finished?"
;     (annotates: bossflag == 2)
; [MASIN.ASM:71-75] コリジョン用のデータセット①②③④ / コリジョンをとる。
;     "Collision data setup ①–④ / do collision"
; [MASIN.ASM:76] 爆発後
;     "After the explosion."
; [MASIN.ASM:77, 96] 恐らく、いい加減な値が入っている。
;     "Probably holds some haphazard value."
;     (annotates: tst.b r_no1(a0) (written by atariridesub))
; [MASIN.ASM:80-81] もうソニックは乗れない。 / だからジャンプと同じになる。
;     "Sonic can’t ride it any more / so it becomes the same as a jump"
; [MASIN.ASM:83] 爆発し終ったらpatnoを変更。
;     "Change patno once the explosion’s over."
; [MASIN.ASM:87-94] 爆破スイッチのアクション。 / コリジョン作業。始め … 終り / パターンチェンジ①②
;     "Detonation-switch action / collision work: start … end / pattern change ① ②"
; [MASIN.ASM:98-100] 位置を８ドット下げる。 / masinbomb に移行。 / タイマー設定（１秒）
;     "Lower it 8 dots / go to masinbomb / timer (1 second)"
; [MASIN.ASM:106-107] ソニックはもう乗れない。 / 落ちる。
;     "Sonic can’t ride any more / he falls"
; [MASIN.ASM:115] 爆発パターンを８イント毎に出す。
;     "Put out an explosion every 8 ints."
; [MASIN.ASM:127-128] (00 to 255)/4 = (00 to 63), -32 (English)
;     ""
; [MASIN.ASM:141-145] 爆発が終わった。 / モードを進める（masinusagi） / パターンナンバーを変更。 / タイマーを設定。 / ポジションを下げる。
;     ""
; [MASIN.ASM:147-149] はじめにｎ匹出す。 / 留まるタイマー。 / ｘ方向オフセット。(+-28)
;     "Release n first / timer for staying put / X offset (±28)"
; [MASIN.ASM:152] ワークが残っていなかった場合。
;     "When no work slots were left."
; [MASIN.ASM:156-159] 横に並べる位置をずらす。 〃 / 特殊タイマーセット。 / タイマーを変える。
;     "Stagger them side by side / set the special timer / change the timer"
; [MASIN.ASM:165] ウサギ達を逃がす。
;     "Let the rabbits go."
;     (annotates: masinusagi)
; [MASIN.ASM:166-167] ８イント毎に１匹出す。 （ウサギは１羽２羽です。念のため。）
;     "Release one (匹, hiki) every 8 ints. “(Rabbits are counted 1 wa, 2 wa. Just to be sure.)” — a joke on the traditional bird counter 羽 used for rabbits"
; [MASIN.ASM:174-176] 出現位置をずらす / 幅 32(0～31) / 幅 26(0～25)
;     "Offset the appearance position / width 32 (0–31) / width 26 (0–25)"
;     (annotates: after subq #6 the range is actually −6…25)
; [MASIN.ASM:182] 特殊タイマーセット。
;     ""
; [MASIN.ASM:185] もう出さなくていいのかな？
;     "No need to put out any more, I wonder?"
; [MASIN.ASM:194-197] ワーク数 / アクションナンバー / レングス / スタートアドレス
;     "Work count / action number / length / start address"
;     (annotates: masinclear)
; [MASIN.ASM:203] もう終わったかな？
;     "Finished yet, I wonder? (commented)"
; [MASIN.ASM:207] さようなら。
;     "Goodbye."
;     (annotates: jmp frameout after goleset)



; ---- begin _incObj/3E Prison Capsule.asm
; ---------------------------------------------------------------------------
; Object 3E - prison capsule
; ---------------------------------------------------------------------------

masin:	; disasm: Prison
		moveq	#0,d0
		move.b	r_no0(a0),d0
		move.w	Pri_Index(pc,d0.w),d1
		jsr	Pri_Index(pc,d1.w)
		out_of_range.s	.delete
		jmp	(actionsub).l

.delete:
		jmp	(frameout).l
; ===========================================================================
Pri_Index:	dc.w Pri_Main-Pri_Index
		dc.w Pri_BodyMain-Pri_Index
		dc.w Pri_Switched-Pri_Index
	if CB_Capsule
		dc.w masincenter-Pri_Index
	else
		dc.w Pri_Explosion-Pri_Index
	endif
		dc.w Pri_Explosion-Pri_Index
		dc.w Pri_Explosion-Pri_Index
		dc.w Pri_Animals-Pri_Index
		dc.w Pri_EndAct-Pri_Index

pri_origY = objoff_30		; original y-axis position

Pri_Var:	dc.b 2,	$20, 4,	0	; routine, width, priority, frame
		dc.b 4,	$C, 5, 1
		dc.b 6,	$10, 4,	3
		dc.b 8,	$10, 3,	5
; ===========================================================================

Pri_Main:	; Routine 0
		move.l	#masinpat,patbase(a0)
		move.w	#make_art_tile(ArtTile_Prison_Capsule,0,0),sproffset(a0)
		move.b	#4,actflg(a0)
		move.w	yposi(a0),pri_origY(a0)
		moveq	#0,d0
		move.b	userflag(a0),d0
		lsl.w	#2,d0
		lea	Pri_Var(pc,d0.w),a1
		move.b	(a1)+,r_no0(a0)
		move.b	(a1)+,sprhsize(a0)
		move.b	(a1)+,sprpri(a0)
		move.b	(a1)+,patno(a0)
		cmpi.w	#8,d0		; is object type number 02?
		bne.s	.not02		; if not, branch

		move.b	#6,colino(a0)
		move.b	#8,colicnt(a0)

.not02:
		rts
; ===========================================================================

Pri_BodyMain:	; Routine 2
		cmpi.b	#2,(bossflag).w
		beq.s	.chkopened
		move.w	#$2B,d1
		move.w	#$18,d2
		move.w	#$18,d3
		move.w	xposi(a0),d4
		jmp	(atariridesub).l
; ===========================================================================

.chkopened:
		tst.b	r_no1(a0)	; has the prison been opened?
		beq.s	.open		; if yes, branch
		clr.b	r_no1(a0)
		bclr	#3,(v_player+cddat).w
		bset	#1,(v_player+cddat).w

.open:
		move.b	#2,patno(a0)	; use frame number 2 (destroyed prison)
		rts
; ===========================================================================

Pri_Switched:	; Routine 4
		move.w	#$17,d1
		move.w	#8,d2
		move.w	#8,d3
		move.w	xposi(a0),d4
		jsr	(atariridesub).l
		lea	(Ani_Pri).l,a1
		jsr	(patchg).l
		move.w	pri_origY(a0),yposi(a0)
		tst.b	r_no1(a0)	; has prison already been opened?
		beq.s	Pri_Done
	if CB_Capsule
		btst	#bitDn,(swdata1).w
		bne.s	Pri_Challenge
	endif
; Use this zone's normal camera bounds and animal release sequence.
Pri_Open:
		addq.w	#8,yposi(a0)
		move.b	#$A,r_no0(a0)
		move.w	#60,pattim(a0) ; set time between animal spawns
		clr.b	(pltime_f).w	; stop time counter
		clr.b	(bossstart).w ; lock screen position
		move.b	#1,(plautoflag).w ; lock controls
		move.w	#(btnR<<8),(swdata).w ; make Sonic run to the right
		clr.b	r_no1(a0)
		bclr	#3,(v_player+cddat).w
		bset	#1,(v_player+cddat).w
Pri_Done:
		rts

	if CB_Capsule
; Use the existing switch as the central target. Holding Down on the
; first landing opts in. Start the player in a ball above the target.
Pri_Challenge:
		move.b	#6,r_no0(a0)
		move.b	#8,colicnt(a0)
		clr.b	r_no1(a0)
		bclr	#cd_rideon,cddat(a0)
		lea	(v_player).w,a1
		bclr	#cd_rideon,cddat(a1)
		bset	#cd_ball,cddat(a1)
		bset	#cd_jump,cddat(a1)
		move.b	#id_Roll,mstno(a1)
		move.b	#14,sprvs(a1)
		move.b	#7,sprhs(a1)
		clr.w	xspeed(a1)
		bra.s	Pri_Rebound

; React_Enemy clears colino and decrements colicnt on each hit.
masincenter:
		tst.b	objoff_32(a0)
		beq.s	.check
		subq.b	#1,objoff_32(a0)
		bne.s	.wait
		move.b	#6,colino(a0)
.wait:
		rts
.check:
		tst.b	colino(a0)
		bne.s	.wait
		move.w	#sfx_HitBoss,d0
		jsr	(soundset).l
		moveq	#0,d0
		move.b	colicnt(a0),d0
		beq.w	Pri_Open
		subq.w	#8,d0
		add.w	pri_origY(a0),d0
		move.w	d0,yposi(a0)
Pri_Rebound:
		move.b	#22,objoff_32(a0)
		move.w	#-$500,(v_player+yspeed).w
		rts
	endif
; ===========================================================================

Pri_Explosion:	; Routine 6, 8, $A
		moveq	#7,d0
		and.b	(v_vbla_byte).w,d0
		bne.s	.noexplosion
		jsr	(actwkchk).l
		bne.s	.noexplosion
		_move.b	#yarare2_act,actno(a1) ; load explosion object
		move.w	xposi(a0),xposi(a1)
		move.w	yposi(a0),yposi(a1)
		jsr	(random).l
		moveq	#0,d1
		move.b	d0,d1
		lsr.b	#2,d1
		subi.w	#$20,d1
		add.w	d1,xposi(a1)
		lsr.w	#8,d0
		lsr.b	#3,d0
		add.w	d0,yposi(a1)

.noexplosion:
		subq.w	#1,pattim(a0)
		beq.s	.makeanimal
		rts
; ===========================================================================

.makeanimal:
		move.b	#2,(bossflag).w
		move.b	#$C,r_no0(a0)	; replace explosions with animals
		move.b	#6,patno(a0)
		move.w	#150,pattim(a0)
		addi.w	#$20,yposi(a0)
		moveq	#7,d6
		move.w	#$9A,d5
		moveq	#-$1C,d4

.loop:
		jsr	(actwkchk).l
		bne.s	.fail
		_move.b	#usagi_act,actno(a1) ; load animal object
		move.w	xposi(a0),xposi(a1)
		move.w	yposi(a0),yposi(a1)
		add.w	d4,xposi(a1)
		addq.w	#7,d4
		move.w	d5,objoff_36(a1)
		subq.w	#8,d5
		dbf	d6,.loop	; repeat 7 more times

.fail:
		rts
; ===========================================================================

Pri_Animals:	; Routine $C
		moveq	#7,d0
		and.b	(v_vbla_byte).w,d0
		bne.s	.noanimal
		jsr	(actwkchk).l
		bne.s	.noanimal
		_move.b	#usagi_act,actno(a1) ; load animal object
		move.w	xposi(a0),xposi(a1)
		move.w	yposi(a0),yposi(a1)
		jsr	(random).l
		andi.w	#$1F,d0
		subq.w	#6,d0
		tst.w	d1
		bpl.s	.ispositive
		neg.w	d0

.ispositive:
		add.w	d0,xposi(a1)
		move.w	#$C,objoff_36(a1)

.noanimal:
		subq.w	#1,pattim(a0)
		bne.s	.wait
		addq.b	#2,r_no0(a0)
		move.w	#180,pattim(a0)

.wait:
		rts
; ===========================================================================

Pri_EndAct:	; Routine $E
	if FixBugs
		moveq	#(v_lvlobjend-v_lvlobjspace)/actwide-1,d0
	else
		moveq	#(playerwk_end-(playerwk+actwide*1))/actwide/2-1,d0	; Nonsensical length, it only covers the first half of object RAM.
	endif
		moveq	#usagi_act,d1
		moveq	#actwide,d2
	if FixBugs
		lea	(v_lvlobjspace).w,a1
	else
		lea	(playerwk+actwide*1).w,a1 ; Nonsensical starting point, since dynamic object allocations begin at v_lvlobjspace.
	endif

.findanimal:
		cmp.b	actno(a1),d1		; is object $28 (animal) loaded?
		beq.s	.found		; if yes, branch
		adda.w	d2,a1		; next object RAM
		dbf	d0,.findanimal	; repeat $3E times

		jsr	(goleset).l
		jmp	(frameout).l

.found:
		rts

; ---- end _incObj/3E Prison Capsule.asm
		include	"_anim/Prison Capsule.asm"
masinpat:	include	"_maps/Prison Capsule.asm"	; disasm: Map_Pri
