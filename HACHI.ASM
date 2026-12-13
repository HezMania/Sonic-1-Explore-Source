; ===========================================================================
; HACHI.ASM
; Original file date 1991-04-19, ROM range 009E5C-00A1A3 (REV01)
; Layout per The Sonic Code Book, Appendix A (Module Map).
; ===========================================================================

; ---- begin _incObj/22 Buzz Bomber.asm
; ===========================================================================
; ---------------------------------------------------------------------------
; Object 22 - Buzz Bomber enemy (GHZ, MZ, SYZ)
; ---------------------------------------------------------------------------

hachi:	; disasm: BuzzBomber
		moveq	#0,d0
		move.b	r_no0(a0),d0
		move.w	Buzz_Index(pc,d0.w),d1
		jmp	Buzz_Index(pc,d1.w)
; ===========================================================================
Buzz_Index:	dc.w Buzz_Main-Buzz_Index
		dc.w Buzz_Action-Buzz_Index
		dc.w Buzz_Delete-Buzz_Index

buzz_timedelay = objoff_32
buzz_buzzstatus = objoff_34
buzz_parent = objoff_3C
; ===========================================================================

Buzz_Main:	; Routine 0
		addq.b	#2,r_no0(a0)
		move.l	#hachipat,patbase(a0)
		move.w	#make_art_tile(ArtTile_Buzz_Bomber,0,0),sproffset(a0)
		move.b	#4,actflg(a0)
		move.b	#3,sprpri(a0)
		move.b	#8,colino(a0)
		move.b	#$18,sprhsize(a0)

Buzz_Action:	; Routine 2
		moveq	#0,d0
		move.b	r_no1(a0),d0
		move.w	.index(pc,d0.w),d1
		jsr	.index(pc,d1.w)
		lea	(Ani_Buzz).l,a1
		bsr.w	patchg
		bra.w	frameoutchk
; ===========================================================================
.index:		dc.w .move-.index
		dc.w .chknearsonic-.index
; ===========================================================================

.move:
		subq.w	#1,buzz_timedelay(a0) ; subtract 1 from time delay
		bpl.s	.noflip		; if time remains, branch
		btst	#1,buzz_buzzstatus(a0) ; is Buzz Bomber near Sonic?
		bne.s	.fire		; if yes, branch
		addq.b	#2,r_no1(a0)
		move.w	#127,buzz_timedelay(a0) ; set time delay to just over 2 seconds
		move.w	#$400,xspeed(a0) ; move Buzz Bomber to the right
		move.b	#1,mstno(a0)	; use "flying" animation
		btst	#0,cddat(a0)	; is Buzz Bomber facing left?
		bne.s	.noflip		; if not, branch
		neg.w	xspeed(a0)	; move Buzz Bomber to the left

.noflip:
		rts
; ===========================================================================

.fire:
		bsr.w	actwkchk
		bne.s	.fail
		_move.b	#htama_act,actno(a1) ; load missile object
		move.w	xposi(a0),xposi(a1)
		move.w	yposi(a0),yposi(a1)
		addi.w	#$1C,yposi(a1)
		move.w	#$200,yspeed(a1) ; move missile downwards
		move.w	#$200,xspeed(a1) ; move missile to the right
	if FixBugs
		moveq	#$18-4,d0
	else
		move.w	#$18,d0
	endif
		btst	#0,cddat(a0)	; is Buzz Bomber facing left?
		bne.s	.noflip2	; if not, branch
		neg.w	d0
		neg.w	xspeed(a1)	; move missile to the left

.noflip2:
		add.w	d0,xposi(a1)
		move.b	cddat(a0),cddat(a1)
		move.w	#$E,buzz_timedelay(a1)
		move.l	a0,buzz_parent(a1)
		move.b	#1,buzz_buzzstatus(a0) ; set to "already fired" to prevent refiring
		move.w	#59,buzz_timedelay(a0)
		move.b	#2,mstno(a0)	; use "firing" animation

.fail:
		rts
; ===========================================================================

.chknearsonic:
		subq.w	#1,buzz_timedelay(a0) ; subtract 1 from time delay
		bmi.s	.chgdirection
		bsr.w	speedset2
		tst.b	buzz_buzzstatus(a0)
		bne.s	.keepgoing
		move.w	(v_player+xposi).w,d0
		sub.w	xposi(a0),d0
		bpl.s	.isleft
		neg.w	d0

.isleft:
		cmpi.w	#$60,d0		; is Buzz Bomber within $60 pixels of Sonic?
		bhs.s	.keepgoing	; if not, branch
		tst.b	actflg(a0)
		bpl.s	.keepgoing
		move.b	#2,buzz_buzzstatus(a0) ; set Buzz Bomber to "near Sonic"
		move.w	#29,buzz_timedelay(a0) ; set time delay to half a second
		bra.s	.stop
; ===========================================================================

.chgdirection:
		move.b	#0,buzz_buzzstatus(a0) ; set Buzz Bomber to "normal"
		bchg	#0,cddat(a0)	; change direction
		move.w	#59,buzz_timedelay(a0)

.stop:
		subq.b	#2,r_no1(a0)
		move.w	#0,xspeed(a0)	; stop Buzz Bomber moving
		move.b	#0,mstno(a0)	; use "hovering" animation

.keepgoing:
		rts
; ===========================================================================

Buzz_Delete:	; Routine 4
		bsr.w	frameout
		rts

; ---- end _incObj/22 Buzz Bomber.asm
; ---- begin _incObj/23 Buzz Bomber Missile.asm
; ---------------------------------------------------------------------------
; Object 23 - missile that Buzz Bomber throws
; ---------------------------------------------------------------------------

htama:	; disasm: Missile
		moveq	#0,d0
		move.b	r_no0(a0),d0
		move.w	Msl_Index(pc,d0.w),d1
		jmp	Msl_Index(pc,d1.w)
; ===========================================================================
Msl_Index:	dc.w Msl_Main-Msl_Index
		dc.w Msl_Animate-Msl_Index
		dc.w Msl_FromBuzz-Msl_Index
		dc.w Msl_Delete-Msl_Index
		dc.w Msl_FromNewt-Msl_Index

msl_parent = objoff_3C
; ===========================================================================

Msl_Main:	; Routine 0
		subq.w	#1,objoff_32(a0)
		bpl.s	Msl_ChkCancel
		addq.b	#2,r_no0(a0)
		move.l	#htamapat,patbase(a0)
		move.w	#make_art_tile(ArtTile_Buzz_Bomber,1,0),sproffset(a0)
		move.b	#4,actflg(a0)
		move.b	#3,sprpri(a0)
		move.b	#8,sprhsize(a0)
		andi.b	#3,cddat(a0)
		tst.b	userflag(a0)	; was object created by a Newtron?
		beq.s	Msl_Animate	; if not, branch

		move.b	#8,r_no0(a0) ; run "Msl_FromNewt" routine
		move.b	#$87,colino(a0)
		move.b	#1,mstno(a0)
		bra.s	Msl_Animate2
; ===========================================================================

Msl_Animate:	; Routine 2
		bsr.s	Msl_ChkCancel
	if FixBugs
		; Msl_ChkCancel can call DeleteObject, so we shouldn't queue
		; this object for display or update the animation state.
		; Failing to account for this results in a null pointer
		; dereference, which is harmless in Sonic 1 but will crash
		; Sonic 2. Fun fact: Sonic 2 REV00 has some leftover debug
		; code in its BuildSprites function for detecting this type
		; of bug.
		beq.s	Msl_ChkCancel.return
	endif
		lea	(Ani_Missile).l,a1
		bsr.w	patchg
		bra.w	actionsub

; ---------------------------------------------------------------------------
; Subroutine to check if the Buzz Bomber which fired the missile has been
; destroyed, and if it has, then cancel the missile
; ---------------------------------------------------------------------------
; ||||||||||||||| S U B R O U T I N E |||||||||||||||||||||||||||||||||||||||


Msl_ChkCancel:
		movea.l	msl_parent(a0),a1
		_cmpi.b	#yarare_act,actno(a1) ; has Buzz Bomber been destroyed?
	if FixBugs
		; This adds a return value so that we know if the object has
		; been freed.
		bne.s	.return
		bsr.s	Msl_Delete
		moveq	#0,d0

.return:
	else
		beq.s	Msl_Delete	; if yes, branch
	endif
		rts
; End of function Msl_ChkCancel

; ===========================================================================

Msl_FromBuzz:	; Routine 4
		btst	#7,cddat(a0)
		bne.s	.explode
		move.b	#$87,colino(a0)
		move.b	#1,mstno(a0)
		bsr.w	speedset2

	if FixBugs=0
		; Object should not call DisplaySprite and DeleteObject on
		; the same frame, or else cause a null-pointer dereference.
		lea	(Ani_Missile).l,a1
		bsr.w	patchg
		bsr.w	actionsub
	endif

		move.w	(scralim_down).w,d0
		addi.w	#$E0,d0
		cmp.w	yposi(a0),d0	; has object moved below the level boundary?
		blo.s	Msl_Delete	; if yes, branch

	if FixBugs
		lea	(Ani_Missile).l,a1
		bsr.w	patchg
		bra.w	actionsub
	else
		rts
	endif
; ===========================================================================

.explode:
		_move.b	#bakuha_act,actno(a0) ; change object to an explosion (Obj24)
		move.b	#0,r_no0(a0)
		bra.w	bakuha
; ===========================================================================

Msl_Delete:	; Routine 6
		bsr.w	frameout
		rts
; ===========================================================================

Msl_FromNewt:	; Routine 8
		tst.b	actflg(a0)
		bpl.s	Msl_Delete
		bsr.w	speedset2

Msl_Animate2:
		lea	(Ani_Missile).l,a1
		bsr.w	patchg
		bsr.w	actionsub
		rts

; ---- end _incObj/23 Buzz Bomber Missile.asm
		include	"_anim/Buzz Bomber.asm"
		include	"_anim/Buzz Bomber Missile.asm"
hachipat:	include	"_maps/Buzz Bomber.asm"	; disasm: Map_Buzz
htamapat:	include	"_maps/Buzz Bomber Missile.asm"	; disasm: Map_Missile
