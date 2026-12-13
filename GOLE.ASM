; ===========================================================================
; GOLE.ASM
; Original file date 1991-04-28, ROM range 00F1B4-00F40F (REV01)
; Layout per The Sonic Code Book, Appendix A (Module Map).
; ===========================================================================


; ---- begin _incObj/0D Signpost.asm ; includes "GotThroughAct" subroutine
; ---------------------------------------------------------------------------
; Object 0D - signpost at the end of a level
; ---------------------------------------------------------------------------

gole:	; disasm: Signpost
		moveq	#0,d0
		move.b	r_no0(a0),d0
		move.w	Sign_Index(pc,d0.w),d1
		jsr	Sign_Index(pc,d1.w)
		lea	(Ani_Sign).l,a1
		bsr.w	patchg
		bsr.w	actionsub
		out_of_range.w	frameout
		rts
; ===========================================================================
Sign_Index:	dc.w Sign_Main-Sign_Index
		dc.w Sign_Touch-Sign_Index
		dc.w Sign_Spin-Sign_Index
		dc.w Sign_SonicRun-Sign_Index
		dc.w Sign_Exit-Sign_Index

spintime = objoff_30		; time for signpost to spin
sparkletime = objoff_32		; time between sparkles
sparkle_id = objoff_34		; counter to keep track of sparkles
; ===========================================================================

Sign_Main:	; Routine 0
		addq.b	#2,r_no0(a0)
		move.l	#golepat,patbase(a0)
		move.w	#make_art_tile(ArtTile_Signpost,0,0),sproffset(a0)
		move.b	#4,actflg(a0)
		move.b	#$18,sprhsize(a0)
		move.b	#4,sprpri(a0)

Sign_Touch:	; Routine 2
		move.w	(v_player+xposi).w,d0
		sub.w	xposi(a0),d0
		bcs.s	.notouch
		cmpi.w	#$20,d0		; is Sonic within $20 pixels of the signpost?
		bhs.s	.notouch	; if not, branch
		move.w	#sfx_Signpost,d0
		jsr	(bgmset).l	; play signpost sound
		clr.b	(pltime_f).w	; stop time counter
		move.w	(scralim_right).w,(scralim_left).w ; lock screen position
		addq.b	#2,r_no0(a0)

.notouch:
		rts
; ===========================================================================

Sign_Spin:	; Routine 4
		subq.w	#1,spintime(a0)	; subtract 1 from spin time
		bpl.s	.chksparkle	; if time remains, branch
		move.w	#60,spintime(a0) ; set spin cycle time to 1 second
		addq.b	#1,mstno(a0)	; next spin cycle
		cmpi.b	#3,mstno(a0)	; have 3 spin cycles completed?
		bne.s	.chksparkle	; if not, branch
		addq.b	#2,r_no0(a0)

.chksparkle:
		subq.w	#1,sparkletime(a0) ; subtract 1 from time delay
		bpl.s	.fail		; if time remains, branch
		move.w	#$B,sparkletime(a0) ; set time between sparkles to $B frames
		moveq	#0,d0
		move.b	sparkle_id(a0),d0 ; get sparkle id
		addq.b	#2,sparkle_id(a0) ; increment sparkle counter
		andi.b	#$E,sparkle_id(a0)
		lea	Sign_SparkPos(pc,d0.w),a2 ; load sparkle position data
		bsr.w	actwkchk
		bne.s	.fail
		_move.b	#ring_act,actno(a1)	; load rings object
		move.b	#id_Ring_Sparkle,r_no0(a1) ; jump to ring sparkle subroutine
		move.b	(a2)+,d0
		ext.w	d0
		add.w	xposi(a0),d0
		move.w	d0,xposi(a1)
		move.b	(a2)+,d0
		ext.w	d0
		add.w	yposi(a0),d0
		move.w	d0,yposi(a1)
		move.l	#ringpat,patbase(a1)
		move.w	#make_art_tile(ArtTile_Ring,1,0),sproffset(a1)
		move.b	#4,actflg(a1)
		move.b	#2,sprpri(a1)
		move.b	#8,sprhsize(a1)

.fail:
		rts
; ===========================================================================
Sign_SparkPos:	dc.b -$18,-$10		; x-position, y-position
		dc.b	8,   8
		dc.b -$10,   0
		dc.b  $18,  -8
		dc.b	0,  -8
		dc.b  $10,   0
		dc.b -$18,   8
		dc.b  $18, $10
; ===========================================================================

Sign_SonicRun:	; Routine 6
	if CB_ProtoRingWarp
		cmpi.b	#backto_act,(actwk07).w
		beq.w	locret_ECEE	; wait for the temporary warp
	endif
		tst.w	(editmode).w	; is debug mode on?
		bne.w	locret_ECEE	; if yes, branch
	if FixBugs
		; This function's checks are a mess, creating an edgecase where it's
		; possible for the player to avoid having their controls locked by
		; jumping at the right side of the screen just as the score tally
		; appears.
		tst.b	(v_player+actno).w	; Check if Sonic's object has been deleted (because he entered the giant ring)
		beq.s	loc_EC86
		btst	#1,(v_player+cddat).w
		bne.w	locret_ECEE
	else
		btst	#1,(v_player+cddat).w
		bne.s	loc_EC70
	endif
		move.b	#1,(plautoflag).w ; lock controls
		move.w	#btnR<<8,(swdata).w ; make Sonic run to the right
	if FixBugs=0
loc_EC70:
		tst.b	(v_player+actno).w	; Check if Sonic's object has been deleted (because he entered the giant ring)
		beq.s	loc_EC86
	endif
		move.w	(v_player+xposi).w,d0
		move.w	(scralim_right).w,d1
		addi.w	#$128,d1
		cmp.w	d1,d0
		blo.s	locret_ECEE

loc_EC86:
		addq.b	#2,r_no0(a0)


; ---------------------------------------------------------------------------
; Subroutine to set up bonuses at the end of an act
; ---------------------------------------------------------------------------

; ||||||||||||||| S U B R O U T I N E |||||||||||||||||||||||||||||||||||||||


goleset:	; disasm: GotThroughAct
		tst.b	(v_endcard).w
		bne.s	locret_ECEE
		move.w	(scralim_right).w,(scralim_left).w
		clr.b	(plpower_m).w	; disable invincibility
		clr.b	(pltime_f).w	; stop time counter
		move.b	#stclear_act,(v_endcard).w
		moveq	#plcid_TitleCard,d0
		jsr	(divdevset2).l	; load title card patterns
		move.b	#1,(bonus_f).w
		moveq	#0,d0
		move.b	(v_timemin).w,d0
		mulu.w	#60,d0		; convert minutes to seconds
		moveq	#0,d1
		move.b	(v_timesec).w,d1
		add.w	d1,d0		; add up your time
		divu.w	#15,d0		; divide by 15
		moveq	#$14,d1
		cmp.w	d1,d0		; is time 5 minutes or higher?
		blo.s	.hastimebonus	; if not, branch
		move.w	d1,d0		; use minimum time bonus (0)

.hastimebonus:
		add.w	d0,d0
		move.w	TimeBonuses(pc,d0.w),(timebonus).w ; set time bonus
		move.w	(plring).w,d0	; load number of rings
		mulu.w	#10,d0		; multiply by 10
		move.w	d0,(ringbonus).w ; set ring bonus
		move.w	#bgm_GotThrough,d0
		jsr	(soundset).l	; play "Sonic got through" music

locret_ECEE:
		rts
; End of function GotThroughAct

; ===========================================================================
	if CB_OldTimeBonus
; Code Book: the old table, GOLE.ASM:157-158 (timebonustbl after GAME.ASM's end)
TimeBonuses:	dc.w 5000, 1000, 500, 400, 300, 300, 200, 200, 100, 100
		dc.w 100, 100, 50, 50, 50, 50, 10, 10, 10, 10, 0
	else
TimeBonuses:	dc.w 5000, 5000, 1000, 500, 400, 400, 300, 300,	200, 200
		dc.w 200, 200, 100, 100, 100, 100, 50, 50, 50, 50, 0
	endif
; ===========================================================================

Sign_Exit:	; Routine 8
		rts

; ---- end _incObj/0D Signpost.asm
		include	"_anim/Signpost.asm"
golepat:	include	"_maps/Signpost.asm"	; disasm: Map_Sign
