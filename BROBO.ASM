; ===========================================================================
; BROBO.ASM
; Original file date 1991-03-16, ROM range 0120CA-0123A1 (REV01)
; Layout per The Sonic Code Book, Appendix A (Module Map).
; ===========================================================================

; ---- begin _incObj/5F Bomb Enemy.asm
; ---------------------------------------------------------------------------
; Object 5F - walking bomb enemy (SLZ, SBZ)
; ---------------------------------------------------------------------------

brobo:	; disasm: Bomb
		moveq	#0,d0
		move.b	r_no0(a0),d0
		move.w	Bom_Index(pc,d0.w),d1
		jmp	Bom_Index(pc,d1.w)
; ===========================================================================
Bom_Index:	dc.w Bom_Main-Bom_Index
		dc.w Bom_Action-Bom_Index
		dc.w Bom_Display-Bom_Index
		dc.w Bom_End-Bom_Index

bom_time = objoff_30		; time of fuse
bom_origY = objoff_34		; original y-axis position
bom_parent = objoff_3C		; address of parent object
; ===========================================================================

Bom_Main:	; Routine 0
		addq.b	#2,r_no0(a0)
		move.l	#brobopat,patbase(a0)
		move.w	#make_art_tile(ArtTile_Bomb,0,0),sproffset(a0)
		ori.b	#4,actflg(a0)
		move.b	#3,sprpri(a0)
		move.b	#$C,sprhsize(a0)
		move.b	userflag(a0),d0
		beq.s	loc_11A3C
		move.b	d0,r_no0(a0)
		rts
; ===========================================================================

loc_11A3C:
		move.b	#$9A,colino(a0)
		bchg	#0,cddat(a0)

Bom_Action:	; Routine 2
		moveq	#0,d0
		move.b	r_no1(a0),d0
		move.w	.index(pc,d0.w),d1
		jsr	.index(pc,d1.w)
		lea	(Ani_Bomb).l,a1
		bsr.w	patchg
		bra.w	frameoutchk
; ===========================================================================
.index:		dc.w .walk-.index
		dc.w .wait-.index
		dc.w .explode-.index
; ===========================================================================

.walk:
		bsr.w	.chksonic
		subq.w	#1,bom_time(a0)	; subtract 1 from time delay
		bpl.s	.noflip		; if time remains, branch
		addq.b	#2,r_no1(a0) ; goto .wait
		move.w	#1535,bom_time(a0) ; set time delay to 25 seconds
		move.w	#$10,xspeed(a0)
		move.b	#1,mstno(a0)	; use walking animation
		bchg	#0,cddat(a0)
		beq.s	.noflip
		neg.w	xspeed(a0)	; change direction

.noflip:
		rts
; ===========================================================================

.wait:
		bsr.w	.chksonic
		subq.w	#1,bom_time(a0)	; subtract 1 from time delay
		bmi.s	.stopwalking	; if time expires, branch
		bsr.w	speedset2
		rts
; ===========================================================================

.stopwalking:
		subq.b	#2,r_no1(a0)
		move.w	#179,bom_time(a0) ; set time delay to 3 seconds
		clr.w	xspeed(a0)	; stop walking
		move.b	#0,mstno(a0)	; use waiting animation
		rts
; ===========================================================================

.explode:
		subq.w	#1,bom_time(a0)	; subtract 1 from time delay
		bpl.s	.noexplode	; if time remains, branch
		_move.b	#yarare2_act,actno(a0) ; change bomb into an explosion
		move.b	#0,r_no0(a0)

.noexplode:
		rts
; ===========================================================================

.chksonic:
		move.w	(v_player+xposi).w,d0
		sub.w	xposi(a0),d0
		bcc.s	.isleft
		neg.w	d0

.isleft:
		cmpi.w	#$60,d0		; is Sonic within $60 pixels?
		bhs.s	.outofrange	; if not, branch
		move.w	(v_player+yposi).w,d0
		sub.w	yposi(a0),d0
		bcc.s	.isabove
		neg.w	d0

.isabove:
		cmpi.w	#$60,d0
		bhs.s	.outofrange
		tst.w	(editmode).w
		bne.s	.outofrange

		move.b	#4,r_no1(a0)
		move.w	#143,bom_time(a0) ; set fuse time
		clr.w	xspeed(a0)
		move.b	#2,mstno(a0)	; use activated animation
		bsr.w	actwkchk2
		bne.s	.outofrange
		_move.b	#brobo_act,actno(a1)	; load fuse object
		move.w	xposi(a0),xposi(a1)
		move.w	yposi(a0),yposi(a1)
		move.w	yposi(a0),bom_origY(a1)
		move.b	cddat(a0),cddat(a1)
		move.b	#4,userflag(a1)
		move.b	#3,mstno(a1)
		move.w	#$10,yspeed(a1)
		btst	#1,cddat(a0)	; is bomb upside-down?
		beq.s	.normal		; if not, branch
		neg.w	yspeed(a1)	; reverse direction for fuse

.normal:
		move.w	#143,bom_time(a1) ; set fuse time
		move.l	a0,bom_parent(a1)

.outofrange:
		rts
; ===========================================================================

Bom_Display:	; Routine 4
		bsr.s	loc_11B70
		lea	(Ani_Bomb).l,a1
		bsr.w	patchg
		bra.w	frameoutchk
; ===========================================================================

loc_11B70:
		subq.w	#1,bom_time(a0)
		bmi.s	loc_11B7C
		bsr.w	speedset2
		rts
; ===========================================================================

loc_11B7C:
	if FixBugs
		; Avoid returning to Bom_Display to prevent display-and-delete
		; and double-delete bugs.
		addq.l	#4,sp
	endif
		clr.w	bom_time(a0)
		clr.b	r_no0(a0)
		move.w	bom_origY(a0),yposi(a0)
		moveq	#3,d1
		movea.l	a0,a1
		lea	(Bom_ShrSpeed).l,a2 ; load shrapnel speed data
		bra.s	.makeshrapnel
; ===========================================================================

.loop:
		bsr.w	actwkchk2
		bne.s	.fail

.makeshrapnel:
		_move.b	#brobo_act,actno(a1)	; load shrapnel object
		move.w	xposi(a0),xposi(a1)
		move.w	yposi(a0),yposi(a1)
		move.b	#6,userflag(a1)
		move.b	#4,mstno(a1)
		move.w	(a2)+,xspeed(a1)
		move.w	(a2)+,yspeed(a1)
		move.b	#$98,colino(a1)
		bset	#7,actflg(a1)

.fail:
		dbf	d1,.loop	; repeat 3 more times

		move.b	#6,r_no0(a0)

Bom_End:	; Routine 6
		bsr.w	speedset2
		addi.w	#$18,yspeed(a0)
		lea	(Ani_Bomb).l,a1
		bsr.w	patchg
		tst.b	actflg(a0)
		bpl.w	frameout
		bra.w	actionsub
; ===========================================================================
Bom_ShrSpeed:	dc.w -$200, -$300, -$100, -$200, $200, -$300, $100, -$200

; ---- end _incObj/5F Bomb Enemy.asm
		include	"_anim/Bomb Enemy.asm"
brobopat:	include	"_maps/Bomb Enemy.asm"	; disasm: Map_Bomb
