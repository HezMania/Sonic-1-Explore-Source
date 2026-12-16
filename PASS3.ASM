; Pass 3 modules live past the driver and special layouts. No short calls back
; into the object bank. New mappings use the supplied X or resident pieces.
    include "PASS3PL.ASM"
    if CB_EnemyTest
        include "EnemyTest/ENEMY.ASM"
    else
    if CB_FHole|CB_SwitchDoor|CB_ACTTests|CB_Scenery|CB_TestZone
EnemyXcg:
        binclude "EnemyX.nem"
        even
    endif
    endif

    if CB_PhotoStages
; Requeue visible scenery without advancing objects, players or the camera.
; Skip the real player and HUD. Use the current screen as the first set.
CBPhotoObjects:
        lea     (playerwk+2*actwide).w,a0
        moveq   #(playerwk_end-playerwk)/actwide-3,d7
.loop:
        tst.b   actno(a0)
        beq.s   .next
        tst.b   actflg(a0)
        bpl.s   .next
        tst.l   patbase(a0)
        beq.s   .next
        jsr     (actionsub).l
.next:
        lea     actwide(a0),a0
        dbf     d7,.loop
        rts

CBPhotoNext:
    if CB_TestZone
        clr.b   (cbTestZoneMode).w
    endif
        addq.b  #1,(stageno).w
        cmpi.b  #id_EndZ,(stageno).w
        blo.s   .act1
        clr.b   (stageno).w
.act1:
        clr.b   (v_act).w
        clr.b   (plflag).w
        move.b  #1,(cbPhotoRequest).w
        move.b  #gamemd,(gmmode).w
        rts
    endif

    if CB_SpikeBridge
    if CB_LogArt
; TOGE_H1-H8. Align each 12-pixel log body at y=-6..5.
thashipat: mappingsTable
        mappingsTableEntry.w .f0
        mappingsTableEntry.w .f1
        mappingsTableEntry.w .f2
        mappingsTableEntry.w .f3
        mappingsTableEntry.w .f4
        mappingsTableEntry.w .f5
        mappingsTableEntry.w .f6
        mappingsTableEntry.w .f7
.f0:    spriteHeader
        spritePiece -8,-16,2,3,ArtTile_Log01,0,0,0,0
.f0_End
.f1:    spriteHeader
        spritePiece -8,-16,2,3,(ArtTile_Log01+6),0,0,0,0
.f1_End
.f2:    spriteHeader
        spritePiece -8,-8,2,2,ArtTile_Log234,0,0,0,0
.f2_End
.f3:    spriteHeader
        spritePiece -8,-8,2,3,(ArtTile_Log234+4),0,0,0,0
.f3_End
.f4:    spriteHeader
        spritePiece -8,-8,2,3,(ArtTile_Log234+10),0,0,0,0
.f4_End
.f5:    spriteHeader
        spritePiece -8,-8,2,3,ArtTile_Log56,0,0,0,0
.f5_End
.f6:    spriteHeader
        spritePiece -8,-8,2,2,(ArtTile_Log56+6),0,0,0,0
.f6_End
.f7:    spriteHeader
        spritePiece -8,-16,2,3,ArtTile_Log7,0,0,0,0
.f7_End
        even
    else
; Recompose the surviving bridge log and pole pieces in their resident banks.
; Frames 5-7 pass behind the log. The lost TOGE_H piece list is unknown.
thashipat: mappingsTable
        mappingsTableEntry.w .f0
        mappingsTableEntry.w .f1
        mappingsTableEntry.w .f2
        mappingsTableEntry.w .f3
        mappingsTableEntry.w .f4
        mappingsTableEntry.w .f5
        mappingsTableEntry.w .f6
        mappingsTableEntry.w .f7
.f0:    spriteHeader
        spritePiece -4,-16,1,2,10,0,0,0,0
        spritePiece -8,-8,2,2,0,0,0,0,0
.f0_End
.f1:    spriteHeader
        spritePiece -8,-11,2,2,12,0,0,0,0
        spritePiece -8,-8,2,2,0,0,0,0,0
.f1_End
.f2:    spriteHeader
        spritePiece -8,-8,2,2,16,0,0,0,0
        spritePiece -8,-8,2,2,0,0,0,0,0
.f2_End
.f3:    spriteHeader
        spritePiece -8,-5,2,2,20,0,0,0,0
        spritePiece -8,-8,2,2,0,0,0,0,0
.f3_End
.f4:    spriteHeader
        spritePiece -4,0,1,2,24,0,0,0,0
        spritePiece -8,-8,2,2,0,0,0,0,0
.f4_End
.f5:    spriteHeader
        spritePiece -8,-8,2,2,0,0,0,0,0
        spritePiece -3,4,1,1,26,0,0,0,0
.f5_End
.f6:    spriteHeader
        spritePiece -8,-8,2,2,0,0,0,0,0
.f6_End
.f7:    spriteHeader
        spritePiece -8,-8,2,2,0,0,0,0,0
        spritePiece -3,-12,1,1,27,0,0,0,0
.f7_End
        even
    endif
    endif

    if CB_SwitchDoor
; Chapter 30, DOOR lines 269-321. Hold the switch to advance the gate a
; pixel per update. Release pauses it. The nonzero subtype decorates it.
CBGate:
        tst.b   r_no0(a0)
        bne.s   .tick
        move.b  #2,r_no0(a0)
        move.l  #CBGateMap,patbase(a0)
    if CB_GatePieces
        move.b  #4,actflg(a0)
        move.b  #5,sprpri(a0)
        move.b  #11,sprhsize(a0)
        tst.b   userflag(a0)
        beq.s   .bind
        move.b  #1,patno(a0)
        move.b  #4,sprpri(a0)
.bind:
        bsr.w   CBGateBind
    else
        move.w  #$03E8,sproffset(a0)
        move.b  #4,actflg(a0)
        move.b  #4,sprpri(a0)
        move.b  #8,sprhsize(a0)
        tst.b   userflag(a0)
        beq.s   .tick
        move.b  #1,patno(a0)
        move.w  #$43E8,sproffset(a0)
    endif
.tick:
        tst.b   patno(a0)
        bne.s   .draw
        tst.w   (cbDoorSwitch).w
        beq.s   .solid
        subq.w  #1,yposi(a0)
        addq.b  #1,objoff_30(a0)
        cmpi.b  #$20,objoff_30(a0)
        bhs.s   .open
.solid:
    if CB_GatePieces
        moveq   #22,d1
    else
        moveq   #$11,d1
    endif
        moveq   #$10,d2
        moveq   #$11,d3
        move.w  xposi(a0),d4
        jsr     (atariridesub).l
.draw:
        jmp     (frameoutchk).l
.open:
        btst    #3,cddat(a0)
        beq.s   .push
        bclr    #3,(v_player+cddat).w
.push:
        btst    #5,cddat(a0)
        beq.s   .delete
        bclr    #5,(v_player+cddat).w
.delete:
        jmp     (frameout).l
    if CB_GatePieces
        include "_maps/CB Edge Door.asm"
    else
CBGateMap: mappingsTable
        mappingsTableEntry.w .f0
        mappingsTableEntry.w .f1
.f0:    spriteHeader
        spritePiece -8,-16,2,4,0,0,0,0,0
.f0_End
.f1:    spriteHeader
        spritePiece -8,-16,2,4,8,0,0,0,0
.f1_End
        even
    endif
    endif

    if CB_FHole
; FHOLE was $1B before the water surface took the ID. This test uses $04.
; 00 = overlay, 01 = recessed surface, 02 = optional unused ANA_B.
CBHole:
        tst.b   r_no0(a0)
        bne.s   .tick
        move.l  #CBHoleMap,patbase(a0)
    if CB_HolePieces=0
        move.w  #$43E8,sproffset(a0)
    endif
        move.b  #4,actflg(a0)
        move.b  #$20,sprhsize(a0)
        move.b  #1,sprpri(a0)
        move.b  #6,r_no0(a0)
        tst.b   userflag(a0)
    if CB_HolePieces
        beq.s   .bind
        move.b  #5,sprpri(a0)
    else
        beq.s   .draw
        move.b  #4,sprpri(a0)
    endif
        move.b  #2,r_no0(a0)
        cmpi.b  #2,userflag(a0)
    if CB_HolePieces
        bne.s   .bind
        move.b  #1,patno(a0)
.bind:
        bsr.w   CBHoleBind
    else
        bne.s   .tick
        move.b  #1,patno(a0)
    endif
.tick:
        cmpi.b  #6,r_no0(a0)
        beq.s   .draw
        moveq   #$20,d1
        moveq   #-$14,d3
        cmpi.b  #4,r_no0(a0)
        beq.s   .ride
        jsr     (rideonchk_h).l
        bra.s   .draw
.ride:
        jsr     (ridechk).l
        btst    #3,cddat(a0)
        beq.s   .draw
        move.w  xposi(a0),d2
        moveq   #-$14,d3
        jsr     (rideplayset2).l
.draw:
        jmp     (frameoutchk).l
    if CB_HolePieces
        include "_maps/CB FHole.asm"
    else
CBHoleMap: mappingsTable
        mappingsTableEntry.w .f0
        mappingsTableEntry.w .f1
.f0:    spriteHeader
        spritePiece -32,-16,4,4,0,0,0,0,0
        spritePiece 0,-16,4,4,0,1,0,0,0
.f0_End
.f1:    spriteHeader
        spritePiece -32,-24,4,4,0,0,0,0,0
        spritePiece 0,-24,4,4,0,1,0,0,0
        spritePiece -32,8,4,2,16,0,0,0,0
        spritePiece 0,8,4,2,16,1,0,0,0
.f1_End
        even
    endif
    endif

    if CB_ACTTests|CB_Scenery
        include "PASS3ACT.ASM"
    endif
    if CB_MarbleTests
        include "PASS3MZ.ASM"
    endif
