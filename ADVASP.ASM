; ===========================================================================
; ADVASP.ASM
; Original file date 1991-04-28, ROM range 00ACA6-00B1A9 (REV01)
; Layout per The Sonic Code Book, Appendix A (Module Map).
; ===========================================================================


; ---- begin _incObj/0E Title Screen Sonic.asm
; ---------------------------------------------------------------------------
; Object 0E - Sonic on the title screen
; ---------------------------------------------------------------------------

advasp0:	; disasm: TitleSonic
		moveq	#0,d0
		move.b	r_no0(a0),d0
		move.w	TSon_Index(pc,d0.w),d1
	if CB_EarlyTitle
		jsr	TSon_Index(pc,d1.w)
		bra.w	actionsub
	else
		jmp	TSon_Index(pc,d1.w)
	endif
; ===========================================================================
TSon_Index:	dc.w TSon_Main-TSon_Index
		dc.w TSon_Delay-TSon_Index
		dc.w TSon_Move-TSon_Index
		dc.w TSon_Animate-TSon_Index
; ===========================================================================

TSon_Main:	; Routine 0
		addq.b	#2,r_no0(a0)
	if CB_EarlyTitle
		move.w	#$F8,xposi(a0)
		move.w	#$A0+12*8,vposi(a0)
	else
	if FixBugs
		; Fix title screen position
		; https://info.sonicretro.org/SCHG_How-to:Fix_the_Title_Screen_position_in_Sonic_1
		move.w	#$F0+8,xposi(a0)
	else
		move.w	#$F0,xposi(a0)
	endif
		move.w	#$DE,vposi(a0) ; position is fixed to screen
	endif
		move.l	#Map_TSon,patbase(a0)
		move.w	#make_art_tile(ArtTile_Title_Sonic,1,0),sproffset(a0)
	if CB_EarlyTitle
		clr.b	sprpri(a0)
	else
		move.b	#1,sprpri(a0)
	endif
		move.b	#29,pattimm(a0) ; set time delay to 0.5 seconds
		lea	(Ani_TSon).l,a1
		bsr.w	patchg

TSon_Delay:	;Routine 2
		subq.b	#1,pattimm(a0) ; subtract 1 from time delay
		bpl.s	.wait		; if time remains, branch
		addq.b	#2,r_no0(a0) ; go to next routine
	if CB_EarlyTitle
		rts
	else
		bra.w	actionsub
	endif

.wait:
		rts
; ===========================================================================

TSon_Move:	; Routine 4
		subq.w	#8,vposi(a0) ; move Sonic up
	if CB_EarlyTitle
		cmpi.w	#$A0,vposi(a0)
	else
		cmpi.w	#$96,vposi(a0)
	endif ; has Sonic reached final position?
		bne.s	.display	; if not, branch
		addq.b	#2,r_no0(a0)

.display:
	if CB_EarlyTitle
		rts
	else
		bra.w	actionsub
	endif

		rts
; ===========================================================================

TSon_Animate:	; Routine 6
		lea	(Ani_TSon).l,a1
		bsr.w	patchg
	if CB_EarlyTitle
		rts
	else
		bra.w	actionsub
	endif

		rts

; ---- end _incObj/0E Title Screen Sonic.asm
; ---- begin _incObj/0F Press Start and TM.asm
; ---------------------------------------------------------------------------
; Object 0F - "PRESS START BUTTON" and "TM" from title screen
; ---------------------------------------------------------------------------

advasp1:	; disasm: PSBTM
		moveq	#0,d0
		move.b	r_no0(a0),d0
		move.w	PSB_Index(pc,d0.w),d1
		jsr	PSB_Index(pc,d1.w)
		bra.w	actionsub
; ===========================================================================
PSB_Index:	dc.w PSB_Main-PSB_Index
		dc.w PSB_PrsStart-PSB_Index
		dc.w PSB_Exit-PSB_Index
; ===========================================================================

PSB_Main:	; Routine 0
		addq.b	#2,r_no0(a0)
	if FixBugs
		; Fix title screen position
		; https://info.sonicretro.org/SCHG_How-to:Fix_the_Title_Screen_position_in_Sonic_1
		move.w	#$D0+8,xposi(a0)
	else
		move.w	#$D0,xposi(a0)
	endif
		move.w	#$130,vposi(a0)
		move.l	#Map_PSB,patbase(a0)
		move.w	#make_art_tile(ArtTile_Title_Foreground,0,0),sproffset(a0)
		cmpi.b	#2,patno(a0)	; is object "PRESS START"?
		blo.s	PSB_PrsStart	; if yes, branch

		addq.b	#2,r_no0(a0)
		cmpi.b	#3,patno(a0)	; is the object "TM"?
		bne.s	PSB_Exit	; if not, branch

		move.w	#make_art_tile(ArtTile_Title_Trademark,1,0),sproffset(a0) ; "TM" specific code
	if FixBugs
		; Fix title screen position
		; https://info.sonicretro.org/SCHG_How-to:Fix_the_Title_Screen_position_in_Sonic_1
		move.w	#$170+8,xposi(a0)
	else
		move.w	#$170,xposi(a0)
	endif
		move.w	#$F8,vposi(a0)

PSB_Exit:	; Routine 4
		rts
; ===========================================================================

PSB_PrsStart:	; Routine 2
		lea	(Ani_PSBTM).l,a1
		bra.w	patchg	; "PRESS START" is animated

; ---- end _incObj/0F Press Start and TM.asm

		include	"_anim/Title Screen Sonic.asm"
		include	"_anim/Press Start and TM.asm"

; ---- begin _incObj/sub AnimateSprite.asm
; ---------------------------------------------------------------------------
; Subroutine to animate a sprite using an animation script
; ---------------------------------------------------------------------------

; ||||||||||||||| S U B R O U T I N E |||||||||||||||||||||||||||||||||||||||


patchg:	; disasm: AnimateSprite
		moveq	#0,d0
		move.b	mstno(a0),d0	; move animation number to d0
		cmp.b	obPrevAni(a0),d0 ; has animation changed?
		beq.s	Anim_Run	; if not, branch

		move.b	d0,obPrevAni(a0)
		move.b	#0,patcnt(a0) ; reset animation
		move.b	#0,pattim(a0) ; reset frame duration

Anim_Run:
		subq.b	#1,pattim(a0) ; subtract 1 from frame duration
		bpl.s	Anim_Wait	; if time remains, branch
		add.w	d0,d0
		adda.w	(a1,d0.w),a1	; jump to appropriate animation script
		move.b	(a1),pattim(a0) ; load frame duration
		moveq	#0,d1
		move.b	patcnt(a0),d1 ; load current frame number
		move.b	1(a1,d1.w),d0	; read sprite number from script
		bmi.s	Anim_End_FF	; if animation is complete, branch

Anim_Next:
		move.b	d0,d1
		andi.b	#$1F,d0
		move.b	d0,patno(a0)	; load sprite number
		move.b	cddat(a0),d0
		rol.b	#3,d1
		eor.b	d0,d1
		andi.b	#3,d1
		andi.b	#$FC,actflg(a0)
		or.b	d1,actflg(a0)
		addq.b	#1,patcnt(a0) ; next frame number

Anim_Wait:
		rts
; ===========================================================================

Anim_End_FF:
		addq.b	#1,d0		; is the end flag = $FF ?
		bne.s	Anim_End_FE	; if not, branch
		move.b	#0,patcnt(a0) ; restart the animation
		move.b	1(a1),d0	; read sprite number
		bra.s	Anim_Next
; ===========================================================================

Anim_End_FE:
		addq.b	#1,d0		; is the end flag = $FE ?
		bne.s	Anim_End_FD	; if not, branch
		move.b	2(a1,d1.w),d0	; read the next byte in the script
		sub.b	d0,patcnt(a0) ; jump back d0 bytes in the script
		sub.b	d0,d1
		move.b	1(a1,d1.w),d0	; read sprite number
		bra.s	Anim_Next
; ===========================================================================

Anim_End_FD:
		addq.b	#1,d0		; is the end flag = $FD ?
		bne.s	Anim_End_FC	; if not, branch
		move.b	2(a1,d1.w),mstno(a0) ; read next byte, run that animation

Anim_End_FC:
		addq.b	#1,d0		; is the end flag = $FC ?
		bne.s	Anim_End_FB	; if not, branch
		addq.b	#2,r_no0(a0) ; jump to next routine

Anim_End_FB:
		addq.b	#1,d0		; is the end flag = $FB ?
		bne.s	Anim_End_FA	; if not, branch
		move.b	#0,patcnt(a0) ; reset animation
		clr.b	r_no1(a0)	; reset 2nd routine counter

Anim_End_FA:
		addq.b	#1,d0		; is the end flag = $FA ?
		bne.s	Anim_End	; if not, branch
		addq.b	#2,r_no1(a0) ; jump to next routine

Anim_End:
		rts
; End of function AnimateSprite

; ---- end _incObj/sub AnimateSprite.asm

Map_PSB:	include	"_maps/Press Start and TM.asm"
Map_TSon:	include	"_maps/Title Screen Sonic.asm"
