; ---------------------------------------------------------------------------
; Sprite mappings - Splats (usapat), restored from the original USA.ASM:116-135
; (The Sonic Code Book). Sprite-tool size: H 24, V 40. Tiles $00-$1C (usacg).
; ---------------------------------------------------------------------------
usapat_internal:	mappingsTable
	mappingsTableEntry.w	.U01
	mappingsTableEntry.w	.U02

.U01:	spriteHeader		; usasp0 "U01": falling
	spritePiece	-$C, -$14, 3, 4, 0, 0, 0, 0, 0
	spritePiece	-$C, $C, 3, 1, $C, 0, 0, 0, 0
.U01_End

.U02:	spriteHeader		; usasp1 "U02": rising
	spritePiece	-$C, -$14, 3, 4, $F, 0, 0, 0, 0
	spritePiece	-5, $C, 2, 1, $1B, 0, 0, 0, 0
.U02_End

	even
