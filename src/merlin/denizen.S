         XC    OFF
         XC
         REL
         DSK   DENIZEN.L

* Subroutines for handling map denizens.
* The high bit in a map byte indicates there is something "on top" of the tile.
* The map renderer then has to lookup this denizen and render its tile in place
* of the terrain underneath.  Denizens are sorted by their offset into the map.
* 
* Denizen count is assumed to be at most 64.
* There are helper functions for denizen movement.
*
* The denizen buffer contains nothing but packed denizen records.
* The count is maintained in the map header.
* 
* ONE DENIZEN RECORD
* offset | data | length
* -------|------|-------
* 0 | offset-lo | 1
* 1 | offset-hi | 1
* 2 | tile | 1
* 3 | aux | 1

         PUT   equiv
         USE   macros

begSub   =     $200
endSub   =     $202
begPtr   =     $204
endMap   =     $206
mulbb    EXT

         DO    _tile/2

* pointer to denizen records, usually initialized with &den(0,...)
denizens ENT
         DA    $0000

* pointer to extended map, usually initialized with &den(0,...)
xmap     ENT
         DA    $0000

* Setup for denizen operations
* * inputs
*   - A - signed offset
*   - xmap - pointer to extended map, usually set by &den(0,...)
*   - denizens - pointer to denizen buffer, usually set by &den(0,...)
* * outputs
*   - zptr - pointer to denizen buffer
*   - prod - zptr + A
*   - A - denizen count
*   - stat - denizen count
*   - Z - set if no denizens
* * dirties - Y
setup    STA   stat
         cp16  xmap;zptr
         LDY   #4
         LDA   (zptr),Y
         PHA
         cp16 denizens;zptr
         cp16 zptr;prod
         addi8 stat;prod
         PLA
         STA   stat
         RTS

* Update the map header
* * inputs
*   - stat - new denizen count
*   - xmap - pointer to extended map, usually set by &den(0,...)
* * outputs
*   - map header is updated with new denizen count
* * dirties - prod
update   PHY
         cp16  xmap;prod
         LDY   #4
         LDA   stat
         STA   (prod),Y
         PLY
         RTS

* convert cell pointer to cell offset
* * inputs
*   - stream - absolute pointer to map cell
*   - xmap - map pointer, usually set by &den(0,...)
* * outputs
*   - X00 - offset of cell (stream - xmap)
* * dirties - A
get_rel  ENT
         sub16 xmap;stream;X00
         RTS

* Delete a denizen record and update map cell.
* * inputs
*   - stream - pointer to map cell
*   - xmap - pointer to extended map, usually set by &den(0,...)
*   - denizens - pointer to denizen buffer, usually set by &den(0,...)
* * outputs - extended map is updated
* * dirties - A,Y,zptr,prod,stat,byt,X00
del_den  ENT
         LDA   (stream)
         AND   #%01111111
         STA   (stream)
         JSR   get_den
         BMI   :fin
         LDA   stat
         DEC
         ASL
         ASL
         STA   X00        ; re-use as offset to last record
         addu8 #2;prod    ; another 2 makes 4
:loop    CPY   X00
         BEQ   :dec
         LDA   (prod),Y
         STA   (zptr),Y
         INY
         BRA   :loop
:dec     DEC   stat
         JSR   update
:fin     RTS

* Insert or replace denizen record and update map cell.
* * inputs
*   - stream - address of map cell
*   - fac1 - tile index
*   - fac2 - aux byte
*   - xmap - pointer to extended map, usually set by &den(0,...)
*   - denizens - pointer to denizen buffer, usually set by &den(0,...)
* * outputs - extended map is updated, X00 = stream - xmap
* * dirties - A,Y,zptr,prod,stat,byt
ins_den  ENT
         LDA   (stream)
         ORA   #%10000000
         STA   (stream)
         JSR   get_den
         PHP
         INY
         INY
         INY
         PLP
         BMI   :insert
:write   LDA   fac2
         STA   (zptr),Y
         DEY
         LDA   fac1
         STA   (zptr),Y
         DEY
         LDA   X00+1
         STA   (zptr),Y
         DEY
         LDA   X00
         STA   (zptr),Y
         RTS
:insert  STY   byt
         INC   stat
         JSR   update
         LDA   #$FC
         JSR   setup
         ASL
         ASL
         TAY
         DEY
:loop    CPY   byt
         BEQ   :write
         LDA   (prod),Y
         STA   (zptr),Y
         DEY
         BRA   :loop

* Get information on the denizen at the given map cell.
* Records must be sorted by cell offset, maximum record count is 64.
* * inputs
*   - stream - pointer to a map cell
*   - xmap - pointer to extended map, usually set by &den(0,...)
*   - denizens - pointer to denizen buffer, usually set by &den(0,...)
* * outputs
*   - Y - record offset if found, insertion offset otherwise
*   - A - tile index if found, $FF otherwise
*   - N - 1 if not found, 0 otherwise
*   - zptr - pointer to start of records
*   - prod - pointer to start of records + 2
*   - stat - denizen count
*   - X00 - offset to map cell
* * dirties - byt.
get_den  ENT
         JSR   get_rel
         LDA   #2
         JSR   setup
         BEQ   :fail
         LSR
         STA   byt        ; most recent absolute value of the bisecting displacement
                          ; in units of records, locks to #$FF or #$00 after bisecting is done
:go      PHA              ; save id of record being checked
         ASL
         ASL
         TAY              ; offset to start of record
         INY
         LDA   X00+1
         CMP   (zptr),Y
         BNE   :cont
         DEY
         LDA   X00
         CMP   (zptr),Y
         BNE   :cont

         PLA
         LDA   (prod),Y
         RTS

:cont    LDA   byt
         BMI   :dec       ; no more bisecting target is downward
         BEQ   :inc       ; no more bisecting target is upward
         BCS   :pos

         LSR              ; still bisecting target is downward
         BEQ   :beg_dec
         STA   byt
         SEC
         PLA
         SBC   byt
         BRA   :go

:pos     LSR              ; still bisecting target is upward
         BEQ   :beg_inc
         STA   byt
         CLC
         PLA
         ADC   byt
         BRA   :go

:beg_dec LDA   #$FF
         STA   byt
         CLC
:dec     PLA
         BCS   :failn
         DEC
         BMI   :failn
         BRA   :go

:beg_inc STZ   byt
:inc     PLA
         BCC   :fail
         INC
         CMP   stat
         BCS   :fail
         BRA   :go

:failn   INC
:fail    ASL
         ASL
         TAY
         LDA   #$FF
         RTS

         FIN

         DO    _game

* convert relative denizen location to absolute
* * inputs
*   - X00 - relative pointer to tile
*   - xmap - map pointer, usually set by &den(0,...)
* * outputs
*   - stream - absolute pointer to tile
* * dirties - A
get_abs  ENT
         add16 xmap;X00;stream
         RTS

* initialize data for denizen movement
* * inputs
*   - xmap - map pointer, usually set by &den(0,...)
*   - submap header - usually setup by &map(...)
* * outputs
*   - stream - pointer to cell in main map corresponding to first cell of last row of submap
*   - X - count of cells to process
*   - A - count of rows to process
* * dirties - fac1,fac2,prod
ini_mov  ENT
         LDA   endMap
         STA   fac1
         LDA   endSub+1
         DEC
         STA   fac2
         JSR   mulbb
         add16 begPtr;prod;stream
         LDA   endSub
         STA   fac1
         LDA   endSub+1
         STA   fac2
         JSR   mulbb
         LDX   prod
         LDA   endSub+1
         RTS

* test denizen move for bounds violation
* * inputs
*   - A - denizen's vector, positive means right or down, negative means left or up
*   - X - 0 if horizontal move, 1 if vertical move
*   - Y - offset from left (X=0) or top (X=1) of submap
* * outputs - if C=1 this move is not allowed
* * dirties - A
tst_bnd  ENT
         CMP   #0
         PHP
         TYA
         CLC
         ADC   begSub,X
         PLP
         BMI   :up
         INC
         CMP   endMap,X
         BPL   :deny
         CLC
         RTS
:up      DEC
         BMI   :deny
         CLC
         RTS
:deny    SEC
         RTS         

* if carry is set do DEY*4,
* if carry is clear do INY*4,
* carry is toggled upon return
step_y_4 BCS   :dwn
         INY
         INY
         INY
         INY
         SEC
         RTS
:dwn     DEY
         DEY
         DEY
         DEY
         CLC
         RTS

* swap neighboring denizen records
* * inputs
*   - zptr - ptr to denizen records
*   - Y - offset to some record
*   - C - if clear swap upward, if set swap downward
* * dirties - A,X
swap_den PHY
         LDX   #4
:loop    PHX
         LDA   (zptr),Y
         TAX
         JSR   step_y_4
         LDA   (zptr),Y
         PHA
         TXA
         STA   (zptr),Y
         PLA
         JSR   step_y_4
         STA   (zptr),Y
         INY
         PLX
         DEX
         BNE   :loop
         PLY
         RTS

* move denizen up in memory as needed as part of sorting
* * inputs
*   - zptr - pointer to denizen records
*   - X - denizen count
*   - Y - current offset into denizen buffer
*   - x2 - map offset of denizen being moved
* * outputs
*   - Y - new offset into denizen buffer
* dirties - A,X,x1
try_up   INY
         INY
         INY
         INY
         TYA
         LSR
         LSR
         STX   x1
         CMP   x1
         BEQ   :fin
         SEC
         LDA   (zptr),Y
         SBC   x2
         STA   x1
         INY
         LDA   (zptr),Y
         DEY
         SBC   x2+1
         STA   x1+1
         LDA   x1+1
         BPL   :fin
         SEC
         JSR   swap_den
         BRA   try_up
:fin     DEY
         DEY
         DEY
         DEY
         RTS

* move denizen down in memory as needed as part of sorting
* * inputs
*   - zptr - pointer to denizen records
*   - Y - current offset into denizen buffer
*   - x2 - map offset of denizen being moved
* * outputs
*   - Y - new offset into denizen buffer
* dirties - A,X,x1
try_dwn  DEY
         DEY
         DEY
         DEY
         CPY   #$FC
         BEQ   :fin
         SEC
         LDA   x2
         SBC   (zptr),Y
         STA   x1
         LDA   x2+1
         INY
         SBC   (zptr),Y
         DEY
         STA   x1+1
         LDA   x1+1
         BPL   :fin
         CLC
         JSR   swap_den
         BRA   try_dwn
:fin     INY
         INY
         INY
         INY
         RTS

* move denizen to a new map cell while maintaining sorting of denizen records
* * inputs
*   - Y - offset to record in denizen buffer
*   - x2 - pointer to new map cell
*   - xmap - map pointer, usually set by &den(0,...)
*   - denizens - denizen buffer pointer, usually set by &den(0,...)
* * outputs
*   - Y - new offset into denizen buffer
*   - map buffer - denizen bits updated
*   - denizen buffer - sorted
* * dirties - zptr,x1
mov_den  ENT
         PHA
         PHX
         PHY
         cp16  xmap;zptr
         LDY   #4
         LDA   (zptr),Y
         TAX              ; denizen count
         PLY
         cp16  denizens;zptr
* get the old offset
         LDA   (zptr),Y
         STA   x1
         INY
         LDA   (zptr),Y
         STA   x1+1
         DEY
* update the map bits
         add16 xmap;x1
         LDA   (x1)
         AND   #%01111111 ; remove from x1
         STA   (x1)
         LDA   (x2)
         ORA   #%10000000 ; put in x2
         STA   (x2)
* update the offset
         sub16 xmap;x2
         LDA   x2
         STA   (zptr),Y
         INY
         LDA   x2+1
         STA   (zptr),Y
         DEY
* maintain sorting and cleanup
         JSR   try_up
         JSR   try_dwn
         add16 xmap;x2
         PLX
         PLA
         RTS

         FIN