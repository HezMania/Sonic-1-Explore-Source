; ===========================================================================
; KAZARI.ASM
; Original file date 1991-04-12, ROM range 0128BC-012A0F (REV01)
; Layout per The Sonic Code Book, Appendix A (Module Map).
; ===========================================================================

; ---- begin _incObj/62 Gargoyle.asm
; ---------------------------------------------------------------------------
; Object 62 - gargoyle head (LZ)
; ---------------------------------------------------------------------------

kazari:	; disasm: Gargoyle
		moveq	#0,d0
		move.b	r_no0(a0),d0
		move.w	Gar_Index(pc,d0.w),d1
		jsr	Gar_Index(pc,d1.w)
		bra.w	frameoutchk
; ===========================================================================
Gar_Index:	dc.w Gar_Main-Gar_Index
		dc.w Gar_MakeFire-Gar_Index
		dc.w Gar_FireBall-Gar_Index
		dc.w Gar_AniFire-Gar_Index

Gar_SpitRate:	dc.b 30, 60, 90, 120, 150, 180,	210, 240
; ===========================================================================

Gar_Main:	; Routine 0
		addq.b	#2,r_no0(a0)
		move.l	#kazaripat,patbase(a0)
		move.w	#make_art_tile(ArtTile_LZ_Gargoyle,2,0),sproffset(a0)
		ori.b	#4,actflg(a0)
		move.b	#3,sprpri(a0)
		move.b	#$10,sprhsize(a0)
		move.b	userflag(a0),d0 ; get object type
		andi.w	#$F,d0		; read only the 2nd digit
		move.b	Gar_SpitRate(pc,d0.w),pattimm(a0) ; set fireball spit rate
		move.b	pattimm(a0),pattim(a0)
		andi.b	#$F,userflag(a0)

Gar_MakeFire:	; Routine 2
		subq.b	#1,pattim(a0) ; decrement timer
		bne.s	.nofire		; if time remains, branch

		move.b	pattimm(a0),pattim(a0) ; reset timer
		bsr.w	scronchk
		bne.s	.nofire
		bsr.w	actwkchk
		bne.s	.nofire
		_move.b	#kazari_act,actno(a1) ; load fireball object
		addq.b	#4,r_no0(a1) ; use Gar_FireBall routine
		move.w	xposi(a0),xposi(a1)
		move.w	yposi(a0),yposi(a1)
		move.b	actflg(a0),actflg(a1)
		move.b	cddat(a0),cddat(a1)

.nofire:
		rts
; ===========================================================================

Gar_FireBall:	; Routine 4
		addq.b	#2,r_no0(a0)
		move.b	#8,sprvs(a0)
		move.b	#8,sprhs(a0)
		move.l	#kazaripat,patbase(a0)
		move.w	#make_art_tile(ArtTile_LZ_Gargoyle,0,0),sproffset(a0)
		ori.b	#4,actflg(a0)
		move.b	#4,sprpri(a0)
		move.b	#$98,colino(a0)
		move.b	#8,sprhsize(a0)
		move.b	#2,patno(a0)
		addq.w	#8,yposi(a0)
		move.w	#$200,xspeed(a0)
		btst	#0,cddat(a0)	; is gargoyle facing left?
		bne.s	.noflip		; if not, branch
		neg.w	xspeed(a0)

.noflip:
		move.w	#sfx_Fireball,d0
		jsr	(soundset).l	; play lava ball sound

Gar_AniFire:	; Routine 6
		move.b	(v_framebyte).w,d0
		andi.b	#7,d0
		bne.s	.nochg
		bchg	#0,patno(a0)	; change every 8 frames

.nochg:
		bsr.w	speedset2
		btst	#0,cddat(a0) ; is fireball moving left?
		bne.s	.isright	; if not, branch
		moveq	#-8,d3
		bsr.w	emycol_l
		tst.w	d1
	if FixBugs
		bmi.s	.delete		; delete if the fireball hits a wall
	else
		bmi.w	frameout	; delete if the fireball hits a wall
	endif
		rts

.isright:
		moveq	#8,d3
		bsr.w	emycol_r
		tst.w	d1
	if FixBugs
		bmi.s	.delete
	else
		bmi.w	frameout
	endif
		rts

	if FixBugs
		; Avoid returning to Gargoyle to prevent display-and-delete
		; and double-delete bugs.
.delete:
		addq.l	#4,sp
		bra.w	frameout
	endif

; ---- end _incObj/62 Gargoyle.asm
kazaripat:	include	"_maps/Gargoyle.asm"	; disasm: Map_Gar
