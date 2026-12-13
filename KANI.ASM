; ===========================================================================
; KANI.ASM
; Original file date 1991-02-21, ROM range 009B6E-009E5B (REV01)
; Layout per The Sonic Code Book, Appendix A (Module Map).
; ===========================================================================


; ---- begin _incObj/1F Crabmeat.asm
; ---------------------------------------------------------------------------
; Object 1F - Crabmeat enemy (GHZ, SYZ)
; ---------------------------------------------------------------------------

kani:	; disasm: Crabmeat
		moveq	#0,d0
		move.b	r_no0(a0),d0
		move.w	Crab_Index(pc,d0.w),d1
		jmp	Crab_Index(pc,d1.w)
; ===========================================================================
Crab_Index:
ptr_Crab_Main:		dc.w Crab_Main-Crab_Index
ptr_Crab_Action:	dc.w Crab_Action-Crab_Index
ptr_Crab_Delete:	dc.w Crab_Delete-Crab_Index
ptr_Crab_BallMain:	dc.w Crab_BallMain-Crab_Index
ptr_Crab_BallMove:	dc.w Crab_BallMove-Crab_Index

id_Crab_Main = ptr_Crab_Main-Crab_Index	; 0
id_Crab_Action = ptr_Crab_Action-Crab_Index	; 2
id_Crab_Delete = ptr_Crab_Delete-Crab_Index	; 4
id_Crab_BallMain = ptr_Crab_BallMain-Crab_Index	; 6
id_Crab_BallMove = ptr_Crab_BallMove-Crab_Index	; 8

crab_timedelay = objoff_30
crab_mode = objoff_32
; ===========================================================================

Crab_Main:	; Routine 0
		move.b	#$10,sprvs(a0)
		move.b	#8,sprhs(a0)
		move.l	#kanipat,patbase(a0)
		move.w	#make_art_tile(ArtTile_Crabmeat,0,0),sproffset(a0)
		move.b	#4,actflg(a0)
		move.b	#3,sprpri(a0)
		move.b	#6,colino(a0)
		move.b	#$15,sprhsize(a0)
		bsr.w	ObjectFall
		jsr	(emycol_d).l	; find floor
		tst.w	d1
		bpl.s	.floornotfound
		add.w	d1,yposi(a0)
		move.b	d3,direc(a0)
		move.w	#0,yspeed(a0)
		addq.b	#2,r_no0(a0)

.floornotfound:
		rts
; ===========================================================================

Crab_Action:	; Routine 2
		moveq	#0,d0
		move.b	r_no1(a0),d0
		move.w	.index(pc,d0.w),d1
		jsr	.index(pc,d1.w)
		lea	(Ani_Crab).l,a1
		bsr.w	patchg
		bra.w	frameoutchk
; ===========================================================================
.index:		dc.w .waittofire-.index
		dc.w .walkonfloor-.index
; ===========================================================================

.waittofire:
		subq.w	#1,crab_timedelay(a0) ; subtract 1 from time delay
		bpl.s	.dontmove
		tst.b	actflg(a0)
		bpl.s	.movecrab
		bchg	#1,crab_mode(a0)
		bne.s	.fire

.movecrab:
		addq.b	#2,r_no1(a0)
		move.w	#127,crab_timedelay(a0) ; set time delay to approx 2 seconds
		move.w	#$80,xspeed(a0)	; move Crabmeat to the right
		bsr.w	Crab_SetAni
		addq.b	#3,d0
		move.b	d0,mstno(a0)
		bchg	#0,cddat(a0)
		bne.s	.noflip
		neg.w	xspeed(a0)	; change direction

.dontmove:
.noflip:
		rts
; ===========================================================================

.fire:
		move.w	#59,crab_timedelay(a0)
		move.b	#6,mstno(a0)	; use firing animation
		bsr.w	actwkchk
		bne.s	.failleft
		_move.b	#kani_act,actno(a1) ; load left fireball
		move.b	#id_Crab_BallMain,r_no0(a1)
		move.w	xposi(a0),xposi(a1)
		subi.w	#$10,xposi(a1)
		move.w	yposi(a0),yposi(a1)
		move.w	#-$100,xspeed(a1)

.failleft:
		bsr.w	actwkchk
		bne.s	.failright
		_move.b	#kani_act,actno(a1) ; load right fireball
		move.b	#id_Crab_BallMain,r_no0(a1)
		move.w	xposi(a0),xposi(a1)
		addi.w	#$10,xposi(a1)
		move.w	yposi(a0),yposi(a1)
		move.w	#$100,xspeed(a1)

.failright:
		rts
; ===========================================================================

.walkonfloor:
		subq.w	#1,crab_timedelay(a0)
		bmi.s	loc_966E
		bsr.w	speedset2
		bchg	#0,crab_mode(a0)
		bne.s	loc_9654
		move.w	xposi(a0),d3
		addi.w	#$10,d3
		btst	#0,cddat(a0)
		beq.s	loc_9640
		subi.w	#$20,d3

loc_9640:
		jsr	(emycol_d2).l
		cmpi.w	#-8,d1
		blt.s	loc_966E
		cmpi.w	#$C,d1
		bge.s	loc_966E
		rts
; ===========================================================================

loc_9654:
		jsr	(emycol_d).l
		add.w	d1,yposi(a0)
		move.b	d3,direc(a0)
		bsr.w	Crab_SetAni
		addq.b	#3,d0
		move.b	d0,mstno(a0)
		rts
; ===========================================================================

loc_966E:
		subq.b	#2,r_no1(a0)
		move.w	#59,crab_timedelay(a0)
		move.w	#0,xspeed(a0)
		bsr.w	Crab_SetAni
		move.b	d0,mstno(a0)
		rts
; ---------------------------------------------------------------------------
; Subroutine to set the correct animation for a Crabmeat
; ---------------------------------------------------------------------------

; ||||||||||||||| S U B R O U T I N E |||||||||||||||||||||||||||||||||||||||


Crab_SetAni:
		moveq	#0,d0
		move.b	direc(a0),d3
		bmi.s	loc_96A4
		cmpi.b	#6,d3
		blo.s	locret_96A2
		moveq	#1,d0
		btst	#0,cddat(a0)
		bne.s	locret_96A2
		moveq	#2,d0

locret_96A2:
		rts
; ===========================================================================

loc_96A4:
		cmpi.b	#-6,d3
		bhi.s	locret_96B6
		moveq	#2,d0
		btst	#0,cddat(a0)
		bne.s	locret_96B6
		moveq	#1,d0

locret_96B6:
		rts
; End of function Crab_SetAni

; ===========================================================================

Crab_Delete:	; Routine 4
		bsr.w	frameout
		rts
; ===========================================================================
; ---------------------------------------------------------------------------
; Sub-object - missile that the Crabmeat throws
; ---------------------------------------------------------------------------

Crab_BallMain:	; Routine 6
		addq.b	#2,r_no0(a0)
		move.l	#kanipat,patbase(a0)
		move.w	#make_art_tile(ArtTile_Crabmeat,0,0),sproffset(a0)
		move.b	#4,actflg(a0)
		move.b	#3,sprpri(a0)
		move.b	#$87,colino(a0)
		move.b	#8,sprhsize(a0)
		move.w	#-$400,yspeed(a0)
		move.b	#7,mstno(a0)

Crab_BallMove:	; Routine 8
		lea	(Ani_Crab).l,a1
		bsr.w	patchg
		bsr.w	ObjectFall
	if FixBugs=0
		; Another bug where an object is queued for display and then
		; deleted, causing a null-pointer dereference.
		bsr.w	actionsub
	endif
		move.w	(scralim_down).w,d0
		addi.w	#$E0,d0
		cmp.w	yposi(a0),d0	; has object moved below the level boundary?
	if FixBugs
		blo.s	Crab_Delete
		bra.w	actionsub
	else
		blo.s	.delete		; if yes, branch
		rts

.delete:
		bra.w	frameout
	endif

; ---- end _incObj/1F Crabmeat.asm
		include	"_anim/Crabmeat.asm"
kanipat:	include	"_maps/Crabmeat.asm"	; disasm: Map_Crab
