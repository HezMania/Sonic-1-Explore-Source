; ===========================================================================
; FIRE.ASM
; Original file date 1991-04-13, ROM range 00E924-00EE5D (REV01)
; Layout per The Sonic Code Book, Appendix A (Module Map).
; ===========================================================================
; ---------------------------------------------------------------------------
; Translated developer comments from the original FIRE.ASM
; (The Sonic Code Book, Appendices N/O). Line numbers are the original file's.
; Comments tied to a known label are placed inline above that label instead.
; ---------------------------------------------------------------------------
; [FIRE.ASM:28] 火の玉が発生する時間。1～6
;     "Time until a fireball spawns. 1–6"
;     (annotates: mfiretbl: dc.b 1*30 … 6*30 (1–6 = multiples of 30 frames))
; [FIRE.ASM:31, 74] アクションを進める。
;     "Advance the action."
;     (annotates: addq.b #word,r_no0(a0))
; [FIRE.ASM:32-33] userflagの上位４ビットで / ;発生する間隔を設定する。
;     "Use the upper 4 bits of userflag to set the spawn interval."
;     (annotates: move.b userflag…; lsr.w #4)
; [FIRE.ASM:37] 高さデータを消去。
;     "Erase the height data."
;     (annotates: andi.b #$0f,userflag(a0). The cleared upper nibble was just called the interval, so the comment is inconsistent.)
; [FIRE.ASM:38] レギュラーの処理。
;     "Regular processing."
;     (annotates: mfiremove)
; [FIRE.ASM:39] 発生タイミングをみる。
;     "Check the spawn timing."
;     (annotates: subq.b #1,pattim(a0))
; [FIRE.ASM:42] スクロール中に存在するか？
;     "Is it within the scrolled-in (on-screen) area?"
;     (annotates: bsr scronchk)
; [FIRE.ASM:44] ワークが空いているか？
;     "Is a work slot free?"
;     (annotates: bsr actwkchk)
; [FIRE.ASM:46] 実際の火の玉を発生させる。
;     "Spawn the actual fireball."
;     (annotates: move.b #fire_act,actno(a1))
; [FIRE.ASM:49] userflagをコピー(下位4ビット)
;     "Copy userflag (lower 4 bits)."
; [FIRE.ASM:65 / 66 / 67] 初期設定 / ;アクション / ;消滅
;     "Initialisation” / “Action” / “Vanish"
;     (annotates: fire_move_tbl)
; [FIRE.ASM:68] スピードのテーブル。
;     "Speed table."
;     (annotates: firetbl)
; [FIRE.ASM:75] ステータスセット。
;     "Set status."
;     (annotates: sprvs)
; [FIRE.ASM:77] パターンベースアドレス。
;     "Pattern (mappings) base address."
;     (annotates: move.l #firepat,patbase)
; [FIRE.ASM:80-82] ＺＯＮＥ４だけ / ;スプライトのオフセットが / ;違っている。
;     "Only in ZONE4 is the sprite (VRAM) offset different."
;     (annotates: cmpi.b #4-1,stageno → $0480 (SLZ))
; [FIRE.ASM:90-92] ＺＯＮＥ３のボス用。 / ;プライオリティを下げる。 / ;userflag+1 が $ff になっている。
;     "For the ZONE3 boss. Lower the priority. (userflag+1 is set to $ff.)"
;     (annotates: MZ boss fireballs, addq.b #(5-3),sprpri)
; [FIRE.ASM:94-97] スピード / ;userflagから / ;縦方向の速度を / ;セットアップ。
;     "Speed: set up the vertical speed from userflag."
;     (annotates: firetbl(pc,d0.w))
; [FIRE.ASM:98] 横のサイズ。
;     "Horizontal size."
;     (annotates: sprhsize)
; [FIRE.ASM:100] 横に飛ぶ火の玉用。( 6,7 )
;     "For fireballs that fly sideways (types 6, 7)."
; [FIRE.ASM:109] シュボッ。
;     "Fwoosh!"
;     (annotates: SFX $ae (§0 #16))
; [FIRE.ASM:120] フレームアウトのチェック。
;     "Frame-out check."
;     (annotates: firefoutchk)
; [FIRE.ASM:131-132] 0 0～3は、基本的に同じ。 / ;1 初期のスピードが違うだけ。
;     "0–3 are basically the same; only the initial speed differs."
;     (annotates: firekindtbl)
; [FIRE.ASM:142] 下向きの加速度を食らって落ちてくる。
;     "Gets hit by downward acceleration and falls back down."
;     (annotates: fire_ud)
; [FIRE.ASM:147] 消滅に変更。
;     "Change to vanish."
; [FIRE.ASM:156 / 166 / 176 / 187] 一定の速度で上がっていく。 / …落ちていく。 / …左に進む。 / …右に進む。
;     "Rises / falls / moves left / moves right at a constant speed."
;     (annotates: fire_up/down/left/right)
; [FIRE.ASM:200] 消滅。
;     "Vanish."
;     (annotates: firedie)
; [FIRE.ASM:205] 火の玉のパターンチェンジテーブル。マップはyuka.asm。
;     "Fireball animation table. The mappings are in yuka.asm."
;     (annotates: firechg (verified, §0 #17))
; [FIRE.ASM:209 / 211] 縦用 / ;横用
;     "For vertical” / “For horizontal"
;     (annotates: firechg0/firechg2)
; [FIRE.ASM:218, 224] patchgでr_no0を進めている。
;     "patchg advances r_no0 here."
;     (annotates: the -4 (afRoutine) command)



; ---- begin _incObj/13 Lava Ball Maker.asm
; ---------------------------------------------------------------------------
; Object 13 - lava ball maker (MZ, SLZ)
; ---------------------------------------------------------------------------

; [FIRE.ASM:17] マスターファイアー
;     "Master fire"
;     (annotates: header of mfire (the fireball spawner))
mfire:	; disasm: LavaMaker
		moveq	#0,d0
		move.b	r_no0(a0),d0
		move.w	LavaM_Index(pc,d0.w),d1
		jsr	LavaM_Index(pc,d1.w)
	if FixBugs
		; See LavaBall.
		out_of_range.w	frameout
		rts
	else
		bra.w	LBall_ChkDel
	endif
; ===========================================================================
LavaM_Index:	dc.w LavaM_Main-LavaM_Index
		dc.w LavaM_MakeLava-LavaM_Index
; ---------------------------------------------------------------------------
;
; Lava ball production rates
;
LavaM_Rates:	dc.b 30, 60, 90, 120, 150, 180
; ===========================================================================

LavaM_Main:	; Routine 0
		addq.b	#2,r_no0(a0)
		move.b	userflag(a0),d0
		lsr.w	#4,d0
		andi.w	#$F,d0
		move.b	LavaM_Rates(pc,d0.w),pattimm(a0)
		move.b	pattimm(a0),pattim(a0) ; set time delay for lava balls
		andi.b	#$F,userflag(a0)

LavaM_MakeLava:	; Routine 2
		subq.b	#1,pattim(a0) ; subtract 1 from time delay
		bne.s	LavaM_Wait	; if time still remains, branch
		move.b	pattimm(a0),pattim(a0) ; reset time delay
		bsr.w	scronchk
		bne.s	LavaM_Wait
		bsr.w	actwkchk
		bne.s	LavaM_Wait
		_move.b	#fire_act,actno(a1) ; load lava ball object
		move.w	xposi(a0),xposi(a1)
		move.w	yposi(a0),yposi(a1)
		move.b	userflag(a0),userflag(a1)

LavaM_Wait:
		rts

; ---- end _incObj/13 Lava Ball Maker.asm
; ---- begin _incObj/14 Lava Ball.asm
; ---------------------------------------------------------------------------
; Object 14 - lava balls (MZ, SLZ)
; ---------------------------------------------------------------------------

; [FIRE.ASM:55] 火の玉のアクション
;     "Fireball action"
;     (annotates: header of fire)
fire:	; disasm: LavaBall
		moveq	#0,d0
		move.b	r_no0(a0),d0
		move.w	LBall_Index(pc,d0.w),d1
	if FixBugs
		jmp	LBall_Index(pc,d1.w)
	else
		jsr	LBall_Index(pc,d1.w)
		bra.w	actionsub
	endif
; ===========================================================================
LBall_Index:	dc.w LBall_Main-LBall_Index
		dc.w LBall_Action-LBall_Index
		dc.w LBall_Delete-LBall_Index

LBall_Speeds:	dc.w -$400, -$500, -$600, -$700, -$200
		dc.w $200, -$200, $200,	0
; ===========================================================================

LBall_Main:	; Routine 0
		addq.b	#2,r_no0(a0)
		move.b	#8,sprvs(a0)
		move.b	#8,sprhs(a0)
		move.l	#firepat,patbase(a0)
		move.w	#make_art_tile(ArtTile_MZ_Fireball,0,0),sproffset(a0)
		cmpi.b	#id_SLZ,(stageno).w	; check if level is SLZ
		bne.s	.notSLZ
		move.w	#make_art_tile(ArtTile_SLZ_Fireball,0,0),sproffset(a0)	; SLZ specific code

.notSLZ:
		move.b	#4,actflg(a0)
		move.b	#3,sprpri(a0)
		move.b	#$8B,colino(a0)
		move.w	yposi(a0),objoff_30(a0)
		tst.b	objoff_29(a0)
		beq.s	.speed
		addq.b	#2,sprpri(a0)

.speed:
		moveq	#0,d0
		move.b	userflag(a0),d0
		add.w	d0,d0
		move.w	LBall_Speeds(pc,d0.w),yspeed(a0) ; load object speed (vertical)
		move.b	#8,sprhsize(a0)
		cmpi.b	#6,userflag(a0) ; is object type below $6 ?
		blo.s	.sound		; if yes, branch

		move.b	#$10,sprhsize(a0)
		move.b	#2,mstno(a0)	; use horizontal animation
		move.w	yspeed(a0),xspeed(a0) ; set horizontal speed
		move.w	#0,yspeed(a0)	; delete vertical speed

.sound:
		move.w	#sfx_Fireball,d0
		jsr	(soundset).l	; play lava ball sound

LBall_Action:	; Routine 2
		moveq	#0,d0
		move.b	userflag(a0),d0
		add.w	d0,d0
		move.w	LBall_TypeIndex(pc,d0.w),d1
		jsr	LBall_TypeIndex(pc,d1.w)
		bsr.w	speedset2
		lea	(firechg).l,a1
		bsr.w	patchg

LBall_ChkDel:
		out_of_range.w	frameout
	if FixBugs
		bra.w	actionsub
	else
		rts
	endif
; ===========================================================================
LBall_TypeIndex:dc.w LBall_Type00-LBall_TypeIndex, LBall_Type00-LBall_TypeIndex
		dc.w LBall_Type00-LBall_TypeIndex, LBall_Type00-LBall_TypeIndex
		dc.w LBall_Type04-LBall_TypeIndex, LBall_Type05-LBall_TypeIndex
		dc.w LBall_Type06-LBall_TypeIndex, LBall_Type07-LBall_TypeIndex
		dc.w LBall_Type08-LBall_TypeIndex
; ===========================================================================
; lavaball types 00-03 fly up and fall back down

LBall_Type00:
		addi.w	#$18,yspeed(a0)	; increase object's downward speed
		move.w	objoff_30(a0),d0
		cmp.w	yposi(a0),d0	; has object fallen back to its original position?
		bhs.s	loc_E41E	; if not, branch
		addq.b	#2,r_no0(a0)	; goto "LBall_Delete" routine

loc_E41E:
		bclr	#1,cddat(a0)
		tst.w	yspeed(a0)
		bpl.s	locret_E430
		bset	#1,cddat(a0)

locret_E430:
		rts
; ===========================================================================
; lavaball type 04 flies up until it hits the ceiling

LBall_Type04:
		bset	#1,cddat(a0)
		bsr.w	emycol_u
		tst.w	d1
		bpl.s	locret_E452
		move.b	#8,userflag(a0)
		move.b	#1,mstno(a0)
		move.w	#0,yspeed(a0)	; stop the object when it touches the ceiling

locret_E452:
		rts
; ===========================================================================
; lavaball type 05 falls down until it hits the floor

LBall_Type05:
		bclr	#1,cddat(a0)
		bsr.w	emycol_d
		tst.w	d1
		bpl.s	locret_E474
		move.b	#8,userflag(a0)
		move.b	#1,mstno(a0)
		move.w	#0,yspeed(a0)	; stop the object when it touches the floor

locret_E474:
		rts
; ===========================================================================
; lavaball types 06-07 move sideways

LBall_Type06:
		bset	#0,cddat(a0)
		moveq	#-8,d3
		bsr.w	emycol_l
		tst.w	d1
		bpl.s	locret_E498
		move.b	#8,userflag(a0)
		move.b	#3,mstno(a0)
		move.w	#0,xspeed(a0)	; stop object when it touches a wall

locret_E498:
		rts
; ===========================================================================

LBall_Type07:
		bclr	#0,cddat(a0)
		moveq	#8,d3
		bsr.w	emycol_r
		tst.w	d1
		bpl.s	locret_E4BC
		move.b	#8,userflag(a0)
		move.b	#3,mstno(a0)
		move.w	#0,xspeed(a0)	; stop object when it touches a wall

locret_E4BC:
		rts
; ===========================================================================

LBall_Type08:
		rts
; ===========================================================================

LBall_Delete:
		bra.w	frameout

; ---- end _incObj/14 Lava Ball.asm
		include	"_anim/Fireballs.asm"

; ---- begin _incObj/6D Flamethrower.asm
; ---------------------------------------------------------------------------
; Object 6D - flame thrower (SBZ)
; ---------------------------------------------------------------------------

fire6:	; disasm: Flamethrower
		moveq	#0,d0
		move.b	r_no0(a0),d0
		move.w	Flame_Index(pc,d0.w),d1
		jmp	Flame_Index(pc,d1.w)
; ===========================================================================
Flame_Index:	dc.w Flame_Main-Flame_Index
		dc.w Flame_Action-Flame_Index
; ===========================================================================

Flame_Main:	; Routine 0
		addq.b	#2,r_no0(a0)
		move.l	#fire6pat,patbase(a0)
		move.w	#make_art_tile(ArtTile_SBZ_Flamethrower,0,1),sproffset(a0)
		ori.b	#4,actflg(a0)
		move.b	#1,sprpri(a0)
		move.w	yposi(a0),objoff_30(a0)	; store obY (gets overwritten later though)
		move.b	#$C,sprhsize(a0)
		move.b	userflag(a0),d0
		andi.w	#$F0,d0		; read 1st digit of object type
		add.w	d0,d0		; multiply by 2
		move.w	d0,objoff_30(a0)
		move.w	d0,objoff_32(a0)	; set flaming time
		move.b	userflag(a0),d0
		andi.w	#$F,d0		; read 2nd digit of object type
		lsl.w	#5,d0		; multiply by $20
		move.w	d0,objoff_34(a0)	; set pause time
		move.b	#$A,objoff_36(a0)
		btst	#1,cddat(a0)
		beq.s	Flame_Action
		move.b	#2,mstno(a0)
		move.b	#$15,objoff_36(a0)

Flame_Action:	; Routine 2
		subq.w	#1,objoff_30(a0)	; subtract 1 from time
		bpl.s	loc_E57A	; if time remains, branch
		move.w	objoff_34(a0),objoff_30(a0)	; begin pause time
		bchg	#0,mstno(a0)
		beq.s	loc_E57A
		move.w	objoff_32(a0),objoff_30(a0)	; begin flaming time
		move.w	#sfx_Flamethrower,d0
		jsr	(soundset).l ; play flame sound

loc_E57A:
		lea	(Ani_Flame).l,a1
		bsr.w	patchg
		move.b	#0,colino(a0)
		move.b	objoff_36(a0),d0
		cmp.b	patno(a0),d0
		bne.s	Flame_ChkDel
		move.b	#$A3,colino(a0)

Flame_ChkDel:
		out_of_range.w	frameout
		bra.w	actionsub

; ---- end _incObj/6D Flamethrower.asm
		include	"_anim/Flamethrower.asm"
fire6pat:	include	"_maps/Flamethrower.asm"	; disasm: Map_Flame
