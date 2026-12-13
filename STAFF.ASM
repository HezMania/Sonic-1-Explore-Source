; ===========================================================================
; STAFF.ASM
; Original file date 1991-05-01, ROM range 017A10-017EAB (REV01)
; Layout per The Sonic Code Book, Appendix A (Module Map).
; ===========================================================================


; ---- begin _incObj/8A Credits.asm
; ---------------------------------------------------------------------------
; Object 8A - "SONIC TEAM PRESENTS" and credits
; ---------------------------------------------------------------------------

staff:	; disasm: CreditsText
		moveq	#0,d0
		move.b	r_no0(a0),d0
		move.w	Cred_Index(pc,d0.w),d1
		jmp	Cred_Index(pc,d1.w)
; ===========================================================================
Cred_Index:	dc.w Cred_Main-Cred_Index
		dc.w Cred_Display-Cred_Index
; ===========================================================================

Cred_Main:	; Routine 0
		addq.b	#2,r_no0(a0)
		move.w	#$120,xposi(a0)
		move.w	#$F0,vposi(a0)
		move.l	#Map_Cred,patbase(a0)
		move.w	#make_art_tile(ArtTile_Credits_Font,0,0),sproffset(a0)
		move.w	(enddemono).w,d0 ; load credits index number
		move.b	d0,patno(a0)	; display appropriate sprite
		move.b	#0,actflg(a0)
		move.b	#0,sprpri(a0)

		cmpi.b	#advamd,(gmmode).w ; is the mode #4 (title screen)?
		bne.s	Cred_Display	; if not, branch

		move.w	#make_art_tile(ArtTile_Sonic_Team_Font,0,0),sproffset(a0)
		move.b	#$A,patno(a0)	; display "SONIC TEAM PRESENTS"
		tst.b	(f_creditscheat).w ; is hidden credits cheat on?
		beq.s	Cred_Display	; if not, branch
		cmpi.b	#btnABC+btnDn,(swdata1).w ; is A+B+C+Down being pressed? ($72)
		bne.s	Cred_Display	; if not, branch
		move.w	#cWhite,(colorwk2+$40).w ; 3rd palette, 1st entry = white
		move.w	#$880,(colorwk2+$42).w ; 3rd palette, 2nd entry = cyan
		jmp	(frameout).l
; ===========================================================================

Cred_Display:	; Routine 2
		jmp	(actionsub).l

; ---- end _incObj/8A Credits.asm
Map_Cred:	include	"_maps/Credits.asm"
