; ===========================================================================
; MOGURA.ASM
; Original file date 1991-04-02, ROM range 00B32E-00B541 (REV01)
; Layout per The Sonic Code Book, Appendix A (Module Map).
; ===========================================================================

; ---- begin _incObj/2D Burrobot.asm
; ---------------------------------------------------------------------------
; Object 2D - Burrobot enemy (LZ)
; ---------------------------------------------------------------------------

mogura:	; disasm: Burrobot
		moveq	#0,d0
		move.b	r_no0(a0),d0
		move.w	Burro_Index(pc,d0.w),d1
		jmp	Burro_Index(pc,d1.w)
; ===========================================================================
Burro_Index:	dc.w Burro_Main-Burro_Index
		dc.w Burro_Action-Burro_Index

burro_timedelay = objoff_30		; time between direction changes
; ===========================================================================

Burro_Main:	; Routine 0
		addq.b	#2,r_no0(a0)
		move.b	#$13,sprvs(a0)
		move.b	#8,sprhs(a0)
		move.l	#mogurapat,patbase(a0)
		move.w	#make_art_tile(ArtTile_Burrobot,0,0),sproffset(a0)
		ori.b	#4,actflg(a0)
		move.b	#4,sprpri(a0)
		move.b	#5,colino(a0)
		move.b	#$C,sprhsize(a0)
	if CB_EarlyBurro
		tst.b	userflag(a0)
		bpl.s	.buried
		move.b	#8,r_no1(a0)
		bra.s	Burro_Action
.buried:
	endif
		addq.b	#6,r_no1(a0) ; run "Burro_ChkSonic" routine
		move.b	#2,mstno(a0)

Burro_Action:	; Routine 2
		moveq	#0,d0
		move.b	r_no1(a0),d0
		move.w	.index(pc,d0.w),d1
		jsr	.index(pc,d1.w)
		lea	(Ani_Burro).l,a1
		bsr.w	patchg
		bra.w	frameoutchk
; ===========================================================================
.index:		dc.w .changedir-.index
		dc.w Burro_Move-.index
		dc.w Burro_Jump-.index
		dc.w Burro_ChkSonic-.index
; ===========================================================================

	if CB_EarlyBurro
		dc.w .fall-.index
.fall:
		jsr	(speedset).l
		jsr	(emycol_d).l
		tst.w	d1
		bpl.s	.air
		add.w	d1,yposi(a0)
		clr.w	yspeed(a0)
		clr.b	r_no1(a0)
.air:
		rts
	endif
.changedir:
		subq.w	#1,burro_timedelay(a0)
		bpl.s	.nochg
		addq.b	#2,r_no1(a0)
		move.w	#255,burro_timedelay(a0)
		move.w	#$80,xspeed(a0)
		move.b	#1,mstno(a0)
		bchg	#0,cddat(a0)	; change direction the Burrobot is facing
		beq.s	.nochg
		neg.w	xspeed(a0)	; change direction the Burrobot is moving

.nochg:
		rts
; ===========================================================================

Burro_Move:
		subq.w	#1,burro_timedelay(a0)
		bmi.s	loc_AD84
		bsr.w	speedset2
		bchg	#0,objoff_32(a0)
		bne.s	loc_AD78
		move.w	xposi(a0),d3
		addi.w	#$C,d3
		btst	#0,cddat(a0)
		bne.s	loc_AD6A
		subi.w	#$18,d3

loc_AD6A:
		jsr	(emycol_d2).l
		cmpi.w	#$C,d1
		bge.s	loc_AD84
		rts
; ===========================================================================

loc_AD78:
		jsr	(emycol_d).l
		add.w	d1,yposi(a0)
		rts
; ===========================================================================

loc_AD84:
		btst	#2,(v_vbla_byte).w
		beq.s	loc_ADA4
		subq.b	#2,r_no1(a0)
		move.w	#59,burro_timedelay(a0)
		move.w	#0,xspeed(a0)
		move.b	#0,mstno(a0)
		rts
; ===========================================================================

loc_ADA4:
		addq.b	#2,r_no1(a0)
		move.w	#-$400,yspeed(a0)
		move.b	#2,mstno(a0)
		rts
; ===========================================================================

Burro_Jump:
		bsr.w	speedset2
		addi.w	#$18,yspeed(a0)
		bmi.s	locret_ADF0
		move.b	#3,mstno(a0)
		jsr	(emycol_d).l
		tst.w	d1
		bpl.s	locret_ADF0
		add.w	d1,yposi(a0)
		move.w	#0,yspeed(a0)
		move.b	#1,mstno(a0)
		move.w	#255,burro_timedelay(a0)
		subq.b	#2,r_no1(a0)
		bsr.w	Burro_ChkSonic2

locret_ADF0:
		rts
; ===========================================================================

Burro_ChkSonic:
		move.w	#$60,d2
		bsr.w	Burro_ChkSonic2
		bcc.s	locret_AE20
		move.w	(v_player+yposi).w,d0
		sub.w	yposi(a0),d0
		bcc.s	locret_AE20
		cmpi.w	#-$80,d0
		blo.s	locret_AE20
		tst.w	(editmode).w
		bne.s	locret_AE20
		subq.b	#2,r_no1(a0)
		move.w	d1,xspeed(a0)
		move.w	#-$400,yspeed(a0)

locret_AE20:
		rts

; ||||||||||||||| S U B R O U T I N E |||||||||||||||||||||||||||||||||||||||


Burro_ChkSonic2:
		move.w	#$80,d1
		bset	#0,cddat(a0)
		move.w	(v_player+xposi).w,d0
		sub.w	xposi(a0),d0
		bcc.s	loc_AE40
		neg.w	d0
		neg.w	d1
		bclr	#0,cddat(a0)

loc_AE40:
		cmp.w	d2,d0
		rts
; End of function Burro_ChkSonic2

; ---- end _incObj/2D Burrobot.asm
		include	"_anim/Burrobot.asm"
mogurapat:	include	"_maps/Burrobot.asm"	; disasm: Map_Burro
