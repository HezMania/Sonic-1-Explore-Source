; ACT.ASM object numbers collide with ENEMY. Multiplex experiments on $06.
; Debug coordinates replace the fixed bench positions. The old numeral
; frames are individual X indices, so no digit artwork has been invented.
CBTestSprite:
    if CB_Scenery
        btst    #7,userflag(a0)
        bne.w   CBScenery
    endif
    if CB_ACTTests
        tst.b   r_no0(a0)
        bne.s   .tick
        move.b  #2,r_no0(a0)
        move.b  #4,actflg(a0)
        move.b  #3,sprpri(a0)
        move.w  #$63E8,sproffset(a0)
        move.l  #CBActMap,patbase(a0)
        move.b  #16,sprhsize(a0)
        move.b  userflag(a0),d0
        beq.s   .small
        cmpi.b  #3,d0
        bhs.s   .digit
        move.b  #5,sprpri(a0)
        move.b  #3,patno(a0)
        move.b  #20,pattim(a0)
        bra.s   .draw
.small:
        move.b  #16,pattim(a0)
        bra.s   .draw
.digit:
        move.b  #7,sprpri(a0)
        andi.b  #15,d0
        addq.b  #4,d0
        move.b  d0,patno(a0)
        move.w  #$83E8,sproffset(a0)
.tick:
        move.b  userflag(a0),d0
        beq.s   .toggle
        cmpi.b  #2,d0
        bne.s   .draw
.toggle:
        subq.b  #1,pattim(a0)
        bpl.s   .draw
        bchg    #0,patno(a0)
        move.b  #16,pattim(a0)
        tst.b   d0
        beq.s   .draw
        move.b  #20,pattim(a0)
.draw:
        jmp     (frameoutchk).l
CBActMap: mappingsTable
        mappingsTableEntry.w .f0
        mappingsTableEntry.w .f1
        mappingsTableEntry.w .f2
        mappingsTableEntry.w .f3
        mappingsTableEntry.w .f4
        mappingsTableEntry.w .f5
        mappingsTableEntry.w .f6
        mappingsTableEntry.w .f7
        mappingsTableEntry.w .f8
        mappingsTableEntry.w .f9
        mappingsTableEntry.w .f10
        mappingsTableEntry.w .f11
        mappingsTableEntry.w .f12
        mappingsTableEntry.w .f13
        mappingsTableEntry.w .f14
        mappingsTableEntry.w .f15
        mappingsTableEntry.w .f16
        mappingsTableEntry.w .f17
        mappingsTableEntry.w .f18
        mappingsTableEntry.w .f19
.f0:    spriteHeader
        spritePiece -16,-16,4,4,0,0,0,0,1
.f0_End
.f1:    spriteHeader
        spritePiece -16,-16,4,4,4,0,0,0,1
.f1_End
.f2:    spriteHeader
        spritePiece -16,-128,4,4,0,0,0,0,0
        spritePiece -16,-96,4,4,0,0,0,0,0
        spritePiece -16,-64,4,4,0,0,0,0,0
        spritePiece -16,-32,4,4,0,0,0,0,0
        spritePiece -16,0,4,4,0,0,0,0,0
        spritePiece -16,32,4,4,0,0,0,0,0
        spritePiece -16,64,4,4,0,0,0,0,0
        spritePiece -16,96,4,4,0,0,0,0,0
.f2_End
.f3:    spriteHeader
        spritePiece -16,-128,4,4,4,0,0,0,1
        spritePiece -16,-96,4,4,4,0,0,0,1
        spritePiece -16,-64,4,4,4,0,0,0,1
        spritePiece -16,-32,4,4,4,0,0,0,1
        spritePiece -16,0,4,4,4,0,0,0,1
        spritePiece -16,32,4,4,4,0,0,0,1
        spritePiece -16,64,4,4,4,0,0,0,1
        spritePiece -16,96,4,4,4,0,0,0,1
.f3_End
.f4:    spriteHeader
        spritePiece -4,-4,1,1,0,0,0,0,0
.f4_End
.f5:    spriteHeader
        spritePiece -4,-4,1,1,1,0,0,0,0
.f5_End
.f6:    spriteHeader
        spritePiece -4,-4,1,1,2,0,0,0,0
.f6_End
.f7:    spriteHeader
        spritePiece -4,-4,1,1,3,0,0,0,0
.f7_End
.f8:    spriteHeader
        spritePiece -4,-4,1,1,4,0,0,0,0
.f8_End
.f9:    spriteHeader
        spritePiece -4,-4,1,1,5,0,0,0,0
.f9_End
.f10:    spriteHeader
        spritePiece -4,-4,1,1,6,0,0,0,0
.f10_End
.f11:    spriteHeader
        spritePiece -4,-4,1,1,7,0,0,0,0
.f11_End
.f12:    spriteHeader
        spritePiece -4,-4,1,1,8,0,0,0,0
.f12_End
.f13:    spriteHeader
        spritePiece -4,-4,1,1,9,0,0,0,0
.f13_End
.f14:    spriteHeader
        spritePiece -4,-4,1,1,10,0,0,0,0
.f14_End
.f15:    spriteHeader
        spritePiece -4,-4,1,1,11,0,0,0,0
.f15_End
.f16:    spriteHeader
        spritePiece -4,-4,1,1,12,0,0,0,0
.f16_End
.f17:    spriteHeader
        spritePiece -4,-4,1,1,13,0,0,0,0
.f17_End
.f18:    spriteHeader
        spritePiece -4,-4,1,1,14,0,0,0,0
.f18_End
.f19:    spriteHeader
        spritePiece -4,-4,1,1,15,0,0,0,0
.f19_End
        even
    else
        jmp     (frameout).l
    endif
    if CB_Scenery
; $80..$84 = cloud, tree, pole, palm, rock. Convert placed cloud position
; into scroll Z space once. Retire off-range cloud emitters with the level.
CBScenery:
        tst.b   r_no0(a0)
        bne.s   .tick
        move.b  #2,r_no0(a0)
        move.l  #CBSceneryMap,patbase(a0)
        move.w  #$23E8,sproffset(a0)
        move.b  #4,actflg(a0)
        move.b  #6,sprpri(a0)
        move.b  #44,sprhsize(a0)
        move.b  userflag(a0),d0
        andi.b  #7,d0
        cmpi.b  #4,d0
        bhi.s   .delete
        move.b  d0,patno(a0)
        bne.s   .fixed
        move.b  #af_scrz,actflg(a0)
        move.w  xposi(a0),objoff_30(a0)
        move.w  (scrz_h_posit).w,d1
        sub.w   (scra_h_posit).w,d1
        add.w   d1,xposi(a0)
        move.w  (scrz_v_posit).w,d1
        sub.w   (scra_v_posit).w,d1
        add.w   d1,yposi(a0)
        move.b  userflag(a0),d0
        ext.w   d0
        move.w  d0,xspeed(a0)
.tick:
        tst.b   patno(a0)
        bne.s   .fixed
        jsr     (speedset2).l
        move.w  xposi(a0),d0
        sub.w   (scrz_h_posit).w,d0
        cmpi.w  #-44,d0
        bge.s   .check
        addi.w  #$200,xposi(a0)
.check:
        out_of_range.w .delete,objoff_30(a0)
        jmp     (actionsub).l
.fixed:
        jmp     (frameoutchk).l
.delete:
        jmp     (frameout).l
CBSceneryMap: mappingsTable
        mappingsTableEntry.w .f0
        mappingsTableEntry.w .f1
        mappingsTableEntry.w .f2
        mappingsTableEntry.w .f3
        mappingsTableEntry.w .f4
.f0:    spriteHeader
        spritePiece -44,-24,4,4,0,0,0,0,0
        spritePiece -12,-24,4,4,0,0,0,0,0
        spritePiece 20,-24,3,4,0,0,0,0,0
        spritePiece -44,8,4,2,0,0,0,0,0
        spritePiece -12,8,4,2,0,0,0,0,0
        spritePiece 20,8,3,2,0,0,0,0,0
.f0_End
.f1:    spriteHeader
        spritePiece -32,-24,4,4,4,0,0,0,0
        spritePiece 0,-24,4,4,4,0,0,0,0
        spritePiece -32,8,4,2,4,0,0,0,0
        spritePiece 0,8,4,2,4,0,0,0,0
.f1_End
.f2:    spriteHeader
        spritePiece -8,-16,2,4,8,0,0,0,0
.f2_End
.f3:    spriteHeader
        spritePiece -40,-40,4,4,0,0,0,0,0
        spritePiece -8,-40,4,4,0,0,0,0,0
        spritePiece 24,-40,2,4,0,0,0,0,0
        spritePiece -40,-8,4,4,0,0,0,0,0
        spritePiece -8,-8,4,4,0,0,0,0,0
        spritePiece 24,-8,2,4,0,0,0,0,0
        spritePiece -40,24,4,2,0,0,0,0,0
        spritePiece -8,24,4,2,0,0,0,0,0
        spritePiece 24,24,2,2,0,0,0,0,0
.f3_End
.f4:    spriteHeader
        spritePiece -40,-32,4,4,4,0,0,0,0
        spritePiece -8,-32,4,4,4,0,0,0,0
        spritePiece 24,-32,2,4,4,0,0,0,0
        spritePiece -40,0,4,4,4,0,0,0,0
        spritePiece -8,0,4,4,4,0,0,0,0
        spritePiece 24,0,2,4,4,0,0,0,0
.f4_End
        even
    endif
