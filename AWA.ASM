; ===========================================================================
; AWA.ASM
; Original file date 1991-04-16, ROM range 012D78-013171 (REV01)
; Layout per The Sonic Code Book, Appendix A (Module Map).
; ===========================================================================

; ---- begin _incObj/64 Bubbles.asm
; ---------------------------------------------------------------------------
; Object 64 - bubbles (LZ)
; ---------------------------------------------------------------------------

awa:	; disasm: Bubble
		moveq	#0,d0
		move.b	r_no0(a0),d0
		move.w	Bub_Index(pc,d0.w),d1
		jmp	Bub_Index(pc,d1.w)
; ===========================================================================
Bub_Index:	dc.w Bub_Main-Bub_Index
		dc.w Bub_Animate-Bub_Index
		dc.w Bub_ChkWater-Bub_Index
		dc.w Bub_Display-Bub_Index
		dc.w Bub_Delete-Bub_Index
		dc.w Bub_BblMaker-Bub_Index

bub_inhalable = objoff_2E	; flag set when bubble is collectable
bub_origX = objoff_30		; original x-axis position
bub_time = objoff_32		; time until next bubble spawn
bub_freq = objoff_33		; frequency of bubble spawn
; ===========================================================================

Bub_Main:	; Routine 0
		addq.b	#2,r_no0(a0)
		move.l	#awapat,patbase(a0)
		move.w	#make_art_tile(ArtTile_LZ_Bubbles,0,1),sproffset(a0)
		move.b	#$84,actflg(a0)
		move.b	#$10,sprhsize(a0)
		move.b	#1,sprpri(a0)
		move.b	userflag(a0),d0 ; get bubble type
		bpl.s	.bubble		; if type is $0-$7F, branch

		addq.b	#8,r_no0(a0) ; goto Bub_BblMaker next
		andi.w	#$7F,d0		; read only last 7 bits (deduct $80)
		move.b	d0,bub_time(a0)
		move.b	d0,bub_freq(a0)	; set bubble frequency
		move.b	#6,mstno(a0)
		bra.w	Bub_BblMaker
; ===========================================================================

.bubble:
		move.b	d0,mstno(a0)
		move.w	xposi(a0),bub_origX(a0)
		move.w	#-$88,yspeed(a0) ; float bubble upwards
		jsr	(random).l
		move.b	d0,direc(a0)

Bub_Animate:	; Routine 2
		lea	(Ani_Bub).l,a1
		jsr	(patchg).l
		cmpi.b	#6,patno(a0)	; is bubble full-size?
		bne.s	Bub_ChkWater	; if not, branch

		move.b	#1,bub_inhalable(a0) ; set "inhalable" flag

Bub_ChkWater:	; Routine 4
		move.w	(waterposi).w,d0
		cmp.w	yposi(a0),d0	; is bubble underwater?
		blo.s	.wobble		; if yes, branch

.burst:
		move.b	#6,r_no0(a0) ; goto Bub_Display next
		addq.b	#3,mstno(a0)	; run "bursting" animation
		bra.w	Bub_Display
; ===========================================================================

.wobble:
		move.b	direc(a0),d0
		addq.b	#1,direc(a0)
	if CB_SineBubbles
		add.b	d0,d0
		jsr	(sinset).l
		asr.w	#6,d0
	else
		andi.w	#$7F,d0
		lea	(awasintbl).l,a1
		move.b	(a1,d0.w),d0
		ext.w	d0
	endif
		add.w	bub_origX(a0),d0
		move.w	d0,xposi(a0)	; change bubble's x-axis position
		tst.b	bub_inhalable(a0)
		beq.s	.display
		bsr.w	Bub_ChkSonic	; has Sonic touched the bubble?
		beq.s	.display	; if not, branch

		bsr.w	plairset	; cancel countdown music
		move.w	#sfx_Bubble,d0
		jsr	(soundset).l	; play collecting bubble sound
		lea	(v_player).w,a1
		clr.w	xspeed(a1)
		clr.w	yspeed(a1)
		clr.w	mspeed(a1)	; stop Sonic
		move.b	#id_GetAir,mstno(a1) ; use bubble-collecting animation
		move.w	#35,falltimer(a1)
		move.b	#0,jumpflag(a1)
		bclr	#5,cddat(a1)
		bclr	#4,cddat(a1)
		btst	#2,cddat(a1)
		beq.w	.burst
		bclr	#2,cddat(a1)
		move.b	#$13,sprvs(a1)
		move.b	#9,sprhs(a1)
		subq.w	#5,yposi(a1)
		bra.w	.burst
; ===========================================================================

.display:
		bsr.w	speedset2
		tst.b	actflg(a0)
		bpl.s	.delete
		jmp	(actionsub).l

.delete:
		jmp	(frameout).l
; ===========================================================================

Bub_Display:	; Routine 6
		lea	(Ani_Bub).l,a1
		jsr	(patchg).l
		tst.b	actflg(a0)
		bpl.s	.delete
		jmp	(actionsub).l

.delete:
		jmp	(frameout).l
; ===========================================================================

Bub_Delete:	; Routine 8
		bra.w	frameout
; ===========================================================================

Bub_BblMaker:	; Routine $A
		tst.w	objoff_36(a0)
		bne.s	.loc_12874
		move.w	(waterposi).w,d0
		cmp.w	yposi(a0),d0	; is bubble maker underwater?
		bhs.w	.chkdel		; if not, branch
		tst.b	actflg(a0)
		bpl.w	.chkdel
		subq.w	#1,objoff_38(a0)
		bpl.w	.loc_12914
		move.w	#1,objoff_36(a0)

.tryagain:
		jsr	(random).l
		move.w	d0,d1
		andi.w	#7,d0
		cmpi.w	#6,d0		; random number over 6?
		bhs.s	.tryagain	; if yes, branch

		move.b	d0,objoff_34(a0)
		andi.w	#$C,d1
		lea	(Bub_BblTypes).l,a1
		adda.w	d1,a1
		move.l	a1,objoff_3C(a0)
		subq.b	#1,bub_time(a0)
		bpl.s	.loc_12872
		move.b	bub_freq(a0),bub_time(a0)
		bset	#7,objoff_36(a0)

.loc_12872:
		bra.s	.loc_1287C
; ===========================================================================

.loc_12874:
		subq.w	#1,objoff_38(a0)
		bpl.w	.loc_12914

.loc_1287C:
		jsr	(random).l
		andi.w	#$1F,d0
		move.w	d0,objoff_38(a0)
		bsr.w	actwkchk
		bne.s	.fail
		_move.b	#awa_act,actno(a1) ; load bubble object
		move.w	xposi(a0),xposi(a1)
		jsr	(random).l
		andi.w	#$F,d0
		subq.w	#8,d0
		add.w	d0,xposi(a1)
		move.w	yposi(a0),yposi(a1)
		moveq	#0,d0
		move.b	objoff_34(a0),d0
		movea.l	objoff_3C(a0),a2
		move.b	(a2,d0.w),userflag(a1)
		btst	#7,objoff_36(a0)
		beq.s	.fail
		jsr	(random).l
		andi.w	#3,d0
		bne.s	.loc_buh
		bset	#6,objoff_36(a0)
		bne.s	.fail
		move.b	#2,userflag(a1)

.loc_buh:
		tst.b	objoff_34(a0)
		bne.s	.fail
		bset	#6,objoff_36(a0)
		bne.s	.fail
		move.b	#2,userflag(a1)

.fail:
		subq.b	#1,objoff_34(a0)
		bpl.s	.loc_12914
		jsr	(random).l
		andi.w	#$7F,d0
		addi.w	#$80,d0
		add.w	d0,objoff_38(a0)
		clr.w	objoff_36(a0)

.loc_12914:
		lea	(Ani_Bub).l,a1
		jsr	(patchg).l

.chkdel:
		out_of_range.w	frameout
		move.w	(waterposi).w,d0
		cmp.w	yposi(a0),d0
		blo.w	actionsub
		rts
; ===========================================================================
; bubble production sequence

; 0 = small bubble, 1 = large bubble

Bub_BblTypes:	dc.b 0,	1, 0, 0, 0, 0, 1, 0, 0,	0, 0, 1, 0, 1, 0, 0, 1,	0

; ===========================================================================

Bub_ChkSonic:
		tst.b	(playerflag).w
		bmi.s	.loc_12998
		lea	(v_player).w,a1
		move.w	xposi(a1),d0
		move.w	xposi(a0),d1
		subi.w	#$10,d1
		cmp.w	d0,d1
		bhs.s	.loc_12998
		addi.w	#$20,d1
		cmp.w	d0,d1
		blo.s	.loc_12998
		move.w	yposi(a1),d0
		move.w	yposi(a0),d1
		cmp.w	d0,d1
		bhs.s	.loc_12998
		addi.w	#$10,d1
		cmp.w	d0,d1
		blo.s	.loc_12998
		moveq	#1,d0
		rts
; ===========================================================================

.loc_12998:
		moveq	#0,d0
		rts

; ---- end _incObj/64 Bubbles.asm
		include	"_anim/Bubbles.asm"
awapat:	include	"_maps/Bubbles.asm"	; disasm: Map_Bub
