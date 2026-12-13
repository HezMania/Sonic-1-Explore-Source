; ===========================================================================
; BRKABE.ASM
; Original file date 1991-02-21, ROM range 00D7AA-00D9C5 (REV01)
; Layout per The Sonic Code Book, Appendix A (Module Map).
; ===========================================================================

; ---- begin _incObj/3C Smashable Wall.asm
; ---------------------------------------------------------------------------
; Object 3C - smashable wall (GHZ, SLZ)
; ---------------------------------------------------------------------------

brkabe:	; disasm: SmashWall
		moveq	#0,d0
		move.b	r_no0(a0),d0
		move.w	Smash_Index(pc,d0.w),d1
		jsr	Smash_Index(pc,d1.w)
		bra.w	frameoutchk
; ===========================================================================
Smash_Index:	dc.w Smash_Main-Smash_Index
		dc.w Smash_Solid-Smash_Index
		dc.w Smash_FragMove-Smash_Index

smash_speed = objoff_30		; Sonic's horizontal speed
; ===========================================================================

Smash_Main:	; Routine 0
		addq.b	#2,r_no0(a0)
		move.l	#brkabepat,patbase(a0)
		move.w	#make_art_tile(ArtTile_GHZ_SLZ_Smashable_Wall,2,0),sproffset(a0)
		move.b	#4,actflg(a0)
		move.b	#$10,sprhsize(a0)
		move.b	#4,sprpri(a0)
		move.b	userflag(a0),patno(a0)

Smash_Solid:	; Routine 2
		move.w	(v_player+xspeed).w,smash_speed(a0) ; load Sonic's horizontal speed
		move.w	#$1B,d1
		move.w	#$20,d2
		move.w	#$20,d3
		move.w	xposi(a0),d4
		bsr.w	atariridesub
		btst	#5,cddat(a0)	; is Sonic pushing against the wall?
		bne.s	.chkroll	; if yes, branch

.donothing:
		rts
; ===========================================================================

.chkroll:
		cmpi.b	#id_Roll,mstno(a1) ; is Sonic rolling?
		bne.s	.donothing	; if not, branch
		move.w	smash_speed(a0),d0
		bpl.s	.chkspeed
		neg.w	d0

.chkspeed:
	if CB_WallSpeed
		cmpi.w	#$520,d0
	else
		cmpi.w	#$480,d0	; is Sonic's speed $480 or higher?
	endif
		blo.s	.donothing	; if not, branch
		move.w	smash_speed(a0),xspeed(a1)
		addq.w	#4,xposi(a1)
		lea	(Smash_FragSpd1).l,a4 ; use fragments that move right
		move.w	xposi(a0),d0
		cmp.w	xposi(a1),d0	; is Sonic to the right of the block?
		blo.s	.smash		; if yes, branch
		subq.w	#8,xposi(a1)
		lea	(Smash_FragSpd2).l,a4 ; use fragments that move left

.smash:
		move.w	xspeed(a1),mspeed(a1)
		bclr	#5,cddat(a0)
		bclr	#5,cddat(a1)
		moveq	#7,d1		; load 8 fragments
		move.w	#$70,d2
		bsr.s	breakgosub

Smash_FragMove:	; Routine 4
		bsr.w	speedset2
		addi.w	#$70,yspeed(a0)	; make fragment fall faster
		bsr.w	actionsub
		tst.b	actflg(a0)
		bpl.w	frameout
		rts

; ---- end _incObj/3C Smashable Wall.asm

; ---- begin _incObj/sub SmashObject.asm
; ---------------------------------------------------------------------------
; Subroutine to smash a block (GHZ walls and MZ blocks)
; ---------------------------------------------------------------------------

; ||||||||||||||| S U B R O U T I N E |||||||||||||||||||||||||||||||||||||||


breakgosub:	; disasm: SmashObject
		moveq	#0,d0
		move.b	patno(a0),d0
		add.w	d0,d0
		movea.l	patbase(a0),a3
		adda.w	(a3,d0.w),a3
		addq.w	#1,a3
		bset	#5,actflg(a0)
		_move.b	actno(a0),d4
		move.b	actflg(a0),d5
		movea.l	a0,a1
		bra.s	.loadfrag
; ===========================================================================

.loop:
		bsr.w	actwkchk
		bne.s	.playsnd
		addq.w	#5,a3

.loadfrag:
		move.b	#4,r_no0(a1)
		_move.b	d4,actno(a1)
		move.l	a3,patbase(a1)
		move.b	d5,actflg(a1)
		move.w	xposi(a0),xposi(a1)
		move.w	yposi(a0),yposi(a1)
		move.w	sproffset(a0),sproffset(a1)
		move.b	sprpri(a0),sprpri(a1)
		move.b	sprhsize(a0),sprhsize(a1)
		move.w	(a4)+,xspeed(a1)
		move.w	(a4)+,yspeed(a1)
		cmpa.l	a0,a1
		bhs.s	.loc_D268
		move.l	a0,-(sp)
		movea.l	a1,a0
		bsr.w	speedset2
		add.w	d2,yspeed(a0)
		movea.l	(sp)+,a0
		bsr.w	actionsub2

.loc_D268:
		dbf	d1,.loop

.playsnd:
		move.w	#sfx_WallSmash,d0
		jmp	(soundset).l ; play smashing sound

; End of function SmashObject

; ---- end _incObj/sub SmashObject.asm

; ===========================================================================
; Smashed block fragment speeds
;
Smash_FragSpd1:	dc.w $400, -$500	; x-move speed, y-move speed
		dc.w $600, -$100
		dc.w $600, $100
		dc.w $400, $500
		dc.w $600, -$600
		dc.w $800, -$200
		dc.w $800, $200
		dc.w $600, $600

Smash_FragSpd2:	dc.w -$600, -$600
		dc.w -$800, -$200
		dc.w -$800, $200
		dc.w -$600, $600
		dc.w -$400, -$500
		dc.w -$600, -$100
		dc.w -$600, $100
		dc.w -$400, $500

brkabepat:	include	"_maps/Smashable Walls.asm"	; disasm: Map_Smash
