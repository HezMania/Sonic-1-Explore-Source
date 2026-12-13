; ===========================================================================
; BRYUKA.ASM
; Original file date 1991-04-17, ROM range 01031E-010483 (REV01)
; Layout per The Sonic Code Book, Appendix A (Module Map).
; ===========================================================================


; ---- begin _incObj/51 Smashable Green Block.asm
; ---------------------------------------------------------------------------
; Object 51 - smashable green block (MZ)
; ---------------------------------------------------------------------------

bryuka:	; disasm: SmashBlock
		moveq	#0,d0
		move.b	r_no0(a0),d0
		move.w	Smab_Index(pc,d0.w),d1
		jsr	Smab_Index(pc,d1.w)
		bra.w	frameoutchk
; ===========================================================================
Smab_Index:	dc.w Smab_Main-Smab_Index
		dc.w Smab_Solid-Smab_Index
		dc.w Smab_Points-Smab_Index
; ===========================================================================

Smab_Main:	; Routine 0
		addq.b	#2,r_no0(a0)
		move.l	#bryukapat,patbase(a0)
		move.w	#make_art_tile(ArtTile_MZ_Block,2,0),sproffset(a0)
		move.b	#4,actflg(a0)
		move.b	#$10,sprhsize(a0)
		move.b	#4,sprpri(a0)
		move.b	userflag(a0),patno(a0)

Smab_Solid:	; Routine 2

sonicAniFrame = objoff_32		; Sonic's current animation number
.count = objoff_34		; number of blocks hit + previous stuff

		move.w	(emyscorecnt).w,objoff_34(a0)
		move.b	(v_player+mstno).w,sonicAniFrame(a0) ; load Sonic's animation number
		move.w	#$1B,d1
		move.w	#$10,d2
		move.w	#$11,d3
		move.w	xposi(a0),d4
		bsr.w	atariridesub
		btst	#3,cddat(a0)	; has Sonic landed on the block?
		bne.s	.smash		; if yes, branch

.notspinning:
		rts
; ===========================================================================

.smash:
		cmpi.b	#id_Roll,sonicAniFrame(a0) ; is Sonic rolling/jumping?
		bne.s	.notspinning	; if not, branch
		move.w	.count(a0),(emyscorecnt).w
		bset	#2,cddat(a1)
		move.b	#$E,sprvs(a1)
		move.b	#7,sprhs(a1)
		move.b	#id_Roll,mstno(a1) ; make Sonic roll
		move.w	#-$300,yspeed(a1) ; rebound Sonic
		bset	#1,cddat(a1)
		bclr	#3,cddat(a1)
		move.b	#2,r_no0(a1)
		bclr	#3,cddat(a0)
		clr.b	obSolid(a0)
		move.b	#1,patno(a0)
		lea	(Smab_Speeds).l,a4 ; load broken fragment speed data
		moveq	#3,d1		; set number of fragments to 4
		move.w	#$38,d2
		bsr.w	breakgosub
		bsr.w	actwkchk
		bne.s	Smab_Points
		_move.b	#tensuu_act,actno(a1) ; load points object
		move.w	xposi(a0),xposi(a1)
		move.w	yposi(a0),yposi(a1)
		move.w	(emyscorecnt).w,d2
		addq.w	#2,(emyscorecnt).w ; increment bonus counter
		cmpi.w	#6,d2		; have fewer than 3 blocks broken?
		blo.s	.bonus		; if yes, branch
		moveq	#6,d2		; set cap for points

.bonus:
		moveq	#0,d0
		move.w	Smab_Scores(pc,d2.w),d0
		cmpi.w	#$20,(emyscorecnt).w ; have 16 blocks been smashed?
		blo.s	.givepoints	; if not, branch
		move.w	#1000,d0	; give higher points for 16th block
		moveq	#10,d2

.givepoints:
		jsr	(scoreup).l
		lsr.w	#1,d2
		move.b	d2,patno(a1)

Smab_Points:	; Routine 4
		bsr.w	speedset2
		addi.w	#$38,yspeed(a0)
	if FixBugs=0
		; Objects should not call DisplaySprite and DeleteObject on
		; the same frame or else cause a null-pointer dereference.
		bsr.w	actionsub
	endif
		tst.b	actflg(a0)
		bpl.w	frameout
	if FixBugs
		bra.w	actionsub
	else
		rts
	endif
; ===========================================================================
Smab_Speeds:	dc.w -$200, -$200	; x-speed, y-speed
		dc.w -$100, -$100
		dc.w $200, -$200
		dc.w $100, -$100

Smab_Scores:	dc.w 10, 20, 50, 100

; ---- end _incObj/51 Smashable Green Block.asm
bryukapat:	include	"_maps/Smashable Green Block.asm"	; disasm: Map_Smab
