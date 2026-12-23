; ========================================================
; PLASM.R
; 256 bytes effect for X68000
; Written by hitchhikr of Neural
; ========================================================

; ========================================================
                        mc68000
                        opt     o+
                        opt     a+

; =======================================================
                        include "doscalls.inc"
                        include "iocscalls.inc"
                        include "hwregs.inc"

; ========================================================
SIN_LEN                 equ     256

; ========================================================
                        xdef    _start
_start:
                        clr.l   -(a7)
                        DOS     _SUPER
                        ; avoid surious interrupts
                        or.w    #$500,sr
                        moveq   #10,d1
                        IOCS    _CRTMOD
                        lea     SPR_PAL0_DTA,a6
                        lea     PCG_DATA,a3
                        move.l  d6,(BG0_X-PCG_DATA,a3)
                        lea     (PCG_DATA-PCG_DATA,a3),a0
                        ; 4 bit chunky
                        lea     (SPR_DATA-PCG_DATA,a3),a2
                        move.w  #(16*16)-1,d4
.build_all_masks:
                        moveq   #64,d7
                        ; only cynthia is turned on
                        ; (%1000000)
                        move.w  d7,(GFX_EN-SPR_PAL0_DTA,a6)
.build_mask:
                        move.b  d6,(a0)+
                        dbf     d7,.build_mask
                        ; clear any suprious sprites
                        move.l  d5,(a2)+
                        addq.w  #1,d6
                        dbf     d4,.build_all_masks
                        lsr.w   #8,d4
                        moveq   #$1f,d3
.set_palette:
                        move.w  d4,d0
                        muls.w  d0,d0
                        move.l  d0,d2
                        move.l  d0,d1
                        divs.w  #2300*2,d0
                        divs.w  #641*2,d1
                        divs.w  #1741*2,d2
                        cmp.w   d3,d2
                        blt     .saturate_g
                        move.w  d3,d2
.saturate_g:
                        cmp.w   d3,d1
                        blt     .saturate_r
                        move.w  d3,d1
.saturate_r:
                        ror.w   #6,d2
                        or.w    d2,d0
                        asl.w   #5,d1
                        or.w    d1,d0
                        addq.w  #3,d0
                        add.w   d0,d0
                        move.w  d0,(a6)+
                        dbf     d4,.set_palette
                        ; ripped from gigabates
                        moveq   #0,d0
                        lea     ((SIN_LEN/2)+1).w,a2
.calc_sin:
                        subq.l  #2,a2
                        move.l  d0,d1
                        asr.l   #5,d1
                        ; a1 = end of loaded executable
                        move.w  d1,(a1)+
                        neg.w   d1
                        move.w  d1,SIN_LEN-2(a1)
                        add.l   a2,d0
                        bne.b   .calc_sin
                        move.w  #$1fe,d7
                        move.w  #%1000000001,(SPR_BG_CTRL-PCG_DATA,a3)
                        ; install vblank int
                        moveq   #1,d1
                        lea     .vblank(pc),a1
                        IOCS    _VDISPST

; ========================================================
.main_loop:
                        bra.b   .main_loop

; ========================================================
.vblank:
;                        move.w  #$fffe,SPR_PAL0_DTA
                        ; a4 = start of loaded executable
                        lea     (_start-_start,a4),a0
                        add.l   #((8&$ffff)<<16)|(-4&$ffff),-(a0)
                        add.l   #((-6&$ffff)<<16)|(-2&$ffff),-(a0)
                        ; y
                        movem.w (a0)+,d1/d3
                        lea     (BG0_DATA-PCG_DATA,a3),a2
                        moveq   #32-1,d6
.draw_all_tiles:
                        ; x
                        movem.w (a0),d0/d2
                        moveq   #32-1,d4
                        and.w   d7,d1
                        and.w   d7,d3
                        move.w  sine_table(pc,d1.w),a5
                        add.w   sine_table(pc,d3.w),a5
.draw_tiles_line:
                        and.w   d7,d0
                        and.w   d7,d2
                        move.w  sine_table(pc,d0.w),d5
                        add.w   sine_table(pc,d2.w),d5
                        add.w   a5,d5
                        ; correct tile offset
                        add.w   d7,d5
                        ;lsr.w   #2,d5
                        ; separate the palette index from the tile index
                        ;lsl.w   #4,d5
                        lsl.w   #2,d5
                        lsr.b   #4,d5
                        move.w  d5,(a2)+
                        sub.w   #18,d0
                        add.w   #30,d2
                        dbra    d4,.draw_tiles_line
                        add.w   #28,d1
                        sub.w   #14,d3
                        lea     ((32*2),a2),a2
                        dbra    d6,.draw_all_tiles
;                        move.w  #0,SPR_PAL0_DTA
                        rte

; ========================================================
sine_table:
                        end
