; ===========================================================================
; ZONE.ASM
; Original file date 1991-05-09, ROM range 00C990-00D4B5 (REV01)
; Layout per The Sonic Code Book, Appendix A (Module Map).
; ===========================================================================


; ---- begin _incObj/34 Title Cards.asm
; ---------------------------------------------------------------------------
; Object 34 - zone title cards
; ---------------------------------------------------------------------------

zone:	; disasm: TitleCard
	if CB_CardMusic
		tst.b	objoff_34(a0)
		beq.s	.noSong
		subq.b	#1,objoff_35(a0)
		bpl.s	.noSong
		moveq	#0,d0
		move.b	objoff_34(a0),d0
		clr.b	objoff_34(a0)	; first component only, once
		jsr	(bgmset).l
.noSong:
	endif
		moveq	#0,d0
		move.b	r_no0(a0),d0
		move.w	Card_Index(pc,d0.w),d1
		jmp	Card_Index(pc,d1.w)
; ===========================================================================
Card_Index:	dc.w Card_CheckSBZ3-Card_Index
		dc.w Card_ChkPos-Card_Index
		dc.w Card_Wait-Card_Index
		dc.w Card_Wait-Card_Index

card_mainX = objoff_30		; position for card to display on
card_finalX = objoff_32		; position for card to finish on
; ===========================================================================

Card_CheckSBZ3:	; Routine 0
		movea.l	a0,a1
		moveq	#0,d0
		move.b	(stageno).w,d0
		cmpi.w	#(id_LZ<<8)+3,(stageno).w ; check if level is SBZ 3
		bne.s	Card_CheckFZ
		moveq	#5,d0		; load title card number 5 (SBZ)

Card_CheckFZ:
		move.w	d0,d2
		cmpi.w	#(id_SBZ<<8)+2,(stageno).w ; check if level is FZ
		bne.s	Card_LoadConfig
		moveq	#6,d0		; load title card number 6 (FZ)
		moveq	#$B,d2		; use "FINAL" mappings

Card_LoadConfig:
		lea	(Card_ConData).l,a3
		lsl.w	#4,d0
		adda.w	d0,a3
		lea	(Card_ItemData).l,a2
		moveq	#3,d1

Card_Loop:
		_move.b	#zone_act,actno(a1)
		move.w	(a3),xposi(a1)	; load start x-position
		move.w	(a3)+,card_finalX(a1) ; load finish x-position (same as start)
		move.w	(a3)+,card_mainX(a1) ; load main x-position
		move.w	(a2)+,vposi(a1)
		move.b	(a2)+,r_no0(a1)
		move.b	(a2)+,d0
		bne.s	Card_ActNumber
		move.b	d2,d0

Card_ActNumber:
		cmpi.b	#7,d0
		bne.s	Card_MakeSprite
		add.b	(v_act).w,d0
		cmpi.b	#3,(v_act).w
		bne.s	Card_MakeSprite
		subq.b	#1,d0

Card_MakeSprite:
	if CB_TestZone
; Use the resident title-card letters and indicate which of the two starts
; is active. Keep the four objects and their travel/exit logic unchanged.
		tst.b	(cbTestZoneMode).w
		beq.s	.normal
		cmpi.b	#2,d1
		blo.s	.number
		moveq	#15,d0
		sub.b	d1,d0
		bra.s	.normal
.number:
		tst.b	d1
		beq.s	.normal
		moveq	#6,d0
		add.b	(cbTestZoneMode).w,d0
.normal:
	endif
		move.b	d0,patno(a1)	; display frame number d0
		move.l	#Map_Card,patbase(a1)
		move.w	#make_art_tile(ArtTile_Title_Card,0,1),sproffset(a1)
		move.b	#$78,sprhsize(a1)
		move.b	#0,actflg(a1)
		move.b	#0,sprpri(a1)
		move.w	#60,pattim(a1) ; set time delay to 1 second
		lea	actwide(a1),a1	; next object
		dbf	d1,Card_Loop	; repeat sequence another 3 times

Card_ChkPos:	; Routine 2
		moveq	#$10,d1		; set horizontal speed
		move.w	card_mainX(a0),d0
		cmp.w	xposi(a0),d0	; has item reached the target position?
		beq.s	Card_NoMove	; if yes, branch
		bge.s	Card_Move
		neg.w	d1

Card_Move:
		add.w	d1,xposi(a0)	; change item's position

Card_NoMove:
		move.w	xposi(a0),d0
		bmi.s	locret_C3D8
		cmpi.w	#$200,d0	; has item moved beyond $200 on x-axis?
		bhs.s	locret_C3D8	; if yes, branch
		bra.w	actionsub
; ===========================================================================

locret_C3D8:
		rts
; ===========================================================================

Card_Wait:	; Routine 4/6
		tst.w	pattim(a0)	; is time remaining zero?
		beq.s	Card_ChkPos2	; if yes, branch
		subq.w	#1,pattim(a0) ; subtract 1 from time
		bra.w	actionsub
; ===========================================================================

Card_ChkPos2:
		tst.b	actflg(a0)
		bpl.s	Card_ChangeArt
		moveq	#$20,d1
		move.w	card_finalX(a0),d0
		cmp.w	xposi(a0),d0	; has item reached the finish position?
		beq.s	Card_ChangeArt	; if yes, branch
		bge.s	Card_Move2
		neg.w	d1

Card_Move2:
		add.w	d1,xposi(a0)	; change item's position
		move.w	xposi(a0),d0
		bmi.s	locret_C412
		cmpi.w	#$200,d0	; has item moved beyond $200 on x-axis?
		bhs.s	locret_C412	; if yes, branch
		bra.w	actionsub
; ===========================================================================

locret_C412:
		rts
; ===========================================================================

Card_ChangeArt:
		cmpi.b	#4,r_no0(a0)
		bne.s	Card_Delete
		moveq	#plcid_Explode,d0
		jsr	(divdevset).l	; load explosion patterns
		moveq	#0,d0
		move.b	(stageno).w,d0
		addi.w	#plcid_GHZAnimals,d0
		jsr	(divdevset).l	; load animal patterns

Card_Delete:
		bra.w	frameout
; ===========================================================================
Card_ItemData:	dc.w $D0	; y-axis position
		dc.b 2,	0	; routine number, frame number (changes)
		dc.w $E4
		dc.b 2,	6
		dc.w $EA
		dc.b 2,	7
		dc.w $E0
		dc.b 2,	$A
; ---------------------------------------------------------------------------
; Title card configuration data
; Format:
; 4 bytes per item (YYYY XXXX)
; 4 items per level (GREEN HILL, ZONE, ACT X, oval)
; ---------------------------------------------------------------------------
Card_ConData:	dc.w 0,	$120, $FEFC, $13C, $414, $154, $214, $154 ; GHZ
		dc.w 0,	$120, $FEF4, $134, $40C, $14C, $20C, $14C ; LZ
		dc.w 0,	$120, $FEE0, $120, $3F8, $138, $1F8, $138 ; MZ
		dc.w 0,	$120, $FEFC, $13C, $414, $154, $214, $154 ; SLZ
		dc.w 0,	$120, $FF04, $144, $41C, $15C, $21C, $15C ; SYZ
		dc.w 0,	$120, $FF04, $144, $41C, $15C, $21C, $15C ; SBZ
		dc.w 0,	$120, $FEE4, $124, $3EC, $3EC, $1EC, $12C ; FZ
; ===========================================================================

; ---- end _incObj/34 Title Cards.asm
; ---- begin _incObj/39 Game Over.asm
; ---------------------------------------------------------------------------
; Object 39 - "GAME OVER" and "TIME OVER"
; ---------------------------------------------------------------------------

gameover:	; disasm: GameOverCard
		moveq	#0,d0
		move.b	r_no0(a0),d0
		move.w	Over_Index(pc,d0.w),d1
		jmp	Over_Index(pc,d1.w)
; ===========================================================================
Over_Index:	dc.w Over_ChkPLC-Over_Index
		dc.w Over_Move-Over_Index
		dc.w Over_Wait-Over_Index
; ===========================================================================

Over_ChkPLC:	; Routine 0
		tst.l	(divdevwk).w ; are the pattern load cues empty?
		beq.s	Over_Main	; if yes, branch
		rts
; ===========================================================================

Over_Main:
		addq.b	#2,r_no0(a0)
		move.w	#$50,xposi(a0)	; set x-position
		btst	#0,patno(a0)	; is the object "OVER"?
		beq.s	Over_1stWord	; if not, branch
		move.w	#$1F0,xposi(a0)	; set x-position for "OVER"

Over_1stWord:
		move.w	#$F0,vposi(a0)
		move.l	#Map_Over,patbase(a0)
		move.w	#make_art_tile(ArtTile_Game_Over,0,1),sproffset(a0)
		move.b	#0,actflg(a0)
		move.b	#0,sprpri(a0)

Over_Move:	; Routine 2
		moveq	#$10,d1		; set horizontal speed
		cmpi.w	#$120,xposi(a0)	; has item reached its target position?
		beq.s	Over_SetWait	; if yes, branch
		bcs.s	Over_UpdatePos
		neg.w	d1

Over_UpdatePos:
		add.w	d1,xposi(a0)	; change item's position
		bra.w	actionsub
; ===========================================================================

Over_SetWait:
		move.w	#720,pattim(a0) ; set time delay to 12 seconds
		addq.b	#2,r_no0(a0)
		rts
; ===========================================================================

Over_Wait:	; Routine 4
		move.b	(v_jpadpress1).w,d0
		andi.b	#btnABC,d0	; is button A, B or C pressed?
		bne.s	Over_ChgMode	; if yes, branch
		btst	#0,patno(a0)
		bne.s	Over_Display
		tst.w	pattim(a0)	; has time delay reached zero?
		beq.s	Over_ChgMode	; if yes, branch
		subq.w	#1,pattim(a0) ; subtract 1 from time delay
		bra.w	actionsub
; ===========================================================================

Over_ChgMode:
		tst.b	(pltimeover_f).w	; is time over flag set?
		bne.s	Over_ResetLvl	; if yes, branch
		move.b	#continuemd,(gmmode).w ; set mode to $14 (continue screen)
		tst.b	(continue_suu).w	; do you have any continues?
		bne.s	Over_Display	; if yes, branch
		move.b	#logomd,(gmmode).w ; set mode to 0 (Sega screen)
		bra.s	Over_Display
; ===========================================================================

Over_ResetLvl:
		if Revision<>0
			clr.l	(pltime_s).w
		endif
		move.w	#1,(gameflag).w ; restart level

Over_Display:
		bra.w	actionsub

; ---- end _incObj/39 Game Over.asm
; ---- begin _incObj/3A Got Through Card.asm
; ---------------------------------------------------------------------------
; Object 3A - "SONIC GOT THROUGH" title card
; ---------------------------------------------------------------------------

stclear:	; disasm: GotThroughCard
		moveq	#0,d0
		move.b	r_no0(a0),d0
		move.w	Got_Index(pc,d0.w),d1
		jmp	Got_Index(pc,d1.w)
; ===========================================================================
Got_Index:	dc.w Got_ChkPLC-Got_Index
		dc.w Got_Move-Got_Index
		dc.w Got_Wait-Got_Index
		dc.w Got_TimeBonus-Got_Index
		dc.w Got_Wait-Got_Index
		dc.w Got_NextLevel-Got_Index
		dc.w Got_Wait-Got_Index
		dc.w Got_Move2-Got_Index
		dc.w loc_C766-Got_Index

got_mainX = objoff_30		; position for card to display on
got_finalX = objoff_32		; position for card to finish on
; ===========================================================================

Got_ChkPLC:	; Routine 0
		tst.l	(divdevwk).w ; are the pattern load cues empty?
		beq.s	Got_Main	; if yes, branch
		rts
; ===========================================================================

Got_Main:
		movea.l	a0,a1
		lea	(Got_Config).l,a2
		moveq	#6,d1

Got_Loop:
		_move.b	#stclear_act,actno(a1)
		move.w	(a2),xposi(a1)	; load start x-position
		move.w	(a2)+,got_finalX(a1) ; load finish x-position (same as start)
		move.w	(a2)+,got_mainX(a1) ; load main x-position
		move.w	(a2)+,vposi(a1) ; load y-position
		move.b	(a2)+,r_no0(a1)
		move.b	(a2)+,d0
		cmpi.b	#6,d0
		bne.s	loc_C5CA
		add.b	(v_act).w,d0	; add act number to frame number

loc_C5CA:
		move.b	d0,patno(a1)
		move.l	#Map_Got,patbase(a1)
		move.w	#make_art_tile(ArtTile_Title_Card,0,1),sproffset(a1)
		move.b	#0,actflg(a1)
		lea	actwide(a1),a1
		dbf	d1,Got_Loop	; repeat 6 times

Got_Move:	; Routine 2
		moveq	#$10,d1		; set horizontal speed
		move.w	got_mainX(a0),d0
		cmp.w	xposi(a0),d0	; has item reached its target position?
		beq.s	loc_C61A	; if yes, branch
		bge.s	Got_ChgPos
		neg.w	d1

Got_ChgPos:
		add.w	d1,xposi(a0)	; change item's position

loc_C5FE:
		move.w	xposi(a0),d0
		bmi.s	locret_C60E
		cmpi.w	#$200,d0	; has item moved beyond $200 on x-axis?
		bhs.s	locret_C60E	; if yes, branch
		bra.w	actionsub
; ===========================================================================

locret_C60E:
		rts
; ===========================================================================

loc_C610:
		move.b	#$E,r_no0(a0)
		bra.w	Got_Move2
; ===========================================================================

loc_C61A:
		cmpi.b	#$E,(v_endcardring+r_no0).w
		beq.s	loc_C610
		cmpi.b	#4,patno(a0)
		bne.s	loc_C5FE
		addq.b	#2,r_no0(a0)
		move.w	#180,pattim(a0) ; set time delay to 3 seconds

Got_Wait:	; Routine 4, 8, $C
		subq.w	#1,pattim(a0) ; subtract 1 from time delay
		bne.s	Got_Display
		addq.b	#2,r_no0(a0)

Got_Display:
		bra.w	actionsub
; ===========================================================================

Got_TimeBonus:	; Routine 6
		bsr.w	actionsub
		move.b	#1,(bonus_f).w ; set time/ring bonus update flag
		moveq	#0,d0
		tst.w	(timebonus).w	; is time bonus = zero?
		beq.s	Got_RingBonus	; if yes, branch
		addi.w	#10,d0		; add 10 to score
		subi.w	#10,(timebonus).w ; subtract 10 from time bonus

Got_RingBonus:
		tst.w	(ringbonus).w	; is ring bonus = zero?
		beq.s	Got_ChkBonus	; if yes, branch
		addi.w	#10,d0		; add 10 to score
		subi.w	#10,(ringbonus).w ; subtract 10 from ring bonus

Got_ChkBonus:
		tst.w	d0		; is there any bonus?
		bne.s	Got_AddBonus	; if yes, branch
		move.w	#sfx_Cash,d0
		jsr	(soundset).l	; play "ker-ching" sound
		addq.b	#2,r_no0(a0)
		cmpi.w	#(id_SBZ<<8)+1,(stageno).w
		bne.s	Got_SetDelay
		addq.b	#4,r_no0(a0)

Got_SetDelay:
		move.w	#180,pattim(a0) ; set time delay to 3 seconds

locret_C692:
		rts
; ===========================================================================

Got_AddBonus:
		jsr	(scoreup).l
		move.b	(v_vbla_byte).w,d0
		andi.b	#3,d0
		bne.s	locret_C692
		move.w	#sfx_Switch,d0
		jmp	(soundset).l	; play "blip" sound
; ===========================================================================

Got_NextLevel:	; Routine $A
		move.b	(stageno).w,d0
		andi.w	#7,d0
		lsl.w	#3,d0
		move.b	(v_act).w,d1
		andi.w	#3,d1
		add.w	d1,d1
		add.w	d1,d0
		move.w	LevelOrder(pc,d0.w),d0 ; load level from level order array
		move.w	d0,(stageno).w	; set level number
		tst.w	d0
		bne.s	Got_ChkSS
		move.b	#logomd,(gmmode).w
		bra.s	Got_Display2
; ===========================================================================

Got_ChkSS:
		clr.b	(plflag).w	; clear lamppost counter
		tst.b	(specflag).w	; has Sonic jumped into a giant ring?
		beq.s	loc_C6EA	; if not, branch
		move.b	#spgamemd,(gmmode).w ; set game mode to Special Stage (10)
		bra.s	Got_Display2
; ===========================================================================

loc_C6EA:
		move.w	#1,(gameflag).w ; restart level

Got_Display2:
		bra.w	actionsub
; ===========================================================================
; ---------------------------------------------------------------------------
; Level order array
; ---------------------------------------------------------------------------
LevelOrder:
; ---- begin _inc/LevelOrder.asm
; ===========================================================================
; ---------------------------------------------------------------------------
; Level order array
; ---------------------------------------------------------------------------

		; Green Hill Zone
		dc.b id_GHZ, 1	; Act 1
		dc.b id_GHZ, 2	; Act 2
		dc.b id_MZ, 0	; Act 3
		dc.b 0, 0

		; Labyrinth Zone
		dc.b id_LZ, 1	; Act 1
		dc.b id_LZ, 2	; Act 2
		dc.b id_SLZ, 0	; Act 3
		dc.b id_SBZ, 2	; Scrap Brain Zone Act 3

		; Marble Zone
		dc.b id_MZ, 1	; Act 1
		dc.b id_MZ, 2	; Act 2
		dc.b id_SYZ, 0	; Act 3
		dc.b 0, 0

		; Star Light Zone
		dc.b id_SLZ, 1	; Act 1
		dc.b id_SLZ, 2	; Act 2
		dc.b id_SBZ, 0	; Act 3
		dc.b 0, 0

		; Spring Yard Zone
		dc.b id_SYZ, 1	; Act 1
		dc.b id_SYZ, 2	; Act 2
		dc.b id_LZ, 0	; Act 3
		dc.b 0, 0

		; Scrap Brain Zone
		dc.b id_SBZ, 1	; Act 1
		dc.b id_LZ, 3	; Act 2
		dc.b 0, 0	; Final Zone
		dc.b 0, 0
		even

		zonewarning LevelOrder,8

; ---- end _inc/LevelOrder.asm

; ===========================================================================

Got_Move2:	; Routine $E
		moveq	#$20,d1		; set horizontal speed
		move.w	got_finalX(a0),d0
		cmp.w	xposi(a0),d0	; has item reached its finish position?
		beq.s	Got_SBZ2	; if yes, branch
		bge.s	Got_ChgPos2
		neg.w	d1

Got_ChgPos2:
		add.w	d1,xposi(a0)	; change item's position
		move.w	xposi(a0),d0
		bmi.s	locret_C748
		cmpi.w	#$200,d0	; has item moved beyond $200 on x-axis?
		bhs.s	locret_C748	; if yes, branch
		bra.w	actionsub
; ===========================================================================

locret_C748:
		rts
; ===========================================================================

Got_SBZ2:
		cmpi.b	#4,patno(a0)
		bne.w	frameout
		addq.b	#2,r_no0(a0)
		clr.b	(plautoflag).w	; unlock controls
		move.w	#bgm_FZ,d0
		jmp	(bgmset).l	; play FZ music
; ===========================================================================

loc_C766:	; Routine $10
		addq.w	#2,(scralim_right).w
		cmpi.w	#$2100,(scralim_right).w
		beq.w	frameout
		rts
; ===========================================================================
		;    x-start, x-main, y-main,
		;    routine, frame number

Got_Config:	dc.w 4,		$124,	$BC			; "SONIC HAS"
		dc.b 				2,	0

		dc.w -$120,	$120,	$D0			; "PASSED"
		dc.b 				2,	1

		dc.w $40C,	$14C,	$D6			; "ACT" 1/2/3
		dc.b 				2,	6

		dc.w $520,	$120,	$EC			; score
		dc.b 				2,	2

		dc.w $540,	$120,	$FC			; time bonus
		dc.b 				2,	3

		dc.w $560,	$120,	$10C			; ring bonus
		dc.b 				2,	4

		dc.w $20C,	$14C,	$CC			; oval
		dc.b 				2,	5

; ---- end _incObj/3A Got Through Card.asm
; ---- begin _incObj/7E Special Stage Results.asm
; ---------------------------------------------------------------------------
; Object 7E - special stage results screen
; ---------------------------------------------------------------------------

spclear:	; disasm: SSResult
		moveq	#0,d0
		move.b	r_no0(a0),d0
		move.w	SSR_Index(pc,d0.w),d1
		jmp	SSR_Index(pc,d1.w)
; ===========================================================================
SSR_Index:	dc.w SSR_ChkPLC-SSR_Index
		dc.w SSR_Move-SSR_Index
		dc.w SSR_Wait-SSR_Index
		dc.w SSR_RingBonus-SSR_Index
		dc.w SSR_Wait-SSR_Index
		dc.w SSR_Exit-SSR_Index
		dc.w SSR_Wait-SSR_Index
		dc.w SSR_Continue-SSR_Index
		dc.w SSR_Wait-SSR_Index
		dc.w SSR_Exit-SSR_Index
		dc.w loc_C91A-SSR_Index

ssr_mainX = objoff_30		; position for card to display on
; ===========================================================================

SSR_ChkPLC:	; Routine 0
		tst.l	(divdevwk).w ; are the pattern load cues empty?
		beq.s	SSR_Main	; if yes, branch
		rts
; ===========================================================================

SSR_Main:
		movea.l	a0,a1
		lea	(SSR_Config).l,a2
		moveq	#3,d1
		cmpi.w	#50,(plring).w	; do you have 50 or more rings?
		blo.s	SSR_Loop	; if no, branch
		addq.w	#1,d1		; if yes, add 1 to d1 (number of sprites)

SSR_Loop:
		_move.b	#spclear_act,actno(a1)
		move.w	(a2)+,xposi(a1)	; load start x-position
		move.w	(a2)+,ssr_mainX(a1) ; load main x-position
		move.w	(a2)+,vposi(a1) ; load y-position
		move.b	(a2)+,r_no0(a1)
		move.b	(a2)+,patno(a1)
		move.l	#Map_SSR,patbase(a1)
		move.w	#make_art_tile(ArtTile_Title_Card,0,1),sproffset(a1)
		move.b	#0,actflg(a1)
		lea	actwide(a1),a1
		dbf	d1,SSR_Loop	; repeat sequence 3 or 4 times

		moveq	#7,d0
		move.b	(chaoscnt).w,d1
		beq.s	loc_C842
		moveq	#0,d0
		cmpi.b	#6,d1		; do you have all chaos emeralds?
		bne.s	loc_C842	; if not, branch
		moveq	#8,d0		; load "Sonic got them all" text
		move.w	#$18,xposi(a0)
		move.w	#$118,ssr_mainX(a0) ; change position of text

loc_C842:
		move.b	d0,patno(a0)

SSR_Move:	; Routine 2
		moveq	#$10,d1		; set horizontal speed
		move.w	ssr_mainX(a0),d0
		cmp.w	xposi(a0),d0	; has item reached its target position?
		beq.s	loc_C86C	; if yes, branch
		bge.s	SSR_ChgPos
		neg.w	d1

SSR_ChgPos:
		add.w	d1,xposi(a0)	; change item's position

loc_C85A:
		move.w	xposi(a0),d0
		bmi.s	locret_C86A
		cmpi.w	#$200,d0	; has item moved beyond $200 on x-axis?
		bhs.s	locret_C86A	; if yes, branch
		bra.w	actionsub
; ===========================================================================

locret_C86A:
		rts
; ===========================================================================

loc_C86C:
		cmpi.b	#2,patno(a0)
		bne.s	loc_C85A
		addq.b	#2,r_no0(a0)
		move.w	#180,pattim(a0) ; set time delay to 3 seconds
		move.b	#chaos_act,(v_ssresemeralds).w ; load chaos emerald object

SSR_Wait:	; Routine 4, 8, $C, $10
		subq.w	#1,pattim(a0) ; subtract 1 from time delay
		bne.s	SSR_Display
		addq.b	#2,r_no0(a0)

SSR_Display:
		bra.w	actionsub
; ===========================================================================

SSR_RingBonus:	; Routine 6
		bsr.w	actionsub
		move.b	#1,(bonus_f).w ; set ring bonus update flag
		tst.w	(ringbonus).w	; is ring bonus = zero?
		beq.s	loc_C8C4	; if yes, branch
		subi.w	#10,(ringbonus).w ; subtract 10 from ring bonus
		moveq	#10,d0		; add 10 to score
		jsr	(scoreup).l
		move.b	(v_vbla_byte).w,d0
		andi.b	#3,d0
		bne.s	locret_C8EA
		move.w	#sfx_Switch,d0
		jmp	(soundset).l	; play "blip" sound
; ===========================================================================

loc_C8C4:
		move.w	#sfx_Cash,d0
		jsr	(soundset).l	; play "ker-ching" sound
		addq.b	#2,r_no0(a0)
		move.w	#180,pattim(a0) ; set time delay to 3 seconds
		cmpi.w	#50,(plring).w	; do you have at least 50 rings?
		blo.s	locret_C8EA	; if not, branch
		move.w	#60,pattim(a0) ; set time delay to 1 second
		addq.b	#4,r_no0(a0) ; goto "SSR_Continue" routine

locret_C8EA:
		rts
; ===========================================================================

SSR_Exit:	; Routine $A, $12
		move.w	#1,(gameflag).w ; restart level
		bra.w	actionsub
; ===========================================================================

SSR_Continue:	; Routine $E
		move.b	#4,(v_ssrescontinue+patno).w
		move.b	#$14,(v_ssrescontinue+r_no0).w
		move.w	#sfx_Continue,d0
		jsr	(soundset).l	; play continues jingle
		addq.b	#2,r_no0(a0)
		move.w	#360,pattim(a0) ; set time delay to 6 seconds
		bra.w	actionsub
; ===========================================================================

loc_C91A:	; Routine $14
		move.b	(v_vbla_byte).w,d0
		andi.b	#$F,d0
		bne.s	SSR_Display2
		bchg	#0,patno(a0)

SSR_Display2:
		bra.w	actionsub
; ===========================================================================
SSR_Config:	dc.w $20, $120,	$C4	; start x-pos, main x-pos, y-pos
		dc.b 2,	0		; rountine number, frame number
		dc.w $320, $120, $118
		dc.b 2,	1
		dc.w $360, $120, $128
		dc.b 2,	2
		dc.w $1EC, $11C, $C4
		dc.b 2,	3
		dc.w $3A0, $120, $138
		dc.b 2,	6

; ---- end _incObj/7E Special Stage Results.asm
; ---- begin _incObj/7F SS Result Chaos Emeralds.asm
; ---------------------------------------------------------------------------
; Object 7F - chaos emeralds from the special stage results screen
; ---------------------------------------------------------------------------

chaos:	; disasm: SSRChaos
		moveq	#0,d0
		move.b	r_no0(a0),d0
		move.w	SSRC_Index(pc,d0.w),d1
		jmp	SSRC_Index(pc,d1.w)
; ===========================================================================
SSRC_Index:	dc.w SSRC_Main-SSRC_Index
		dc.w SSRC_Flash-SSRC_Index

; ---------------------------------------------------------------------------
; X-axis positions for chaos emeralds
; ---------------------------------------------------------------------------
SSRC_PosData:	dc.w $110, $128, $F8, $140, $E0, $158
; ===========================================================================

SSRC_Main:	; Routine 0
		movea.l	a0,a1
		lea	(SSRC_PosData).l,a2
		moveq	#0,d2
		moveq	#0,d1
		move.b	(chaoscnt).w,d1 ; d1 is number of emeralds
		subq.b	#1,d1		; subtract 1 from d1
		bcs.w	frameout	; if you have 0 emeralds, branch

SSRC_Loop:
		_move.b	#chaos_act,actno(a1)
		move.w	(a2)+,xposi(a1)	; set x-position
		move.w	#$F0,vposi(a1) ; set y-position
		lea	(chaosflag).w,a3 ; check which emeralds you have
		move.b	(a3,d2.w),d3
		move.b	d3,patno(a1)
		move.b	d3,mstno(a1)
		addq.b	#1,d2
		addq.b	#2,r_no0(a1)
		move.l	#Map_SSRC,patbase(a1)
		move.w	#make_art_tile(ArtTile_SS_Results_Emeralds,0,1),sproffset(a1)
		move.b	#0,actflg(a1)
		lea	actwide(a1),a1	; next object
		dbf	d1,SSRC_Loop	; loop for d1 number of emeralds

SSRC_Flash:	; Routine 2
		move.b	patno(a0),d0
		move.b	#6,patno(a0)	; load 6th frame (blank)
		cmpi.b	#6,d0
		bne.s	SSRC_Display
		move.b	mstno(a0),patno(a0) ; load visible frame

SSRC_Display:
		bra.w	actionsub

; ---- end _incObj/7F SS Result Chaos Emeralds.asm

; ---------------------------------------------------------------------------
; Sprite mappings - zone title cards
; ---------------------------------------------------------------------------
Map_Card:	mappingsTable
	mappingsTableEntry.w	M_Card_GHZ	; Green Hill Zone
	mappingsTableEntry.w	M_Card_LZ	; Labyrinth Zone
	mappingsTableEntry.w	M_Card_MZ	; Marble Zone
	mappingsTableEntry.w	M_Card_SLZ	; Star Light Zone
	mappingsTableEntry.w	M_Card_SYZ	; Spring Yard Zone
	mappingsTableEntry.w	M_Card_SBZ	; Scrap Brain Zone
	mappingsTableEntry.w	M_Card_Zone	; "ZONE" text
	mappingsTableEntry.w	M_Card_Act1	; Act number 1
	mappingsTableEntry.w	M_Card_Act2	; Act number 2
	mappingsTableEntry.w	M_Card_Act3	; Act number 3
	mappingsTableEntry.w	M_Card_Oval	; Blue oval
	mappingsTableEntry.w	M_Card_FZ	; Final Zone
	if CB_TestZone
	mappingsTableEntry.w	M_Card_Test
	mappingsTableEntry.w	M_Card_Stage
M_Card_Test:	spriteHeader
	spritePiece	12,-8,2,2,$42,0,0,0,0	; T
	spritePiece	28,-8,2,2,$10,0,0,0,0	; E
	spritePiece	44,-8,2,2,$3E,0,0,0,0	; S
	spritePiece	60,-8,2,2,$42,0,0,0,0	; T
M_Card_Test_End
	even
M_Card_Stage:	spriteHeader
	spritePiece	-48,-8,2,2,$3E,0,0,0,0	; S
	spritePiece	-32,-8,2,2,$42,0,0,0,0	; T
	spritePiece	-16,-8,2,2,0,0,0,0,0	; A
	spritePiece	0,-8,2,2,$18,0,0,0,0	; G
	spritePiece	16,-8,2,2,$10,0,0,0,0	; E
M_Card_Stage_End
	even
	endif

M_Card_GHZ:	spriteHeader	; GREEN HILL
	spritePiece	-$4C, -8, 2, 2, $18, 0, 0, 0, 0	; G
	spritePiece	-$3C, -8, 2, 2, $3A, 0, 0, 0, 0	; R
	spritePiece	-$2C, -8, 2, 2, $10, 0, 0, 0, 0	; E
	spritePiece	-$1C, -8, 2, 2, $10, 0, 0, 0, 0	; E
	spritePiece	-$C, -8, 2, 2, $2E, 0, 0, 0, 0	; N

	spritePiece	$14, -8, 2, 2, $1C, 0, 0, 0, 0	; H
	spritePiece	$24, -8, 1, 2, $20, 0, 0, 0, 0	; I
	spritePiece	$2C, -8, 2, 2, $26, 0, 0, 0, 0	; L
	spritePiece	$3C, -8, 2, 2, $26, 0, 0, 0, 0	; L
M_Card_GHZ_End
	even

M_Card_LZ:	spriteHeader	; LABYRINTH
	spritePiece	-$44, -8, 2, 2, $26, 0, 0, 0, 0	; L
	spritePiece	-$34, -8, 2, 2, 0, 0, 0, 0, 0	; A
	spritePiece	-$24, -8, 2, 2, 4, 0, 0, 0, 0	; B
	spritePiece	-$14, -8, 2, 2, $4A, 0, 0, 0, 0	; Y
	spritePiece	-4, -8, 2, 2, $3A, 0, 0, 0, 0	; R
	spritePiece	$C, -8, 1, 2, $20, 0, 0, 0, 0	; I
	spritePiece	$14, -8, 2, 2, $2E, 0, 0, 0, 0	; N
	spritePiece	$24, -8, 2, 2, $42, 0, 0, 0, 0	; T
	spritePiece	$34, -8, 2, 2, $1C, 0, 0, 0, 0	; H
M_Card_LZ_End
	even

M_Card_MZ:	spriteHeader	; MARBLE
	spritePiece	-$31, -8, 2, 2, $2A, 0, 0, 0, 0	; M
	spritePiece	-$20, -8, 2, 2, 0, 0, 0, 0, 0	; A
	spritePiece	-$10, -8, 2, 2, $3A, 0, 0, 0, 0	; R
	spritePiece	 0, -8, 2, 2, 4, 0, 0, 0, 0	; B
	spritePiece	 $10, -8, 2, 2, $26, 0, 0, 0, 0	; L
	spritePiece	 $20, -8, 2, 2, $10, 0, 0, 0, 0	; E
M_Card_MZ_End
	even

M_Card_SLZ:	spriteHeader	; STAR LIGHT
	spritePiece	-$4C, -8, 2, 2, $3E, 0, 0, 0, 0	; S
	spritePiece	-$3C, -8, 2, 2, $42, 0, 0, 0, 0	; T
	spritePiece	-$2C, -8, 2, 2, 0, 0, 0, 0, 0	; A
	spritePiece	-$1C, -8, 2, 2, $3A, 0, 0, 0, 0	; R

	spritePiece	4, -8, 2, 2, $26, 0, 0, 0, 0	; L
	spritePiece	$14, -8, 1, 2, $20, 0, 0, 0, 0	; I
	spritePiece	$1C, -8, 2, 2, $18, 0, 0, 0, 0	; G
	spritePiece	$2C, -8, 2, 2, $1C, 0, 0, 0, 0	; H
	spritePiece	$3C, -8, 2, 2, $42, 0, 0, 0, 0	; T
M_Card_SLZ_End
	even

M_Card_SYZ:	spriteHeader	; SPRING YARD
	spritePiece	-$54, -8, 2, 2, $3E, 0, 0, 0, 0	; S
	spritePiece	-$44, -8, 2, 2, $36, 0, 0, 0, 0	; P
	spritePiece	-$34, -8, 2, 2, $3A, 0, 0, 0, 0	; R
	spritePiece	-$24, -8, 1, 2, $20, 0, 0, 0, 0	; I
	spritePiece	-$1C, -8, 2, 2, $2E, 0, 0, 0, 0	; N
	spritePiece	-$C, -8, 2, 2, $18, 0, 0, 0, 0	; G

	spritePiece	$14, -8, 2, 2, $4A, 0, 0, 0, 0	; Y
	spritePiece	$24, -8, 2, 2, 0, 0, 0, 0, 0	; A
	spritePiece	$34, -8, 2, 2, $3A, 0, 0, 0, 0	; R
	spritePiece	$44, -8, 2, 2, $C, 0, 0, 0, 0	; D
M_Card_SYZ_End
	even

M_Card_SBZ:	spriteHeader	; SCRAP BRAIN
	spritePiece	-$54, -8, 2, 2, $3E, 0, 0, 0, 0	; S
	spritePiece	-$44, -8, 2, 2, 8, 0, 0, 0, 0	; C
	spritePiece	-$34, -8, 2, 2, $3A, 0, 0, 0, 0	; R
	spritePiece	-$24, -8, 2, 2, 0, 0, 0, 0, 0	; A
	spritePiece	-$14, -8, 2, 2, $36, 0, 0, 0, 0	; P

	spritePiece	$C, -8, 2, 2, 4, 0, 0, 0, 0	; B
	spritePiece	$1C, -8, 2, 2, $3A, 0, 0, 0, 0	; R
	spritePiece	$2C, -8, 2, 2, 0, 0, 0, 0, 0	; A
	spritePiece	$3C, -8, 1, 2, $20, 0, 0, 0, 0	; I
	spritePiece	$44, -8, 2, 2, $2E, 0, 0, 0, 0	; N
M_Card_SBZ_End
	even

M_Card_Zone:	spriteHeader	; ZONE
	spritePiece	-$20, -8, 2, 2, $4E, 0, 0, 0, 0	; Z
	spritePiece	-$10, -8, 2, 2, $32, 0, 0, 0, 0	; O
	spritePiece	0, -8, 2, 2, $2E, 0, 0, 0, 0	; N
	spritePiece	$10, -8, 2, 2, $10, 0, 0, 0, 0	; E
M_Card_Zone_End
	even

M_Card_Act1:	spriteHeader	; Act number 1
	spritePiece	-$14, 4, 4, 1, $53, 0, 0, 0, 0	; "ACT"
	spritePiece	$C, -$C, 1, 3, $57, 0, 0, 0, 0	; 1
M_Card_Act1_End

M_Card_Act2:	spriteHeader	; Act number 2
	spritePiece	-$14, 4, 4, 1, $53, 0, 0, 0, 0	; "ACT"
	spritePiece	8, -$C, 2, 3, $5A, 0, 0, 0, 0	; 2
M_Card_Act2_End

M_Card_Act3:	spriteHeader	; Act number 3
	spritePiece	-$14, 4, 4, 1, $53, 0, 0, 0, 0	; "ACT"
	spritePiece	8, -$C, 2, 3, $60, 0, 0, 0, 0	; 3
M_Card_Act3_End

M_Card_Oval:	spriteHeader	; Blue oval
	spritePiece	-$C, -$1C, 4, 1, $70, 0, 0, 0, 0
	spritePiece	$14, -$1C, 1, 3, $74, 0, 0, 0, 0
	spritePiece	-$14, -$14, 2, 1, $77, 0, 0, 0, 0
	spritePiece	-$1C, -$C, 2, 2, $79, 0, 0, 0, 0
	spritePiece	-$14, $14, 4, 1, $70, 1, 1, 0, 0
	spritePiece	-$1C, 4, 1, 3, $74, 1, 1, 0, 0
	spritePiece	4, $C, 2, 1, $77, 1, 1, 0, 0
	spritePiece	$C, -4, 2, 2, $79, 1, 01, 0, 0
	spritePiece	-4, -$14, 3, 1, $7D, 0, 0, 0, 0
	spritePiece	-$C, -$C, 4, 1, $7C, 0, 0, 0, 0
	spritePiece	-$C, -4, 3, 1, $7C, 0, 0, 0, 0
	spritePiece	-$14, 4, 4, 1, $7C, 0, 0, 0, 0
	spritePiece	-$14, $C, 3, 1, $7C, 0, 0, 0, 0
M_Card_Oval_End
	even

M_Card_FZ:	spriteHeader	; FINAL
	spritePiece	-$24, -8, 2, 2, $14, 0, 0, 0, 0	; F
	spritePiece	-$14, -8, 1, 2, $20, 0, 0, 0, 0	; I
	spritePiece	-$C, -8, 2, 2, $2E, 0, 0, 0, 0	; N
	spritePiece	4, -8, 2, 2, 0, 0, 0, 0, 0	; A
	spritePiece	$14, -8, 2, 2, $26, 0, 0, 0, 0	; L
M_Card_FZ_End
	even

; ===========================================================================

Map_Over:	include	"_maps/Game Over.asm"

; ---------------------------------------------------------------------------
; Sprite mappings - "SONIC HAS PASSED" title card
; ---------------------------------------------------------------------------
Map_Got:	mappingsTable
	mappingsTableEntry.w	M_Got_SonicHas	; "SONIC HAS" text
	mappingsTableEntry.w	M_Got_Passed	; "PASSED" text
	mappingsTableEntry.w	M_Got_Score	; Score tally
	mappingsTableEntry.w	M_Got_TBonus	; Time Bonus tally
	mappingsTableEntry.w	M_Got_RBonus	; Ring Bonus tally

	; These elements are cross-referenced from the regular title card mappings!
	mappingsTableEntry.w	M_Card_Oval	; Blue oval
	mappingsTableEntry.w	M_Card_Act1	; Act number 1
	mappingsTableEntry.w	M_Card_Act2	; Act number 2
	mappingsTableEntry.w	M_Card_Act3	; Act number 3
	
M_Got_SonicHas:	spriteHeader	; SONIC HAS
	spritePiece	-$48, -8, 2, 2, $3E, 0, 0, 0, 0	; S
	spritePiece	-$38, -8, 2, 2, $32, 0, 0, 0, 0	; O
	spritePiece	-$28, -8, 2, 2, $2E, 0, 0, 0, 0	; N
	spritePiece	-$18, -8, 1, 2, $20, 0, 0, 0, 0	; I
	spritePiece	-$10, -8, 2, 2, 8, 0, 0, 0, 0	; C

	spritePiece	$10, -8, 2, 2, $1C, 0, 0, 0, 0	; H
	spritePiece	$20, -8, 2, 2, 0, 0, 0, 0, 0	; A
	spritePiece	$30, -8, 2, 2, $3E, 0, 0, 0, 0	; S
M_Got_SonicHas_End

M_Got_Passed:	spriteHeader	; PASSED
	spritePiece	-$30, -8, 2, 2, $36, 0, 0, 0, 0	; P
	spritePiece	-$20, -8, 2, 2, 0, 0, 0, 0, 0	; A
	spritePiece	-$10, -8, 2, 2, $3E, 0, 0, 0, 0	; S
	spritePiece	0, -8, 2, 2, $3E, 0, 0, 0, 0	; S
	spritePiece	$10, -8, 2, 2, $10, 0, 0, 0, 0	; E
	spritePiece	$20, -8, 2, 2, $C, 0, 0, 0, 0	; D
M_Got_Passed_End

M_Got_Score:	spriteHeader	; Score tally
	spritePiece	-$50, -8, 4, 2, $14A, 0, 0, 0, 0; "SCOR"
	spritePiece	-$30, -8, 1, 2, $162, 0, 0, 0, 0; "E"
	spritePiece	$18, -8, 3, 2, $164, 0, 0, 0, 0	; Tally (first four digits)
	spritePiece	$30, -8, 4, 2, $16A, 0, 0, 0, 0	; Tally (second four digits)
	spritePiece	-$33, -9, 2, 1, $6E, 0, 0, 0, 0	; Small oval (upper half)
	spritePiece	-$33, -1, 2, 1, $6E, 1, 1, 0, 0	; Small oval (lower half)
M_Got_Score_End

M_Got_TBonus:	spriteHeader	; Time Bonus tally
	spritePiece	-$50, -8, 4, 2, $15A, 0, 0, 0, 0; "TIME"
	spritePiece	-$27, -8, 4, 2, $66, 0, 0, 0, 0	; "BONU"
	spritePiece	-7, -8, 1, 2, $14A, 0, 0, 0, 0	; "S"
	spritePiece	-$A, -9, 2, 1, $6E, 0, 0, 0, 0	; Small oval (upper half)
	spritePiece	-$A, -1, 2, 1, $6E, 1, 1, 0, 0	; Small oval (lower half)
	spritePiece	$28, -8, 4, 2, -$10, 0, 0, 0, 0	; Tally (first four digits)
	spritePiece	$48, -8, 1, 2, $170, 0, 0, 0, 0	; Tally (second four digits)
M_Got_TBonus_End

M_Got_RBonus:	spriteHeader	; Ring Bonus tally
	spritePiece	-$50, -8, 4, 2, $152, 0, 0, 0, 0; "RING"
	spritePiece	-$27, -8, 4, 2, $66, 0, 0, 0, 0	; "BONU"
	spritePiece	-7, -8, 1, 2, $14A, 0, 0, 0, 0	; "S"
	spritePiece	-$A, -9, 2, 1, $6E, 0, 0, 0, 0	; Small oval (upper half)
	spritePiece	-$A, -1, 2, 1, $6E, 1, 1, 0, 0	; Small oval (lower half)
	spritePiece	$28, -8, 4, 2, -8, 0, 0, 0, 0	; Tally (first four digits)
	spritePiece	$48, -8, 1, 2, $170, 0, 0, 0, 0	; Tally (second four digits)
M_Got_RBonus_End
	even

; ---------------------------------------------------------------------------
; Sprite mappings - special stage results screen
; ---------------------------------------------------------------------------
Map_SSR:	mappingsTable
	mappingsTableEntry.w	M_SSR_Chaos	; "CHAOS EMERLADS" text
	mappingsTableEntry.w	M_SSR_Score	; Score tally
	mappingsTableEntry.w	M_SSR_Ring	; Ring Bonus tally
	mappingsTableEntry.w	M_Card_Oval	; Blue oval (cross-referended from the regular title card mappings)
	mappingsTableEntry.w	M_SSR_ContSon1	; Continue tally with mini Sonic (foot down)
	mappingsTableEntry.w	M_SSR_ContSon2	; Continue tally with mini Sonic (foot up)
	mappingsTableEntry.w	M_SSR_Continue	; Continue tally without mini Sonic
	mappingsTableEntry.w	M_SSR_SpeStage	; "SPECIAL STAGE" text
	mappingsTableEntry.w	M_SSR_GotAll	; "SONIC GOT THEM ALL" text

M_SSR_Chaos:	spriteHeader	; CHAOS EMERALDS
	spritePiece	-$70, -8, 2, 2, 8, 0, 0, 0, 0	; C
	spritePiece	-$60, -8, 2, 2, $1C, 0, 0, 0, 0	; H
	spritePiece	-$50, -8, 2, 2, 0, 0, 0, 0, 0	; A
	spritePiece	-$40, -8, 2, 2, $32, 0, 0, 0, 0	; O
	spritePiece	-$30, -8, 2, 2, $3E, 0, 0, 0, 0	; S

	spritePiece	-$10, -8, 2, 2, $10, 0, 0, 0, 0	; E
	spritePiece	0, -8, 2, 2, $2A, 0, 0, 0, 0	; M
	spritePiece	$10, -8, 2, 2, $10, 0, 0, 0, 0	; E
	spritePiece	$20, -8, 2, 2, $3A, 0, 0, 0, 0	; R
	spritePiece	$30, -8, 2, 2, 0, 0, 0, 0, 0	; A
	spritePiece	$40, -8, 2, 2, $26, 0, 0, 0, 0	; L
	spritePiece	$50, -8, 2, 2, $C, 0, 0, 0, 0	; D
	spritePiece	$60, -8, 2, 2, $3E, 0, 0, 0, 0	; S
M_SSR_Chaos_End

M_SSR_Score:	spriteHeader	; Score tally
	spritePiece	-$50, -8, 4, 2, $14A, 0, 0, 0, 0; "SCOR"
	spritePiece	-$30, -8, 1, 2, $162, 0, 0, 0, 0; "E"
	spritePiece	$18, -8, 3, 2, $164, 0, 0, 0, 0	; Tally (first four digits)
	spritePiece	$30, -8, 4, 2, $16A, 0, 0, 0, 0	; Tally (second four digits)
	spritePiece	-$33, -9, 2, 1, $6E, 0, 0, 0, 0	; Small oval (upper half)
	spritePiece	-$33, -1, 2, 1, $6E, 1, 1, 0, 0	; Small oval (lower half)
M_SSR_Score_End

M_SSR_Ring:	spriteHeader	; Ring Bonus tally
	spritePiece	-$50, -8, 4, 2, $152, 0, 0, 0, 0; "RING"
	spritePiece	-$27, -8, 4, 2, $66, 0, 0, 0, 0	; "BONU"
	spritePiece	-7, -8, 1, 2, $14A, 0, 0, 0, 0	; "S"
	spritePiece	-$A, -9, 2, 1, $6E, 0, 0, 0, 0	; Small oval (upper half)
	spritePiece	-$A, -1, 2, 1, $6E, 1, 1, 0, 0	; Small oval (lower half)
	spritePiece	$28, -8, 4, 2, -8, 0, 0, 0, 0	; Tally (first four digits)
	spritePiece	$48, -8, 1, 2, $170, 0, 0, 0, 0	; Tally (second four digits)
M_SSR_Ring_End

M_SSR_ContSon1:	spriteHeader	; Continue tally with mini Sonic (foot down)
	spritePiece	-$50, -8, 4, 2, -$2F, 0, 0, 0, 0; "CONT"
	spritePiece	-$30, -8, 4, 2, -$27, 0, 0, 0, 0; "INUE" and small oval (left half)
	spritePiece	-$10, -8, 1, 2, -$1F, 0, 0, 0, 0; Small oval (right half)
	spritePiece	$40, -8, 2, 3, -$1D, 0, 0, 1, 0	; Mini Sonic (foot down)
M_SSR_ContSon1_End

M_SSR_ContSon2:	spriteHeader	; Continue tally with mini Sonic (foot up)
	spritePiece	-$50, -8, 4, 2, -$2F, 0, 0, 0, 0; "CONT"
	spritePiece	-$30, -8, 4, 2, -$27, 0, 0, 0, 0; "INUE" and small oval (left half)
	spritePiece	-$10, -8, 1, 2, -$1F, 0, 0, 0, 0; Small oval (right half)
	spritePiece	$40, -8, 2, 3, -$17, 0, 0, 1, 0	; Mini Sonic (foot up)
M_SSR_ContSon2_End

M_SSR_Continue:	spriteHeader	; Continue tally without mini Sonic
	spritePiece	-$50, -8, 4, 2, -$2F, 0, 0, 0, 0; "CONT"
	spritePiece	-$30, -8, 4, 2, -$27, 0, 0, 0, 0; "INUE" and small oval (left half)
	spritePiece	-$10, -8, 1, 2, -$1F, 0, 0, 0, 0; Small oval (right half)
M_SSR_Continue_End

M_SSR_SpeStage:	spriteHeader	; SPECIAL STAGE
	spritePiece	-$64, -8, 2, 2, $3E, 0, 0, 0, 0	; S
	spritePiece	-$54, -8, 2, 2, $36, 0, 0, 0, 0	; P
	spritePiece	-$44, -8, 2, 2, $10, 0, 0, 0, 0	; E
	spritePiece	-$34, -8, 2, 2, 8, 0, 0, 0, 0	; C
	spritePiece	-$24, -8, 1, 2, $20, 0, 0, 0, 0	; I
	spritePiece	-$1C, -8, 2, 2, 0, 0, 0, 0, 0	; A
	spritePiece	-$C, -8, 2, 2, $26, 0, 0, 0, 0	; L

	spritePiece	$14, -8, 2, 2, $3E, 0, 0, 0, 0	; S
	spritePiece	$24, -8, 2, 2, $42, 0, 0, 0, 0	; T
	spritePiece	$34, -8, 2, 2, 0, 0, 0, 0, 0	; A
	spritePiece	$44, -8, 2, 2, $18, 0, 0, 0, 0	; G
	spritePiece	$54, -8, 2, 2, $10, 0, 0, 0, 0	; E
M_SSR_SpeStage_End

M_SSR_GotAll:	spriteHeader	; SONIC GOT THEM ALL
	spritePiece	-$78, -8, 2, 2, $3E, 0, 0, 0, 0	; S
	spritePiece	-$68, -8, 2, 2, $32, 0, 0, 0, 0	; O
	spritePiece	-$58, -8, 2, 2, $2E, 0, 0, 0, 0	; N
	spritePiece	-$48, -8, 1, 2, $20, 0, 0, 0, 0	; I
	spritePiece	-$40, -8, 2, 2, 8, 0, 0, 0, 0	; C

	spritePiece	-$28, -8, 2, 2, $18, 0, 0, 0, 0	; G
	spritePiece	-$18, -8, 2, 2, $32, 0, 0, 0, 0	; O
	spritePiece	-8, -8, 2, 2, $42, 0, 0, 0, 0	; T

	spritePiece	$10, -8, 2, 2, $42, 0, 0, 0, 0	; T
	spritePiece	$20, -8, 2, 2, $1C, 0, 0, 0, 0	; H
	spritePiece	$30, -8, 2, 2, $10, 0, 0, 0, 0	; E
	spritePiece	$40, -8, 2, 2, $2A, 0, 0, 0, 0	; M

	spritePiece	$58, -8, 2, 2, 0, 0, 0, 0, 0	; A
	spritePiece	$68, -8, 2, 2, $26, 0, 0, 0, 0	; L
	spritePiece	$78, -8, 2, 2, $26, 0, 0, 0, 0	; L
M_SSR_GotAll_End
	even

; ===========================================================================

Map_SSRC:	include	"_maps/SS Result Chaos Emeralds.asm"
