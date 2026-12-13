; ===========================================================================
; BOBIN.ASM
; Original file date 1991-04-17, ROM range 00F05C-00F1B3 (REV01)
; Layout per The Sonic Code Book, Appendix A (Module Map).
; ===========================================================================

; ---- begin _incObj/47 Bumper.asm
; ---------------------------------------------------------------------------
; Object 47 - pinball bumper (SYZ)
; ---------------------------------------------------------------------------

bobin:	; disasm: Bumper
		moveq	#0,d0
		move.b	r_no0(a0),d0
		move.w	Bump_Index(pc,d0.w),d1
		jmp	Bump_Index(pc,d1.w)
; ===========================================================================
Bump_Index:	dc.w Bump_Main-Bump_Index
		dc.w Bump_Hit-Bump_Index
; ===========================================================================

Bump_Main:	; Routine 0
		addq.b	#2,r_no0(a0)
		move.l	#bobinpat,patbase(a0)
		move.w	#make_art_tile(ArtTile_SYZ_Bumper,0,0),sproffset(a0)
		move.b	#4,actflg(a0)
		move.b	#$10,sprhsize(a0)
		move.b	#1,sprpri(a0)
		move.b	#$D7,colino(a0)

Bump_Hit:	; Routine 2
		tst.b	colicnt(a0)	; has Sonic touched the bumper?
		beq.w	.display	; if not, branch
		clr.b	colicnt(a0)
		lea	(v_player).w,a1
		move.w	xposi(a0),d1
		move.w	yposi(a0),d2
		sub.w	xposi(a1),d1
		sub.w	yposi(a1),d2
		jsr	(atan).l
		jsr	(sinset).l
		muls.w	#-$700,d1
		asr.l	#8,d1
		move.w	d1,xspeed(a1)	; bounce Sonic away
		muls.w	#-$700,d0
		asr.l	#8,d0
		move.w	d0,yspeed(a1)	; bounce Sonic away
		bset	#1,cddat(a1)
		bclr	#4,cddat(a1)
		bclr	#5,cddat(a1)
		clr.b	jumpflag(a1)
		move.b	#1,mstno(a0)	; use "hit" animation
		move.w	#sfx_Bumper,d0
		jsr	(soundset).l	; play bumper sound
		lea	(flagworkcnt).w,a2
		moveq	#0,d0
		move.b	cdsts(a0),d0
		beq.s	.addscore
		cmpi.b	#$8A,2(a2,d0.w)	; has bumper been hit 10 times?
		bhs.s	.display	; if yes, Sonic gets no points
		addq.b	#1,2(a2,d0.w)

.addscore:
		moveq	#1,d0
		jsr	(scoreup).l	; add 10 to score
		bsr.w	actwkchk
		bne.s	.display
		_move.b	#tensuu_act,actno(a1) ; load points object
		move.w	xposi(a0),xposi(a1)
		move.w	yposi(a0),yposi(a1)
		move.b	#4,patno(a1)

.display:
		lea	(Ani_Bump).l,a1
		bsr.w	patchg
		out_of_range.s	.resetcount
		bra.w	actionsub
; ===========================================================================

.resetcount:
		lea	(flagworkcnt).w,a2
		moveq	#0,d0
		move.b	cdsts(a0),d0
		beq.s	.delete
		bclr	#7,2(a2,d0.w)

.delete:
		bra.w	frameout

; ---- end _incObj/47 Bumper.asm
		include	"_anim/Bumper.asm"
bobinpat:	include	"_maps/Bumper.asm"	; disasm: Map_Bump
