; Prototype _maps/GHZ Edge Door.asm. Keep the original tile IDs and flips.
CBGateMap: mappingsTable
	mappingsTableEntry.w	.f0
	mappingsTableEntry.w	.f1

.f0:	spriteHeader
	spritePiece	-$C, -$10, 3, 1, $EA, 0, 0, 0, 0
	spritePiece	-$C, -8, 3, 1, $EA, 0, 1, 0, 0
	spritePiece	-$C, 0, 3, 1, $EA, 0, 0, 0, 0
	spritePiece	-$C, 8, 3, 1, $ED, 0, 0, 0, 0
.f0_End

.f1:	spriteHeader
	spritePiece	-$C, -$10, 3, 1, $F0, 0, 0, 0, 0
	spritePiece	-$C, -8, 3, 1, $F0, 0, 1, 0, 0
	spritePiece	-$C, 0, 3, 2, $F3, 0, 0, 0, 0
.f1_End

	even
