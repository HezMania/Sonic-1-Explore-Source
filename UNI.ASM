; ===========================================================================
; UNI.ASM
; Original file date 1991-03-28, ROM range 0123A2-0125D7 (REV01)
; Layout per The Sonic Code Book, Appendix A (Module Map).
; ===========================================================================


; ---- begin _incObj/60 Orbinaut.asm
; ---------------------------------------------------------------------------
; Object 60 - Orbinaut enemy (LZ, SLZ, SBZ)
; ---------------------------------------------------------------------------

uni:	; disasm: Orbinaut
		moveq	#0,d0
		move.b	r_no0(a0),d0
		move.w	Orb_Index(pc,d0.w),d1
		jmp	Orb_Index(pc,d1.w)
; ===========================================================================
Orb_Index:	dc.w Orb_Main-Orb_Index
		dc.w Orb_ChkSonic-Orb_Index
		dc.w Orb_Display-Orb_Index
		dc.w Orb_MoveOrb-Orb_Index
		dc.w Orb_ChkDel2-Orb_Index

orb_parent = objoff_3C		; address of parent object
; ===========================================================================

Orb_Main:	; Routine 0
		move.l	#unipat,patbase(a0)
		move.w	#make_art_tile(ArtTile_SBZ_Orbinaut,0,0),sproffset(a0)	; SBZ specific code
		cmpi.b	#id_SBZ,(stageno).w ; check if level is SBZ
		beq.s	.isscrap
		move.w	#make_art_tile(ArtTile_SLZ_Orbinaut,1,0),sproffset(a0) ; SLZ specific code

.isscrap:
		cmpi.b	#id_LZ,(stageno).w ; check if level is LZ
		bne.s	.notlabyrinth
		move.w	#make_art_tile(ArtTile_LZ_Orbinaut,0,0),sproffset(a0)	; LZ specific code

.notlabyrinth:
		ori.b	#4,actflg(a0)
		move.b	#4,sprpri(a0)
		move.b	#$B,colino(a0)
		move.b	#$C,sprhsize(a0)
		moveq	#0,d2
		lea	objoff_37(a0),a2
		movea.l	a2,a3
		addq.w	#1,a2
		moveq	#3,d1

.makesatellites:
		bsr.w	actwkchk2
		bne.s	.fail
		addq.b	#1,(a3)
		move.w	a1,d5
		subi.w	#playerwk&$FFFF,d5
		lsr.w	#object_size_bits,d5
		andi.w	#$7F,d5
		move.b	d5,(a2)+
		_move.b	actno(a0),actno(a1)	; load spiked orb object
		move.b	#6,r_no0(a1) ; use Orb_MoveOrb routine
		move.l	patbase(a0),patbase(a1)
		move.w	sproffset(a0),sproffset(a1)
		ori.b	#4,actflg(a1)
		move.b	#4,sprpri(a1)
		move.b	#8,sprhsize(a1)
		move.b	#3,patno(a1)
		move.b	#$98,colino(a1)
		move.b	d2,direc(a1)
		addi.b	#$40,d2
		move.l	a0,orb_parent(a1)
		dbf	d1,.makesatellites ; repeat sequence 3 more times

.fail:
		moveq	#1,d0
		btst	#0,cddat(a0)	; is orbinaut facing left?
		beq.s	.noflip		; if not, branch
		neg.w	d0

.noflip:
		move.b	d0,objoff_36(a0)
		move.b	userflag(a0),r_no0(a0) ; if type is 02, skip Orb_ChkSonic
		addq.b	#2,r_no0(a0)
		move.w	#-$40,xspeed(a0) ; move orbinaut to the left
		btst	#0,cddat(a0)	; is orbinaut facing left??
		beq.s	.noflip2	; if not, branch
		neg.w	xspeed(a0)	; move orbinaut to the right

.noflip2:
		rts
; ===========================================================================

Orb_ChkSonic:	; Routine 2
		move.w	(v_player+xposi).w,d0
		sub.w	xposi(a0),d0	; is Sonic to the right of the orbinaut?
		bcc.s	.isright	; if yes, branch
		neg.w	d0

.isright:
		cmpi.w	#$A0,d0		; is Sonic within $A0 pixels of orbinaut?
		bhs.s	.animate	; if not, branch
		move.w	(v_player+yposi).w,d0
		sub.w	yposi(a0),d0	; is Sonic above the orbinaut?
		bcc.s	.isabove	; if yes, branch
		neg.w	d0

.isabove:
		cmpi.w	#$50,d0		; is Sonic within $50 pixels of orbinaut?
		bhs.s	.animate	; if not, branch
		tst.w	(editmode).w	; is debug mode on?
		bne.s	.animate	; if yes, branch
		move.b	#1,mstno(a0)	; use "angry" animation

.animate:
		lea	(Ani_Orb).l,a1
		bsr.w	patchg
		bra.w	Orb_ChkDel
; ===========================================================================

Orb_Display:	; Routine 4
		bsr.w	speedset2

Orb_ChkDel:
		out_of_range.w	.chkgone
		bra.w	actionsub

.chkgone:
		lea	(flagworkcnt).w,a2
		moveq	#0,d0
		move.b	cdsts(a0),d0
		beq.s	loc_11E34
		bclr	#7,2(a2,d0.w)

loc_11E34:
		lea	objoff_37(a0),a2
		moveq	#0,d2
		move.b	(a2)+,d2
		subq.w	#1,d2
		bcs.s	Orb_Delete

loc_11E40:
		moveq	#0,d0
		move.b	(a2)+,d0
		lsl.w	#object_size_bits,d0
		addi.l	#playerwk&$FFFFFF,d0
		movea.l	d0,a1
		bsr.w	frameout2
		dbf	d2,loc_11E40

Orb_Delete:
		bra.w	frameout
; ===========================================================================

Orb_MoveOrb:	; Routine 6
		movea.l	orb_parent(a0),a1
		_cmpi.b	#uni_act,actno(a1) ; does parent object still exist?
		bne.w	frameout	; if not, delete
		cmpi.b	#2,patno(a1)	; is orbinaut angry?
		bne.s	.circle		; if not, branch
		cmpi.b	#$40,direc(a0) ; is spikeorb directly under the orbinaut?
		bne.s	.circle		; if not, branch
		addq.b	#2,r_no0(a0)
		subq.b	#1,objoff_37(a1)
		bne.s	.fire
		addq.b	#2,r_no0(a1)

.fire:
		move.w	#-$200,xspeed(a0) ; move orb to the left (quickly)
		btst	#0,cddat(a1)
		beq.s	.noflip
		neg.w	xspeed(a0)

.noflip:
		bra.w	actionsub
; ===========================================================================

.circle:
		move.b	direc(a0),d0
		jsr	(sinset).l
		asr.w	#4,d1
		add.w	xposi(a1),d1
		move.w	d1,xposi(a0)
		asr.w	#4,d0
		add.w	yposi(a1),d0
		move.w	d0,yposi(a0)
		move.b	objoff_36(a1),d0
		add.b	d0,direc(a0)
		bra.w	actionsub
; ===========================================================================

Orb_ChkDel2:	; Routine 8
		bsr.w	speedset2
		tst.b	actflg(a0)
		bpl.w	frameout
		bra.w	actionsub

; ---- end _incObj/60 Orbinaut.asm
		include	"_anim/Orbinaut.asm"
unipat:	include	"_maps/Orbinaut.asm"	; disasm: Map_Orb
