; ===========================================================================
; TBL.ASM
; ROM range 0628C0-06AF23 (REV01)
; Layout per The Sonic Code Book, Appendix A (Module Map).
; ===========================================================================

		; AngleMap starts at $62900 in all revisions, which amounts
		; to $104 bytes of padding for rev00 and $40 for rev01/rev02.
		; From a technical standpoint, this padding serves no purpose.
		if PaddingOptimization=0
			if Revision=0
				dc.b	[$104]$FF
			else
				dc.b	[$40]$FF
			endif
		endif

; ---------------------------------------------------------------------------
; Collision data
; ---------------------------------------------------------------------------
scddirtbl:	binclude	"collide/Angle Map.bin"	; disasm: AngleMap
		even
scdtbl:	binclude	"collide/Collision Array (Normal).bin"	; disasm: CollArray1
scdtblwk = scdtbl
		even
scdtblwk2:	binclude	"collide/Collision Array (Rotated).bin"	; disasm: CollArray2
		even
zone1scd:	binclude	"collide/GHZ.bin"	; GHZ index [disasm: Col_GHZ]
		even
zone2scd:		binclude	"collide/LZ.bin"	; LZ index [disasm: Col_LZ]
		even
zone3scd:		binclude	"collide/MZ.bin"	; MZ index [disasm: Col_MZ]
		even
zone4scd:	binclude	"collide/SLZ.bin"	; SLZ index [disasm: Col_SLZ]
		even
zone5scd:	binclude	"collide/SYZ.bin"	; SYZ index [disasm: Col_SYZ]
		even
zone6scd:	binclude	"collide/SBZ.bin"	; SBZ index [disasm: Col_SBZ]
		even

; ---------------------------------------------------------------------------
; Special Stage layouts
; ---------------------------------------------------------------------------
rotmaptbl0:		binclude	"sslayout/1.eni"	; disasm: SS_1
		even
rotmaptbl1:		binclude	"sslayout/2.eni"	; disasm: SS_2
		even
rotmaptbl2:		binclude	"sslayout/3.eni"	; disasm: SS_3
		even
rotmaptbl3:		binclude	"sslayout/4.eni"	; disasm: SS_4
		even
	if Revision=0
rotmaptbl4:		binclude	"sslayout/5.eni"	; disasm: SS_5
		even
rotmaptbl5:		binclude	"sslayout/6.eni"	; disasm: SS_6
		even
	else
		; SS 5 and 6 had broken objects outside the accessible layout;
		; rev01 removes those - remaining layouts stay unchanged.
rotmaptbl4:		binclude	"sslayout/5 (JP1).eni"	; disasm: SS_5
		even
rotmaptbl5:		binclude	"sslayout/6 (JP1).eni"	; disasm: SS_6
		even
	endif

; ---------------------------------------------------------------------------
; Animated uncompressed graphics
; ---------------------------------------------------------------------------
takicg:	binclude	"artunc/GHZ Waterfall.bin"	; disasm: Art_GhzWater
		even
himawaricg:	binclude	"artunc/GHZ Flower Large.bin"	; disasm: Art_GhzFlower1
		even
hanacg:	binclude	"artunc/GHZ Flower Small.bin"	; disasm: Art_GhzFlower2
		even
yogancg1:	binclude	"artunc/MZ Lava Surface.bin"	; disasm: Art_MzLava1
		even
yogancg2:	binclude	"artunc/MZ Lava.bin"	; disasm: Art_MzLava2
		even
efirecg:	binclude	"artunc/MZ Background Torch.bin"	; disasm: Art_MzTorch
		even
bomcg:	binclude	"artunc/SBZ Background Smoke.bin"	; disasm: Art_SbzSmoke
		even

; ---------------------------------------------------------------------------
; Level layout index
; Format: foreground, background, leftover/unused
; ---------------------------------------------------------------------------
zonemaptbl:	; disasm: Level_Index
		; GHZ
		dc.w Level_GHZ1-zonemaptbl, Level_GHZbg-zonemaptbl, Level_GHZ1Unk-zonemaptbl
		dc.w Level_GHZ2-zonemaptbl, Level_GHZbg-zonemaptbl, Level_GHZ2Unk-zonemaptbl
		dc.w Level_GHZ3-zonemaptbl, Level_GHZbg-zonemaptbl, Level_GHZ3Unk-zonemaptbl
		dc.w Level_GHZ4Unk-zonemaptbl, Level_GHZ4Unk-zonemaptbl, Level_GHZ4Unk-zonemaptbl
		; LZ
		dc.w Level_LZ1-zonemaptbl, Level_LZbg-zonemaptbl, Level_LZ1Unk-zonemaptbl
		dc.w Level_LZ2-zonemaptbl, Level_LZbg-zonemaptbl, Level_LZ2Unk-zonemaptbl
		dc.w Level_LZ3-zonemaptbl, Level_LZbg-zonemaptbl, Level_LZ3Unk-zonemaptbl
		dc.w Level_SBZ3-zonemaptbl, Level_LZbg-zonemaptbl, Level_SBZ3Unk-zonemaptbl
		; MZ
		dc.w Level_MZ1-zonemaptbl, Level_MZ1bg-zonemaptbl, Level_MZ1-zonemaptbl
		dc.w Level_MZ2-zonemaptbl, Level_MZ2bg-zonemaptbl, Level_MZ2Unk-zonemaptbl
		dc.w Level_MZ3-zonemaptbl, Level_MZ3bg-zonemaptbl, Level_MZ3Unk-zonemaptbl
		dc.w Level_MZ4Unk-zonemaptbl, Level_MZ4Unk-zonemaptbl, Level_MZ4Unk-zonemaptbl
		; SLZ
		dc.w Level_SLZ1-zonemaptbl, Level_SLZbg-zonemaptbl, Level_SLZ1Unk-zonemaptbl
		dc.w Level_SLZ2-zonemaptbl, Level_SLZbg-zonemaptbl, Level_SLZ1Unk-zonemaptbl
		dc.w Level_SLZ3-zonemaptbl, Level_SLZbg-zonemaptbl, Level_SLZ1Unk-zonemaptbl
		dc.w Level_SLZ1Unk-zonemaptbl, Level_SLZ1Unk-zonemaptbl, Level_SLZ1Unk-zonemaptbl
		; SYZ
		dc.w Level_SYZ1-zonemaptbl, Level_SYZbg-zonemaptbl, Level_SYZ1Unk-zonemaptbl
		dc.w Level_SYZ2-zonemaptbl, Level_SYZbg-zonemaptbl, Level_SYZ2Unk-zonemaptbl
		dc.w Level_SYZ3-zonemaptbl, Level_SYZbg-zonemaptbl, Level_SYZ3Unk-zonemaptbl
		dc.w Level_SYZ4Unk-zonemaptbl, Level_SYZ4Unk-zonemaptbl, Level_SYZ4Unk-zonemaptbl
		; SBZ
		dc.w Level_SBZ1-zonemaptbl, Level_SBZ1bg-zonemaptbl, Level_SBZ1bg-zonemaptbl
		dc.w Level_SBZ2-zonemaptbl, Level_SBZ2bg-zonemaptbl, Level_SBZ2bg-zonemaptbl
		dc.w Level_SBZ2-zonemaptbl, Level_SBZ2bg-zonemaptbl, Level_SBZ2Unk-zonemaptbl
		dc.w Level_SBZ4Unk-zonemaptbl, Level_SBZ4Unk-zonemaptbl, Level_SBZ4Unk-zonemaptbl
		zonewarning zonemaptbl,24
		; Ending
		dc.w Level_End-zonemaptbl, Level_GHZbg-zonemaptbl, Level_EndUnk-zonemaptbl
		dc.w Level_End-zonemaptbl, Level_GHZbg-zonemaptbl, Level_EndUnk-zonemaptbl
		dc.w Level_EndUnk-zonemaptbl, Level_EndUnk-zonemaptbl, Level_EndUnk-zonemaptbl
		dc.w Level_EndUnk-zonemaptbl, Level_EndUnk-zonemaptbl, Level_EndUnk-zonemaptbl

Level_GHZ1:	binclude	"levels/ghz1.bin"
		even
Level_GHZ1Unk:	dc.l 0
Level_GHZ2:	binclude	"levels/ghz2.bin"
		even
Level_GHZ2Unk:	dc.l 0
Level_GHZ3:	binclude	"levels/ghz3.bin"
		even
Level_GHZbg:	binclude	"levels/ghzbg.bin"
		even
Level_GHZ3Unk:	dc.l 0
Level_GHZ4Unk:	dc.l 0

Level_LZ1:	binclude	"levels/lz1.bin"
		even
Level_LZbg:	binclude	"levels/lzbg.bin"
		even
Level_LZ1Unk:	dc.l 0
Level_LZ2:	binclude	"levels/lz2.bin"
		even
Level_LZ2Unk:	dc.l 0
Level_LZ3:	binclude	"levels/lz3.bin"
		even
Level_LZ3Unk:	dc.l 0
Level_SBZ3:	binclude	"levels/sbz3.bin"
		even
Level_SBZ3Unk:	dc.l 0

Level_MZ1:	binclude	"levels/mz1.bin"
		even
Level_MZ1bg:	binclude	"levels/mz1bg.bin"
		even
Level_MZ2:	binclude	"levels/mz2.bin"
		even
Level_MZ2bg:	binclude	"levels/mz2bg.bin"
		even
Level_MZ2Unk:	dc.l 0
Level_MZ3:	binclude	"levels/mz3.bin"
		even
Level_MZ3bg:	binclude	"levels/mz3bg.bin"
		even
Level_MZ3Unk:	dc.l 0
Level_MZ4Unk:	dc.l 0

Level_SLZ1:	binclude	"levels/slz1.bin"
		even
Level_SLZbg:	binclude	"levels/slzbg.bin"
		even
Level_SLZ2:	binclude	"levels/slz2.bin"
		even
Level_SLZ3:	binclude	"levels/slz3.bin"
		even
Level_SLZ1Unk:	dc.l 0

Level_SYZ1:	binclude	"levels/syz1.bin"
		even
Level_SYZbg:
	if Revision=0
		binclude	"levels/syzbg.bin"
	else
		binclude	"levels/syzbg (JP1).bin"
	endif
		even
Level_SYZ1Unk:	dc.l 0
Level_SYZ2:	binclude	"levels/syz2.bin"
		even
Level_SYZ2Unk:	dc.l 0
Level_SYZ3:	binclude	"levels/syz3.bin"
		even
Level_SYZ3Unk:	dc.l 0
Level_SYZ4Unk:	dc.l 0

Level_SBZ1:	binclude	"levels/sbz1.bin"
		even
Level_SBZ1bg:	binclude	"levels/sbz1bg.bin"
		even
Level_SBZ2:	binclude	"levels/sbz2.bin"
		even
Level_SBZ2bg:	binclude	"levels/sbz2bg.bin"
		even
Level_SBZ2Unk:	dc.l 0
Level_SBZ4Unk:	dc.l 0
Level_End:	binclude	"levels/ending.bin"
		even
Level_EndUnk:	dc.l 0

; ---------------------------------------------------------------------------
; Uncompressed graphics - Giant Rings
; ---------------------------------------------------------------------------
bigringcg:	binclude	"artunc/Giant Ring.bin"	; disasm: Art_BigRing
		even

