; ---------------------------------------------------------------------------
; Sprite mappings - buzz bomber missile vanishing
; ---------------------------------------------------------------------------
Map_MisDissolve_internal:	mappingsTable
	mappingsTableEntry.w	byte_8EAE
	mappingsTableEntry.w	byte_8EB4
	mappingsTableEntry.w	byte_8EBA
	mappingsTableEntry.w	byte_8EC0

byte_8EAE:	spriteHeader
	if CB_HogBurst
	spritePiece	-$C, -$C, 3, 3, ArtTile_BurstAB, 0, 0, 0, 0
	else
	spritePiece	-$C, -$C, 3, 3, 0, 0, 0, 0, 0
	endif
byte_8EAE_End

byte_8EB4:	spriteHeader
	if CB_HogBurst
	spritePiece	-$C, -$C, 3, 3, (ArtTile_BurstAB+9), 0, 0, 0, 0
	else
	spritePiece	-$C, -$C, 3, 3, 9, 0, 0, 0, 0
	endif
byte_8EB4_End

byte_8EBA:	spriteHeader
	if CB_HogBurst
	spritePiece	-$C, -$C, 3, 3, ArtTile_BurstC, 0, 0, 0, 0
	else
	spritePiece	-$C, -$C, 3, 3, $12, 0, 0, 0, 0
	endif
byte_8EBA_End

byte_8EC0:	spriteHeader
	if CB_HogBurst
	spritePiece	-$C, -$C, 2, 3, ArtTile_BurstDL, 0, 0, 0, 0
	spritePiece	4, -$C, 1, 3, ArtTile_BurstDR, 0, 0, 0, 0
	else
	spritePiece	-$C, -$C, 3, 3, $1B, 0, 0, 0, 0
	endif
byte_8EC0_End

	even
