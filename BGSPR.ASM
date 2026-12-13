; ===========================================================================
; BGSPR.ASM
; Original file date 1991-03-22, ROM range 008E48-008EDB (REV01)
; Layout per The Sonic Code Book, Appendix A (Module Map).
; ===========================================================================


; ---- begin _incObj/1C Scenery.asm
; ---------------------------------------------------------------------------
; Object 1C - scenery (GHZ bridge stump, SLZ lava thrower)
; ---------------------------------------------------------------------------

bgspr:	; disasm: Scenery
		moveq	#0,d0
		move.b	r_no0(a0),d0
		move.w	Scen_Index(pc,d0.w),d1
		jmp	Scen_Index(pc,d1.w)
; ===========================================================================
Scen_Index:	dc.w Scen_Main-Scen_Index
		dc.w Scen_ChkDel-Scen_Index
; ===========================================================================

Scen_Main:	; Routine 0
		addq.b	#2,r_no0(a0)
		moveq	#0,d0
		move.b	userflag(a0),d0 ; copy object subtype to d0
		mulu.w	#$A,d0		; multiply by $A
		lea	Scen_Values(pc,d0.w),a1
		move.l	(a1)+,patbase(a0)
		move.w	(a1)+,sproffset(a0)
		ori.b	#4,actflg(a0)
		move.b	(a1)+,patno(a0)
		move.b	(a1)+,sprhsize(a0)
		move.b	(a1)+,sprpri(a0)
		move.b	(a1)+,colino(a0)

Scen_ChkDel:	; Routine 2
		out_of_range.w	frameout
		bra.w	actionsub
; ===========================================================================
; ---------------------------------------------------------------------------
; Variables for object $1C are stored in an array
; ---------------------------------------------------------------------------
Scen_Values:	dc.l hassyapat                                     ; mappings address
		dc.w make_art_tile(ArtTile_SLZ_Fireball_Launcher,2,0) ; VRAM setting
		dc.b 0,	8, 2, 0                                   ; frame, width, priority, collision response
		dc.l hassyapat
		dc.w make_art_tile(ArtTile_SLZ_Fireball_Launcher,2,0)
		dc.b 0,	8, 2, 0
		dc.l hassyapat
		dc.w make_art_tile(ArtTile_SLZ_Fireball_Launcher,2,0)
		dc.b 0,	8, 2, 0
		dc.l hashipat
		dc.w make_art_tile(ArtTile_GHZ_Bridge,2,0)
		dc.b 1,	$10, 1,	0
		even

; ---- end _incObj/1C Scenery.asm
hassyapat:	include	"_maps/Scenery.asm"	; disasm: Map_Scen
