; Prototype _maps/1B.asm. Keep the original tile IDs and flips.
CBHoleMap: mappingsTable
	mappingsTableEntry.w	.f0
	mappingsTableEntry.w	.f1

.f0:	spriteHeader
	spritePiece	-$20, -$10, 3, 3, $89, 0, 0, 0, 0
	spritePiece	8, -$10, 3, 3, $89, 1, 0, 0, 0
	spritePiece	-8, -8, 2, 2, $92, 0, 0, 0, 0
	spritePiece	-$10, 8, 4, 1, $96, 0, 0, 0, 0
.f0_End

.f1:	spriteHeader
	spritePiece	-$20, -$18, 4, 4, $9A, 0, 0, 0, 0
	spritePiece	0, -$18, 4, 4, $9A, 1, 0, 0, 0
	spritePiece	-$20, 8, 4, 2, $AA, 0, 0, 0, 0
	spritePiece	0, 8, 4, 2, $AA, 1, 0, 0, 0
.f1_End

	even
