; ===========================================================================
; HASHI.ASM
; Original file date 1991-04-24, ROM range 0079A6-007FCF (REV01)
; Layout per The Sonic Code Book, Appendix A (Module Map).
; ===========================================================================


; ---- begin _incObj/11 Bridge (part 1).asm
; ---------------------------------------------------------------------------
; Object 11 - GHZ bridge
; ---------------------------------------------------------------------------

hashi:	; disasm: Bridge
		moveq	#0,d0
		move.b	r_no0(a0),d0
		move.w	Bri_Index(pc,d0.w),d1
		jmp	Bri_Index(pc,d1.w)
; ===========================================================================
Bri_Index:	dc.w Bri_Main-Bri_Index, Bri_Action-Bri_Index
		dc.w Bri_Platform-Bri_Index, Bri_Delete-Bri_Index
		dc.w Bri_Delete-Bri_Index, Bri_Display-Bri_Index
; ===========================================================================

Bri_Main:	; Routine 0
		addq.b	#2,r_no0(a0)
		move.l	#hashipat,patbase(a0)
		move.w	#make_art_tile(ArtTile_GHZ_Bridge,2,0),sproffset(a0)
		move.b	#4,actflg(a0)
		move.b	#3,sprpri(a0)
		move.b	#$80,sprhsize(a0)
		move.w	yposi(a0),d2
		move.w	xposi(a0),d3
		_move.b	actno(a0),d4	; copy object number ($11) to d4
		lea	userflag(a0),a2
		moveq	#0,d1
		move.b	(a2),d1		; copy bridge length to d1
		move.b	#0,(a2)+	; clear bridge length
		move.w	d1,d0
		lsr.w	#1,d0
		lsl.w	#4,d0
		sub.w	d0,d3		; d3 is position of leftmost log
		subq.b	#2,d1
		bcs.s	Bri_Action	; don't make more if bridge has only 1 log

.buildloop:
		bsr.w	actwkchk
		bne.s	Bri_Action
		addq.b	#1,userflag(a0)
		cmp.w	xposi(a0),d3	; is this log the leftmost one?
		bne.s	.notleftmost	; if not, branch

		addi.w	#$10,d3
		move.w	d2,yposi(a0)
		move.w	d2,objoff_3C(a0)
		move.w	a0,d5
		subi.w	#playerwk&$FFFF,d5
		lsr.w	#object_size_bits,d5
		andi.w	#$7F,d5
		move.b	d5,(a2)+
		addq.b	#1,userflag(a0)

.notleftmost:
		move.w	a1,d5
		subi.w	#playerwk&$FFFF,d5
		lsr.w	#object_size_bits,d5
		andi.w	#$7F,d5
		move.b	d5,(a2)+
		move.b	#$A,r_no0(a1)
		_move.b	d4,actno(a1)	; load bridge object (d4 = $11)
		move.w	d2,yposi(a1)
		move.w	d2,objoff_3C(a1)
		move.w	d3,xposi(a1)
		move.l	#hashipat,patbase(a1)
		move.w	#make_art_tile(ArtTile_GHZ_Bridge,2,0),sproffset(a1)
		move.b	#4,actflg(a1)
		move.b	#3,sprpri(a1)
		move.b	#8,sprhsize(a1)
		addi.w	#$10,d3
		dbf	d1,.buildloop ; repeat d1 times (length of bridge)

Bri_Action:	; Routine 2
		bsr.s	Bri_Solid
		tst.b	objoff_3E(a0)
		beq.s	.display
		subq.b	#4,objoff_3E(a0)
		bsr.w	Bri_Bend

.display:
		bsr.w	actionsub
		bra.w	Bri_ChkDel

; ||||||||||||||| S U B R O U T I N E |||||||||||||||||||||||||||||||||||||||


Bri_Solid:
		moveq	#0,d1
		move.b	userflag(a0),d1
		lsl.w	#3,d1
		move.w	d1,d2
		addq.w	#8,d1
		add.w	d2,d2
.rideonchk2:				; original name (disasm: Bri_Solid+$E)
		lea	(v_player).w,a1
		tst.w	yspeed(a1)
		bmi.w	Plat_Exit
		move.w	xposi(a1),d0
		sub.w	xposi(a0),d0
		add.w	d1,d0
		bmi.w	Plat_Exit
		cmp.w	d2,d0
		bhs.w	Plat_Exit
		bra.s	Plat_NoXCheck
; End of function Bri_Solid

; ---- end _incObj/11 Bridge (part 1).asm

; ---------------------------------------------------------------------------
; Platform subroutine
; ---------------------------------------------------------------------------

; ||||||||||||||| S U B R O U T I N E |||||||||||||||||||||||||||||||||||||||

rideonchk:	; disasm: PlatformObject
		lea	(v_player).w,a1
		tst.w	yspeed(a1)	; is Sonic moving up/jumping?
		bmi.w	Plat_Exit	; if yes, branch

;		perform x-axis range check
		move.w	xposi(a1),d0
		sub.w	xposi(a0),d0
		add.w	d1,d0
		bmi.w	Plat_Exit
		add.w	d1,d1
		cmp.w	d1,d0
		bhs.w	Plat_Exit

Plat_NoXCheck:
		move.w	yposi(a0),d0
		subq.w	#8,d0

Platform3:
;		perform y-axis range check
		move.w	yposi(a1),d2
		move.b	sprvs(a1),d1
		ext.w	d1
		add.w	d2,d1
		addq.w	#4,d1
		sub.w	d1,d0
		bhi.w	Plat_Exit
		cmpi.w	#-$10,d0
		blo.w	Plat_Exit

		tst.b	(playerflag).w
		bmi.w	Plat_Exit
		cmpi.b	#6,r_no0(a1)
		bhs.w	Plat_Exit
		add.w	d0,d2
		addq.w	#3,d2
		move.w	d2,yposi(a1)
		addq.b	#2,r_no0(a0)

rideonset:	; disasm: loc_74AE
		btst	#3,cddat(a1)
		beq.s	loc_74DC
		moveq	#0,d0
		move.b	rideactwkno(a1),d0
		lsl.w	#object_size_bits,d0
		addi.l	#playerwk&$FFFFFF,d0
		movea.l	d0,a2
		bclr	#3,cddat(a2)
		clr.b	r_no1(a2)
		cmpi.b	#4,r_no0(a2)
		bne.s	loc_74DC
		subq.b	#2,r_no0(a2)

loc_74DC:
		move.w	a0,d0
		subi.w	#playerwk&$FFFF,d0
		lsr.w	#object_size_bits,d0
		andi.w	#$7F,d0
		move.b	d0,rideactwkno(a1)
		move.b	#0,direc(a1)
		move.w	#0,yspeed(a1)
		move.w	xspeed(a1),mspeed(a1)
		btst	#1,cddat(a1)
		beq.s	loc_7512
		move.l	a0,-(sp)
		movea.l	a1,a0
		jsr	(jumpcolsub).l
		movea.l	(sp)+,a0

loc_7512:
		bset	#3,cddat(a1)
		bset	#3,cddat(a0)

Plat_Exit:
		rts
; End of function PlatformObject

; ---------------------------------------------------------------------------
; Sloped platform subroutine (GHZ collapsing ledges and SLZ seesaws)
; ---------------------------------------------------------------------------

; ||||||||||||||| S U B R O U T I N E |||||||||||||||||||||||||||||||||||||||


rideonchk_t:	; disasm: SlopeObject
		lea	(v_player).w,a1
		tst.w	yspeed(a1)
		bmi.w	Plat_Exit
		move.w	xposi(a1),d0
		sub.w	xposi(a0),d0
		add.w	d1,d0
		bmi.s	Plat_Exit
		add.w	d1,d1
		cmp.w	d1,d0
		bhs.s	Plat_Exit
		btst	#0,actflg(a0)
		beq.s	loc_754A
		not.w	d0
		add.w	d1,d0

loc_754A:
		lsr.w	#1,d0
		moveq	#0,d3
		move.b	(a2,d0.w),d3
		move.w	yposi(a0),d0
		sub.w	d3,d0
		bra.w	Platform3
; End of function SlopeObject


; ||||||||||||||| S U B R O U T I N E |||||||||||||||||||||||||||||||||||||||


rideonchk_h:	; disasm: Swing_Solid
		lea	(v_player).w,a1
		tst.w	yspeed(a1)
		bmi.w	Plat_Exit
		move.w	xposi(a1),d0
		sub.w	xposi(a0),d0
		add.w	d1,d0
		bmi.w	Plat_Exit
		add.w	d1,d1
		cmp.w	d1,d0
		bhs.w	Plat_Exit
		move.w	yposi(a0),d0
		sub.w	d3,d0
		bra.w	Platform3
; End of function Obj15_Solid

; ===========================================================================

; ---- begin _incObj/11 Bridge (part 2).asm

Bri_Platform:	; Routine 4
		bsr.s	Bri_WalkOff
		bsr.w	actionsub
		bra.w	Bri_ChkDel

; ---------------------------------------------------------------------------
; Subroutine allowing Sonic to walk off a bridge
; ---------------------------------------------------------------------------

; ||||||||||||||| S U B R O U T I N E |||||||||||||||||||||||||||||||||||||||


Bri_WalkOff:
		moveq	#0,d1
		move.b	userflag(a0),d1
		lsl.w	#3,d1
		move.w	d1,d2
		addq.w	#8,d1
		bsr.s	ridechk2
		bcc.s	locret_75BE
		lsr.w	#4,d0
		move.b	d0,objoff_3F(a0)
		move.b	objoff_3E(a0),d0
		cmpi.b	#$40,d0
		beq.s	loc_75B6
		addq.b	#4,objoff_3E(a0)

loc_75B6:
		bsr.w	Bri_Bend
		bsr.w	Bri_MoveSonic

locret_75BE:
		rts
; End of function Bri_WalkOff

; ---- end _incObj/11 Bridge (part 2).asm

; ---------------------------------------------------------------------------
; Subroutine allowing Sonic to walk or jump off a platform
; ---------------------------------------------------------------------------

; ||||||||||||||| S U B R O U T I N E |||||||||||||||||||||||||||||||||||||||


ridechk:	; disasm: ExitPlatform
		move.w	d1,d2

ridechk2:	; disasm: ExitPlatform2
		add.w	d2,d2
		lea	(v_player).w,a1
		btst	#1,cddat(a1)
		bne.s	loc_75E0
		move.w	xposi(a1),d0
		sub.w	xposi(a0),d0
		add.w	d1,d0
		bmi.s	loc_75E0
		cmp.w	d2,d0
		blo.s	locret_75F2

loc_75E0:
		bclr	#3,cddat(a1)
		move.b	#2,r_no0(a0)
		bclr	#3,cddat(a0)

locret_75F2:
		rts
; End of function ExitPlatform

; ---- begin _incObj/11 Bridge (part 3).asm
; ||||||||||||||| S U B R O U T I N E |||||||||||||||||||||||||||||||||||||||


Bri_MoveSonic:
		moveq	#0,d0
		move.b	objoff_3F(a0),d0
		move.b	objoff_29(a0,d0.w),d0
		lsl.w	#object_size_bits,d0
		addi.l	#playerwk&$FFFFFF,d0
		movea.l	d0,a2
		lea	(v_player).w,a1
		move.w	yposi(a2),d0
		subq.w	#8,d0
		moveq	#0,d1
		move.b	sprvs(a1),d1
		sub.w	d1,d0
		move.w	d0,yposi(a1)	; change Sonic's position on y-axis
		rts
; End of function Bri_MoveSonic


; ||||||||||||||| S U B R O U T I N E |||||||||||||||||||||||||||||||||||||||


Bri_Bend:
		move.b	objoff_3E(a0),d0
		bsr.w	sinset
		move.w	d0,d4
		lea	(Obj11_BendData2).l,a4
		moveq	#0,d0
		move.b	userflag(a0),d0
		lsl.w	#4,d0
		moveq	#0,d3
		move.b	objoff_3F(a0),d3
		move.w	d3,d2
		add.w	d0,d3
		moveq	#0,d5
		lea	(Obj11_BendData).l,a5
		move.b	(a5,d3.w),d5
		andi.w	#$F,d3
		lsl.w	#4,d3
		lea	(a4,d3.w),a3
		lea	objoff_29(a0),a2

loc_765C:
		moveq	#0,d0
		move.b	(a2)+,d0
		lsl.w	#object_size_bits,d0
		addi.l	#playerwk&$FFFFFF,d0
		movea.l	d0,a1
		moveq	#0,d0
		move.b	(a3)+,d0
		addq.w	#1,d0
		mulu.w	d5,d0
		mulu.w	d4,d0
		swap	d0
		add.w	objoff_3C(a1),d0
		move.w	d0,yposi(a1)
		dbf	d2,loc_765C
		moveq	#0,d0
		move.b	userflag(a0),d0
		moveq	#0,d3
		move.b	objoff_3F(a0),d3
		addq.b	#1,d3
		sub.b	d0,d3
		neg.b	d3
		bmi.s	locret_76CA
		move.w	d3,d2
		lsl.w	#4,d3
		lea	(a4,d3.w),a3
		adda.w	d2,a3
		subq.w	#1,d2
		bcs.s	locret_76CA

loc_76A4:
		moveq	#0,d0
		move.b	(a2)+,d0
		lsl.w	#object_size_bits,d0
		addi.l	#playerwk&$FFFFFF,d0
		movea.l	d0,a1
		moveq	#0,d0
		move.b	-(a3),d0
		addq.w	#1,d0
		mulu.w	d5,d0
		mulu.w	d4,d0
		swap	d0
		add.w	objoff_3C(a1),d0
		move.w	d0,yposi(a1)
		dbf	d2,loc_76A4

locret_76CA:
		rts
; End of function Bri_Bend

; ===========================================================================
; ---------------------------------------------------------------------------
; GHZ bridge-bending data
; (Defines how the bridge bends when Sonic walks across it)
; ---------------------------------------------------------------------------
Obj11_BendData:	binclude	"misc/ghzbend1.bin"
		even
Obj11_BendData2:binclude	"misc/ghzbend2.bin"
		even

; ===========================================================================

Bri_ChkDel:
		out_of_range.w	.deletebridge
		rts
; ===========================================================================

.deletebridge:
		moveq	#0,d2
		lea	userflag(a0),a2 ; load bridge length
		move.b	(a2)+,d2	; move bridge length to d2
		subq.b	#1,d2		; subtract 1
		bcs.s	.delparent

.loop:
		moveq	#0,d0
		move.b	(a2)+,d0
		lsl.w	#object_size_bits,d0
		addi.l	#playerwk&$FFFFFF,d0
		movea.l	d0,a1
		cmp.w	a0,d0
		beq.s	.skipdel
		bsr.w	frameout2

.skipdel:
		dbf	d2,.loop ; repeat d2 times (bridge length)

.delparent:
		bsr.w	frameout
		rts
; ===========================================================================

Bri_Delete:	; Routine 6, 8
		bsr.w	frameout
		rts
; ===========================================================================

Bri_Display:	; Routine $A
		bsr.w	actionsub
		rts

; ---- end _incObj/11 Bridge (part 3).asm
hashipat:	include	"_maps/Bridge.asm"	; disasm: Map_Bri
