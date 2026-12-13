; ===========================================================================
; MUSI.ASM
; Original file date 1991-04-10, ROM range 00FCA6-00FE91 (REV01)
; Layout per The Sonic Code Book, Appendix A (Module Map).
; ===========================================================================


; ---- begin _incObj/40 Moto Bug.asm ; includes "_incObj/sub RememberState.asm"
; ---------------------------------------------------------------------------
; Object 40 - Moto Bug enemy (GHZ)
; ---------------------------------------------------------------------------

musi:	; disasm: MotoBug
		moveq	#0,d0
		move.b	r_no0(a0),d0
		move.w	Moto_Index(pc,d0.w),d1
		jmp	Moto_Index(pc,d1.w)
; ===========================================================================
Moto_Index:	dc.w Moto_Main-Moto_Index
		dc.w Moto_Action-Moto_Index
		dc.w Moto_Animate-Moto_Index
		dc.w Moto_Delete-Moto_Index
; ===========================================================================

Moto_Main:	; Routine 0
		move.l	#musipat,patbase(a0)
		move.w	#make_art_tile(ArtTile_Moto_Bug,0,0),sproffset(a0)
		move.b	#4,actflg(a0)
		move.b	#4,sprpri(a0)
		move.b	#$14,sprhsize(a0)
		tst.b	mstno(a0)	; is object a smoke trail?
		bne.s	.smoke		; if yes, branch
		move.b	#$E,sprvs(a0)
		move.b	#8,sprhs(a0)
		move.b	#$C,colino(a0)
		bsr.w	ObjectFall
		jsr	(emycol_d).l
		tst.w	d1
		bpl.s	.notonfloor
		add.w	d1,yposi(a0)	; match object's position with the floor
		move.w	#0,yspeed(a0)
		addq.b	#2,r_no0(a0) ; goto Moto_Action next
		bchg	#0,cddat(a0)

.notonfloor:
		rts
; ===========================================================================

.smoke:
		addq.b	#4,r_no0(a0) ; goto Moto_Animate next
		bra.w	Moto_Animate
; ===========================================================================

Moto_Action:	; Routine 2
		moveq	#0,d0
		move.b	r_no1(a0),d0
		move.w	Moto_ActIndex(pc,d0.w),d1
		jsr	Moto_ActIndex(pc,d1.w)
		lea	(Ani_Moto).l,a1
		bsr.w	patchg

; ---- begin _incObj/sub RememberState.asm ; Moto_Action terminates in this file
; ---------------------------------------------------------------------------
; Subroutine to remember whether an object is destroyed/collected
; ---------------------------------------------------------------------------

frameoutchk:	; disasm: RememberState
		out_of_range.w	.offscreen
		bra.w	actionsub

.offscreen:
		lea	(flagworkcnt).w,a2
		moveq	#0,d0
		move.b	cdsts(a0),d0
		beq.s	.delete
		bclr	#7,2(a2,d0.w)

.delete:
		bra.w	frameout

; ---- end _incObj/sub RememberState.asm

; ===========================================================================
Moto_ActIndex:	dc.w .move-Moto_ActIndex
		dc.w .findfloor-Moto_ActIndex

.time = objoff_30
.smokedelay = objoff_33
; ===========================================================================

.move:
		subq.w	#1,.time(a0)	; subtract 1 from pause time
		bpl.s	.wait		; if time remains, branch
		addq.b	#2,r_no1(a0)
		move.w	#-$100,xspeed(a0) ; move object to the left
		move.b	#1,mstno(a0)
		bchg	#0,cddat(a0)
		bne.s	.wait
		neg.w	xspeed(a0)	; change direction

.wait:
		rts
; ===========================================================================

.findfloor:
		bsr.w	speedset2
		jsr	(emycol_d).l
		cmpi.w	#-8,d1
		blt.s	.pause
		cmpi.w	#$C,d1
		bge.s	.pause
		add.w	d1,yposi(a0)	; match object's position with the floor
		subq.b	#1,.smokedelay(a0)
		bpl.s	.nosmoke
		move.b	#$F,.smokedelay(a0)
		bsr.w	actwkchk
		bne.s	.nosmoke
		_move.b	#musi_act,actno(a1) ; load exhaust smoke object
		move.w	xposi(a0),xposi(a1)
		move.w	yposi(a0),yposi(a1)
		move.b	cddat(a0),cddat(a1)
		move.b	#2,mstno(a1)

.nosmoke:
		rts

.pause:
		subq.b	#2,r_no1(a0)
		move.w	#59,.time(a0)	; set pause time to 1 second
		move.w	#0,xspeed(a0)	; stop the object moving
		move.b	#0,mstno(a0)
		rts
; ===========================================================================

Moto_Animate:	; Routine 4
		lea	(Ani_Moto).l,a1
		bsr.w	patchg
		bra.w	actionsub
; ===========================================================================

Moto_Delete:	; Routine 6
		bra.w	frameout

; ---- end _incObj/40 Moto Bug.asm
		include	"_anim/Moto Bug.asm"
musipat:	include	"_maps/Moto Bug.asm"	; disasm: Map_Moto
