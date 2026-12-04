norom

function cpu_addr(addr) = addr-$7FF0
function ppu_addr(addr,bank) = addr+$8010+(bank*$2000)

; charmap
'0' = $00
'1' = $01
'2' = $02
'3' = $03
'4' = $04
'5' = $05
'6' = $06
'7' = $07
'8' = $08
'9' = $09
'A' = $0A
'B' = $0B
'C' = $0C
'D' = $0D
'E' = $0E
'F' = $0F
'G' = $10
'H' = $11
'I' = $12
'J' = $13
'K' = $14
'L' = $15
'M' = $16
'N' = $17
'O' = $18
'P' = $19
'Q' = $1A
'R' = $1B
'S' = $1C
'T' = $1D
'U' = $1E
'V' = $1F
'W' = $20
'X' = $21
'Y' = $22
'Z' = $23
' ' = $24
'-' = $28
'x' = $29
'!' = $2B
'.' = $AF
''' = $FA

; extend dynamic jump handler
org cpu_addr($90CD)
    jmp JumpEngine2

; put watermark on config menu
org ppu_addr($0583,2)
    db "- HOME EDITION VRG PATCH -"

; bail jump if coin counter register would be mapped at destination on arcade
org ppu_addr($0B60,2)
base $7B60
JumpEngine2:
    bpl .CheckJump  ;check jump destination if not in PRG-ROM
    jmp ($0006)     ;this code path is 5 cycles slower than normal
.CheckJump:
    and #%11100000
    eor #%01000000
    bne .TakeJump   ;take jump if destination not $4000-$5FFF
    lda $07
    and #%00011111
    bne .BailJump   ;bail jump if destination $4100-$5FFF
    lda $06
    and #%11100000
    bne .BailJump   ;bail jump if destination $4020-$5FFF
.TakeJump:
    lda $07         ;restore A and N+Z flags
    jmp ($0006)
.BailJump:
    lda $07         ;restore A and N+Z flags
    rts             ;return to emulate arcade behavior