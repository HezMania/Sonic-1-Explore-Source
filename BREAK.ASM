; ===========================================================================
; BREAK.ASM
; Original file date 1991-04-07, ROM range 00888E-008E47 (REV01)
; Layout per The Sonic Code Book, Appendix A (Module Map).
; ===========================================================================
; ---------------------------------------------------------------------------
; Translated developer comments from the original BREAK.ASM
; (The Sonic Code Book, Appendices N/O). Line numbers are the original file's.
; Comments tied to a known label are placed inline above that label instead.
; ---------------------------------------------------------------------------
; [BREAK.ASM:526-527, 530] ＺＯＮＥ３用
;     "For ZONE3” (MZ)"
;     (annotates: break2sp0/1)
; [BREAK.ASM:528-529, 553] ＺＯＮＥ４用
;     "For ZONE4” (SLZ)"
;     (annotates: break2sp2/3)


; ---- begin _incObj/1A Collapsing Ledge (part 1).asm
; ---------------------------------------------------------------------------
; Object 1A - GHZ collapsing ledge
; ---------------------------------------------------------------------------

break:	; disasm: CollapseLedge
		moveq	#0,d0
		move.b	r_no0(a0),d0
		move.w	Ledge_Index(pc,d0.w),d1
		jmp	Ledge_Index(pc,d1.w)
; ===========================================================================
Ledge_Index:	dc.w Ledge_Main-Ledge_Index, Ledge_Touch-Ledge_Index
		dc.w Ledge_Collapse-Ledge_Index, Ledge_Display-Ledge_Index
		dc.w Ledge_Delete-Ledge_Index, Ledge_WalkOff-Ledge_Index

ledge_timedelay = objoff_38		; time between touching the ledge and it collapsing
ledge_collapse_flag = objoff_3A		; collapse flag
; ===========================================================================

Ledge_Main:	; Routine 0
		addq.b	#2,r_no0(a0)
		move.l	#Map_Ledge,patbase(a0)
		move.w	#make_art_tile(ArtTile_Level,2,0),sproffset(a0)
		ori.b	#4,actflg(a0)
		move.b	#4,sprpri(a0)
		move.b	#7,ledge_timedelay(a0) ; set time delay for collapse
		move.b	#$64,sprhsize(a0)
		move.b	userflag(a0),patno(a0)
		move.b	#$38,sprvs(a0)
		bset	#4,actflg(a0)

Ledge_Touch:	; Routine 2
		tst.b	ledge_collapse_flag(a0)	; is ledge collapsing?
		beq.s	.slope		; if not, branch
		tst.b	ledge_timedelay(a0)	; has time reached zero?
		beq.w	Ledge_Fragment	; if yes, branch
		subq.b	#1,ledge_timedelay(a0) ; subtract 1 from time

.slope:
		move.w	#$30,d1
		lea	(Ledge_SlopeData).l,a2
		bsr.w	rideonchk_t
		bra.w	frameoutchk
; ===========================================================================

Ledge_Collapse:	; Routine 4
		tst.b	ledge_timedelay(a0)
		beq.w	loc_847A
		move.b	#1,ledge_collapse_flag(a0)	; set collapse flag
		subq.b	#1,ledge_timedelay(a0)

; ||||||||||||||| S U B R O U T I N E |||||||||||||||||||||||||||||||||||||||


Ledge_WalkOff:	; Routine $A
		move.w	#$30,d1
		bsr.w	ridechk
		move.w	#$30,d1
		lea	(Ledge_SlopeData).l,a2
		move.w	xposi(a0),d2
		bsr.w	rideplayset_t
		bra.w	frameoutchk
; End of function Ledge_WalkOff

; ===========================================================================

Ledge_Display:	; Routine 6
		tst.b	ledge_timedelay(a0)	; has time delay reached zero?
		beq.s	Ledge_TimeZero	; if yes, branch
		tst.b	ledge_collapse_flag(a0)	; is ledge collapsing?
		bne.w	loc_82D0	; if yes, branch
		subq.b	#1,ledge_timedelay(a0) ; subtract 1 from time
		bra.w	actionsub
; ===========================================================================

loc_82D0:
		subq.b	#1,ledge_timedelay(a0)
		bsr.w	Ledge_WalkOff
		lea	(v_player).w,a1
		btst	#3,cddat(a1)
		beq.s	loc_82FC
		tst.b	ledge_timedelay(a0)
		bne.s	locret_8308
		bclr	#3,cddat(a1)
		bclr	#5,cddat(a1)
		move.b	#id_Run,obPrevAni(a1) ; restart Sonic's animation

loc_82FC:
		move.b	#0,ledge_collapse_flag(a0)
		move.b	#6,r_no0(a0) ; run "Ledge_Display" routine

locret_8308:
		rts
; ===========================================================================

Ledge_TimeZero:
		bsr.w	ObjectFall
		bsr.w	actionsub
		tst.b	actflg(a0)
		bpl.s	Ledge_Delete
		rts
; ===========================================================================

Ledge_Delete:	; Routine 8
		bsr.w	frameout
		rts

; ---- end _incObj/1A Collapsing Ledge (part 1).asm
; ---- begin _incObj/53 Collapsing Floors.asm
; ---------------------------------------------------------------------------
; Object 53 - collapsing floors (MZ, SLZ, SBZ)
; ---------------------------------------------------------------------------

break2:	; disasm: CollapseFloor
		moveq	#0,d0
		move.b	r_no0(a0),d0
		move.w	CFlo_Index(pc,d0.w),d1
		jmp	CFlo_Index(pc,d1.w)
; ===========================================================================
CFlo_Index:	dc.w CFlo_Main-CFlo_Index, CFlo_Touch-CFlo_Index
		dc.w CFlo_Collapse-CFlo_Index, CFlo_Display-CFlo_Index
		dc.w CFlo_Delete-CFlo_Index, CFlo_WalkOff-CFlo_Index

cflo_timedelay = objoff_38
cflo_collapse_flag = objoff_3A
; ===========================================================================

CFlo_Main:	; Routine 0
		addq.b	#2,r_no0(a0)
		move.l	#break2pat,patbase(a0)
		move.w	#make_art_tile(ArtTile_MZ_Block,2,0),sproffset(a0)
		cmpi.b	#id_SLZ,(stageno).w ; check if level is SLZ
		bne.s	.notSLZ

		move.w	#make_art_tile(ArtTile_SLZ_Collapsing_Floor,2,0),sproffset(a0) ; SLZ specific code
		addq.b	#2,patno(a0)

.notSLZ:
		cmpi.b	#id_SBZ,(stageno).w ; check if level is SBZ
		bne.s	.notSBZ
		move.w	#make_art_tile(ArtTile_SBZ_Collapsing_Floor,2,0),sproffset(a0) ; SBZ specific code

.notSBZ:
		ori.b	#4,actflg(a0)
		move.b	#4,sprpri(a0)
		move.b	#7,cflo_timedelay(a0)
		move.b	#$44,sprhsize(a0)

CFlo_Touch:	; Routine 2
		tst.b	cflo_collapse_flag(a0)	; has Sonic touched the object?
		beq.s	.solid		; if not, branch
		tst.b	cflo_timedelay(a0)	; has time delay reached zero?
		beq.w	CFlo_Fragment	; if yes, branch
		subq.b	#1,cflo_timedelay(a0) ; subtract 1 from time

.solid:
		move.w	#$20,d1
		bsr.w	rideonchk
		tst.b	userflag(a0)
		bpl.s	.remstate
		btst	#3,cddat(a1)
		beq.s	.remstate
		bclr	#0,actflg(a0)
		move.w	xposi(a1),d0
		sub.w	xposi(a0),d0
		bcc.s	.remstate
		bset	#0,actflg(a0)

.remstate:
		bra.w	frameoutchk
; ===========================================================================

CFlo_Collapse:	; Routine 4
		tst.b	cflo_timedelay(a0)
		beq.w	loc_8458
		move.b	#1,cflo_collapse_flag(a0)	; set object as "touched"
		subq.b	#1,cflo_timedelay(a0)

; ||||||||||||||| S U B R O U T I N E |||||||||||||||||||||||||||||||||||||||


CFlo_WalkOff:	; Routine $A
		move.w	#$20,d1
		bsr.w	ridechk
		move.w	xposi(a0),d2
		bsr.w	rideplayset
		bra.w	frameoutchk
; End of function CFlo_WalkOff

; ===========================================================================

CFlo_Display:	; Routine 6
		tst.b	cflo_timedelay(a0)	; has time delay reached zero?
		beq.s	CFlo_TimeZero	; if yes, branch
		tst.b	cflo_collapse_flag(a0)	; has Sonic touched the object?
		bne.w	loc_8402	; if yes, branch
		subq.b	#1,cflo_timedelay(a0); subtract 1 from time
		bra.w	actionsub
; ===========================================================================

loc_8402:
		subq.b	#1,cflo_timedelay(a0)
		bsr.w	CFlo_WalkOff
		lea	(v_player).w,a1
		btst	#3,cddat(a1)
		beq.s	loc_842E
		tst.b	cflo_timedelay(a0)
		bne.s	locret_843A
		bclr	#3,cddat(a1)
		bclr	#5,cddat(a1)
		move.b	#id_Run,obPrevAni(a1) ; restart Sonic's animation

loc_842E:
		move.b	#0,cflo_collapse_flag(a0)
		move.b	#6,r_no0(a0) ; run "CFlo_Display" routine

locret_843A:
		rts
; ===========================================================================

CFlo_TimeZero:
		bsr.w	ObjectFall
		bsr.w	actionsub
		tst.b	actflg(a0)
		bpl.s	CFlo_Delete
		rts
; ===========================================================================

CFlo_Delete:	; Routine 8
		bsr.w	frameout
		rts
; ===========================================================================

CFlo_Fragment:
		move.b	#0,cflo_collapse_flag(a0)

loc_8458:
		lea	(CFlo_Data2).l,a4
		btst	#0,userflag(a0)
		beq.s	loc_846C
		lea	(CFlo_Data3).l,a4

loc_846C:
		moveq	#7,d1
		addq.b	#1,patno(a0)
		bra.s	loc_8486

; ---- end _incObj/53 Collapsing Floors.asm

; ===========================================================================

Ledge_Fragment:
		move.b	#0,ledge_collapse_flag(a0)

loc_847A:
		lea	(CFlo_Data1).l,a4
		moveq	#$18,d1
		addq.b	#2,patno(a0)

loc_8486:
		moveq	#0,d0
		move.b	patno(a0),d0
		add.w	d0,d0
		movea.l	patbase(a0),a3
		adda.w	(a3,d0.w),a3
		addq.w	#1,a3
		bset	#5,actflg(a0)
		_move.b	actno(a0),d4
		move.b	actflg(a0),d5
		movea.l	a0,a1
		bra.s	loc_84B2
; ===========================================================================

loc_84AA:
		bsr.w	actwkchk
		bne.s	loc_84F2
		addq.w	#5,a3

loc_84B2:
		move.b	#6,r_no0(a1)
		_move.b	d4,actno(a1)
		move.l	a3,patbase(a1)
		move.b	d5,actflg(a1)
		move.w	xposi(a0),xposi(a1)
		move.w	yposi(a0),yposi(a1)
		move.w	sproffset(a0),sproffset(a1)
		move.b	sprpri(a0),sprpri(a1)
		move.b	sprhsize(a0),sprhsize(a1)
		move.b	(a4)+,ledge_timedelay(a1)
		cmpa.l	a0,a1
		bhs.s	loc_84EE
		bsr.w	actionsub2

loc_84EE:
		dbf	d1,loc_84AA

loc_84F2:
		bsr.w	actionsub
		move.w	#sfx_Collapse,d0
		jmp	(soundset).l	; play collapsing sound
; ===========================================================================
; ---------------------------------------------------------------------------
; Disintegration data for collapsing ledges (MZ, SLZ, SBZ)
; ---------------------------------------------------------------------------
CFlo_Data1:	dc.b $1C, $18, $14, $10, $1A, $16, $12,	$E, $A,	6, $18,	$14, $10, $C, 8, 4
		dc.b $16, $12, $E, $A, 6, 2, $14, $10, $C, 0
CFlo_Data2:	dc.b $1E, $16, $E, 6, $1A, $12,	$A, 2
CFlo_Data3:	dc.b $16, $1E, $1A, $12, 6, $E,	$A, 2

; ---------------------------------------------------------------------------
; Sloped platform subroutine (GHZ collapsing ledges and MZ platforms)
; ---------------------------------------------------------------------------

; ||||||||||||||| S U B R O U T I N E |||||||||||||||||||||||||||||||||||||||


rideplayset_t:	; disasm: SlopeObject2
		lea	(v_player).w,a1
		btst	#3,cddat(a1)
		beq.s	locret_856E
		move.w	xposi(a1),d0
		sub.w	xposi(a0),d0
		add.w	d1,d0
		lsr.w	#1,d0
		btst	#0,actflg(a0)
		beq.s	loc_854E
		not.w	d0
		add.w	d1,d0

loc_854E:
		moveq	#0,d1
		move.b	(a2,d0.w),d1
		move.w	yposi(a0),d0
		sub.w	d1,d0
		moveq	#0,d1
		move.b	sprvs(a1),d1
		sub.w	d1,d0
		move.w	d0,yposi(a1)
		sub.w	xposi(a0),d2
		sub.w	d2,xposi(a1)

locret_856E:
		rts
; End of function SlopeObject2

; ===========================================================================
; ---------------------------------------------------------------------------
; Collision data for GHZ collapsing ledge
; ---------------------------------------------------------------------------
Ledge_SlopeData:
		binclude	"misc/GHZ Collapsing Ledge Heightmap.bin"
		even

Map_Ledge:	include	"_maps/Collapsing Ledge.asm"
break2pat:	include	"_maps/Collapsing Floors.asm"	; disasm: Map_CFlo
