; ===========================================================================
; USA.ASM
; Original file date 1991-04-24, ROM range 00FE92-00FEC5 (REV01)
; Layout per The Sonic Code Book, Appendix A (Module Map).
; ===========================================================================

; ---- begin _incObj/4F.asm
; ---------------------------------------------------------------------------
; Object 4F - blank
; ---------------------------------------------------------------------------

	if CB_Splats=0
usa:	; disasm: Obj4F
		rts
	else
; ---------------------------------------------------------------------------
; Code Book restoration: Splats (usa = "rabbit"), object $4F.
; The original keeps this in two comment @ blocks (USA.ASM:16-89, :116-135);
; the code below is the prototype ROM's working version, which matches them:
; wake range $E0 ($300 if the subtype is non-zero), xspeed +/-$100,
; hops at -$400, turns at walls, and falls through blocks >= $2D2 (usadie).
; ---------------------------------------------------------------------------
usa:	; disasm: Obj4F
		moveq	#0,d0
		move.b	r_no0(a0),d0
		move.w	usa_move_tbl(pc,d0.w),d1
		jmp	usa_move_tbl(pc,d1.w)
; ===========================================================================
usa_move_tbl:	dc.w usainit-usa_move_tbl, usawait-usa_move_tbl
		dc.w usamove-usa_move_tbl, usadie-usa_move_tbl
; ===========================================================================

usainit:
		addq.b	#2,r_no0(a0)
		move.l	#usapat,patbase(a0)
		move.w	#make_art_tile(ArtTile_Splats,0,0),sproffset(a0)
		cmpi.b	#id_MZ,(stageno).w
		bne.s	.set
		move.w	#make_art_tile(ArtTile_MZ_Splats,1,0),sproffset(a0)
.set:
		move.b	#4,actflg(a0)
		move.b	#4,sprpri(a0)
		move.b	#$C,sprhsize(a0)
		move.b	#20,sprvs(a0)
		move.b	#2,colino(a0)	; COLI size 2: ";2: toge yoko & usa"
usawait:
		tst.b	userflag(a0)
		beq.s	.near
		move.w	#$300,d2
		bra.s	usawait2
.near:
		move.w	#$E0,d2

usawait2:
		move.w	#$100,d1
		bset	#0,actflg(a0)
		move.w	(playerwk+xposi).w,d0
		sub.w	xposi(a0),d0
		bcc.s	.right
		neg.w	d0
		neg.w	d1
		bclr	#0,actflg(a0)

.right:
		cmp.w	d2,d0
		bcc.s	usamove		; ?end falls through: it bounces in place before it wakes
		move.w	d1,xspeed(a0)
		addq.b	#2,r_no0(a0)

usamove:
		bsr.w	speedset
		move.b	#1,patno(a0)	; rising
		tst.w	yspeed(a0)
		bmi.s	.wall
		move.b	#0,patno(a0)	; falling
		bsr.w	emycol_d
		tst.w	d1
		bpl.s	.wall
		move.w	(a1),d0		; the block word under Splats
		andi.w	#$3FF,d0
		cmpi.w	#$2D2,d0
		bcs.s	.jump0		; below $2D2: bounce
		move.b	#6,r_no0(a0)	; can fall through even while waiting
		bra.s	.wall
; ===========================================================================

.jump0:
		add.w	d1,yposi(a0)
		move.w	#-$400,yspeed(a0)

.wall:
		bsr.w	kabecolchk
		beq.s	.end
		neg.w	xspeed(a0)
		bchg	#0,actflg(a0)
		bchg	#0,cddat(a0)

.end:
		bra.w	frameoutchk
; ===========================================================================

usadie:
		bsr.w	speedset
		bsr.w	actionsub
		tst.b	actflg(a0)
		bpl.w	frameout
		rts
	endif

; ---- end _incObj/4F.asm

; ---- begin _incObj/50 Yadrin.asm
; ||||||||||||||| S U B R O U T I N E |||||||||||||||||||||||||||||||||||||||


kabecolchk:	; disasm: Yad_ChkWall
		move.w	(gametimer).w,d0
		add.w	d7,d0
		andi.w	#3,d0
		bne.s	loc_F836
		moveq	#0,d3
		move.b	sprhsize(a0),d3
		tst.w	xspeed(a0)
		bmi.s	loc_F82C
		bsr.w	emycol_r
		tst.w	d1
		bpl.s	loc_F836

loc_F828:
		moveq	#1,d0
		rts
; ===========================================================================

loc_F82C:
		not.w	d3
		bsr.w	emycol_l
		tst.w	d1
		bmi.s	loc_F828

loc_F836:
		moveq	#0,d0
		rts
