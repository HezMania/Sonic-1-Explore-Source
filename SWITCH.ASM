; ===========================================================================
; SWITCH.ASM
; Original file date 1990-11-30, ROM range 008EDC-008FB1 (REV01)
; Layout per The Sonic Code Book, Appendix A (Module Map).
; ===========================================================================


; ---- begin _incObj/1D Unused Switch.asm
; ---------------------------------------------------------------------------
; Object 1D - switch that activates when Sonic touches it
; (this is not used anywhere in the game)
; ---------------------------------------------------------------------------

switch:	; disasm: MagicSwitch
		moveq	#0,d0
		move.b	r_no0(a0),d0
		move.w	Swi_Index(pc,d0.w),d1
		jmp	Swi_Index(pc,d1.w)
; ===========================================================================
Swi_Index:	dc.w Swi_Main-Swi_Index
		dc.w Swi_Action-Swi_Index
		dc.w Swi_Delete-Swi_Index

swi_origY = objoff_30		; original y-axis position
; ===========================================================================

Swi_Main:	; Routine 0
		addq.b	#2,r_no0(a0)
		move.l	#Map_Swi,patbase(a0)
	if CB_SwitchDoor
		move.w	#make_art_tile(ArtTile_Level,2,0)-9,sproffset(a0)
	else
		move.w	#make_art_tile(ArtTile_Level,2,0),sproffset(a0)
	endif
		move.b	#4,actflg(a0)
		move.w	yposi(a0),swi_origY(a0) ; save position on y-axis
		move.b	#$10,sprhsize(a0)
		move.b	#5,sprpri(a0)

Swi_Action:	; Routine 2
	if CB_SwitchDoor
; Each switch releases its own contact. Multiple switches may share a gate.
		tst.b	objoff_32(a0)
		beq.s	.check
		clr.b	objoff_32(a0)
		subq.w	#1,(cbDoorSwitch).w
.check:
	endif
		move.w	swi_origY(a0),yposi(a0) ; restore position on y-axis
		move.w	#$10,d1
		bsr.w	Swi_ChkTouch	; check if Sonic touches the switch
		beq.s	Swi_ChkDel	; if not, branch

		addq.w	#2,yposi(a0)	; move object 2 pixels
		moveq	#1,d0
	if CB_SwitchDoor
		move.b	d0,objoff_32(a0)
		add.w	d0,(cbDoorSwitch).w
	else
		move.w	d0,(switchflag).w
	endif	; set switch 0 as "pressed"

Swi_ChkDel:
		bsr.w	actionsub
		out_of_range.w	Swi_Delete
		rts
; ===========================================================================

Swi_Delete:	; Routine 4
	if CB_SwitchDoor
		tst.b	objoff_32(a0)
		beq.s	.gone
		subq.w	#1,(cbDoorSwitch).w
.gone:
	endif
		bsr.w	frameout
		rts

; ---------------------------------------------------------------------------
; Subroutine to check if Sonic touches the object
; ---------------------------------------------------------------------------

; ||||||||||||||| S U B R O U T I N E |||||||||||||||||||||||||||||||||||||||


Swi_ChkTouch:
		lea	(v_player).w,a1
		move.w	xposi(a1),d0
		sub.w	xposi(a0),d0
		add.w	d1,d0
		bmi.s	Swi_NoTouch
		add.w	d1,d1
		cmp.w	d1,d0
		bhs.s	Swi_NoTouch
		move.w	yposi(a1),d2
		move.b	sprvs(a1),d1
		ext.w	d1
		add.w	d2,d1
		move.w	yposi(a0),d0
		subi.w	#$10,d0
		sub.w	d1,d0
		bhi.s	Swi_NoTouch
		cmpi.w	#-$10,d0
		blo.s	Swi_NoTouch
		moveq	#-1,d0		; Sonic has touched it
		rts
; ===========================================================================

Swi_NoTouch:
		moveq	#0,d0		; Sonic hasn't touched it
		rts
; End of function Swi_ChkTouch

; ---- end _incObj/1D Unused Switch.asm
Map_Swi:	include	"_maps/Unused Switch.asm"
