; =======================================================
; FOREVR
; Written by hitchhikr of Neural
; =======================================================
                        mc68000
                        opt     o+
                        opt     a+

; =======================================================
                        include "doscalls.inc"
                        include "iocscalls.inc"
                        include "hwregs.inc"

; =======================================================
CHESSBOARD_WIDTH        equ     512
CHESSBOARD_HEIGHT       equ     120
CHESS_COORDS            equ     $90000
SINTABLE                equ     $a0000
SIN_LEN                 equ     256

NOTE_CS                 equ     0
NOTE_D                  equ     1
NOTE_DS                 equ     2
NOTE_E                  equ     4
NOTE_F                  equ     5
NOTE_FS                 equ     6
NOTE_G                  equ     8
NOTE_GS                 equ     9
NOTE_A                  equ     10
NOTE_AS                 equ     12
NOTE_B                  equ     13
NOTE_C                  equ     14

OCTAVE_1                equ     0
OCTAVE_2                equ     1
OCTAVE_3                equ     2
OCTAVE_4                equ     3
OCTAVE_5                equ     4
OCTAVE_6                equ     5
OCTAVE_7                equ     6
OCTAVE_8                equ     8

; =======================================================
SET_FM                  MACRO
.wait_fm_chip_reg\@:
                        tst.b   FM_STATUS-FM_DATA(a0)
                        bmi     .wait_fm_chip_reg\@
                        move.b  d2,FM_CTRL-FM_DATA(a0)
.wait_fm_chip_data\@:
                        tst.b   FM_STATUS-FM_DATA(a0)
                        bmi     .wait_fm_chip_data\@
                        move.b  d3,FM_DATA-FM_DATA(a0)
                        ENDM

; =======================================================
                        xdef    _start
_start:
                        lea     _start(pc),a6
                        clr.l   -(a7)
                        DOS     _SUPER
                        lea     CRT_RASTER,a5
                        ; disable all interrupts
                        move.l  d6,MFP_IERA-1-CRT_RASTER(a5)
                        or.w    #$500,sr
                        ; 256*240*256
                        moveq   #11,d1
                        IOCS    _CRTMOD
                        IOCS    _G_CLR_ON
                        ; switch off gfx during precalc
                        move.w  d6,GFX_EN-CRT_RASTER(a5)
                        ; set to 60.0xhz (and hope it'll work)
                        ;move.w  #$109,CRT_VERT_TOT-CRT_RASTER(a5)
                        lea     CHESS_COORDS,a2
                        ; d5 = $xxxx0000
                        subq.w  #1,d5
.clear_coords:
                        move.l  d6,(a2)+
                        dbf     d5,.clear_coords
                        ; transfer the sprites patterns
                        ; and clear the sprites
                        lea     pic(pc),a0
                        lea     PCG_DATA,a1
                        lea     SPR_DATA-PCG_DATA(a1),a2
                        move.w  #192-1,d5
.set_line:
                        ; 16/2 = 1 sprite in chunky 4
                        ; *3 = 3 sprites
                        ; *16 = 16 lines per sprite
                        ; = 384 bytes
                        move.w  d6,((16/2)*3*16)(a1)
                        move.w  (a0)+,(a1)+
                        move.l  d6,(a2)+
                        move.w  d6,(a2)+
                        dbf     d5,.set_line
                        ; bottom of the screen
                        lea     GVRAM_PAGE0+(((CHESSBOARD_HEIGHT*2)-1)*1024),a0
                        lea     BG_PAL0_DTA-CRT_RASTER(a5),a1
                        ; $00ff
                        lsr.w   #8,d5
                        moveq   #$1f,d3
.set_palette:
                        move.w  d6,d0
                        mulu.w  d0,d0
                        divu.w  #1597,d0
                        move.w  d0,d2
                        asr.w   #2,d2
                        move.w  d2,d4
                        ror.w   #6,d2
                        asl.w   #5,d4
                        or.w    d4,d0
                        or.w    d2,d0
                        add.w   d0,d0
                        move.w  d0,(a1)+
                        addq.w  #1,d6
                        dbf     d5,.set_palette
                        ; construct the chessboard bitmap
                        moveq   #CHESSBOARD_HEIGHT-1,d7
                        moveq   #61,d5                          ; deepness
                        swap    d5
                        ; re-use that one
                        move.w  d7,4(a6)
                        lea     CHESS_COORDS,a2
                        move.w  #$f0,d6
.draw_chess:
                        ; pass over the amount of lines
                        ; and primary dots
                        lea     4(a2),a3
                        ; re-use that one
                        move.l  #(256/2)<<16,(a6)               ; x center<<16
                        moveq   #0,d0
                        moveq   #0,d1
                        moveq   #0,d2
.toggle_left_part:
                        addq.w  #1,d2
                        sub.l   d5,(a6)
                        bpl     .toggle_left_part
                        move.w  (a6),d4
                        add.l   d5,(a6)
                        moveq   #0,d3
                        cmp.w   4(a6),d2
                        beq     .change_block
                        move.w  d2,4(a6)
                        moveq   #1,d3
                        sub.w   #14,d6
                        bge     .change_block
                        moveq   #0,d6
.change_block:
                        ; --- draw a block
.plot_line:
                        ; plot a pixel
                        btst    #0,d0
                        bne     .page_1
                        move.w  d4,d2
                        add.w   d2,d2
                        move.w  d6,(a0,d2.w)
.page_1:
                        addq.w  #1,d4
                        cmp     #CHESSBOARD_WIDTH,d4            ; right border
                        bge     .next_line
                        cmp.w   (a6),d4
                        ble     .plot_line
                        ; block change
                        bchg    #0,d0
                        tst.b   d3
                        beq     .first_dot
                        move.w  d4,d2
                        add.w   d2,d2
                        ; record it
                        move.w  d2,(a3)+
                        addq.w  #1,d1
.first_dot:
                        add.l   d5,(a6)
                        bra     .plot_line
.next_line:
                        ; store the number of primary dots
                        ; and the number of lines between 2 dots
                        tst.w   d1
                        bne     .store_lines_nbr
                        addq.w  #1,(a4)
                        bra     .no_store
.store_lines_nbr:
                        move.w  d1,2(a2)
                        lea     (a2),a4
                        addq.w  #1,(a4)
                        addq.l  #4,a2
                        add.w   d1,a2
                        add.w   d1,a2
.no_store:
                        lea     -1024(a0),a0
                        sub.l   #$8000,d5
                        dbf     d7,.draw_chess
                        lea     GVRAM_PAGE1+(((CHESSBOARD_HEIGHT*2)-1)*1024),a0
                        lea     CHESS_COORDS,a2
                        ; color shading start index
                        moveq   #$70,d7
.draw_chess_inner_blocks:
                        ; number of lines
                        move.w  (a2)+,d0
                        lea     (a2),a3
                        move.w  d7,d6
                        bra     .go_inner
.draw_lines_block:
                        ; for the next batch
                        ; +2 = next number of lines
                        lea     2+2(a3),a4
                        moveq   #0,d3
                        ; number of dots to pass over
                        add.w   (a3),a4
                        add.w   (a3),a4
                        ; number of dots to really draw
                        move.w  (a4)+,d1
                        addq.w  #1,d6
                        move.w  d6,d4
                        bra     .go_inner_dots
.draw_dots:
                        ; x coord of the dot 1
                        ; x coord of the dot 2
                        movem.w (a4),d2/d5
.fill:
                        move.w  d4,(a0,d2.w)
                        addq.w  #2,d2
                        cmp.w   d5,d2
                        blt     .fill
                        addq.l  #2,a4
                        add.w   #$18,d4
                        bchg    #0,d3
                        beq     .go_inner_dots
                        move.w  d6,d4
.go_inner_dots:
                        dbf     d1,.draw_dots
                        ; next line of dots
                        lea     -1024(a0),a0
.go_inner:
                        dbf     d0,.draw_lines_block
                        ; number of dots drawn
                        subq.w  #6,d7
                        bge     .min_color
                        moveq   #0,d7
.min_color:
                        add.w   (a3),a2
                        add.w   (a3),a2
                        moveq   #0,d3
                        tst.w   (a2)+
                        bne     .draw_chess_inner_blocks
                        ; ripped from gigabates
                        ; reset the scroll registers
                        lea     CRT_GFX_X3+4-CRT_RASTER(a5),a4
                        move.l  d3,-(a4)
                        move.l  d3,-(a4)
                        move.l  d3,-(a4)
                        move.l  d3,-(a4)
                        ; a4 = CRT_GFX_X0
                        lea     SINTABLE,a1
                        lea     ((SIN_LEN/2)+1).w,a2
.calc_sin:
                        subq.l  #2,a2
                        move.l  d3,d1
                        divs.w  #39,d1
                        ; a1 = end of loaded executable
                        move.w  d1,(a1)+
                        neg.w   d1
                        move.w  d1,SIN_LEN-2(a1)
                        add.l   a2,d3
                        bne.b   .calc_sin
                        ; channels (1 to 4)
                        moveq   #4,d6
.set_instruments:
                        ; instrument
                        lea     instrument(pc),a1
                        ; output for this channel
                        moveq   #$20,d2
                        ;         RL0<<6|feedback<<3|connection
                        moveq   #-($100-(%11<<6|%000<<3|1)),d3
                        ; + channel
                        add.b   d6,d2
                        lea     FM_DATA,a0
                        SET_FM
.load_instrument:
                        ; (always reload slots for note on)
                        ; slots for this instrument
                        move.b  (a1)+,d2
                        ; end of instrument data
                        beq     .done_instrument
                        move.b  (a1)+,d3
                        ; + channel
                        add.b   d6,d2
                        SET_FM
                        addq.b  #8,d2
                        SET_FM
                        addq.b  #8,d2
                        SET_FM
                        addq.b  #8,d2
                        SET_FM
                        bra     .load_instrument
.done_instrument:
                        subq.b  #1,d6
                        bne     .set_instruments
                        ; install raster int
                        ; a6 = pos_rast (actually start:)
                        moveq   #24,d1
                        move.w  d1,(a6)
                        lea     raster_int(pc),a1
                        IOCS    _CRTCRAS
                        moveq   #1,d1
                        move.w  #%1001111,GFX_EN-CRT_RASTER(a5)
                        lea     vblank_int(pc),a1
                        IOCS    _VDISPST

; =======================================================
never_end:
                        bra     never_end

; =======================================================
; vblank interrupt
vblank_int:

; =======================================================
; move the chessboard
                        add.w   #30,pos_chess-_start(a6)
                        and.w   #$7fe,pos_chess-_start(a6)

; =======================================================
; move the logo
                        lea     pos_letters_y+2(pc),a0
                        addq.w  #2,-(a0)
                        addq.w  #4,-(a0)
                        movem.w (a0),d2/d3
                        lea     SPR_DATA,a0
                        lea     SINTABLE,a2
                        lea     logo(pc),a1
                        move.w  #%1000000000,SPR_BG_CTRL-SPR_DATA(a0)
                        moveq   #%11,d6
                        moveq   #6-1,d7
.set_logo_letters:
                        ; x
                        and.w   #$1fe,d2
                        move.w  (a2,d2.w),d4
                        add.w   #120,d4
                        ; y
                        and.w   #$1fe,d3
                        move.w  (a2,d3.w),d1
                        add.w   #150,d1
                        asr.w   #1,d1
                REPT 3
                        move.w  d4,d0
                    REPT 2
                        move.w  d0,(a0)+
                        move.w  d1,(a0)+
                        move.w  (a1)+,(a0)+
                        move.w  d6,(a0)+
                        add.w   #16,d0
                    ENDR
                        move.w  d0,(a0)+
                        move.w  d1,(a0)+
                        move.w  (a1)+,(a0)+
                        move.w  d6,(a0)+
                        add.w   #16,d1
                ENDR
                        add.w   #64,d2
                        add.w   #64,d3
                        dbf     d7,.set_logo_letters

; =======================================================
; play the song
                        ; -5 to re-use the empty bytes in logo gfx
                        lea     pos_song-5(pc),a2
                        ; speed counter
                        subq.b  #1,(a2)
                        bpl     .no_new_row
                        ; speed
                        move.b  #14,(a2)+
                        ; pos in tracks list
                        move.w  (a2)+,d7
                        add.w   d7,d7
                        move.w  tracks(pc,d7.w),d7
                        ; channels (1 to 4)
                        moveq   #4,d6
.loop_channels:
                        ; track address
                        lea     tracks(pc,d7.w),a0
                        ; row in track
                        add.w   (a2),a0
                        ; octave/note
                        move.b  (a0),d0
                        beq     .no_note
                        ; add base octave and minimal note
                        add.b   #(OCTAVE_4<<4),d0
                        ; note off
                        moveq   #-128,d3
                        bsr     trigger_note
                        ; set octave/note
                        moveq   #$28,d2
                        ; add octave 4
                        move.b  d0,d3
                        bsr     play_chunk
.no_note:
                        ; next channel
                        add.w   #64,d7
                        subq.b  #1,d6
                        bne     .loop_channels
                        ; next row
                        addq.w  #1,(a2)
                        ; 64 lines
                        and.w   #64-1,(a2)
                        bne     .no_new_row
                        ; next track for this channel
                        addq.w  #1,-(a2)
                        ; 4 positions
                        and.w   #4-1,(a2)
.no_new_row:
                        rte
tracks:
                        dc.w    track_1_0-tracks
                        dc.w    track_1_0-tracks
                        dc.w    track_1_1-tracks
                        dc.w    track_1_1-tracks

; =======================================================
; in: d0.b = octave/note
play_chunk:
                        ; + channel to register
                        add.b   d6,d2
                        lea     FM_DATA,a0
                        SET_FM
                        ;         slots<<3
                        moveq   #(%1100<<3),d3
trigger_note:
                        ; key register
                        moveq   #8,d2
                        ; + channel
                        add.b   d6,d3
                        lea     FM_DATA,a0
                        SET_FM
                        rts

; =======================================================
; raster interrupt
raster_int:
                        movem.l d0/d1/a3,-(a7)
                        move.w  (a6),d5
                        move.w  d5,(a5)
                        sub.w   #CHESSBOARD_HEIGHT+19,d5
                        blt     .no_move_line
                        addq.w  #5,d5
                        move.w  pos_chess(pc),d0
                        mulu.w  d5,d0
                        asr.l   #8,d0
                        asr.w   #3,d0
                        move.w  d0,d1
                        move.w  d0,(a4)
                        move.w  d0,4(a4)
                        lea     table_chess_lines(pc),a3
                    REPT 12
                        cmp.b   (a3)+,d5
                        beq     .do_line
                    ENDR
                        cmp.b   (a3)+,d5
                        bne     .no_move_line
.do_line:
                        move.w  d1,8(a4)
                        move.w  d1,12(a4)
.no_move_line:
                        asr.w   #2,d5
                        add.w   #$3fe0,d5
                        move.w  d5,SPR_PAL0_DTA+2-CRT_RASTER(a5)
                        addq.w  #1,(a6)
                        cmp.w   #240+16+2,(a6)
                        blt     .reset_rast
                        move.w  #24,(a6)
.reset_rast:
                        movem.l (a7)+,d0/d1/a3
                        rte

; =======================================================
; song data
; (original notes by heatbeat)
instrument:
                        ; keyscale<<6|attack
                        dc.b    $80,(%01<<6)|%11110
                        ; AMS En<<7|decay
                        dc.b    $A0,%0<<7|%00001
                        ; volume&7 (inverted $7f=min 0=max)
                        dc.b    $60,14
                        ; volume&7 (inverted $7f=min 0=max)
                        dc.b    $E0,%1000<<4|0
                        ; end marker
                        dc.b    0
track_1_0:
                        ;       octave<<4|note
                        dc.b    (OCTAVE_1<<4)|NOTE_A
                        dcb.b   31,0
                        dc.b    (OCTAVE_1<<4)|NOTE_F
                        dcb.b   15,0
                        dc.b    (OCTAVE_1<<4)|NOTE_A
                        dcb.b   15,0
track_2_0:
                        ;       octave<<4|note
                        dc.b    (OCTAVE_1<<4)|NOTE_C      ;
                        dcb.b   31,0
                        dc.b    (OCTAVE_1<<4)|NOTE_A
                        dcb.b   15,0
                        dc.b    (OCTAVE_1<<4)|NOTE_C      ;
                        dcb.b   15,0
track_3_0:
                        ;       octave<<4|note
                        dc.b    (OCTAVE_2<<4)|NOTE_E
                        dcb.b   31,0
                        dc.b    (OCTAVE_1<<4)|NOTE_C      ;
                        dcb.b   15,0
                        dc.b    (OCTAVE_2<<4)|NOTE_E
                        dcb.b   15,0
track_4_0:
                        ;       octave<<4|note
                        dc.b    (OCTAVE_2<<4)|NOTE_A
                        dcb.b   3,0
                        dc.b    (OCTAVE_2<<4)|NOTE_G
                        dcb.b   2,0
                        dc.b    (OCTAVE_2<<4)|NOTE_D
                        dc.b    (OCTAVE_2<<4)|NOTE_E
                        dcb.b   7,0
                        dc.b    (OCTAVE_2<<4)|NOTE_A
                        dcb.b   3,0
                        dc.b    (OCTAVE_2<<4)|NOTE_G
                        dcb.b   2,0
                        dc.b    (OCTAVE_2<<4)|NOTE_E
                        dc.b    (OCTAVE_2<<4)|NOTE_C ;
                        dc.b    (OCTAVE_2<<4)|NOTE_B
                        dc.b    (OCTAVE_2<<4)|NOTE_G
                        dc.b    (OCTAVE_2<<4)|NOTE_D
                        dcb.b   10,0
                        dc.b    (OCTAVE_2<<4)|NOTE_E
                        dc.b    (OCTAVE_1<<4)|NOTE_C ;
                        dcb.b   5,0
                        dc.b    (OCTAVE_2<<4)|NOTE_D
                        dc.b    (OCTAVE_1<<4)|NOTE_C ;
                        dcb.b   1,0
                        dc.b    (OCTAVE_1<<4)|NOTE_A
                        dcb.b   15,0
track_1_1:
                        ;       octave<<4|note
                        dc.b    (OCTAVE_1<<4)|NOTE_A
                        dcb.b   15,0
                        dc.b    (OCTAVE_1<<4)|NOTE_F
                        dcb.b   15,0
                        dc.b    (OCTAVE_1<<4)|NOTE_G
                        dcb.b   15,0
                        dc.b    (OCTAVE_1<<4)|NOTE_A
                        dcb.b   3,0
                        dc.b    (OCTAVE_1<<4)|NOTE_G
                        dcb.b   3,0
                        dc.b    (OCTAVE_1<<4)|NOTE_F
                        dcb.b   3,0
                        dc.b    (OCTAVE_1<<4)|NOTE_G
                        dcb.b   1,0
                        dc.b    (OCTAVE_1<<4)|NOTE_A
                        dcb.b   1,0
track_2_1:
                        ;       octave<<4|note
                        dc.b    (OCTAVE_1<<4)|NOTE_C ;
                        dcb.b   15,0
                        dc.b    (OCTAVE_1<<4)|NOTE_A
                        dcb.b   15,0
                        dc.b    (OCTAVE_1<<4)|NOTE_B
                        dcb.b   15,0
                        dc.b    (OCTAVE_1<<4)|NOTE_C ;
                        dcb.b   3,0
                        dc.b    (OCTAVE_1<<4)|NOTE_B
                        dcb.b   3,0
                        dc.b    (OCTAVE_1<<4)|NOTE_A
                        dcb.b   3,0
                        dc.b    (OCTAVE_1<<4)|NOTE_B
                        dcb.b   1,0
                        dc.b    (OCTAVE_1<<4)|NOTE_C
                        dcb.b   1,0
track_3_1:
                        ;       octave<<4|note
                        dc.b    (OCTAVE_2<<4)|NOTE_E
                        dcb.b   15,0
                        dc.b    (OCTAVE_1<<4)|NOTE_C ;
                        dcb.b   15,0
                        dc.b    (OCTAVE_2<<4)|NOTE_D
                        dcb.b   15,0
                        dc.b    (OCTAVE_2<<4)|NOTE_E
                        dcb.b   3,0
                        dc.b    (OCTAVE_2<<4)|NOTE_D
                        dcb.b   3,00
                        dc.b    (OCTAVE_1<<4)|NOTE_C ;
                        dcb.b   3,0
                        dc.b    (OCTAVE_2<<4)|NOTE_D
                        dcb.b   1,0
                        dc.b    (OCTAVE_2<<4)|NOTE_E
                        dcb.b   1,0
track_4_1:
                        ;       octave<<4|note
                        dc.b    (OCTAVE_2<<4)|NOTE_DS
                        dc.b    (OCTAVE_2<<4)|NOTE_E
                        dc.b    (OCTAVE_2<<4)|NOTE_A
                        dc.b    (OCTAVE_2<<4)|NOTE_DS
                        dc.b    (OCTAVE_2<<4)|NOTE_E
                        dc.b    (OCTAVE_2<<4)|NOTE_A
                        dc.b    (OCTAVE_2<<4)|NOTE_DS
                        dc.b    (OCTAVE_2<<4)|NOTE_E
                        dc.b    (OCTAVE_2<<4)|NOTE_A
                        dc.b    (OCTAVE_2<<4)|NOTE_DS
                        dc.b    (OCTAVE_2<<4)|NOTE_E
                        dc.b    (OCTAVE_2<<4)|NOTE_A
                        dc.b    (OCTAVE_2<<4)|NOTE_C ;
                        dcb.b   1,0
                        dc.b    (OCTAVE_2<<4)|NOTE_B
                        dc.b    (OCTAVE_2<<4)|NOTE_A
                        dc.b    (OCTAVE_2<<4)|NOTE_D
                        dcb.b   1,0
                        dc.b    (OCTAVE_2<<4)|NOTE_E
                        dc.b    (OCTAVE_1<<4)|NOTE_C ;
                        dcb.b   1,0
                        dc.b    (OCTAVE_1<<4)|NOTE_A
                        dcb.b   6,0
                        dc.b    (OCTAVE_2<<4)|NOTE_C ;
                        dcb.b   1,0
                        dc.b    (OCTAVE_2<<4)|NOTE_B
                        dc.b    (OCTAVE_2<<4)|NOTE_A
                        dc.b    (OCTAVE_1<<4)|NOTE_G
                        dc.b    (OCTAVE_1<<4)|NOTE_B
                        dc.b    (OCTAVE_2<<4)|NOTE_D
                        dc.b    (OCTAVE_1<<4)|NOTE_G
                        dc.b    (OCTAVE_1<<4)|NOTE_B
                        dc.b    (OCTAVE_2<<4)|NOTE_D
                        dc.b    (OCTAVE_2<<4)|NOTE_G
                        dc.b    (OCTAVE_2<<4)|NOTE_D
                        dc.b    (OCTAVE_2<<4)|NOTE_G
                        dc.b    (OCTAVE_2<<4)|NOTE_B
                        dc.b    (OCTAVE_3<<4)|NOTE_D
                        dc.b    (OCTAVE_2<<4)|NOTE_B
                        dc.b    (OCTAVE_3<<4)|NOTE_D
                        dc.b    (OCTAVE_3<<4)|NOTE_G
                        dc.b    (OCTAVE_3<<4)|NOTE_D
                        dc.b    (OCTAVE_3<<4)|NOTE_G
                        dc.b    (OCTAVE_3<<4)|NOTE_E
                        dcb.b   1,0
                        dc.b    (OCTAVE_3<<4)|NOTE_D
                        dc.b    (OCTAVE_2<<4)|NOTE_C ;
                        dc.b    (OCTAVE_3<<4)|NOTE_D
                        dc.b    (OCTAVE_2<<4)|NOTE_C ;
                        dc.b    (OCTAVE_2<<4)|NOTE_B
                        dc.b    (OCTAVE_2<<4)|NOTE_G
                        dc.b    (OCTAVE_2<<4)|NOTE_F
                        dc.b    (OCTAVE_2<<4)|NOTE_A
                        dc.b    (OCTAVE_2<<4)|NOTE_C ;
                        dc.b    (OCTAVE_2<<4)|NOTE_B
                        dcb.b   1,0
                        dc.b    (OCTAVE_2<<4)|NOTE_G
                        dc.b    (OCTAVE_2<<4)|NOTE_E
                        dc.b    (OCTAVE_2<<4)|NOTE_D

; =======================================================
table_chess_lines:
                        dc.b    86,65,52,43,37,33,29,26,24,22,20,19,18
                        even

; =======================================================
logo:
                        ; N
                        dc.w    1,0,(1<<SPR_HFLIP_BIT)|1
                        dc.w    0,3,0
                        dc.w    0,3,0

                        ; E
                        dc.w    1,0,0
                        dc.w    0,2,3
                        dc.w    (1<<SPR_VFLIP_BIT)|1,0,0
                        
                        ; U
                        dc.w    0,3,0
                        dc.w    0,3,0
                        dc.w    (1<<SPR_VFLIP_BIT)|1,0,(1<<SPR_HFLIP_BIT)|(1<<SPR_VFLIP_BIT)|1

                        ; R
                        dc.w    0,0,(1<<SPR_HFLIP_BIT)|1
                        dc.w    0,2,(1<<SPR_HFLIP_BIT)|(1<<SPR_VFLIP_BIT)|1
                        dc.w    0,3,(1<<SPR_VFLIP_BIT)|1

                        ; A
                        dc.w    1,0,(1<<SPR_HFLIP_BIT)|1
                        dc.w    0,2,0
                        dc.w    0,3,0

                        ; L
                        dc.w    0,3,3
                        dc.w    0,3,3
                        dc.w    (1<<SPR_VFLIP_BIT)|1,0,0

; =======================================================
pic:
                        incbin  "GFX/nrl_patts_48x16.chunky4"

; =======================================================
; (re-used above)
pos_song:
                        ; no need to init those 3
pos_chess:
pos_letters_x           equ     pos_chess+2
pos_letters_y           equ     pos_letters_x+2
                        end
