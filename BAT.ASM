; ===========================================================================
; BAT.ASM
; Original file date 1991-04-19, ROM range 010734-010911 (REV01)
; Layout per The Sonic Code Book, Appendix A (Module Map).
; ===========================================================================


; ---- begin _incObj/55 Basaran.asm
; ---------------------------------------------------------------------------
; Object 55 - Basaran enemy (MZ)
; ---------------------------------------------------------------------------

bat:	; disasm: Basaran
		moveq	#0,d0
		move.b	r_no0(a0),d0
		move.w	Bas_Index(pc,d0.w),d1
		jmp	Bas_Index(pc,d1.w)
; ===========================================================================
Bas_Index:	dc.w Bas_Main-Bas_Index
		dc.w Bas_Action-Bas_Index
; ===========================================================================

Bas_Main:	; Routine 0
		addq.b	#2,r_no0(a0)
		move.l	#batpat,patbase(a0)
		move.w	#make_art_tile(ArtTile_Basaran,0,1),sproffset(a0)
		move.b	#4,actflg(a0)
		move.b	#$C,sprvs(a0)
		move.b	#2,sprpri(a0)
		move.b	#$B,colino(a0)
		move.b	#$10,sprhsize(a0)

Bas_Action:	; Routine 2
		moveq	#0,d0
		move.b	r_no1(a0),d0
		move.w	.index(pc,d0.w),d1
		jsr	.index(pc,d1.w)
		lea	(Ani_Bas).l,a1
		bsr.w	patchg
		bra.w	frameoutchk
; ===========================================================================
.index:		dc.w .dropcheck-.index
		dc.w .dropfly-.index
		dc.w .flapsound-.index
		dc.w .flyup-.index
; ===========================================================================

.dropcheck:
		move.w	#$80,d2
		bsr.w	.chkdistance	; is Sonic < $80 pixels from basaran?
		bcc.s	.nodrop		; if not, branch
		move.w	(v_player+yposi).w,d0
		move.w	d0,objoff_36(a0)
		sub.w	yposi(a0),d0
		bcs.s	.nodrop
		cmpi.w	#$80,d0		; is Sonic < $80 pixels from basaran?
		bhs.s	.nodrop		; if not, branch
		tst.w	(editmode).w	; is debug mode on?
		bne.s	.nodrop		; if yes, branch

		move.b	(v_vbla_byte).w,d0
		add.b	d7,d0
		andi.b	#7,d0
		bne.s	.nodrop
	if CB_LiveBat
		move.w	#sfx_Basaran,d0
		jsr	(soundset).l
	endif
		move.b	#1,mstno(a0)
		addq.b	#2,r_no1(a0)

.nodrop:
		rts
; ===========================================================================

.dropfly:
		bsr.w	speedset2
		addi.w	#$18,yspeed(a0)	; make basaran fall
		move.w	#$80,d2
		bsr.w	.chkdistance
	if CB_LiveBat
		move.w	(v_player+yposi).w,d0
		sub.w	yposi(a0),d0
		bcs.s	.levelOut
	else
		move.w	objoff_36(a0),d0
		sub.w	yposi(a0),d0
		bcs.s	.chkdel
	endif
		cmpi.w	#$10,d0		; is basaran close to Sonic vertically?
		bhs.s	.dropmore	; if not, branch
	if CB_LiveBat
.levelOut:
	endif
		move.w	d1,xspeed(a0)	; make basaran fly horizontally
		move.w	#0,yspeed(a0)	; stop basaran falling
		move.b	#2,mstno(a0)
		addq.b	#2,r_no1(a0)

.dropmore:
		rts

.chkdel:
		tst.b	actflg(a0)
	if FixBugs
		; Objects shouldn't call DisplaySprite and DeleteObject on
		; the same frame or else cause a null-pointer dereference.
		bmi.s	.return
		addq.l	#4,sp
		bra.w	frameout
.return:
	else
		bpl.w	frameout
	endif
		rts
; ===========================================================================

.flapsound:
		move.b	(v_vbla_byte).w,d0
		andi.b	#$F,d0
		bne.s	.nosound
		move.w	#sfx_Basaran,d0
		jsr	(soundset).l	; play flapping sound every 16th frame

.nosound:
		bsr.w	speedset2
		move.w	(v_player+xposi).w,d0
		sub.w	xposi(a0),d0
		bcc.s	.isright	; if Sonic is right of basaran, branch
		neg.w	d0

.isright:
		cmpi.w	#$80,d0		; is Sonic within $80 pixels of basaran?
		blo.s	.dontflyup	; if yes, branch
		move.b	(v_vbla_byte).w,d0
		add.b	d7,d0
		andi.b	#7,d0
		bne.s	.dontflyup
		addq.b	#2,r_no1(a0)

.dontflyup:
		rts
; ===========================================================================

.flyup:
		bsr.w	speedset2
		subi.w	#$18,yspeed(a0)	; make basaran fly upwards
		bsr.w	emycol_u
		tst.w	d1		; has basaran hit the ceiling?
		bpl.s	.noceiling	; if not, branch
		sub.w	d1,yposi(a0)
		andi.w	#$FFF8,xposi(a0)
		clr.w	xspeed(a0)	; stop basaran moving
		clr.w	yspeed(a0)
		clr.b	mstno(a0)
		clr.b	r_no1(a0)

.noceiling:
		rts
; ===========================================================================

; Subroutine to check Sonic's distance from the basaran

; input:
; d2 = distance to compare

; output:
; d0 = distance between Sonic and basaran
; d1 = speed/direction for basaran to fly

.chkdistance:
		move.w	#$100,d1
		bset	#0,cddat(a0)
		move.w	(v_player+xposi).w,d0
		sub.w	xposi(a0),d0
		bcc.s	.right		; if Sonic is right of basaran, branch
		neg.w	d0
		neg.w	d1
		bclr	#0,cddat(a0)

.right:
		cmp.w	d2,d0
		rts
; ===========================================================================
; unused crap
		bsr.w	speedset2
		bsr.w	actionsub
		tst.b	actflg(a0)
		bpl.w	frameout
		rts

; ---- end _incObj/55 Basaran.asm
		include	"_anim/Basaran.asm"
batpat:	include	"_maps/Basaran.asm"	; disasm: Map_Bas
