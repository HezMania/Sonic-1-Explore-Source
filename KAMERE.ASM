; ===========================================================================
; KAMERE.ASM
; Original file date 1991-03-22, ROM range 00E3F6-00E687 (REV01)
; Layout per The Sonic Code Book, Appendix A (Module Map).
; ===========================================================================


; ---- begin _incObj/42 Newtron.asm
; ---------------------------------------------------------------------------
; Object 42 - Newtron enemy (GHZ)
; ---------------------------------------------------------------------------

kamere:	; disasm: Newtron
		moveq	#0,d0
		move.b	r_no0(a0),d0
		move.w	Newt_Index(pc,d0.w),d1
		jmp	Newt_Index(pc,d1.w)
; ===========================================================================
Newt_Index:	dc.w Newt_Main-Newt_Index
		dc.w Newt_Action-Newt_Index
		dc.w Newt_Delete-Newt_Index
; ===========================================================================

Newt_Main:	; Routine 0
		addq.b	#2,r_no0(a0)
		move.l	#kamerepat,patbase(a0)
		move.w	#make_art_tile(ArtTile_Newtron,0,0),sproffset(a0)
		move.b	#4,actflg(a0)
		move.b	#4,sprpri(a0)
		move.b	#$14,sprhsize(a0)
		move.b	#$10,sprvs(a0)
		move.b	#8,sprhs(a0)

Newt_Action:	; Routine 2
		moveq	#0,d0
		move.b	r_no1(a0),d0
		move.w	.index(pc,d0.w),d1
		jsr	.index(pc,d1.w)
		lea	(Ani_Newt).l,a1
		bsr.w	patchg
		bra.w	frameoutchk
; ===========================================================================
.index:		dc.w .chkdistance-.index
		dc.w .type00-.index
		dc.w .matchfloor-.index
		dc.w .speed-.index
		dc.w .type01-.index
; ===========================================================================

.chkdistance:
		bset	#0,cddat(a0)
		move.w	(v_player+xposi).w,d0
		sub.w	xposi(a0),d0
		bcc.s	.sonicisright
		neg.w	d0
		bclr	#0,cddat(a0)

.sonicisright:
		cmpi.w	#$80,d0		; is Sonic within $80 pixels of the newtron?
		bhs.s	.outofrange	; if not, branch
		addq.b	#2,r_no1(a0) ; goto .type00 next
		move.b	#1,mstno(a0)
		tst.b	userflag(a0)	; check object type
		beq.s	.istype00	; if type is 00, branch

		move.w	#make_art_tile(ArtTile_Newtron,1,0),sproffset(a0)
		move.b	#8,r_no1(a0) ; goto .type01 next
		move.b	#4,mstno(a0)	; use different animation

.outofrange:
.istype00:
		rts
; ===========================================================================

.type00:
		cmpi.b	#4,patno(a0)	; has "appearing" animation finished?
		bhs.s	.fall		; is yes, branch
		bset	#0,cddat(a0)
		move.w	(v_player+xposi).w,d0
		sub.w	xposi(a0),d0
		bcc.s	.sonicisright2
		bclr	#0,cddat(a0)

.sonicisright2:
		rts
; ===========================================================================

.fall:
		cmpi.b	#1,patno(a0)
		bne.s	.loc_DE42
		move.b	#$C,colino(a0)

.loc_DE42:
		bsr.w	ObjectFall
		bsr.w	emycol_d
		tst.w	d1		; has newtron hit the floor?
		bpl.s	.keepfalling	; if not, branch

		add.w	d1,yposi(a0)
		move.w	#0,yspeed(a0)	; stop newtron falling
		addq.b	#2,r_no1(a0)
		move.b	#2,mstno(a0)
		btst	#5,sproffset(a0)
		beq.s	.notgreen
		addq.b	#1,mstno(a0)

.notgreen:
		move.b	#$D,colino(a0)
	if CB_Newtron
		move.w	#$180,xspeed(a0)
	else
		move.w	#$200,xspeed(a0) ; move newtron horizontally
	endif
		btst	#0,cddat(a0)
		bne.s	.keepfalling
		neg.w	xspeed(a0)

.keepfalling:
		rts
; ===========================================================================

.matchfloor:
		bsr.w	speedset2
		bsr.w	emycol_d
		cmpi.w	#-8,d1
		blt.s	.nextroutine
		cmpi.w	#$C,d1
		bge.s	.nextroutine
		add.w	d1,yposi(a0)	; match newtron's position with floor
		rts
; ===========================================================================

.nextroutine:
		addq.b	#2,r_no1(a0) ; goto .speed next
		rts
; ===========================================================================

.speed:
		bsr.w	speedset2
		rts
; ===========================================================================

.type01:
		cmpi.b	#1,patno(a0)
		bne.s	.firemissile
		move.b	#$C,colino(a0)

.firemissile:
		cmpi.b	#2,patno(a0)
		bne.s	.fail
		tst.b	objoff_32(a0)
		bne.s	.fail
		move.b	#1,objoff_32(a0)
		bsr.w	actwkchk
		bne.s	.fail
		_move.b	#htama_act,actno(a1) ; load missile object
		move.w	xposi(a0),xposi(a1)
		move.w	yposi(a0),yposi(a1)
		subq.w	#8,yposi(a1)
		move.w	#$200,xspeed(a1)
		move.w	#$14,d0
		btst	#0,cddat(a0)
		bne.s	.noflip
		neg.w	d0
		neg.w	xspeed(a1)

.noflip:
		add.w	d0,xposi(a1)
		move.b	cddat(a0),cddat(a1)
		move.b	#1,userflag(a1)

.fail:
		rts
; ===========================================================================

Newt_Delete:	; Routine 4
		bra.w	frameout

; ---- end _incObj/42 Newtron.asm
		include	"_anim/Newtron.asm"
kamerepat:	include	"_maps/Newtron.asm"	; disasm: Map_Newt
