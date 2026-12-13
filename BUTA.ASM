; ===========================================================================
; BUTA.ASM
; Original file date 1991-04-27, ROM range 0091CA-00959F (REV01)
; Layout per The Sonic Code Book, Appendix A (Module Map).
; ===========================================================================

; End of function Obj44_SolidWall2

; ===========================================================================

	if CB_HogBurst
; BUTA:126,156 and DEVTBL:505-507. Decode the existing art once before
; the normal level loader reuses workram. This does not grow the PLC queue.
CBBurst_Load:
		lea	(bakuhacg).l,a0
		lea	(workram).l,a4
		jsr	(bitdevr).l
		lea	(workram).l,a0
		lea	(vdp_data_port).l,a1
		locVRAM	ArtTile_BurstAB*tile_size
		move.w	#18*tile_size/4-1,d0
		bsr.s	.copy
		locVRAM	ArtTile_BurstC*tile_size
		moveq	#9*tile_size/4-1,d0
		bsr.s	.copy
		locVRAM	ArtTile_BurstDL*tile_size
		moveq	#6*tile_size/4-1,d0
		bsr.s	.copy
		locVRAM	ArtTile_BurstDR*tile_size
		moveq	#3*tile_size/4-1,d0
.copy:
		move.l	(a0)+,(a1)
		dbf	d0,.copy
		rts
	endif

; ---- begin _incObj/1E Ball Hog.asm
; ---------------------------------------------------------------------------
; Object 1E - Ball Hog enemy (SBZ)
; ---------------------------------------------------------------------------

buta:	; disasm: BallHog
		moveq	#0,d0
		move.b	r_no0(a0),d0
		move.w	Hog_Index(pc,d0.w),d1
		jmp	Hog_Index(pc,d1.w)
; ===========================================================================
Hog_Index:	dc.w Hog_Main-Hog_Index
		dc.w Hog_Action-Hog_Index

hog_launchflag = objoff_32		; 0 to launch a cannonball
	if CB_WalkingHog
buta_time = objoff_30
	endif
; ===========================================================================

Hog_Main:	; Routine 0
		move.b	#$13,sprvs(a0)
		move.b	#8,sprhs(a0)
		move.l	#butapat,patbase(a0)
		move.w	#make_art_tile(ArtTile_Ball_Hog,1,0),sproffset(a0)
		move.b	#4,actflg(a0)
		move.b	#4,sprpri(a0)
		move.b	#5,colino(a0)
	if CB_HogCycle
		move.w	#16*4*4-1,buta_time(a0)
	endif
		move.b	#$C,sprhsize(a0)
		bsr.w	ObjectFall
		jsr	(emycol_d).l	; find floor
		tst.w	d1
		bpl.s	.floornotfound
		add.w	d1,yposi(a0)
		move.w	#0,yspeed(a0)
		addq.b	#2,r_no0(a0)

.floornotfound:
		rts
; ===========================================================================

Hog_Action:	; Routine 2
	if CB_HogCycle
		tst.b	objoff_33(a0)
		bne.s	.walk
		subq.w	#1,buta_time(a0)
		bpl.s	.attack
		move.b	#1,objoff_33(a0)
		move.w	#16*4*4-1,buta_time(a0)
		bchg	#0,cddat(a0)
.walk:
		jmp	(buta_walk).l
.attack:
	else
	if CB_WalkingHog
		tst.b	buta_time(a0)
		beq.s	.attack
		jmp	(buta_walk).l
.attack:
	endif
	endif
		lea	(Ani_Hog).l,a1
		bsr.w	patchg
	if CB_HogCycle
		cmpi.b	#2,patno(a0)
		bne.s	.remember
		tst.b	hog_launchflag(a0)
		beq.s	.makeball
	else
		cmpi.b	#1,patno(a0)	; is final frame (01) displayed?
		bne.s	.setlaunchflag	; if not, branch
		tst.b	hog_launchflag(a0)	; is it set to launch cannonball?
		beq.s	.makeball	; if yes, branch
		bra.s	.remember
; ===========================================================================

.setlaunchflag:
		clr.b	hog_launchflag(a0)	; set to launch cannonball
	endif

.remember:
		bra.w	frameoutchk
; ===========================================================================

.makeball:
		move.b	#1,hog_launchflag(a0)
	if CB_WalkingHog&(CB_HogCycle=0)
		move.b	#64,buta_time(a0)	; pace 16 pixels between throws
	endif
		bsr.w	actwkchk
		bne.s	.fail
		_move.b	#bbomb_act,actno(a1) ; load cannonball object ($20)
		move.w	xposi(a0),xposi(a1)
		move.w	yposi(a0),yposi(a1)
		move.w	#-$100,xspeed(a1) ; cannonball bounces to the left
		move.w	#0,yspeed(a1)
		moveq	#-4,d0
		btst	#0,cddat(a0)	; is Ball Hog facing right?
		beq.s	.noflip		; if not, branch
		neg.w	d0
		neg.w	xspeed(a1)	; cannonball bounces to the right

.noflip:
		add.w	d0,xposi(a1)
		addi.w	#$C,yposi(a1)
		move.b	userflag(a0),userflag(a1) ; copy object type from Ball Hog

.fail:
		bra.s	.remember

; ---- end _incObj/1E Ball Hog.asm
; ---- begin _incObj/20 Cannonball.asm
; ---------------------------------------------------------------------------
; Object 20 - cannonball that Ball Hog throws (SBZ)
; ---------------------------------------------------------------------------

bbomb:	; disasm: Cannonball
		moveq	#0,d0
		move.b	r_no0(a0),d0
		move.w	Cbal_Index(pc,d0.w),d1
		jmp	Cbal_Index(pc,d1.w)
; ===========================================================================
Cbal_Index:	dc.w Cbal_Main-Cbal_Index
		dc.w Cbal_Bounce-Cbal_Index

cbal_time = objoff_30		; time until the cannonball explodes (2 bytes)
; ===========================================================================

Cbal_Main:	; Routine 0
		addq.b	#2,r_no0(a0)
		move.b	#7,sprvs(a0)
		move.l	#butapat,patbase(a0)
		move.w	#make_art_tile(ArtTile_Ball_Hog,1,0),sproffset(a0)
		move.b	#4,actflg(a0)
		move.b	#3,sprpri(a0)
		move.b	#$87,colino(a0)
		move.b	#8,sprhsize(a0)
	if CB_OldFuse
		move.w	#60*8,cbal_time(a0)
	else
		moveq	#0,d0
		move.b	userflag(a0),d0 ; move subtype to d0
		mulu.w	#60,d0		; multiply by 60 frames (1 second)
		move.w	d0,cbal_time(a0) ; set explosion time
	endif
		move.b	#4,patno(a0)

Cbal_Bounce:	; Routine 2
		jsr	(ObjectFall).l
		tst.w	yspeed(a0)
		bmi.s	Cbal_ChkExplode
		jsr	(emycol_d).l
		tst.w	d1		; has ball hit the floor?
		bpl.s	Cbal_ChkExplode	; if not, branch

		add.w	d1,yposi(a0)
		move.w	#-$300,yspeed(a0) ; bounce
		tst.b	d3
		beq.s	Cbal_ChkExplode
		bmi.s	loc_8CA4
		tst.w	xspeed(a0)
		bpl.s	Cbal_ChkExplode
		neg.w	xspeed(a0)
		bra.s	Cbal_ChkExplode
; ===========================================================================

loc_8CA4:
		tst.w	xspeed(a0)
		bmi.s	Cbal_ChkExplode
		neg.w	xspeed(a0)

Cbal_ChkExplode:
		subq.w	#1,cbal_time(a0) ; subtract 1 from explosion time
		bpl.s	Cbal_Animate	; if time is > 0, branch

Cbal_Explode:
	if CB_HogBurst
		cmpi.b	#id_SBZ,(stageno).w
		bne.s	.generic
		cmpi.b	#2,(v_act).w
		bhs.s	.generic
		_move.b	#bakuha_act,actno(a0)
		clr.b	r_no0(a0)
		bra.w	bakuha
.generic:
	endif
		_move.b	#bakuha_act,actno(a0)
		_move.b	#yarare2_act,actno(a0)	; change object to an explosion ($3F)
		move.b	#0,r_no0(a0) ; reset routine counter
		bra.w	yarare2	; jump to explosion code
; ===========================================================================

Cbal_Animate:
		subq.b	#1,pattim(a0) ; subtract 1 from frame duration
		bpl.s	Cbal_Display
		move.b	#5,pattim(a0) ; set frame duration to 5 frames
		bchg	#0,patno(a0)	; change frame

Cbal_Display:
	if FixBugs=0
		; Moved to prevent a display-and-delete bug.
		bsr.w	actionsub
	endif
		move.w	(scralim_down).w,d0
		addi.w	#$E0,d0
		cmp.w	yposi(a0),d0	; has object fallen off the level?
		blo.w	frameout	; if yes, branch
	if FixBugs
		bra.w	actionsub
	else
		rts
	endif

; ---- end _incObj/20 Cannonball.asm
; ---- begin _incObj/24, 27 & 3F Explosions.asm
; ---------------------------------------------------------------------------
; Object 24 - buzz bomber missile vanishing (unused?)
; ---------------------------------------------------------------------------

bakuha:	; disasm: MissileDissolve
		moveq	#0,d0
		move.b	r_no0(a0),d0
		move.w	MDis_Index(pc,d0.w),d1
		jmp	MDis_Index(pc,d1.w)
; ===========================================================================
MDis_Index:	dc.w MDis_Main-MDis_Index
		dc.w MDis_Animate-MDis_Index
; ===========================================================================

MDis_Main:	; Routine 0
		addq.b	#2,r_no0(a0)
		move.l	#Map_MisDissolve,patbase(a0)
	if CB_HogBurst
		clr.w	sproffset(a0)	; absolute tile IDs in the mapping
	else
		move.w	#make_art_tile(ArtTile_Missile_Disolve,0,0),sproffset(a0)
	endif
		move.b	#4,actflg(a0)
		move.b	#1,sprpri(a0)
		move.b	#0,colino(a0)
		move.b	#$C,sprhsize(a0)
		move.b	#9,pattim(a0)
		move.b	#0,patno(a0)
		move.w	#sfx_A5,d0
		jsr	(soundset).l		 ; play sound

MDis_Animate:	; Routine 2
		subq.b	#1,pattim(a0) ; subtract 1 from frame duration
		bpl.s	.display
		move.b	#9,pattim(a0) ; set frame duration to 9 frames
		addq.b	#1,patno(a0)	; next frame
		cmpi.b	#4,patno(a0)	; has animation completed?
		beq.w	frameout	; if yes, branch

.display:
		bra.w	actionsub
; ===========================================================================

; ---------------------------------------------------------------------------
; Object 27 - explosion from a destroyed enemy or monitor
; ---------------------------------------------------------------------------

yarare:	; disasm: ExplosionItem
		moveq	#0,d0
		move.b	r_no0(a0),d0
		move.w	ExItem_Index(pc,d0.w),d1
		jmp	ExItem_Index(pc,d1.w)
; ===========================================================================
ExItem_Index:	dc.w ExItem_Animal-ExItem_Index
		dc.w ExItem_Main-ExItem_Index
		dc.w ExItem_Animate-ExItem_Index
; ===========================================================================

ExItem_Animal:	; Routine 0
		addq.b	#2,r_no0(a0)
		bsr.w	actwkchk
		bne.s	ExItem_Main
		_move.b	#usagi_act,actno(a1) ; load animal object
		move.w	xposi(a0),xposi(a1)
		move.w	yposi(a0),yposi(a1)
		move.w	objoff_3E(a0),objoff_3E(a1)

ExItem_Main:	; Routine 2
		addq.b	#2,r_no0(a0)
		move.l	#Map_ExplodeItem,patbase(a0)
		move.w	#make_art_tile(ArtTile_Explosion,0,0),sproffset(a0)
		move.b	#4,actflg(a0)
		move.b	#1,sprpri(a0)
		move.b	#0,colino(a0)
		move.b	#$C,sprhsize(a0)
		move.b	#7,pattim(a0) ; set frame duration to 7 frames
		move.b	#0,patno(a0)
		move.w	#sfx_BreakItem,d0
		jsr	(soundset).l	; play breaking enemy sound

ExItem_Animate:	; Routine 4 (2 for ExplosionBomb)
		subq.b	#1,pattim(a0) ; subtract 1 from frame duration
		bpl.s	.display
		move.b	#7,pattim(a0) ; set frame duration to 7 frames
		addq.b	#1,patno(a0)	; next frame
		cmpi.b	#5,patno(a0)	; is the final frame (05) displayed?
		beq.w	frameout	; if yes, branch

.display:
		bra.w	actionsub
; ===========================================================================
; ---------------------------------------------------------------------------
; Object 3F - explosion from a destroyed boss, bomb or cannonball
; ---------------------------------------------------------------------------

yarare2:	; disasm: ExplosionBomb
		moveq	#0,d0
		move.b	r_no0(a0),d0
		move.w	ExBom_Index(pc,d0.w),d1
		jmp	ExBom_Index(pc,d1.w)
; ===========================================================================
ExBom_Index:	dc.w ExBom_Main-ExBom_Index
		dc.w ExItem_Animate-ExBom_Index
; ===========================================================================

ExBom_Main:	; Routine 0
		addq.b	#2,r_no0(a0)
		move.l	#Map_ExplodeBomb,patbase(a0)
		move.w	#make_art_tile(ArtTile_Explosion,0,0),sproffset(a0)
		move.b	#4,actflg(a0)
		move.b	#1,sprpri(a0)
		move.b	#0,colino(a0)
		move.b	#$C,sprhsize(a0)
		move.b	#7,pattim(a0)
		move.b	#0,patno(a0)
		move.w	#sfx_Bomb,d0
		jmp	(soundset).l	; play exploding bomb sound

; ---- end _incObj/24, 27 & 3F Explosions.asm
		include	"_anim/Ball Hog.asm"
butapat:	include	"_maps/Ball Hog.asm"	; disasm: Map_Hog
Map_MisDissolve:include	"_maps/Buzz Bomber Missile Dissolve.asm"
		include	"_maps/Explosions.asm"
