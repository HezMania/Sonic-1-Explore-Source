; ===========================================================================
; THASHI.ASM
; Original file date 1991-02-14, ROM range 008320-0084AF (REV01)
; Layout per The Sonic Code Book, Appendix A (Module Map).
; ===========================================================================

; ---- begin _incObj/17 Spiked Pole Helix.asm
; ---------------------------------------------------------------------------
; Object 17 - helix of spikes on a pole (GHZ)
; ---------------------------------------------------------------------------

thashi:	; disasm: Helix
		moveq	#0,d0
		move.b	r_no0(a0),d0
		move.w	Hel_Index(pc,d0.w),d1
		jmp	Hel_Index(pc,d1.w)
; ===========================================================================
Hel_Index:	dc.w Hel_Main-Hel_Index
		dc.w Hel_Action-Hel_Index
		dc.w Hel_Action-Hel_Index
		dc.w Hel_Delete-Hel_Index
		dc.w Hel_Display-Hel_Index

hel_frame = objoff_3E		; start frame (different for each spike)

;  $29-3D can hold 21 child object addresses
; ===========================================================================

Hel_Main:	; Routine 0
		addq.b	#2,r_no0(a0)
		move.l	#Map_Hel,patbase(a0)
		move.w	#make_art_tile(ArtTile_GHZ_Spike_Pole,2,0),sproffset(a0)
	if CB_SpikeBridge
		tst.b	(stageno).w
		bne.s	.keepPole
		move.l	#thashipat,patbase(a0)
	if CB_LogArt
		move.w	#$4000,sproffset(a0)
	else
		move.w	#make_art_tile(ArtTile_GHZ_Bridge,2,0),sproffset(a0)
	endif
.keepPole:
	endif
		move.b	#7,cddat(a0)
		move.b	#4,actflg(a0)
		move.b	#3,sprpri(a0)
		move.b	#8,sprhsize(a0)
		move.w	yposi(a0),d2
		move.w	xposi(a0),d3
		_move.b	actno(a0),d4
		lea	userflag(a0),a2 ; move helix length to a2
		moveq	#0,d1
		move.b	(a2),d1		; move helix length to d1
	if CB_SpikeBridge
		move.b	#1,(a2)+	; count the parent before any allocation can fail
	else
		move.b	#0,(a2)+	; clear subtype
	endif
		move.w	d1,d0
		lsr.w	#1,d0
		lsl.w	#4,d0
		sub.w	d0,d3		; d3 is x-axis position of leftmost spike
		subq.b	#2,d1
		bcs.s	Hel_Action	; skip to action if length is only 1
		moveq	#0,d6

Hel_Build:
		bsr.w	actwkchk
	if CB_SpikeBridge
		bne.w	Hel_DelAll	; never leave a partially solid span or orphaned logs
	else
		bne.s	Hel_Action
	endif
		addq.b	#1,userflag(a0)
		move.w	a1,d5
		subi.w	#playerwk&$FFFF,d5
		lsr.w	#object_size_bits,d5
		andi.w	#$7F,d5
		move.b	d5,(a2)+	; copy child address to parent RAM
		move.b	#8,r_no0(a1)
		_move.b	d4,actno(a1)
		move.w	d2,yposi(a1)
		move.w	d3,xposi(a1)
		move.l	patbase(a0),patbase(a1)
	if CB_SpikeBridge
		move.w	sproffset(a0),sproffset(a1)
	else
		move.w	#make_art_tile(ArtTile_GHZ_Spike_Pole,2,0),sproffset(a1)
	endif
		move.b	#4,actflg(a1)
		move.b	#3,sprpri(a1)
		move.b	#8,sprhsize(a1)
		move.b	d6,hel_frame(a1)
		addq.b	#1,d6
		andi.b	#7,d6
		addi.w	#$10,d3
		cmp.w	xposi(a0),d3	; is this spike in the centre?
		bne.s	Hel_NotCentre	; if not, branch

		move.b	d6,hel_frame(a0) ; set parent spike frame
		addq.b	#1,d6
		andi.b	#7,d6
		addi.w	#$10,d3		; skip to next spike
	if CB_SpikeBridge=0
		addq.b	#1,userflag(a0)
	endif

Hel_NotCentre:
		dbf	d1,Hel_Build ; repeat d1 times (helix length)

Hel_Action:	; Routine 2, 4
	if CB_SpikeBridge
		tst.b	(stageno).w
		bne.s	.draw
		cmpi.b	#4,r_no0(a0)
		beq.s	.ride
		bsr.w	Bri_Solid
		bra.s	.draw
.ride:
		moveq	#0,d1
		move.b	userflag(a0),d1
		lsl.w	#3,d1
		move.w	d1,d2
		addq.w	#8,d1
		bsr.w	ridechk2
		btst	#3,cddat(a0)
		beq.s	.draw
		move.w	xposi(a0),d2
		bsr.w	rideplayset
.draw:
	endif
		bsr.w	Hel_RotateSpikes
		bsr.w	actionsub
		bra.w	Hel_ChkDel

; ||||||||||||||| S U B R O U T I N E |||||||||||||||||||||||||||||||||||||||


Hel_RotateSpikes:
	if CB_LogArt
		cmpi.l	#thashipat,patbase(a0)
		bne.s	.pole
		; A local 12-tick counter. Each segment starts at its own phase.
		subq.b	#1,pattim(a0)
		bpl.s	.same
		move.b	#11,pattim(a0)
		move.b	hel_frame(a0),d0
		add.b	patcnt(a0),d0
		andi.b	#7,d0
		move.b	d0,patno(a0)
		addq.b	#1,patcnt(a0)
		clr.b	colino(a0)
		tst.b	d0
		bne.s	.same
		move.b	#$84,colino(a0)
.same:
		rts
.pole:
	endif
		move.b	(sys_patno).w,d0
		move.b	#0,colino(a0) ; make object harmless
		add.b	hel_frame(a0),d0
		andi.b	#7,d0
		move.b	d0,patno(a0)	; change current frame
		bne.s	locret_7DA6
		move.b	#$84,colino(a0) ; make object harmful

locret_7DA6:
		rts
; End of function Hel_RotateSpikes

; ===========================================================================

Hel_ChkDel:
		out_of_range.w	Hel_DelAll
		rts
; ===========================================================================

Hel_DelAll:
		moveq	#0,d2
		lea	userflag(a0),a2 ; move helix length to a2
		move.b	(a2)+,d2	; move helix length to d2
		subq.b	#2,d2
		bcs.s	Hel_Delete

Hel_DelLoop:
		moveq	#0,d0
		move.b	(a2)+,d0
		lsl.w	#object_size_bits,d0
		addi.l	#playerwk&$FFFFFF,d0
		movea.l	d0,a1		; get child address
		bsr.w	frameout2	; delete object
		dbf	d2,Hel_DelLoop ; repeat d2 times (helix length)

Hel_Delete:	; Routine 6
		bsr.w	frameout
		rts
; ===========================================================================

Hel_Display:	; Routine 8
		bsr.w	Hel_RotateSpikes
		bra.w	actionsub

; ---- end _incObj/17 Spiked Pole Helix.asm
Map_Hel:	include	"_maps/Spiked Pole Helix.asm"
