; Pass 5. Run once at Level_LoadPal while interrupts are masked. The short
; RAM decodes use the same scratch space as CBBurst_Load, before mapinit.
; Keep all standard PLC queues within their original capacity.
    if CB_LogArt|CB_Goggles|CB_TestTerrain
CBLoadPass5Art:
        tst.b   (stageno).w
        bne.w   .water
    if CB_LogArt
        lea     (togehcg).l,a0
        bsr.w   CBUnpack5
        locVRAM ArtTile_Log01*tile_size
        moveq   #12*8-1,d0
        bsr.w   CBCopy5
        locVRAM ArtTile_Log234*tile_size
        moveq   #16*8-1,d0
        bsr.w   CBCopy5
        locVRAM ArtTile_Log56*tile_size
        moveq   #10*8-1,d0
        bsr.w   CBCopy5
        locVRAM ArtTile_Log7*tile_size
        moveq   #6*8-1,d0
        bsr.w   CBCopy5
    endif
    if CB_TestTerrain
        tst.b   (cbTestZoneMode).w
        beq.w   .done
    if CB_Goggles
        locVRAM ArtTile_TestMask*tile_size
        lea     (akuacg).l,a0
        jsr     (bitdev).l
    endif
    if CB_FlashButtons
        locVRAM ArtTile_TestButton*tile_size
        lea     (switchcg).l,a0
        jsr     (bitdev).l
    endif
    if CB_GatePieces|CB_HolePieces
        locVRAM ArtTile_TestGate*tile_size
        lea     (CBTestX).l,a0
        jsr     (bitdev).l
    endif
        locVRAM ArtTile_TestGround*tile_size
        lea     (CBTerrain).l,a0
        lea     (vdp_data_port).l,a1
        move.w  #(CBTerrainEnd-CBTerrain)/4-1,d0
        bra.w   CBCopy5
    endif
.done:
        rts
.water:
    if CB_Goggles
        cmpi.b  #id_LZ,(stageno).w
        bne.s   .done
        lea     (akuacg).l,a0
        bsr.w   CBUnpack5
        locVRAM ArtTile_Mask05*tile_size
        move.w  #24*8-1,d0
        bsr.w   CBCopy5
        locVRAM ArtTile_Mask6*tile_size
        moveq   #4*8-1,d0
        bsr.w   CBCopy5
        locVRAM ArtTile_Mask78*tile_size
        moveq   #8*8-1,d0
        bra.w   CBCopy5
    else
        rts
    endif

CBUnpack5:
        lea     (workram).l,a4
        jsr     (bitdevr).l
        lea     (workram).l,a0
        lea     (vdp_data_port).l,a1
        rts
CBCopy5:
        move.l  (a0)+,(a1)
        dbf     d0,CBCopy5
        rts
    endif

    if CB_TestTerrain
; 4bpp, left to right then top to bottom in each 16x16 block.
; Give the floor two decorative rows. Keep the raised ledges top-solid.
CBGroundBlocks:
        lea     (blockwk+8).w,a0
        move.w  #$4000+ArtTile_TestGround,d0
        moveq   #3,d1
.grass:
        move.w  d0,(a0)+
        addq.w  #1,d0
        dbf     d1,.grass
        lea     (blockwk+$50).w,a0
        moveq   #3,d1
.soil:
        move.w  d0,(a0)+
        addq.w  #1,d0
        dbf     d1,.soil
        lea     (ram00+$920).l,a0
        moveq   #31,d1
.trim:
        move.w  #$000A,(a0)+
        dbf     d1,.trim
        lea     (ram00+$3380).l,a0
        moveq   #3,d1
.top:
        move.w  #$2001,(a0)+
        dbf     d1,.top
        rts
CBTerrain:
        binclude "artunc/Test Stage Terrain.bin"
CBTerrainEnd:
    if (CBTerrainEnd-CBTerrain)<8*tile_size
        fatal "Test Stage needs two complete 16x16 blocks"
    endif
    if (CBTerrainEnd-CBTerrain)>(ArtTile_TestEnd-ArtTile_TestGround)*tile_size
        fatal "Test Stage terrain would overwrite the spike bridge"
    endif
    if (CBTerrainEnd-CBTerrain)&31
        fatal "Test Stage terrain must contain whole tiles"
    endif
    if CB_GatePieces|CB_HolePieces
CBTestX:
        binclude "artnem/Test Stage X.nem"
        even
    endif
    endif

; Retain prototype pattern IDs in the mapping records. Only relocate the
; object's base. In normal GHZ the two hole poses share a 24-tile X bank.
    if CB_GatePieces
CBGateBind:
        move.w  #$3E8-$EA,d0
    if CB_TestTerrain
        tst.b   (cbTestZoneMode).w
        beq.s   .frame
        move.w  #ArtTile_TestGate-$EA,d0
.frame:
    endif
        tst.b   patno(a0)
        beq.s   .write
        ori.w   #$4000,d0
.write:
        move.w  d0,sproffset(a0)
        rts
    endif
    if CB_HolePieces
CBHoleBind:
    if CB_TestTerrain
        tst.b   (cbTestZoneMode).w
        beq.s   .normal
        move.w  #$4000+ArtTile_TestHole-$89,sproffset(a0)
        rts
.normal:
    endif
        move.w  #$43E8-$89,sproffset(a0)
        tst.b   patno(a0)
        beq.s   .done
        move.w  #$43E8-$9A,sproffset(a0)
.done:
        rts
    endif

    if CB_Goggles
; Draw one piece immediately before Sonic's own pieces. This also follows
; invulnerability flashing, priority, camera offsets and composite flips.
; Skip tucked/hidden poses, the debug cursor and a nearly full sprite list.
CBDrawGoggles:
        move.w  a0,d0
        cmpi.w  #v_player&$FFFF,d0
        bne.w   .done
        cmpi.l  #playpat,patbase(a0)
        bne.w   .done
        cmpi.b  #$48,d5
        bhs.w   .done
        moveq   #0,d0
        move.b  patno(a0),d0
        cmpi.w  #(CBLensEnd-CBLens)/5,d0
        bhs.w   .done
        move.w  d0,d1
        lsl.w   #2,d0
        add.w   d1,d0
        lea     CBLens(pc,d0.w),a1
        moveq   #0,d0
        move.b  3(a1),d0
        cmpi.b  #$FF,d0
        beq.s   .done
        cmpi.b  #id_LZ,(stageno).w
        beq.s   .lab
    if CB_TestTerrain
        tst.b   (stageno).w
        bne.s   .done
        tst.b   (cbTestZoneMode).w
        beq.s   .done
        movea.w #ArtTile_TestMask,a3
        bra.s   .emit
    else
        rts
    endif
.lab:
        movea.w #ArtTile_Mask05,a3
        cmpi.b  #24,d0
        blo.s   .emit
        bne.s   .lastTwo
        movea.w #ArtTile_Mask6-24,a3
        bra.s   .emit
.lastTwo:
        movea.w #ArtTile_Mask78-28,a3
.emit:
        move.w  d4,-(sp)
        moveq   #0,d1
        jsr     (CBPieceWithBase).l
        move.w  (sp)+,d4
.done:
        rts

; One five-byte VDP piece per playpat index. X/Y and lens choice are inferred
; from the face in the existing DPLC frames. $FF suppresses a hidden face.
lens:   macro x,y,n
        dc.b    y,5,0,n*4,x
        endm
hiddenLens: macro
        dc.b    0,5,0,$FF,0
        endm
CBLens:
        hiddenLens            ; 0 Null
        lens -5,-11,0         ; 1 Stand
        lens -5,-11,1         ; 2 Wait1
        lens -5,-10,1         ; 3 Wait2
        lens -5,-10,1         ; 4 Wait3
        lens -4,-13,2         ; 5 LookUp
        lens 1,-11,3          ; 6 Walk11
        lens 2,-10,3          ; 7 Walk12
        lens -2,-9,3          ; 8 Walk13
        lens -1,-11,3         ; 9 Walk14
        lens -2,-10,3         ; 10 Walk15
        lens 1,-9,3           ; 11 Walk16
        lens -4,-16,2         ; 12 Walk21
        lens -4,-16,2         ; 13 Walk22
        lens -3,-13,2         ; 14 Walk23
        lens -5,-15,2         ; 15 Walk24
        lens -4,-14,2         ; 16 Walk25
        lens -3,-15,2         ; 17 Walk26
        lens -11,-12,4        ; 18 Walk31
        lens -10,-13,4        ; 19 Walk32
        lens -9,-11,4         ; 20 Walk33
        lens -11,-10,4        ; 21 Walk34
        lens -10,-11,4        ; 22 Walk35
        lens -9,-12,4         ; 23 Walk36
        lens -18,-10,7        ; 24 Walk41
        lens -18,-9,7         ; 25 Walk42
        lens -15,-10,7        ; 26 Walk43
        lens -17,-7,7         ; 27 Walk44
        lens -16,-8,7         ; 28 Walk45
        lens -17,-10,7        ; 29 Walk46
        lens -1,-8,3          ; 30 Run11
        lens -1,-8,3          ; 31 Run12
        lens -1,-8,3          ; 32 Run13
        lens -1,-8,3          ; 33 Run14
        lens -3,-13,5         ; 34 Run21
        lens -3,-13,5         ; 35 Run22
        lens -3,-13,5         ; 36 Run23
        lens -3,-13,5         ; 37 Run24
        lens -8,-10,4         ; 38 Run31
        lens -8,-10,4         ; 39 Run32
        lens -8,-10,4         ; 40 Run33
        lens -8,-10,4         ; 41 Run34
        lens -15,-10,7        ; 42 Run41
        lens -15,-10,7        ; 43 Run42
        lens -15,-10,7        ; 44 Run43
        lens -15,-10,7        ; 45 Run44
        hiddenLens            ; 46 Roll1
        hiddenLens            ; 47 Roll2
        hiddenLens            ; 48 Roll3
        hiddenLens            ; 49 Roll4
        hiddenLens            ; 50 Roll5
        hiddenLens            ; 51 Warp1
        hiddenLens            ; 52 Warp2
        hiddenLens            ; 53 Warp3
        hiddenLens            ; 54 Warp4
        lens -5,-9,1          ; 55 Stop1
        lens -5,-9,1          ; 56 Stop2
        lens -5,0,0           ; 57 Duck
        lens -12,-12,1        ; 58 Balance1
        lens -13,-12,6        ; 59 Balance2
        lens 7,-5,0           ; 60 Float1
        lens -8,-5,6          ; 61 Float2
        hiddenLens            ; 62 Float3
        lens 7,-5,0           ; 63 Float4
        lens -5,-17,2         ; 64 Spring
        lens -10,-1,8         ; 65 Hang1
        lens -11,-1,8         ; 66 Hang2
        lens -5,-17,0         ; 67 Leap1
        lens -3,-17,1         ; 68 Leap2
        lens -5,-7,3          ; 69 Push1
        lens -5,-8,3          ; 70 Push2
        lens -5,-7,3          ; 71 Push3
        lens -5,-8,3          ; 72 Push4
        lens -5,-11,0         ; 73 Surf
        lens -4,-19,2         ; 74 BubStand
        hiddenLens            ; 75 Burnt
        hiddenLens            ; 76 Drown
        hiddenLens            ; 77 Death
        hiddenLens            ; 78 Shrink1
        hiddenLens            ; 79 Shrink2
        hiddenLens            ; 80 Shrink3
        hiddenLens            ; 81 Shrink4
        hiddenLens            ; 82 Shrink5
        lens -20,-5,0         ; 83 Float5
        hiddenLens            ; 84 Float6
        hiddenLens            ; 85 Injury
        lens -2,-17,2         ; 86 GetAir
        lens -11,-9,8         ; 87 WaterSlide
CBLensEnd:
        even
    endif
