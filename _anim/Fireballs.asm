; ---------------------------------------------------------------------------
; Animation script - lava balls
; ---------------------------------------------------------------------------
firechg:	dc.w .vertical-firechg	; disasm: Ani_Fire
		dc.w .vertcollide-firechg
		dc.w .horizontal-firechg
		dc.w .horicollide-firechg
.vertical:	dc.b 5,	0, $20,	1, $21,	afEnd
.vertcollide:	dc.b 5,	2, afRoutine
		even
.horizontal:	dc.b 5,	3, $43,	4, $44,	afEnd
.horicollide:	dc.b 5,	5, afRoutine
		even
