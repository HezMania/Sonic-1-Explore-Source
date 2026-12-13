; ===========================================================================
; RING.ASM
; Original file date 1991-05-15, ROM range 00A1A4-00A799 (REV01)
; Layout per The Sonic Code Book, Appendix A (Module Map).
; ===========================================================================


; ---- begin _incObj/25 & 37 Rings.asm
; ---------------------------------------------------------------------------
; Object 25 - rings
; ---------------------------------------------------------------------------

ring:	; disasm: Rings
		moveq	#0,d0
		move.b	r_no0(a0),d0
		move.w	Ring_Index(pc,d0.w),d1
		jmp	Ring_Index(pc,d1.w)
; ===========================================================================
Ring_Index:
ptr_Ring_Main:		dc.w Ring_Main-Ring_Index
ptr_Ring_Animate:	dc.w Ring_Animate-Ring_Index
ptr_Ring_Collect:	dc.w Ring_Collect-Ring_Index
ptr_Ring_Sparkle:	dc.w Ring_Sparkle-Ring_Index
ptr_Ring_Delete:	dc.w Ring_Delete-Ring_Index

id_Ring_Main = ptr_Ring_Main-Ring_Index	; 0
id_Ring_Animate = ptr_Ring_Animate-Ring_Index	; 2
id_Ring_Collect = ptr_Ring_Collect-Ring_Index	; 4
id_Ring_Sparkle = ptr_Ring_Sparkle-Ring_Index	; 6
id_Ring_Delete = ptr_Ring_Delete-Ring_Index	; 8
; ---------------------------------------------------------------------------
; Distances between rings (format: horizontal, vertical)
; ---------------------------------------------------------------------------
Ring_PosData:	dc.b $10, 0		; horizontal tight
		dc.b $18, 0		; horizontal normal
		dc.b $20, 0		; horizontal wide
		dc.b 0,	$10		; vertical tight
		dc.b 0,	$18		; vertical normal
		dc.b 0,	$20		; vertical wide
		dc.b $10, $10		; diagonal
		dc.b $18, $18
		dc.b $20, $20
		dc.b $F0, $10
		dc.b $E8, $18
		dc.b $E0, $20
		dc.b $10, 8
		dc.b $18, $10
		dc.b $F0, 8
		dc.b $E8, $10
; ===========================================================================

Ring_Main:	; Routine 0
		lea	(flagworkcnt).w,a2
		moveq	#0,d0
		move.b	cdsts(a0),d0
		lea	2(a2,d0.w),a2
		move.b	(a2),d4
		move.b	userflag(a0),d1
		move.b	d1,d0
		andi.w	#7,d1
		cmpi.w	#7,d1
		bne.s	loc_9B80
		moveq	#6,d1

loc_9B80:
		swap	d1
		move.w	#0,d1
		lsr.b	#4,d0
		add.w	d0,d0
		move.b	Ring_PosData(pc,d0.w),d5 ; load ring spacing data
		ext.w	d5
		move.b	Ring_PosData+1(pc,d0.w),d6
		ext.w	d6
		movea.l	a0,a1
		move.w	xposi(a0),d2
		move.w	yposi(a0),d3
		lsr.b	#1,d4
		bcs.s	loc_9C02
		bclr	#7,(a2)
		bra.s	loc_9BBA
; ===========================================================================

Ring_MakeRings:
		swap	d1
		lsr.b	#1,d4
		bcs.s	loc_9C02
		bclr	#7,(a2)
		bsr.w	actwkchk
		bne.s	loc_9C0E

loc_9BBA:
		_move.b	#ring_act,actno(a1)	; load ring object
		addq.b	#2,r_no0(a1)
		move.w	d2,xposi(a1)	; set x-axis position based on d2
		move.w	xposi(a0),objoff_32(a1)
		move.w	d3,yposi(a1)	; set y-axis position based on d3
		move.l	#ringpat,patbase(a1)
		move.w	#make_art_tile(ArtTile_Ring,1,0),sproffset(a1)
		move.b	#4,actflg(a1)
		move.b	#2,sprpri(a1)
		move.b	#$47,colino(a1)
		move.b	#8,sprhsize(a1)
		move.b	cdsts(a0),cdsts(a1)
		move.b	d1,objoff_34(a1)

loc_9C02:
		addq.w	#1,d1
		add.w	d5,d2		; add ring spacing value to d2
		add.w	d6,d3		; add ring spacing value to d3
		swap	d1
		dbf	d1,Ring_MakeRings ; repeat for number of rings

loc_9C0E:
		btst	#0,(a2)
		bne.w	frameout

Ring_Animate:	; Routine 2
		move.b	(sys_patno2).w,patno(a0) ; set frame
		bsr.w	actionsub
		out_of_range.s	Ring_Delete,objoff_32(a0)
		rts
; ===========================================================================

Ring_Collect:	; Routine 4
		addq.b	#2,r_no0(a0)
		move.b	#0,colino(a0)
		move.b	#1,sprpri(a0)
		bsr.w	ringgetsub
		lea	(flagworkcnt).w,a2
		moveq	#0,d0
		move.b	cdsts(a0),d0
		move.b	objoff_34(a0),d1
		bset	d1,2(a2,d0.w)

Ring_Sparkle:	; Routine 6
		lea	(Ani_Ring).l,a1
		bsr.w	patchg
		bra.w	actionsub
; ===========================================================================

Ring_Delete:	; Routine 8
		bra.w	frameout

; ||||||||||||||| S U B R O U T I N E |||||||||||||||||||||||||||||||||||||||


ringgetsub:	; disasm: CollectRing
		addq.w	#1,(plring).w	; add 1 to rings
		ori.b	#1,(plring_f).w ; update the rings counter
		move.w	#sfx_Ring,d0	; play ring sound
	if CB_FiftyRingLife
		; Code Book: an extra life at 50 rings (RING.ASM:148-151), flag bit 0 of plring_f2
		cmpi.w	#50,(plring).w
		blo.s	.playsnd
		bset	#0,(plring_f2).w
		beq.s	.got100
	endif
		cmpi.w	#100,(plring).w ; do you have < 100 rings?
		blo.s	.playsnd	; if yes, branch
		bset	#1,(plring_f2).w ; update lives counter
		beq.s	.got100
		cmpi.w	#200,(plring).w ; do you have < 200 rings?
		blo.s	.playsnd	; if yes, branch
		bset	#2,(plring_f2).w ; update lives counter
		bne.s	.playsnd

.got100:
		addq.b	#1,(pl_suu).w	; add 1 to the number of lives you have
		addq.b	#1,(pl_suu_f).w ; update the lives counter
		move.w	#bgm_ExtraLife,d0 ; play extra life music

.playsnd:
		jmp	(soundset).l
; End of function CollectRing

; ===========================================================================
; ---------------------------------------------------------------------------
; Object 37 - rings flying out of Sonic when he's hit
; ---------------------------------------------------------------------------

flyring:	; disasm: RingLoss
		moveq	#0,d0
		move.b	r_no0(a0),d0
		move.w	RLoss_Index(pc,d0.w),d1
		jmp	RLoss_Index(pc,d1.w)
; ===========================================================================
RLoss_Index:	dc.w RLoss_Count-RLoss_Index
		dc.w RLoss_Bounce-RLoss_Index
		dc.w RLoss_Collect-RLoss_Index
		dc.w RLoss_Sparkle-RLoss_Index
		dc.w RLoss_Delete-RLoss_Index
; ===========================================================================

RLoss_Count:	; Routine 0
		movea.l	a0,a1
		moveq	#0,d5
		move.w	(plring).w,d5	; check number of rings you have
	if CB_LostRings
		moveq	#48,d0
	else
		moveq	#32,d0
	endif
		cmp.w	d0,d5
		blo.s	.belowmax
		move.w	d0,d5

.belowmax:
		subq.w	#1,d5
		move.w	#$288,d4
		bra.s	.makerings
; ===========================================================================

.loop:
		bsr.w	actwkchk
		bne.w	.resetcounter

.makerings:
		_move.b	#flyring_act,actno(a1) ; load bouncing ring object
		addq.b	#2,r_no0(a1)
		move.b	#8,sprvs(a1)
		move.b	#8,sprhs(a1)
		move.w	xposi(a0),xposi(a1)
		move.w	yposi(a0),yposi(a1)
		move.l	#ringpat,patbase(a1)
		move.w	#make_art_tile(ArtTile_Ring,1,0),sproffset(a1)
		move.b	#4,actflg(a1)
		move.b	#3,sprpri(a1)
		move.b	#$47,colino(a1)
		move.b	#8,sprhsize(a1)
	if CB_LostRings
		move.w	#$800,ringtimer2(a1)
		clr.w	ringtimer(a1)
	endif
	if (FixBugs=0)&(CB_LostRings=0)
		; This resets the timer for all spilled rings,
		; even if they were already close to getting deleted
		; https://info.sonicretro.org/SCHG_How-to:Fix_Ring_Timers
		move.b	#-1,(sys_pattim4).w
	endif
		tst.w	d4
		bmi.s	.loc_9D62
		move.w	d4,d0
		bsr.w	sinset
		move.w	d4,d2
		lsr.w	#8,d2
		asl.w	d2,d0
		asl.w	d2,d1
		move.w	d0,d2
		move.w	d1,d3
		addi.b	#$10,d4
		bcc.s	.loc_9D62
		subi.w	#$80,d4
		bcc.s	.loc_9D62
		move.w	#$288,d4

.loc_9D62:
		move.w	d2,xspeed(a1)
		move.w	d3,yspeed(a1)
		neg.w	d2
		neg.w	d4
		dbf	d5,.loop

.resetcounter:
		move.w	#0,(plring).w	; reset number of rings to zero
		move.b	#$80,(plring_f).w ; update ring counter
		move.b	#0,(plring_f2).w

	if FixBugs&(CB_LostRings=0)
		; Fix Ring Timers
		; https://info.sonicretro.org/SCHG_How-to:Fix_Ring_Timers
		moveq	#-1,d0			; Move 255 to d0
		move.b	d0,pattimm(a0)	; Move d0 to new timer
		move.b	d0,(sys_pattim4).w	; Move d0 to old timer (for animated purposes)
	endif
		move.w	#sfx_RingLoss,d0
		jsr	(soundset).l	; play ring loss sound

	if CB_LostRings
ringtimer = objoff_36
ringtimer2 = objoff_38
	endif
RLoss_Bounce:	; Routine 2
	if CB_LostRings
		move.w	ringtimer2(a0),d0
		add.w	d0,ringtimer(a0)
		move.b	ringtimer(a0),d0
		lsr.b	#4,d0
		andi.b	#3,d0
		move.b	d0,patno(a0)
		subq.w	#8,ringtimer2(a0)
		beq.w	frameout
	else
		move.b	(sys_patno4).w,patno(a0)
	endif
		bsr.w	speedset2
		addi.w	#$18,yspeed(a0)
		bmi.s	.chkdel
		move.b	(v_vbla_byte).w,d0
		add.b	d7,d0
		andi.b	#3,d0
		bne.s	.chkdel
		jsr	(emycol_d).l
		tst.w	d1
		bpl.s	.chkdel
		add.w	d1,yposi(a0)
		move.w	yspeed(a0),d0
		asr.w	#2,d0
		sub.w	d0,yspeed(a0)
		neg.w	yspeed(a0)

.chkdel:
	if CB_LostRings=0
	if FixBugs
		; Fix Ring Timers
		; https://info.sonicretro.org/SCHG_How-to:Fix_Ring_Timers
		subq.b	#1,pattimm(a0)	; Subtract 1
		beq.w	frameout		; If 0, delete
	else
		tst.b	(sys_pattim4).w
		beq.s	RLoss_Delete
	endif
	endif

	if FixBugs
		; Fix Accidental Deletion of Scattered Rings
		; https://info.sonicretro.org/SCHG_How-to:Fix_Accidental_Deletion_of_Scattered_Rings
		tst.w	(scralim_up).w		; is vertical wrapping enabled?
		bmi.w	actionsub		; if so, don't delete rings by boundary
	endif
		move.w	(scralim_down).w,d0
		addi.w	#$E0,d0
		cmp.w	yposi(a0),d0	; has object moved below level boundary?
		blo.s	RLoss_Delete	; if yes, branch
		bra.w	actionsub
; ===========================================================================

RLoss_Collect:	; Routine 4
		addq.b	#2,r_no0(a0)
		move.b	#0,colino(a0)
		move.b	#1,sprpri(a0)
		bsr.w	ringgetsub

RLoss_Sparkle:	; Routine 6
		lea	(Ani_Ring).l,a1
		bsr.w	patchg
		bra.w	actionsub
; ===========================================================================

RLoss_Delete:	; Routine 8
		bra.w	frameout

; ---- end _incObj/25 & 37 Rings.asm
; ---- begin _incObj/4B Giant Ring.asm
; ---------------------------------------------------------------------------
; Object 4B - giant ring for entry to special stage
; ---------------------------------------------------------------------------

bigring:	; disasm: GiantRing
		moveq	#0,d0
		move.b	r_no0(a0),d0
		move.w	GRing_Index(pc,d0.w),d1
		jmp	GRing_Index(pc,d1.w)
; ===========================================================================
GRing_Index:	dc.w GRing_Main-GRing_Index
		dc.w GRing_Animate-GRing_Index
		dc.w GRing_Collect-GRing_Index
		dc.w GRing_Delete-GRing_Index
; ===========================================================================

GRing_Main:	; Routine 0
		move.l	#bigringpat,patbase(a0)
		move.w	#make_art_tile(ArtTile_Giant_Ring,1,0),sproffset(a0)
		ori.b	#4,actflg(a0)
		move.b	#$40,sprhsize(a0)
		tst.b	actflg(a0)
		bpl.s	GRing_Animate
		cmpi.b	#6,(chaoscnt).w ; do you have 6 emeralds?
		beq.w	GRing_Delete	; if yes, branch
		cmpi.w	#50,(plring).w	; do you have at least 50 rings?
		bhs.s	GRing_Okay	; if yes, branch
		rts
; ===========================================================================

GRing_Okay:
		addq.b	#2,r_no0(a0)
		move.b	#2,sprpri(a0)
		move.b	#$52,colino(a0)
		move.w	#$C40,(bigringcnt).w	; Signal that Art_BigRing should be loaded ($C40 is the size of Art_BigRing)

GRing_Animate:	; Routine 2
		move.b	(sys_patno2).w,patno(a0)
		out_of_range.w	frameout
		bra.w	actionsub
; ===========================================================================

GRing_Collect:	; Routine 4
	if CB_ProtoRingWarp
		if CB_ProtoRingWarp=2
			cmpi.w	#(id_SBZ<<8)+1,(stageno).w
			beq.s	.warp
			btst	#bitUp,(swdata1).w
			beq.s	.normal
		endif
.warp:
		tst.b	(actwk07).w
		bne.s	.normal
		move.b	#backto_act,(actwk07).w
		moveq	#plcid_Warp,d0
		jsr	(divdevset).l		; PLC $13: backtocg
		bra.w	frameout
.normal:
	endif
		subq.b	#2,r_no0(a0)
		move.b	#0,colino(a0)
		bsr.w	actwkchk
		bne.w	GRing_PlaySnd
		_move.b	#ebigring_act,actno(a1) ; load giant ring flash object
		move.w	xposi(a0),xposi(a1)
		move.w	yposi(a0),yposi(a1)
		move.l	a0,objoff_3C(a1)
		move.w	(v_player+xposi).w,d0
		cmp.w	xposi(a0),d0	; has Sonic come from the left?
		blo.s	GRing_PlaySnd	; if yes, branch
		bset	#0,actflg(a1)	; reverse flash object

GRing_PlaySnd:
		move.w	#sfx_GiantRing,d0
		jsr	(soundset).l	; play giant ring sound
	if CB_ProtoRingWarp
		bra.w	GRing_Animate
	else
		bra.s	GRing_Animate
	endif
; ===========================================================================

GRing_Delete:	; Routine 6
		bra.w	frameout

; ---- end _incObj/4B Giant Ring.asm
; ---- begin _incObj/7C Ring Flash.asm
; ---------------------------------------------------------------------------
; Object 7C - flash effect when you collect the giant ring
; ---------------------------------------------------------------------------

ebigring:	; disasm: RingFlash
		moveq	#0,d0
		move.b	r_no0(a0),d0
		move.w	Flash_Index(pc,d0.w),d1
		jmp	Flash_Index(pc,d1.w)
; ===========================================================================
Flash_Index:	dc.w Flash_Main-Flash_Index
		dc.w Flash_ChkDel-Flash_Index
		dc.w Flash_Delete-Flash_Index
; ===========================================================================

Flash_Main:	; Routine 0
		addq.b	#2,r_no0(a0)
		move.l	#Map_Flash,patbase(a0)
		move.w	#make_art_tile(ArtTile_Giant_Ring_Flash,1,0),sproffset(a0)
		ori.b	#4,actflg(a0)
		move.b	#0,sprpri(a0)
		move.b	#$20,sprhsize(a0)
		move.b	#$FF,patno(a0)

Flash_ChkDel:	; Routine 2
		bsr.s	Flash_Collect
		out_of_range.w	frameout
		bra.w	actionsub

; ||||||||||||||| S U B R O U T I N E |||||||||||||||||||||||||||||||||||||||


Flash_Collect:
		subq.b	#1,pattim(a0)
		bpl.s	locret_9F76
		move.b	#1,pattim(a0)
		addq.b	#1,patno(a0)
		cmpi.b	#8,patno(a0)	; has animation finished?
		bhs.s	Flash_End	; if yes, branch
		cmpi.b	#3,patno(a0)	; is 3rd frame displayed?
		bne.s	locret_9F76	; if not, branch
		movea.l	objoff_3C(a0),a1	; get parent object address
		move.b	#6,r_no0(a1) ; delete parent object
		move.b	#id_Null,(v_player+mstno).w ; make Sonic invisible
		move.b	#1,(specflag).w ; stop Sonic getting bonuses
		clr.b	(plpower_m).w	; remove invincibility
		clr.b	(plpower_b).w	; remove shield

locret_9F76:
		rts
; ===========================================================================

Flash_End:
		addq.b	#2,r_no0(a0)
		move.w	#0,(v_player).w ; remove Sonic object
		addq.l	#4,sp
		rts
; End of function Flash_Collect

; ===========================================================================

Flash_Delete:	; Routine 4
		bra.w	frameout

; ---- end _incObj/7C Ring Flash.asm

		include	"_anim/Rings.asm"

ringpat:	; disasm: Map_Ring
	if Revision=0
		include	"_maps/Rings.asm"
	else
		include	"_maps/Rings (JP1).asm"
	endif

bigringpat:	include	"_maps/Giant Ring.asm"	; disasm: Map_GRing
Map_Flash:	include	"_maps/Ring Flash.asm"
