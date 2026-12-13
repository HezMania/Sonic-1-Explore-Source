; ---------------------------------------------------------------------------
; Animation script - Sonic
; ---------------------------------------------------------------------------
playchg:	; disasm: Ani_Sonic

ptr_Walk:	dc.w plchg00-playchg
ptr_Run:	dc.w plchg01-playchg
ptr_Roll:	dc.w plchg02-playchg
ptr_Roll2:	dc.w plchg03-playchg
ptr_Push:	dc.w plchg04-playchg
ptr_Wait:	dc.w plchg05-playchg
ptr_Balance:	dc.w plchg06-playchg
ptr_LookUp:	dc.w plchg07-playchg
ptr_Duck:	dc.w plchg08-playchg
ptr_Warp1:	dc.w plchg09-playchg
ptr_Warp2:	dc.w plchg10-playchg
ptr_Warp3:	dc.w plchg11-playchg
ptr_Warp4:	dc.w plchg12-playchg
ptr_Stop:	dc.w plchg13-playchg
ptr_Float1:	dc.w plchg14-playchg
ptr_Float2:	dc.w plchg15-playchg
ptr_Spring:	dc.w plchg16-playchg
ptr_Hang:	dc.w plchg17-playchg
ptr_Leap1:	dc.w plchg18-playchg
ptr_Leap2:	dc.w plchg19-playchg
ptr_Surf:	dc.w plchg20-playchg
ptr_GetAir:	dc.w plchg21-playchg
ptr_Burnt:	dc.w plchg22-playchg
ptr_Drown:	dc.w plchg23-playchg
ptr_Death:	dc.w plchg24-playchg
ptr_Shrink:	dc.w plchg25-playchg
ptr_Hurt:	dc.w plchg26-playchg
ptr_WaterSlide:	dc.w plchg27-playchg
ptr_Null:	dc.w plchg28-playchg
ptr_Float3:	dc.w plchg29-playchg
ptr_Float4:	dc.w plchg30-playchg

plchg00:	dc.b $FF, 8, 9,	$A, $B,	6, 7, afEnd	; disasm: SonAni_Walk
		even
plchg01:	dc.b $FF, $1E, $1F, $20, $21, afEnd, afEnd, afEnd	; disasm: SonAni_Run
		even
plchg02:	dc.b $FE, $2E, $2F, $30, $31, $32, afEnd, afEnd	; disasm: SonAni_Roll
		even
plchg03:	dc.b $FE, $2E, $2F, $32, $30, $31, $32,	afEnd	; disasm: SonAni_Roll2
		even
plchg04:	dc.b $FD, $45, $46, $47, $48, afEnd, afEnd, afEnd	; disasm: SonAni_Push
		even
plchg05:	dc.b $17, 1, 1,	1, 1, 1, 1, 1, 1, 1	; disasm: SonAni_Wait
		dc.b 1,	1, 1, 3, 2, 2, 2, 3, 4, afBack, 2
		even
plchg06:	dc.b $1F, $3A, $3B, afEnd	; disasm: SonAni_Balance
		even
plchg07:	dc.b $3F, 5, afEnd	; disasm: SonAni_LookUp
		even
plchg08:	dc.b $3F, $39, afEnd	; disasm: SonAni_Duck
		even
plchg09:	dc.b $3F, $33, afEnd	; disasm: SonAni_Warp1
		even
plchg10:	dc.b $3F, $34, afEnd	; disasm: SonAni_Warp2
		even
plchg11:	dc.b $3F, $35, afEnd	; disasm: SonAni_Warp3
		even
plchg12:	dc.b $3F, $36, afEnd	; disasm: SonAni_Warp4
		even
plchg13:	dc.b 7,	$37, $38, afEnd	; disasm: SonAni_Stop
		even
plchg14:	dc.b 7,	$3C, $3F, afEnd	; disasm: SonAni_Float1
		even
plchg15:	dc.b 7,	$3C, $3D, $53, $3E, $54, afEnd	; disasm: SonAni_Float2
		even
plchg16:	dc.b $2F, $40, afChange, id_Walk	; disasm: SonAni_Spring
		even
plchg17:	dc.b 4,	$41, $42, afEnd	; disasm: SonAni_Hang
		even
plchg18:	dc.b $F, $43, $43, $43,	afBack, 1	; disasm: SonAni_Leap1
		even
plchg19:	dc.b $F, $43, $44, afBack, 1	; disasm: SonAni_Leap2
		even
plchg20:	dc.b $3F, $49, afEnd	; disasm: SonAni_Surf
		even
plchg21:	dc.b $B, $56, $56, $A, $B, afChange, id_Walk	; disasm: SonAni_GetAir
		even
plchg22:	dc.b $20, $4B, afEnd	; disasm: SonAni_Burnt
		even
plchg23:	dc.b $2F, $4C, afEnd	; disasm: SonAni_Drown
		even
plchg24:	dc.b 3,	$4D, afEnd	; disasm: SonAni_Death
		even
plchg25:	dc.b 3,	$4E, $4F, $50, $51, $52, 0, afBack, 1	; disasm: SonAni_Shrink
		even
plchg26:	dc.b 3,	$55, afEnd	; disasm: SonAni_Hurt
		even
plchg27:	; disasm: SonAni_WaterSlide
		dc.b 7, $55, $57, afEnd
		even
plchg28:	dc.b $77, 0, afChange, id_Walk	; disasm: SonAni_Null
		even
plchg29:	dc.b 3,	$3C, $3D, $53, $3E, $54, afEnd	; disasm: SonAni_Float3
		even
plchg30:	dc.b 3,	$3C, afChange, id_Walk	; disasm: SonAni_Float4
		even

id_Walk:	equ (ptr_Walk-playchg)/2	; 0
id_Run:		equ (ptr_Run-playchg)/2	; 1
id_Roll:	equ (ptr_Roll-playchg)/2	; 2
id_Roll2:	equ (ptr_Roll2-playchg)/2	; 3
id_Push:	equ (ptr_Push-playchg)/2	; 4
id_Wait:	equ (ptr_Wait-playchg)/2	; 5
id_Balance:	equ (ptr_Balance-playchg)/2	; 6
id_LookUp:	equ (ptr_LookUp-playchg)/2	; 7
id_Duck:	equ (ptr_Duck-playchg)/2	; 8
id_Warp1:	equ (ptr_Warp1-playchg)/2	; 9
id_Warp2:	equ (ptr_Warp2-playchg)/2	; $A
id_Warp3:	equ (ptr_Warp3-playchg)/2	; $B
id_Warp4:	equ (ptr_Warp4-playchg)/2	; $C
id_Stop:	equ (ptr_Stop-playchg)/2	; $D
id_Float1:	equ (ptr_Float1-playchg)/2	; $E
id_Float2:	equ (ptr_Float2-playchg)/2	; $F
id_Spring:	equ (ptr_Spring-playchg)/2	; $10
id_Hang:	equ (ptr_Hang-playchg)/2	; $11
id_Leap1:	equ (ptr_Leap1-playchg)/2	; $12
id_Leap2:	equ (ptr_Leap2-playchg)/2	; $13
id_Surf:	equ (ptr_Surf-playchg)/2	; $14
id_GetAir:	equ (ptr_GetAir-playchg)/2	; $15
id_Burnt:	equ (ptr_Burnt-playchg)/2	; $16
id_Drown:	equ (ptr_Drown-playchg)/2	; $17
id_Death:	equ (ptr_Death-playchg)/2	; $18
id_Shrink:	equ (ptr_Shrink-playchg)/2	; $19
id_Hurt:	equ (ptr_Hurt-playchg)/2	; $1A
id_WaterSlide:	equ (ptr_WaterSlide-playchg)/2 ; $1B
id_Null:	equ (ptr_Null-playchg)/2	; $1C
id_Float3:	equ (ptr_Float3-playchg)/2	; $1D
id_Float4:	equ (ptr_Float4-playchg)/2	; $1E
