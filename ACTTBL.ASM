; ===========================================================================
; ACTTBL.ASM
; ROM range 06AF24-071353 (REV01)
; Layout per The Sonic Code Book, Appendix A (Module Map).
; ===========================================================================

		; ObjPos_Index starts at $6B000 in all revisions, which amounts
		; to $9C bytes of padding for rev00 and $DC for rev01/rev02.
		; From a technical standpoint, this padding serves no purpose.
	if CB_RollingBall
ballpat:	include	"_maps/GHZ Ball.asm"	; disasm: Map_GBall
	endif
	if CB_Splats
usapat:	include	"_maps/Splats.asm"
	endif
		if PaddingOptimization=0
			align	$100
		endif
	
; ---------------------------------------------------------------------------
; Sprite locations index
; ---------------------------------------------------------------------------
asettbl:	; disasm: ObjPos_Index
		; GHZ
		dc.w ObjPos_GHZ1-asettbl, ObjPos_Null-asettbl
		dc.w ObjPos_GHZ2-asettbl, ObjPos_Null-asettbl
		dc.w ObjPos_GHZ3-asettbl, ObjPos_Null-asettbl
		dc.w ObjPos_GHZ1-asettbl, ObjPos_Null-asettbl
		; LZ
		dc.w ObjPos_LZ1-asettbl, ObjPos_Null-asettbl
		dc.w ObjPos_LZ2-asettbl, ObjPos_Null-asettbl
		dc.w ObjPos_LZ3-asettbl, ObjPos_Null-asettbl
		dc.w ObjPos_SBZ3-asettbl, ObjPos_Null-asettbl
		; MZ
		dc.w ObjPos_MZ1-asettbl, ObjPos_Null-asettbl
		dc.w ObjPos_MZ2-asettbl, ObjPos_Null-asettbl
		dc.w ObjPos_MZ3-asettbl, ObjPos_Null-asettbl
		dc.w ObjPos_MZ1-asettbl, ObjPos_Null-asettbl
		; SLZ
		dc.w ObjPos_SLZ1-asettbl, ObjPos_Null-asettbl
		dc.w ObjPos_SLZ2-asettbl, ObjPos_Null-asettbl
		dc.w ObjPos_SLZ3-asettbl, ObjPos_Null-asettbl
		dc.w ObjPos_SLZ1-asettbl, ObjPos_Null-asettbl
		; SYZ
		dc.w ObjPos_SYZ1-asettbl, ObjPos_Null-asettbl
		dc.w ObjPos_SYZ2-asettbl, ObjPos_Null-asettbl
		dc.w ObjPos_SYZ3-asettbl, ObjPos_Null-asettbl
		dc.w ObjPos_SYZ1-asettbl, ObjPos_Null-asettbl
		; SBZ
		dc.w ObjPos_SBZ1-asettbl, ObjPos_Null-asettbl
		dc.w ObjPos_SBZ2-asettbl, ObjPos_Null-asettbl
		dc.w ObjPos_FZ-asettbl, ObjPos_Null-asettbl
		dc.w ObjPos_SBZ1-asettbl, ObjPos_Null-asettbl
		zonewarning asettbl,$10
		; Ending
		dc.w ObjPos_End-asettbl, ObjPos_Null-asettbl
		dc.w ObjPos_End-asettbl, ObjPos_Null-asettbl
		dc.w ObjPos_End-asettbl, ObjPos_Null-asettbl
		dc.w ObjPos_End-asettbl, ObjPos_Null-asettbl
		; --- Put extra object data here. ---
ObjPosLZPlatform_Index:
		dc.w ObjPos_LZ1pf1-asettbl, ObjPos_LZ1pf2-asettbl
		dc.w ObjPos_LZ2pf1-asettbl, ObjPos_LZ2pf2-asettbl
		dc.w ObjPos_LZ3pf1-asettbl, ObjPos_LZ3pf2-asettbl
		dc.w ObjPos_LZ1pf1-asettbl, ObjPos_LZ1pf2-asettbl
ObjPosSBZPlatform_Index:
		dc.w ObjPos_SBZ1pf1-asettbl, ObjPos_SBZ1pf2-asettbl
		dc.w ObjPos_SBZ1pf3-asettbl, ObjPos_SBZ1pf4-asettbl
		dc.w ObjPos_SBZ1pf5-asettbl, ObjPos_SBZ1pf6-asettbl
		dc.w ObjPos_SBZ1pf1-asettbl, ObjPos_SBZ1pf2-asettbl
		dc.b $FF, $FF, 0, 0, 0,	0

ObjPos_GHZ1:
	if Pass3&CB_ProtoSpawns
		include "objpos/CB_ghz1_test.inc"
	else
	if CB_ProtoSpawns&CB_RollingBall
		binclude	"objpos/CB_ghz1.bin"
	else
		binclude	"objpos/ghz1.bin"
	endif
	endif
		even
ObjPos_GHZ2:
	if CB_CutPlacements
		binclude	"objpos/CB_ghz2.bin"
	else
		binclude	"objpos/ghz2.bin"
	endif
		even
ObjPos_GHZ3:
	if Revision=0
		binclude	"objpos/ghz3.bin"
		even
	else
		binclude	"objpos/ghz3 (JP1).bin"
		even
	endif

ObjPos_LZ1:
	if Revision=0
	if CB_CutPlacements
		binclude	"objpos/CB_lz1.bin"
	else
		binclude	"objpos/lz1.bin"
	endif
		even
	else
	if CB_CutPlacements
		binclude	"objpos/CB_lz1 (JP1).bin"
	else
		binclude	"objpos/lz1 (JP1).bin"
	endif
		even
	endif
ObjPos_LZ2:	binclude	"objpos/lz2.bin"
		even
ObjPos_LZ3:
	if Revision=0
		binclude	"objpos/lz3.bin"
		even
	else
	if CB_CutPlacements
		binclude	"objpos/CB_lz3 (JP1).bin"
	else
		binclude	"objpos/lz3 (JP1).bin"
	endif
		even
	endif
ObjPos_SBZ3:	binclude	"objpos/sbz3.bin"
		even
ObjPos_LZ1pf1:	binclude	"objpos/lz1pf1.bin"
		even
ObjPos_LZ1pf2:	binclude	"objpos/lz1pf2.bin"
		even
ObjPos_LZ2pf1:	binclude	"objpos/lz2pf1.bin"
		even
ObjPos_LZ2pf2:	binclude	"objpos/lz2pf2.bin"
		even
ObjPos_LZ3pf1:	binclude	"objpos/lz3pf1.bin"
		even
ObjPos_LZ3pf2:	binclude	"objpos/lz3pf2.bin"
		even

ObjPos_MZ1:
	if Revision=0
	if CB_ProtoSpawns&CB_Splats
		binclude	"objpos/CB_mz1.bin"
	else
		binclude	"objpos/mz1.bin"
	endif
		even
	else
	if CB_ProtoSpawns&CB_Splats
		binclude	"objpos/CB_mz1 (JP1).bin"
	else
		binclude	"objpos/mz1 (JP1).bin"
	endif
		even
	endif
ObjPos_MZ2:	binclude	"objpos/mz2.bin"
		even
ObjPos_MZ3:	binclude	"objpos/mz3.bin"
		even

ObjPos_SLZ1:	binclude	"objpos/slz1.bin"
		even
ObjPos_SLZ2:	binclude	"objpos/slz2.bin"
		even
ObjPos_SLZ3:	binclude	"objpos/slz3.bin"
		even
ObjPos_SYZ1:	binclude	"objpos/syz1.bin"
		even
ObjPos_SYZ2:	binclude	"objpos/syz2.bin"
		even
ObjPos_SYZ3:
	if Revision=0
		binclude	"objpos/syz3.bin"
		even
	else
		binclude	"objpos/syz3 (JP1).bin"
		even
	endif

ObjPos_SBZ1:
	if Revision=0
	if CB_CutPlacements
		binclude	"objpos/CB_sbz1.bin"
	else
		binclude	"objpos/sbz1.bin"
	endif
		even
	else
	if CB_CutPlacements
		binclude	"objpos/CB_sbz1 (JP1).bin"
	else
		binclude	"objpos/sbz1 (JP1).bin"
	endif
		even
	endif
ObjPos_SBZ2:
	if CB_CutPlacements&(CB_ProtoRingWarp<>0)
		binclude	"objpos/CB_sbz2.bin"
	else
		binclude	"objpos/sbz2.bin"
	endif
		even
ObjPos_FZ:	binclude	"objpos/fz.bin"
		even
ObjPos_SBZ1pf1:	binclude	"objpos/sbz1pf1.bin"
		even
ObjPos_SBZ1pf2:	binclude	"objpos/sbz1pf2.bin"
		even
ObjPos_SBZ1pf3:	binclude	"objpos/sbz1pf3.bin"
		even
ObjPos_SBZ1pf4:	binclude	"objpos/sbz1pf4.bin"
		even
ObjPos_SBZ1pf5:	binclude	"objpos/sbz1pf5.bin"
		even
ObjPos_SBZ1pf6:	binclude	"objpos/sbz1pf6.bin"
		even

ObjPos_End:	binclude	"objpos/ending.bin"
		even

ObjPos_Null:	dc.b $FF, $FF, 0, 0, 0,	0

