; ===========================================================================
; SPACT.ASM
; Original file date 1991-04-29, ROM range 01C13A-01C7D9 (REV01)
; Layout per The Sonic Code Book, Appendix A (Module Map).
; ===========================================================================


; ---- begin _incObj/09 Sonic in Special Stage.asm
; ---------------------------------------------------------------------------
; Object 09 - Sonic (special stage)
; ---------------------------------------------------------------------------

play01:	; disasm: SonicSpecial
		tst.w	(editmode).w	; is debug mode being used?
		beq.s	Obj09_Normal	; if not, branch
		bsr.w	SS_FixCamera
		bra.w	edit
; ===========================================================================

Obj09_Normal:
		moveq	#0,d0
		move.b	r_no0(a0),d0
		move.w	Obj09_Index(pc,d0.w),d1
		jmp	Obj09_Index(pc,d1.w)
; ===========================================================================
Obj09_Index:	dc.w Obj09_Main-Obj09_Index
		dc.w Obj09_ChkDebug-Obj09_Index
		dc.w Obj09_ExitStage-Obj09_Index
		dc.w Obj09_Exit2-Obj09_Index
; ===========================================================================

Obj09_Main:	; Routine 0
		addq.b	#2,r_no0(a0)
		move.b	#$E,sprvs(a0)
		move.b	#7,sprhs(a0)
		move.l	#playpat,patbase(a0)
		move.w	#make_art_tile(ArtTile_Sonic,0,0),sproffset(a0)
		move.b	#4,actflg(a0)
		move.b	#0,sprpri(a0)
		move.b	#id_Roll,mstno(a0)
		bset	#2,cddat(a0)
		bset	#1,cddat(a0)

Obj09_ChkDebug:	; Routine 2
	if CB_TestStages
		tst.b	(cbSSActive).w
		bne.s	Obj09_NoDebug
	endif
		tst.w	(debugflag).w	; is debug mode cheat enabled?
		beq.s	Obj09_NoDebug	; if not, branch
		btst	#bitB,(v_jpadpress1).w ; is button B pressed?
		beq.s	Obj09_NoDebug	; if not, branch
		move.w	#1,(editmode).w ; change Sonic into a ring

Obj09_NoDebug:
		move.b	#0,objoff_30(a0)
		moveq	#0,d0
		move.b	cddat(a0),d0
		andi.w	#2,d0
		move.w	Obj09_Modes(pc,d0.w),d1
		jsr	Obj09_Modes(pc,d1.w)
		jsr	(playwrt).l
		jmp	(actionsub).l
; ===========================================================================
Obj09_Modes:	dc.w Obj09_OnWall-Obj09_Modes
		dc.w Obj09_InAir-Obj09_Modes
; ===========================================================================

Obj09_OnWall:
		bsr.w	Obj09_Jump
		bsr.w	Obj09_Move
		bsr.w	Obj09_Fall
		bra.s	Obj09_Display
; ===========================================================================

Obj09_InAir:
		bsr.w	nullsub_2
		bsr.w	Obj09_Move
		bsr.w	Obj09_Fall

Obj09_Display:
		bsr.w	Obj09_ChkItems
		bsr.w	Obj09_ChkItems2
		jsr	(speedset2).l
		bsr.w	SS_FixCamera
		move.w	(rotdir).w,d0
		add.w	(rotspd).w,d0
		move.w	d0,(rotdir).w
		jsr	(patchgmain).l
		rts

; ||||||||||||||| S U B R O U T I N E |||||||||||||||||||||||||||||||||||||||


Obj09_Move:
		btst	#bitL,(swdata).w ; is left being pressed?
		beq.s	Obj09_ChkRight	; if not, branch
		bsr.w	Obj09_MoveLeft

Obj09_ChkRight:
		btst	#bitR,(swdata).w ; is right being pressed?
		beq.s	loc_1BA78	; if not, branch
		bsr.w	Obj09_MoveRight

loc_1BA78:
		move.b	(swdata).w,d0
		andi.b	#btnL+btnR,d0
		bne.s	loc_1BAA8
		move.w	mspeed(a0),d0
		beq.s	loc_1BAA8
		bmi.s	loc_1BA9A
		subi.w	#$C,d0
		bcc.s	loc_1BA94
		move.w	#0,d0

loc_1BA94:
		move.w	d0,mspeed(a0)
		bra.s	loc_1BAA8
; ===========================================================================

loc_1BA9A:
		addi.w	#$C,d0
		bcc.s	loc_1BAA4
		move.w	#0,d0

loc_1BAA4:
		move.w	d0,mspeed(a0)

loc_1BAA8:
		move.b	(rotdir).w,d0
		addi.b	#$20,d0
		andi.b	#$C0,d0
		neg.b	d0
		jsr	(sinset).l
		muls.w	mspeed(a0),d1
		add.l	d1,xposi(a0)
		muls.w	mspeed(a0),d0
		add.l	d0,yposi(a0)
		movem.l	d0-d1,-(sp)
		move.l	yposi(a0),d2
		move.l	xposi(a0),d3
		bsr.w	sub_1BCE8
		beq.s	loc_1BAF2
		movem.l	(sp)+,d0-d1
		sub.l	d1,xposi(a0)
		sub.l	d0,yposi(a0)
		move.w	#0,mspeed(a0)
		rts
; ===========================================================================

loc_1BAF2:
		movem.l	(sp)+,d0-d1
		rts
; End of function Obj09_Move


; ||||||||||||||| S U B R O U T I N E |||||||||||||||||||||||||||||||||||||||


Obj09_MoveLeft:
		bset	#0,cddat(a0)
		move.w	mspeed(a0),d0
		beq.s	loc_1BB06
		bpl.s	loc_1BB1A

loc_1BB06:
		subi.w	#$C,d0
		cmpi.w	#-$800,d0
		bgt.s	loc_1BB14
		move.w	#-$800,d0

loc_1BB14:
		move.w	d0,mspeed(a0)
		rts
; ===========================================================================

loc_1BB1A:
		subi.w	#$40,d0
		bcc.s	loc_1BB22
	if CB_StageJump
		move.w	#-plstaspd,d0
	else
		nop	
	endif

loc_1BB22:
		move.w	d0,mspeed(a0)
		rts
; End of function Obj09_MoveLeft


; ||||||||||||||| S U B R O U T I N E |||||||||||||||||||||||||||||||||||||||


Obj09_MoveRight:
		bclr	#0,cddat(a0)
		move.w	mspeed(a0),d0
		bmi.s	loc_1BB48
		addi.w	#$C,d0
		cmpi.w	#$800,d0
		blt.s	loc_1BB42
		move.w	#$800,d0

loc_1BB42:
		move.w	d0,mspeed(a0)
		bra.s	locret_1BB54
; ===========================================================================

loc_1BB48:
		addi.w	#$40,d0
		bcc.s	loc_1BB50
	if CB_StageJump
		move.w	#plstaspd,d0
	else
		nop	
	endif

loc_1BB50:
		move.w	d0,mspeed(a0)

locret_1BB54:
		rts
; End of function Obj09_MoveRight


; ||||||||||||||| S U B R O U T I N E |||||||||||||||||||||||||||||||||||||||


Obj09_Jump:
		move.b	(v_jpadpress2).w,d0
		andi.b	#btnABC,d0	; is A, B or C pressed?
		beq.s	Obj09_NoJump	; if not, branch
		move.b	(rotdir).w,d0
		andi.b	#$FC,d0
		neg.b	d0
		subi.b	#$40,d0
		jsr	(sinset).l
		muls.w	#$680,d1
		asr.l	#8,d1
		move.w	d1,xspeed(a0)
		muls.w	#$680,d0
		asr.l	#8,d0
		move.w	d0,yspeed(a0)
		bset	#1,cddat(a0)
		move.w	#sfx_Jump,d0
		jsr	(soundset).l	; play jumping sound

Obj09_NoJump:
		rts
; End of function Obj09_Jump


; ||||||||||||||| S U B R O U T I N E |||||||||||||||||||||||||||||||||||||||


nullsub_2:
	if CB_StageJump
		; Fall through into the surviving variable jump routine.
	else
		rts
; End of function nullsub_2
	endif

; ===========================================================================
; ---------------------------------------------------------------------------
; unused subroutine to limit Sonic's upward vertical speed
; ---------------------------------------------------------------------------
		move.w	#-$400,d1
		cmp.w	yspeed(a0),d1
		ble.s	locret_1BBB4
		move.b	(swdata).w,d0
		andi.b	#btnABC,d0
		bne.s	locret_1BBB4
		move.w	d1,yspeed(a0)

locret_1BBB4:
		rts
; ---------------------------------------------------------------------------
; Subroutine to fix the camera on Sonic's position (special stage)
; ---------------------------------------------------------------------------

; ||||||||||||||| S U B R O U T I N E |||||||||||||||||||||||||||||||||||||||


SS_FixCamera:
		move.w	yposi(a0),d2
		move.w	xposi(a0),d3
		move.w	(scra_h_posit).w,d0
		subi.w	#$A0,d3
		bcs.s	loc_1BBCE
		sub.w	d3,d0
		sub.w	d0,(scra_h_posit).w

loc_1BBCE:
		move.w	(scra_v_posit).w,d0
		subi.w	#$70,d2
		bcs.s	locret_1BBDE
		sub.w	d2,d0
		sub.w	d0,(scra_v_posit).w

locret_1BBDE:
		rts
; End of function SS_FixCamera

; ===========================================================================

Obj09_ExitStage:
		addi.w	#$40,(rotspd).w
		cmpi.w	#$1800,(rotspd).w
		bne.s	loc_1BBF4
		move.b	#gamemd,(gmmode).w

loc_1BBF4:
		cmpi.w	#$3000,(rotspd).w
		blt.s	loc_1BC12
		move.w	#0,(rotspd).w
		move.w	#$4000,(rotdir).w
		addq.b	#2,r_no0(a0)
		move.w	#$3C,objoff_38(a0)

loc_1BC12:
		move.w	(rotdir).w,d0
		add.w	(rotspd).w,d0
		move.w	d0,(rotdir).w
		jsr	(patchgmain).l
		jsr	(playwrt).l
		bsr.w	SS_FixCamera
		jmp	(actionsub).l
; ===========================================================================

Obj09_Exit2:
		subq.w	#1,objoff_38(a0)
		bne.s	loc_1BC40
		move.b	#gamemd,(gmmode).w

loc_1BC40:
		jsr	(patchgmain).l
		jsr	(playwrt).l
		bsr.w	SS_FixCamera
		jmp	(actionsub).l

; ||||||||||||||| S U B R O U T I N E |||||||||||||||||||||||||||||||||||||||


Obj09_Fall:
		move.l	yposi(a0),d2
		move.l	xposi(a0),d3
		move.b	(rotdir).w,d0
		andi.b	#$FC,d0
		jsr	(sinset).l
		move.w	xspeed(a0),d4
		ext.l	d4
		asl.l	#8,d4
		muls.w	#$2A,d0
		add.l	d4,d0
		move.w	yspeed(a0),d4
		ext.l	d4
		asl.l	#8,d4
		muls.w	#$2A,d1
		add.l	d4,d1
		add.l	d0,d3
		bsr.w	sub_1BCE8
		beq.s	loc_1BCB0
		sub.l	d0,d3
		moveq	#0,d0
		move.w	d0,xspeed(a0)
		bclr	#1,cddat(a0)
		add.l	d1,d2
		bsr.w	sub_1BCE8
		beq.s	loc_1BCC6
		sub.l	d1,d2
		moveq	#0,d1
		move.w	d1,yspeed(a0)
		rts
; ===========================================================================

loc_1BCB0:
		add.l	d1,d2
		bsr.w	sub_1BCE8
		beq.s	loc_1BCD4
		sub.l	d1,d2
		moveq	#0,d1
		move.w	d1,yspeed(a0)
		bclr	#1,cddat(a0)

loc_1BCC6:
		asr.l	#8,d0
		asr.l	#8,d1
		move.w	d0,xspeed(a0)
		move.w	d1,yspeed(a0)
		rts
; ===========================================================================

loc_1BCD4:
		asr.l	#8,d0
		asr.l	#8,d1
		move.w	d0,xspeed(a0)
		move.w	d1,yspeed(a0)
		bset	#1,cddat(a0)
		rts
; End of function Obj09_Fall


; ||||||||||||||| S U B R O U T I N E |||||||||||||||||||||||||||||||||||||||


sub_1BCE8:
		lea	(v_ssbuffer1).l,a1
		moveq	#0,d4
		swap	d2
		move.w	d2,d4
		swap	d2
		addi.w	#$44,d4
		divu.w	#$18,d4
		mulu.w	#$80,d4
		adda.l	d4,a1
		moveq	#0,d4
		swap	d3
		move.w	d3,d4
		swap	d3
		addi.w	#$14,d4
		divu.w	#$18,d4
		adda.w	d4,a1
		moveq	#0,d5
		move.b	(a1)+,d4
		bsr.s	sub_1BD30
		move.b	(a1)+,d4
		bsr.s	sub_1BD30
		adda.w	#$7E,a1
		move.b	(a1)+,d4
		bsr.s	sub_1BD30
		move.b	(a1)+,d4
		bsr.s	sub_1BD30
		tst.b	d5
		rts
; End of function sub_1BCE8


; ||||||||||||||| S U B R O U T I N E |||||||||||||||||||||||||||||||||||||||


sub_1BD30:
		beq.s	locret_1BD44
		cmpi.b	#$28,d4
		beq.s	locret_1BD44
		cmpi.b	#$3A,d4
		blo.s	loc_1BD46
		cmpi.b	#$4B,d4
		bhs.s	loc_1BD46

locret_1BD44:
		rts
; ===========================================================================

loc_1BD46:
		move.b	d4,objoff_30(a0)
		move.l	a1,objoff_32(a0)
		moveq	#-1,d5
		rts
; End of function sub_1BD30


; ||||||||||||||| S U B R O U T I N E |||||||||||||||||||||||||||||||||||||||


Obj09_ChkItems:
		lea	(v_ssbuffer1).l,a1
		moveq	#0,d4
		move.w	yposi(a0),d4
		addi.w	#$50,d4
		divu.w	#$18,d4
		mulu.w	#$80,d4
		adda.l	d4,a1
		moveq	#0,d4
		move.w	xposi(a0),d4
		addi.w	#$20,d4
		divu.w	#$18,d4
		adda.w	d4,a1
		move.b	(a1),d4
		bne.s	Obj09_ChkCont
		tst.b	objoff_3A(a0)
		bne.w	Obj09_MakeGhostSolid
		moveq	#0,d4
		rts
; ===========================================================================

Obj09_ChkCont:
		cmpi.b	#$3A,d4		; is the item a ring?
		bne.s	Obj09_Chk1Up
		bsr.w	scrwkchk
		bne.s	Obj09_GetCont
		move.b	#1,(a2)
		move.l	a1,4(a2)

Obj09_GetCont:
		jsr	(ringgetsub).l
		cmpi.w	#50,(plring).w	; check if you have 50 rings
		blo.s	Obj09_NoCont
		bset	#0,(plring_f2).w
		bne.s	Obj09_NoCont
		addq.b	#1,(continue_suu).w ; add 1 to number of continues
		move.w	#sfx_Continue,d0
		jsr	(bgmset).l	; play extra continue sound

Obj09_NoCont:
		moveq	#0,d4
		rts
; ===========================================================================

Obj09_Chk1Up:
		cmpi.b	#$28,d4		; is the item an extra life?
		bne.s	Obj09_ChkEmer
		bsr.w	scrwkchk
		bne.s	Obj09_Get1Up
		move.b	#3,(a2)
		move.l	a1,4(a2)

Obj09_Get1Up:
		addq.b	#1,(pl_suu).w	; add 1 to number of lives
		addq.b	#1,(pl_suu_f).w ; update the lives counter
		move.w	#bgm_ExtraLife,d0
		jsr	(bgmset).l	; play extra life music
		moveq	#0,d4
		rts
; ===========================================================================

Obj09_ChkEmer:
		cmpi.b	#$3B,d4		; is the item an emerald?
		blo.s	Obj09_ChkGhost
		cmpi.b	#$40,d4
		bhi.s	Obj09_ChkGhost
		bsr.w	scrwkchk
		bne.s	Obj09_GetEmer
		move.b	#5,(a2)
		move.l	a1,4(a2)

Obj09_GetEmer:
		cmpi.b	#6,(chaoscnt).w ; do you have all the emeralds?
		beq.s	Obj09_NoEmer	; if yes, branch
		subi.b	#$3B,d4
		moveq	#0,d0
		move.b	(chaoscnt).w,d0
		lea	(chaosflag).w,a2
		move.b	d4,(a2,d0.w)
		addq.b	#1,(chaoscnt).w ; add 1 to number of emeralds

Obj09_NoEmer:
		move.w	#bgm_Emerald,d0
		jsr	(soundset).l ; play emerald music
		moveq	#0,d4
		rts
; ===========================================================================

Obj09_ChkGhost:
		cmpi.b	#$41,d4		; is the item a ghost block?
		bne.s	Obj09_ChkGhostTag
		move.b	#1,objoff_3A(a0)	; mark the ghost block as "passed"

Obj09_ChkGhostTag:
		cmpi.b	#$4A,d4		; is the item a switch for ghost blocks?
		bne.s	Obj09_NoGhost
		cmpi.b	#1,objoff_3A(a0)	; have the ghost blocks been passed?
		bne.s	Obj09_NoGhost	; if not, branch
		move.b	#2,objoff_3A(a0)	; mark the ghost blocks as "solid"

Obj09_NoGhost:
		moveq	#-1,d4
		rts
; ===========================================================================

Obj09_MakeGhostSolid:
		cmpi.b	#2,objoff_3A(a0)	; is the ghost marked as "solid"?
		bne.s	Obj09_GhostNotSolid ; if not, branch
		lea	(v_ssblockbuffer).l,a1
		moveq	#(v_ssblockbuffer_end-v_ssblockbuffer)/$80-1,d1

Obj09_GhostLoop2:
		moveq	#$40-1,d2

Obj09_GhostLoop:
		cmpi.b	#$41,(a1)	; is the item a ghost block?
		bne.s	Obj09_NoReplace	; if not, branch
		move.b	#$2C,(a1)	; replace ghost block with a solid block

Obj09_NoReplace:
		addq.w	#1,a1
		dbf	d2,Obj09_GhostLoop
		lea	$40(a1),a1
		dbf	d1,Obj09_GhostLoop2

Obj09_GhostNotSolid:
		clr.b	objoff_3A(a0)
		moveq	#0,d4
		rts
; End of function Obj09_ChkItems


; ||||||||||||||| S U B R O U T I N E |||||||||||||||||||||||||||||||||||||||


Obj09_ChkItems2:
		move.b	objoff_30(a0),d0
		bne.s	Obj09_ChkBumper
		subq.b	#1,objoff_36(a0)
		bpl.s	loc_1BEA0
		move.b	#0,objoff_36(a0)

loc_1BEA0:
		subq.b	#1,objoff_37(a0)
		bpl.s	locret_1BEAC
		move.b	#0,objoff_37(a0)

locret_1BEAC:
		rts
; ===========================================================================

Obj09_ChkBumper:
		cmpi.b	#$25,d0		; is the item a bumper?
		bne.s	Obj09_GOAL
		move.l	objoff_32(a0),d1
		subi.l	#$FF0001,d1
		move.w	d1,d2
		andi.w	#$7F,d1
		mulu.w	#$18,d1
		subi.w	#$14,d1
		lsr.w	#7,d2
		andi.w	#$7F,d2
		mulu.w	#$18,d2
		subi.w	#$44,d2
		sub.w	xposi(a0),d1
		sub.w	yposi(a0),d2
		jsr	(atan).l
		jsr	(sinset).l
		muls.w	#-$700,d1
		asr.l	#8,d1
		move.w	d1,xspeed(a0)
		muls.w	#-$700,d0
		asr.l	#8,d0
		move.w	d0,yspeed(a0)
		bset	#1,cddat(a0)
		bsr.w	scrwkchk
		bne.s	Obj09_BumpSnd
		move.b	#2,(a2)
		move.l	objoff_32(a0),d0
		subq.l	#1,d0
		move.l	d0,4(a2)

Obj09_BumpSnd:
		move.w	#sfx_Bumper,d0
		jmp	(soundset).l	; play bumper sound
; ===========================================================================

Obj09_GOAL:
		cmpi.b	#$27,d0		; is the item a "GOAL"?
		bne.s	Obj09_UPblock
	if CB_StageRetry
		tst.w	(demoflag).w
		bne.s	.exit
		btst	#bitUp,(swdata).w
		beq.s	.exit
		move.b	#1,objoff_3E(a0)	; defer until action returns
		rts
.exit:
	endif
		addq.b	#2,r_no0(a0) ; run routine "Obj09_ExitStage"
		move.w	#sfx_SSGoal,d0
		jsr	(soundset).l	; play "GOAL" sound
		rts
; ===========================================================================

Obj09_UPblock:
		cmpi.b	#$29,d0		; is the item an "UP" block?
		bne.s	Obj09_DOWNblock
		tst.b	objoff_36(a0)
		bne.w	Obj09_NoGlass
		move.b	#$1E,objoff_36(a0)
		btst	#6,(rotspd+1).w
		beq.s	Obj09_UPsnd
		asl.w	(rotspd).w	; increase stage rotation speed
		movea.l	objoff_32(a0),a1
		subq.l	#1,a1
		move.b	#$2A,(a1)	; change item to a "DOWN" block

Obj09_UPsnd:
		move.w	#sfx_SSItem,d0
		jmp	(soundset).l	; play up/down sound
; ===========================================================================

Obj09_DOWNblock:
		cmpi.b	#$2A,d0		; is the item a "DOWN" block?
		bne.s	Obj09_Rblock
		tst.b	objoff_36(a0)
		bne.w	Obj09_NoGlass
		move.b	#$1E,objoff_36(a0)
		btst	#6,(rotspd+1).w
		bne.s	Obj09_DOWNsnd
		asr.w	(rotspd).w	; reduce stage rotation speed
		movea.l	objoff_32(a0),a1
		subq.l	#1,a1
		move.b	#$29,(a1)	; change item to an "UP" block

Obj09_DOWNsnd:
		move.w	#sfx_SSItem,d0
		jmp	(soundset).l	; play up/down sound
; ===========================================================================

Obj09_Rblock:
		cmpi.b	#$2B,d0		; is the item an "R" block?
		bne.s	Obj09_ChkGlass
		tst.b	objoff_37(a0)
		bne.w	Obj09_NoGlass
		move.b	#$1E,objoff_37(a0)
		bsr.w	scrwkchk
		bne.s	Obj09_RevStage
		move.b	#4,(a2)
		move.l	objoff_32(a0),d0
		subq.l	#1,d0
		move.l	d0,4(a2)

Obj09_RevStage:
		neg.w	(rotspd).w	; reverse stage rotation
		move.w	#sfx_SSItem,d0
		jmp	(soundset).l	; play sound
; ===========================================================================

Obj09_ChkGlass:
		cmpi.b	#$2D,d0		; is the item a glass block?
		beq.s	Obj09_Glass	; if yes, branch
		cmpi.b	#$2E,d0
		beq.s	Obj09_Glass
		cmpi.b	#$2F,d0
		beq.s	Obj09_Glass
		cmpi.b	#$30,d0
		bne.s	Obj09_NoGlass	; if not, branch

Obj09_Glass:
		bsr.w	scrwkchk
		bne.s	Obj09_GlassSnd
		move.b	#6,(a2)
		movea.l	objoff_32(a0),a1
		subq.l	#1,a1
		move.l	a1,4(a2)
		move.b	(a1),d0
		addq.b	#1,d0		; change glass type when touched
		cmpi.b	#$30,d0
		bls.s	Obj09_GlassUpdate ; if glass is still there, branch
		clr.b	d0		; remove the glass block when it's destroyed

Obj09_GlassUpdate:
		move.b	d0,4(a2)	; update the stage layout

Obj09_GlassSnd:
		move.w	#sfx_SSGlass,d0
		jmp	(soundset).l	; play glass block sound
; ===========================================================================

Obj09_NoGlass:
		rts
; End of function Obj09_ChkItems2

; ---- end _incObj/09 Sonic in Special Stage.asm

; ---- begin _incObj/10.asm
; ---------------------------------------------------------------------------
; Object 10 - blank
; ---------------------------------------------------------------------------

	if CB_Pose
; PHOTO's pose controls on top of the current level. Keep a separate $40-byte
; sprite on the 68k RAM stack, not in a live object slot. Only redraw the pose.
CBPhoto:
		lea	-actwide(sp),sp
		movea.l	sp,a0
		moveq	#actwide/4-1,d0
.clear:
		clr.l	(a0)+
		dbf	d0,.clear
		movea.l	sp,a0
		move.b	#play02_act,actno(a0)
		move.b	#4,actflg(a0)
		move.l	#playpat,patbase(a0)
		move.w	#make_art_tile(ArtTile_Sonic,0,0),sproffset(a0)
		move.b	#$18,sprhsize(a0)
		move.b	#id_Wait,objoff_30(a0)
		move.b	#$FF,obPrevAni(a0)
		move.w	(scra_h_posit).w,d0
		addi.w	#160,d0
		move.w	d0,xposi(a0)
		move.w	(scra_v_posit).w,d0
		addi.w	#112,d0
		move.w	d0,yposi(a0)
		clr.b	(v_jpadpress1).w
.frame:
		movea.l	sp,a0
	if CB_PhotoStages
		tst.b	(photoflag).w
		beq.s	.solo
		jsr	(CBPhotoObjects).l
		movea.l	sp,a0
.solo:
	endif
		bsr.w	play02
		jsr	(patset).l
		move.b	#$C,(int_flg).w	; input, water palette and graphics, no HUD clock
		jsr	(sync).l
	if CB_PhotoStages
		tst.b	(photoflag).w
		beq.s	.viewer
		btst	#bitStart,(v_jpadpress1).w
		bne.s	.title
		btst	#bitA,(v_jpadpress1).w
		beq.s	.frame
		jsr	(CBPhotoNext).l
		bra.s	.leave
.title:
		move.b	#advamd,(gmmode).w
		clr.b	(plflag).w
.leave:
		lea	actwide(sp),sp
		clr.b	(v_jpadpress1).w
		rts
.viewer:
	endif
		btst	#bitStart,(v_jpadpress1).w
		beq.s	.frame
		lea	actwide(sp),sp
		clr.b	(v_jpadpress1).w	; consume Start before pause
		lea	(v_player).w,a0
		move.b	#$FF,(playpatno).w
		jmp	(playwrt).l
	endif

play02:	; disasm: Obj10
	if CB_Pose
; SPACT:751-830. One pixel per tick, B cycles both flips. Store the
; selected pose apart from mstno because some scripts chain into others.
		move.b	(swdata1).w,d0
		move.w	xposi(a0),d1
		sub.w	(scra_h_posit).w,d1
		btst	#bitL,d0
		beq.s	.right
		cmpi.w	#16,d1
		bls.s	.right
		subq.w	#1,xposi(a0)
.right:
		btst	#bitR,d0
		beq.s	.up
		cmpi.w	#304,d1
		bhs.s	.up
		addq.w	#1,xposi(a0)
.up:
		move.w	yposi(a0),d1
		sub.w	(scra_v_posit).w,d1
		btst	#bitUp,d0
		beq.s	.down
		cmpi.w	#24,d1
		bls.s	.down
		subq.w	#1,yposi(a0)
.down:
		btst	#bitDn,d0
		beq.s	.keys
		cmpi.w	#200,d1
		bhs.s	.keys
		addq.w	#1,yposi(a0)
.keys:
		move.b	(v_jpadpress1).w,d0
	if CB_PhotoStep
; Tap B+C together for a single pose, or to reverse in the raw frame list.
; A+B freezes/resumes playback. Ordinary B alone still flips the sprite.
		btst	#bitB,(swdata1).w
		beq.s	.normalKeys
		btst	#bitA,d0
		beq.s	.stepCheck
		bchg	#0,objoff_34(a0)
		bra.w	.draw
.stepCheck:
		btst	#bitC,d0
		beq.s	.normalKeys
		tst.b	objoff_32(a0)
		beq.s	.stepAnim
		subq.b	#1,patno(a0)
		bne.w	.draw
		move.b	#82,patno(a0)
		bra.w	.draw
.stepAnim:
		move.b	#1,objoff_34(a0)
		clr.b	pattim(a0)
		bra.s	.animate
.normalKeys:
		tst.b	objoff_34(a0)
		beq.s	.unfrozen
		andi.b	#btnABC,d0
		beq.w	.draw
.unfrozen:
	endif
		btst	#bitB,d0
		beq.s	.mode
		addq.b	#1,objoff_30+1(a0)
		andi.b	#3,objoff_30+1(a0)
.mode:
		btst	#bitA,d0
		beq.s	.select
		bchg	#0,objoff_32(a0)
		move.b	#1,patno(a0)
		move.b	#$FF,obPrevAni(a0)
		clr.b	objoff_33(a0)
.select:
		tst.b	objoff_32(a0)
		bne.s	.frames
		btst	#bitC,d0
		beq.s	.animate
		addq.b	#1,objoff_30(a0)
		cmpi.b	#24,objoff_30(a0)
		bls.s	.animate
		clr.b	objoff_30(a0)
.animate:
		move.b	objoff_30(a0),mstno(a0)
		move.w	#$300,mspeed(a0)
		cmpi.b	#id_Run,mstno(a0)
		beq.s	.fast
		cmpi.b	#id_Roll2,mstno(a0)
		bne.s	.update
.fast:
		move.w	#$700,mspeed(a0)
.update:
		jsr	(patchgmain).l
		bra.s	.draw
.frames:
		; PLAYER:2123-2128, frames 01..82. Tap to step, hold to cycle.
		btst	#bitC,(swdata1).w
		beq.s	.draw
		btst	#bitC,d0
		bne.s	.step
		subq.b	#1,objoff_33(a0)
		bpl.s	.draw
.step:
		move.b	#7,objoff_33(a0)
		addq.b	#1,patno(a0)
		cmpi.b	#82,patno(a0)
		bls.s	.draw
		move.b	#1,patno(a0)
.draw:
		andi.b	#$FC,actflg(a0)
		move.b	objoff_30+1(a0),d0
		or.b	d0,actflg(a0)
		jsr	(playwrt).l
		jmp	(actionsub).l
	else
		rts
	endif

; ---- end _incObj/10.asm
