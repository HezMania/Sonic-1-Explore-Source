; ---------------------------------------------------------------------------
; Sprite mappings - invisible lava tag (MZ)
; ---------------------------------------------------------------------------
Map_LTag_internal:	mappingsTable
	if CB_LavaMarkers
	mappingsTableEntry.w	.f0
	mappingsTableEntry.w	.f1
	mappingsTableEntry.w	.f2

.f0:	spriteHeader
	spritePiece	-32, -32, 2, 2, $18, 0, 0, 0, 0
	spritePiece	16, -32, 2, 2, $18, 0, 0, 0, 0
	spritePiece	-32, 16, 2, 2, $18, 0, 0, 0, 0
	spritePiece	16, 16, 2, 2, $18, 0, 0, 0, 0
.f0_End

.f1:	spriteHeader
	spritePiece	-64, -32, 2, 2, $18, 0, 0, 0, 0
	spritePiece	48, -32, 2, 2, $18, 0, 0, 0, 0
	spritePiece	-64, 16, 2, 2, $18, 0, 0, 0, 0
	spritePiece	48, 16, 2, 2, $18, 0, 0, 0, 0
.f1_End

.f2:	spriteHeader
	spritePiece	-128, -32, 2, 2, $18, 0, 0, 0, 0
	spritePiece	112, -32, 2, 2, $18, 0, 0, 0, 0
	spritePiece	-128, 16, 2, 2, $18, 0, 0, 0, 0
	spritePiece	112, 16, 2, 2, $18, 0, 0, 0, 0
.f2_End
	else
	mappingsTableEntry.w	.f0

.f0:	spriteHeader	; no sprite, because the tag is invisible!
.f0_End

	endif
	even
