; ===========================================================================
; BALL.ASM
; Original file date 1991-04-24, ROM range 008826-00888D (REV01)
; Layout per The Sonic Code Book, Appendix A (Module Map).
; ===========================================================================

; ---- begin _incObj/19.asm
; ---------------------------------------------------------------------------
; Object 19 - blank
; ---------------------------------------------------------------------------

	if CB_RollingBall=0
ball:	; disasm: Obj19
		rts
	else
; ---------------------------------------------------------------------------
; Code Book restoration: the GHZ rolling boulder (BALL.ASM version C,
; comment @ block :18-219), using the shipped ballpat mappings and tamacg art.
; Code from the prototype ROM, which runs this version:
;	ballwait	solid (atariridesub); starts rolling when pushed (cd_push)
;			or once Sonic is to its right, at mspeed $80
;	ballmove	slope acceleration muls #$38 x sin(direc), then Sonic's own
;			fcol (Sonic_AnglePos); a wall at x = $20 kicks it back right
;	balljump	in the air: jumpcolchk (Sonic_Floor) and gravity $28
; Its hurt collision is commented out in the original (*	move.b	#$81,colino(a0)).
; ---------------------------------------------------------------------------
ball:	; disasm: Obj19
		moveq	#0,d0
		move.b	r_no0(a0),d0
		move.w	ball_move_tbl(pc,d0.w),d1
		jmp	ball_move_tbl(pc,d1.w)
; ===========================================================================
ball_move_tbl:	dc.w ballinit-ball_move_tbl, ballmove-ball_move_tbl
		dc.w balljump-ball_move_tbl, balldie-ball_move_tbl
		dc.w ballwait-ball_move_tbl
; ===========================================================================

ballinit:
		move.b	#$18,sprvs(a0)
		move.b	#$C,sprhs(a0)
		jsr	(speedset).l
		jsr	(emycol_d).l
		tst.w	d1
		bpl.w	ballchkdel
		add.w	d1,yposi(a0)
		clr.w	yspeed(a0)
		move.b	#8,r_no0(a0)	; ballwait
		move.l	#ballpat,patbase(a0)
		move.w	#make_art_tile(ArtTile_GHZ_Giant_Ball,2,0),sproffset(a0)
		move.b	#4,actflg(a0)
		move.b	#3,sprpri(a0)
		move.b	#$18,sprhsize(a0)
		move.b	#1,pattimm(a0)
		bsr.w	ballpatchg

.end:
		rts
; ===========================================================================

ballwait:
		move.w	#$23,d1
		move.w	#$18,d2
		move.w	#$18,d3
		move.w	xposi(a0),d4
		jsr	(atariridesub).l
		btst	#cd_push,cddat(a0)	; being pushed?
		bne.s	.go
		move.w	(v_player+xposi).w,d0
		sub.w	xposi(a0),d0
		bcs.s	.stay		; Sonic is still to its left

.go:
		move.b	#2,r_no0(a0)	; ballmove
		move.w	#$80,mspeed(a0)

.stay:
		bsr.w	ballpatchg
		jsr	(actionsub).l
		bra.w	ballchkdel
; ===========================================================================

ballmove:
		btst	#cd_jump,cddat(a0)
		bne.w	balljump
		bsr.w	ballpatchg
		bsr.w	ballspeedsub
		move.w	xposi(a0),-(sp)	; rider needs the pre-move X
		jsr	(speedset2).l
		move.w	#$23,d1
		move.w	#$18,d2
		move.w	#$18,d3
		move.w	(sp)+,d4
		jsr	(atariridesub).l
		; Bit 3 on an object means it carries Sonic. On Sonic it means
		; skip floor tracking because a platform is carrying him.
		bclr	#cd_rideon,cddat(a0)
		jsr	(fcol).l	; Sonic_AnglePos: follow the terrain
		tst.b	obSolid(a0)
		beq.s	.wall
		bset	#cd_rideon,cddat(a0)
.wall:
		cmpi.w	#$20,xposi(a0)	; left wall of the level?
		bhs.s	.notwall
		move.w	#$20,xposi(a0)
		move.w	#$400,mspeed(a0) ; kick it back right

.notwall:
		btst	#cd_jump,cddat(a0)
		beq.s	.show
		move.w	#-$400,yspeed(a0)

.show:
		jsr	(actionsub).l
		bra.w	ballchkdel
; ===========================================================================

balljump:
		bsr.w	ballpatchg
		move.w	xposi(a0),-(sp)	; rider needs the pre-move X
		jsr	(speedset2).l
		move.w	#$23,d1
		move.w	#$18,d2
		move.w	#$18,d3
		move.w	(sp)+,d4
		jsr	(atariridesub).l
		jsr	(jumpcolchk).l	; Sonic_Floor
		btst	#cd_jump,cddat(a0)
		beq.s	.landed
		addi.w	#$28,yspeed(a0)	; gravity
		bra.s	.show

.landed:
		nop			; "?jump2: ... nop" (BALL.ASM:138-140)

.show:
		jsr	(actionsub).l
		bra.w	ballchkdel
; ===========================================================================

; frame 0 is "Q0" + "TERI" (the shine), frames 1-3 roll; the roll speed
; follows mspeed
ballpatchg:
		tst.b	patno(a0)
		beq.s	.roll
		clr.b	patno(a0)	; show the shine every other frame
		rts
; ===========================================================================

.roll:
		move.b	mspeed(a0),d0
		beq.s	.set
		bmi.s	.left
		subq.b	#1,pattim(a0)
		bpl.s	.set
		neg.b	d0
		addq.b	#8,d0
		bcs.s	.r1
		moveq	#0,d0
.r1:
		move.b	d0,pattim(a0)
		move.b	pattimm(a0),d0
		addq.b	#1,d0
		cmpi.b	#4,d0
		bne.s	.r2
		moveq	#1,d0
.r2:
		move.b	d0,pattimm(a0)

.set:
		move.b	pattimm(a0),patno(a0)
		rts
; ===========================================================================

.left:
		subq.b	#1,pattim(a0)
		bpl.s	.set
		addq.b	#8,d0
		bcs.s	.l1
		moveq	#0,d0
.l1:
		move.b	d0,pattim(a0)
		move.b	pattimm(a0),d0
		subq.b	#1,d0
		bne.s	.l2
		moveq	#3,d0
.l2:
		move.b	d0,pattimm(a0)
		bra.s	.set
; ===========================================================================

ballchkdel:
		out_of_range.w	balldie
		move.w	(scralim_down).w,d0
		addi.w	#$140,d0
		cmp.w	yposi(a0),d0
		blt.s	balldie
		rts
; ===========================================================================

balldie:
		jmp	(frameout).l
; ===========================================================================

; slope acceleration: mspeed += sin(direc) * $38 (older value $2A), then
; split mspeed into xspeed/yspeed along the slope
ballspeedsub:
		move.b	direc(a0),d0
		jsr	(sinset).l
		move.w	d0,d2
		muls.w	#$38,d2		; *#$002a,d2
		asr.l	#8,d2
		add.w	d2,mspeed(a0)
		muls.w	mspeed(a0),d1
		asr.l	#8,d1
		move.w	d1,xspeed(a0)
		muls.w	mspeed(a0),d0
		asr.l	#8,d0
		move.w	d0,yspeed(a0)
		rts
	endif

; ---- end _incObj/19.asm
	if CB_RollingBall=0
ballpat:	include	"_maps/GHZ Ball.asm"	; disasm: Map_GBall
	endif
