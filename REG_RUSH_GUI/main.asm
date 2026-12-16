INCLUDE Irvine32.inc

; =====================================================
;  REGISTER RUSH - Catch or Crash
;  Console game for COAL (x86 MASM + Irvine32)
; =====================================================

; ---------- keys ----------
KEY_LEFT      = 25h
KEY_RIGHT     = 27h
KEY_ESC       = 1Bh

; ---------- sizes ----------
MIN_BX        = 1           ; basket leftmost column
MAX_OBJ       = 4           ; most objects that can fall at once
NSTARS        = 40          ; background stars inside the arena
BANNER_W      = 36          ; level pop-up size
BANNER_H      = 7

; ---------- HUD columns (row 1) ----------
HUD_SCORE_COL = 2
HUD_LEVEL_COL = 17
HUD_BAR_COL   = 26
HUD_LIVES_COL = 40
HUD_SLOT_COL  = 46

; ---------- colour attributes: foreground + (background * 16) ----------
ATTR_NORMAL     = white + (black * 16)
ATTR_TITLEBAR   = yellow + (blue * 16)
ATTR_HUD        = white + (gray * 16)
ATTR_HUDLBL     = lightCyan + (gray * 16)
ATTR_HUDVAL     = yellow + (gray * 16)
ATTR_WALL       = black + (blue * 16)
ATTR_BASKET     = black + (yellow * 16)
ATTR_SLOT_ON    = white + (lightRed * 16)
ATTR_BAR_ON     = black + (lightCyan * 16)
ATTR_BAR_MAX    = black + (lightRed * 16)
ATTR_BOX_BORDER = black + (lightCyan * 16)
ATTR_BOX_FILL   = yellow + (blue * 16)
ATTR_BOX_TEXT   = white + (blue * 16)
ATTR_FLOOR_A    = black + (lightGray * 16)
ATTR_FLOOR_B    = black + (gray * 16)
ATTR_STAR       = gray + (black * 16)
ATTR_FLASH_BAD  = white + (lightRed * 16)
ATTR_FLASH_STAR = black + (white * 16)
ATTR_FLASH_LIFE = black + (lightGreen * 16)

.data
; ---------- screen layout (filled in by InitLayout) ----------
scrW        BYTE 80                 ; game width
scrH        BYTE 23                 ; game height
offX        BYTE 0                  ; left margin (to centre the game)
offY        BYTE 0                  ; top margin
basketRow   BYTE 20
floorRow    BYTE 21
helpRow     BYTE 22
maxBX       BYTE 72                 ; rightmost basket column
msgCol      BYTE 66                 ; column of the GOOD!/EXCELLENT! message
outH        DWORD ?
bufInfo     CONSOLE_SCREEN_BUFFER_INFO <>
cursorInfo  CONSOLE_CURSOR_INFO <10, 0>

; ---------- game state ----------
score       DWORD 0
lives       BYTE  3
level       BYTE  1
fallDelay   BYTE  6                 ; loop ticks per fall step (smaller = faster)
objCount    BYTE  2                 ; how many objects are falling right now
regLimit    BYTE  70                ; r < regLimit  -> register
obsLimit    BYTE  88                ; r < obsLimit  -> obstacle (ERR or ???)
levelBase   DWORD 0                 ; score where this level started
levelSpan   DWORD 100               ; score needed to finish this level
fallTick    BYTE  0
msgTimer    BYTE  0
m1          BYTE  0                 ; milestone flags
m2          BYTE  0
m3          BYTE  0
levelPopup  BYTE  0                 ; 1 = show the level banner
flashTimer  BYTE  0
flashAttr   BYTE  0
basketX     BYTE  36

; ---------- basket ----------
basketStr   BYTE "[=====]", 0
eraseStr    BYTE "       ", 0

; ---------- falling objects (one entry per object) ----------
objX        BYTE MAX_OBJ DUP(0)
objY        BYTE MAX_OBJ DUP(0)
objType     BYTE MAX_OBJ DUP(0)

; Types: 0=EAX 1=EBX 2=ECX 3=EDX (+10)  4=ERR (lose a life)  5=??? (lose 20 points)
;        6=star (+30)  7=extra life
; Every name is 3 characters + 0 = 4 bytes, so name address = objNames + type*4
objNames    BYTE "EAX",0, "EBX",0, "ECX",0, "EDX",0, "ERR",0, "???",0, " * ",0, "+1 ",0
objColors   BYTE black + (lightGreen * 16)
            BYTE black + (lightCyan * 16)
            BYTE black + (lightBlue * 16)
            BYTE black + (white * 16)
            BYTE white + (lightRed * 16)
            BYTE white + (magenta * 16)
            BYTE black + (yellow * 16)
            BYTE white + (green * 16)
objErase    BYTE "   ", 0

; ---------- background stars inside the arena ----------
starX       BYTE NSTARS DUP(0)
starY       BYTE NSTARS DUP(0)
starCh      BYTE NSTARS DUP(0)
backAttr    BYTE gray + (black * 16), lightCyan + (black * 16), white + (black * 16)
backCh      BYTE ".", "*", "."

; ---------- helpers ----------
blanks      BYTE 120 DUP(" "), 0
twoSpaces   BYTE "  ", 0
padStr      BYTE "    ", 0
rectRow     BYTE 0
rectCol     BYTE 0
rectW       BYTE 0
rectH       BYTE 0
floorI      BYTE 0
barI        BYTE 0
barFilled   BYTE 0
slotI       BYTE 0
starI       BYTE 0
rsRow       BYTE 0
rsCol       BYTE 0
bannerX     BYTE 0
bannerY     BYTE 0
lgX         BYTE 0
goX         BYTE 0
goY         BYTE 0

; ---------- text ----------
titleBarText BYTE "  R E G I S T E R   R U S H   -   C A T C H   O R   C R A S H  ", 0
helpText     BYTE "LEFT / RIGHT = move     ESC = quit     Catch EAX EBX ECX EDX  -  avoid ERR and ???", 0
scoreLabel   BYTE "SCORE ", 0
levelLabel   BYTE "LEVEL ", 0
livesLabel   BYTE "LIVES", 0

msgGood      BYTE "GOOD!       ", 0
msgExcel     BYTE "EXCELLENT!  ", 0
msgOut       BYTE "OUTSTANDING!", 0

levelText    BYTE "L E V E L   1", 0
lvlName1     BYTE "S T A R T E R", 0
lvlName2     BYTE "F A S T E R", 0
lvlName3     BYTE "S U R V I V A L", 0
lvlNames     DWORD OFFSET lvlName1, OFFSET lvlName2, OFFSET lvlName3
lvlTip1      BYTE "Catch the registers!", 0
lvlTip2      BYTE "More objects, more speed!", 0
lvlTip3      BYTE "More obstacles. Stay alive!", 0
lvlTips      DWORD OFFSET lvlTip1, OFFSET lvlTip2, OFFSET lvlTip3

; ---------- title screen ----------
tTitle      BYTE "R E G I S T E R   R U S H", 0
tSub        BYTE "~  C A T C H   O R   C R A S H  ~", 0
tLine1      BYTE "catch them      =  +10 points", 0
tLine2      BYTE "MOV ERROR       =  lose a life", 0
tLine3      BYTE "INVALID ITEM    =  lose 20 points", 0
tLine4      BYTE "bonus star      =  +30 points", 0
tLine5      BYTE "extra life      =  +1 life (max 5)", 0
tCtrl       BYTE "LEFT / RIGHT arrow keys move the basket        ESC = quit", 0
tStart      BYTE "Press any key to start...", 0

; ---------- game over screen ----------
gTitle      BYTE "G A M E   O V E R", 0
gScore      BYTE "FINAL SCORE   :  ", 0
gLevel      BYTE "LEVEL REACHED :  ", 0
gAgain      BYTE "Press R to play again   -   ESC to quit", 0
rank1       BYTE "~  ROOKIE CODER  ~", 0
rank2       BYTE "~  REGISTER RANGER  ~", 0
rank3       BYTE "~  ASSEMBLY MASTER  ~", 0
rank4       BYTE "~  CPU LEGEND  ~", 0

.code

; =====================================================
;  Small helpers
; =====================================================

; GotoO - Gotoxy, but shifted by the margins so the game is centred
;  In: DH = row, DL = column (relative to the game area)
GotoO PROC
    add  dh, offY
    add  dl, offX
    call Gotoxy
    ret
GotoO ENDP

; Spaces - prints ECX spaces (1..120) in the current colour
Spaces PROC
    mov  edx, OFFSET blanks
    add  edx, 120
    sub  edx, ecx
    call WriteString
    ret
Spaces ENDP

; FillRect - fills a rectangle with spaces of one colour
;  In: EAX = colour, DH = row, DL = column, ECX = width, EBX = height
FillRect PROC
    push edx
    call SetTextColor
    pop  edx
    mov  rectRow, dh
    mov  rectCol, dl
    mov  rectW, cl
    mov  rectH, bl
FillLoop:
    mov  dh, rectRow
    mov  dl, rectCol
    call GotoO
    movzx ecx, rectW
    call Spaces
    inc  rectRow
    dec  rectH
    jnz  FillLoop
    ret
FillRect ENDP

; PrintAt - coloured text at a position
;  In: EAX = colour, DH = row, DL = column, EBX = address of the text
PrintAt PROC
    push edx
    call SetTextColor
    pop  edx
    call GotoO
    mov  edx, ebx
    call WriteString
    ret
PrintAt ENDP

; PrintCenter - coloured text centred on the screen width
;  In: EAX = colour, DH = row, EBX = address of the text
PrintCenter PROC
    push edx
    call SetTextColor
    pop  edx
    mov  ecx, 0                     ; ECX = length of the text
PCLen:
    cmp  BYTE PTR [ebx + ecx], 0
    je   PCGot
    inc  ecx
    jmp  PCLen
PCGot:
    movzx eax, scrW
    sub  eax, ecx
    shr  eax, 1
    mov  dl, al
    call GotoO
    mov  edx, ebx
    call WriteString
    ret
PrintCenter ENDP

; PrintChip - draws one object "chip" (EAX, ERR, star...) in its own colour
;  In: EBX = object type 0..7, DH = row, DL = column
PrintChip PROC
    push edx
    movzx eax, objColors[ebx]
    call SetTextColor
    pop  edx
    shl  ebx, 2
    add  ebx, OFFSET objNames
    call GotoO
    mov  edx, ebx
    call WriteString
    ret
PrintChip ENDP

; ParkCursor - puts the cursor in the bottom-right corner, out of the way
ParkCursor PROC
    mov  dh, scrH
    dec  dh
    mov  dl, scrW
    dec  dl
    call GotoO
    ret
ParkCursor ENDP

Bell PROC
    mov  al, 7
    call WriteChar
    ret
Bell ENDP

DrainKeys PROC
DrainLoop:
    call ReadKey
    jnz  DrainLoop
    ret
DrainKeys ENDP

; =====================================================
;  InitLayout - measures the terminal and fits the game to it
; =====================================================
InitLayout PROC
    INVOKE GetStdHandle, STD_OUTPUT_HANDLE
    mov  outH, eax
    INVOKE GetConsoleScreenBufferInfo, outH, ADDR bufInfo

    ; ----- visible columns -> EAX, visible rows -> ECX -----
    movzx eax, bufInfo.srWindow.Right
    movzx ebx, bufInfo.srWindow.Left
    sub  eax, ebx
    inc  eax
    movzx ecx, bufInfo.srWindow.Bottom
    movzx ebx, bufInfo.srWindow.Top
    sub  ecx, ebx
    inc  ecx

    ; ----- width: between 80 and 100, centred -----
    mov  ebx, eax
    cmp  eax, 100
    jbe  WidthNotWide
    mov  eax, 100
WidthNotWide:
    cmp  eax, 80
    jae  WidthOk
    mov  eax, 80
WidthOk:
    mov  scrW, al
    mov  offX, 0
    cmp  ebx, eax
    jbe  WidthNoMargin
    sub  ebx, eax
    shr  ebx, 1
    mov  offX, bl
WidthNoMargin:

    ; ----- height: between 23 and 30, centred -----
    mov  ebx, ecx
    mov  eax, ecx
    cmp  eax, 30
    jbe  HeightNotTall
    mov  eax, 30
HeightNotTall:
    cmp  eax, 23
    jae  HeightOk
    mov  eax, 23
HeightOk:
    mov  scrH, al
    mov  offY, 0
    cmp  ebx, eax
    jbe  HeightNoMargin
    sub  ebx, eax
    shr  ebx, 1
    mov  offY, bl
HeightNoMargin:

    ; ----- rows and columns derived from the size -----
    mov  al, scrH
    sub  al, 3
    mov  basketRow, al
    inc  al
    mov  floorRow, al
    inc  al
    mov  helpRow, al
    mov  al, scrW
    sub  al, 8
    mov  maxBX, al
    mov  al, scrW
    sub  al, 14
    mov  msgCol, al

    ; ----- hide the blinking cursor -----
    INVOKE SetConsoleCursorInfo, outH, ADDR cursorInfo
    ret
InitLayout ENDP

ShowCursor PROC
    mov  cursorInfo.bVisible, 1
    INVOKE SetConsoleCursorInfo, outH, ADDR cursorInfo
    ret
ShowCursor ENDP

; =====================================================
;  DrawChrome - title bar, HUD bar, walls, floor, help bar
; =====================================================
DrawChrome PROC
    ; ----- title bar (row 0) -----
    mov  eax, ATTR_TITLEBAR
    mov  dh, 0
    mov  dl, 0
    movzx ecx, scrW
    mov  ebx, 1
    call FillRect
    mov  eax, ATTR_TITLEBAR
    mov  dh, 0
    mov  ebx, OFFSET titleBarText
    call PrintCenter

    ; ----- HUD bar (row 1) -----
    mov  eax, ATTR_HUD
    mov  dh, 1
    mov  dl, 0
    movzx ecx, scrW
    mov  ebx, 1
    call FillRect

    ; ----- left wall -----
    movzx ebx, floorRow
    sub  ebx, 2
    mov  eax, ATTR_WALL
    mov  dh, 2
    mov  dl, 0
    mov  ecx, 1
    call FillRect

    ; ----- right wall -----
    movzx ebx, floorRow
    sub  ebx, 2
    mov  eax, ATTR_WALL
    mov  dh, 2
    mov  dl, scrW
    dec  dl
    mov  ecx, 1
    call FillRect

    ; ----- floor: alternating tiles -----
    mov  dh, floorRow
    mov  dl, 0
    call GotoO
    mov  floorI, 0
FloorLoop:
    test floorI, 4
    jz   FloorTileA
    mov  eax, ATTR_FLOOR_B
    jmp  FloorDraw
FloorTileA:
    mov  eax, ATTR_FLOOR_A
FloorDraw:
    call SetTextColor
    mov  al, ' '
    call WriteChar
    inc  floorI
    mov  al, scrW
    cmp  floorI, al
    jb   FloorLoop

    ; ----- help bar (last row; last cell left empty so the screen never scrolls) -----
    mov  eax, ATTR_HUD
    mov  dh, helpRow
    mov  dl, 0
    movzx ecx, scrW
    dec  ecx
    mov  ebx, 1
    call FillRect
    mov  eax, ATTR_HUD
    mov  dh, helpRow
    mov  dl, 2
    mov  ebx, OFFSET helpText
    call PrintAt
    ret
DrawChrome ENDP

; =====================================================
;  DrawHUD - score, level + progress bar, lives
; =====================================================
DrawHUD PROC
    ; ----- score -----
    mov  eax, ATTR_HUDLBL
    mov  dh, 1
    mov  dl, HUD_SCORE_COL
    mov  ebx, OFFSET scoreLabel
    call PrintAt
    mov  eax, ATTR_HUDVAL
    call SetTextColor
    mov  eax, score
    call WriteDec
    mov  edx, OFFSET padStr
    call WriteString

    ; ----- level number -----
    mov  eax, ATTR_HUDLBL
    mov  dh, 1
    mov  dl, HUD_LEVEL_COL
    mov  ebx, OFFSET levelLabel
    call PrintAt
    mov  eax, ATTR_HUDVAL
    call SetTextColor
    movzx eax, level
    call WriteDec

    ; ----- how full is the level bar? (0..10 cells) -----
    mov  barFilled, 0
    cmp  level, 3
    je   BarCalcDone
    mov  eax, score
    cmp  eax, levelBase
    jb   BarCalcDone
    sub  eax, levelBase
    mov  ecx, 10
    mul  ecx
    mov  ecx, levelSpan
    mov  edx, 0
    div  ecx
    cmp  eax, 10
    jbe  BarStore
    mov  eax, 10
BarStore:
    mov  barFilled, al
BarCalcDone:

    ; ----- draw the 10-cell bar -----
    mov  dh, 1
    mov  dl, HUD_BAR_COL
    call GotoO
    mov  barI, 0
BarLoop:
    cmp  level, 3
    je   BarCellMax
    mov  al, barI
    cmp  al, barFilled
    jb   BarCellOn
    mov  eax, ATTR_NORMAL
    jmp  BarCellDraw
BarCellOn:
    mov  eax, ATTR_BAR_ON
    jmp  BarCellDraw
BarCellMax:
    mov  eax, ATTR_BAR_MAX
BarCellDraw:
    call SetTextColor
    mov  al, ' '
    call WriteChar
    inc  barI
    cmp  barI, 10
    jb   BarLoop

    ; ----- lives: 5 slots, red = life left -----
    mov  eax, ATTR_HUDLBL
    mov  dh, 1
    mov  dl, HUD_LIVES_COL
    mov  ebx, OFFSET livesLabel
    call PrintAt
    mov  dh, 1
    mov  dl, HUD_SLOT_COL
    call GotoO
    mov  slotI, 0
SlotLoop:
    mov  al, slotI
    cmp  al, lives
    jb   SlotOn
    mov  eax, ATTR_NORMAL
    jmp  SlotDraw
SlotOn:
    mov  eax, ATTR_SLOT_ON
SlotDraw:
    call SetTextColor
    mov  edx, OFFSET twoSpaces
    call WriteString
    mov  eax, ATTR_HUD
    call SetTextColor
    mov  al, ' '
    call WriteChar
    inc  slotI
    cmp  slotI, 5
    jb   SlotLoop
    ret
DrawHUD ENDP

; =====================================================
;  Encouragement messages (top-right of the HUD)
; =====================================================
ShowMessage PROC                    ; EDX = address of the message
    push edx
    mov  eax, ATTR_HUDVAL
    call SetTextColor
    mov  dh, 1
    mov  dl, msgCol
    call GotoO
    pop  edx
    call WriteString
    mov  msgTimer, 40               ; about 1.2 seconds
    ret
ShowMessage ENDP

ClearMessage PROC
    mov  eax, ATTR_HUD
    mov  dh, 1
    mov  dl, msgCol
    mov  ecx, 12
    mov  ebx, 1
    call FillRect
    ret
ClearMessage ENDP

CheckMilestones PROC
    cmp  score, 50
    jb   MilestoneDone
    cmp  m1, 0
    jne  Milestone2
    mov  m1, 1
    mov  edx, OFFSET msgGood
    call ShowMessage
Milestone2:
    cmp  score, 150
    jb   MilestoneDone
    cmp  m2, 0
    jne  Milestone3
    mov  m2, 1
    mov  edx, OFFSET msgExcel
    call ShowMessage
Milestone3:
    cmp  score, 300
    jb   MilestoneDone
    cmp  m3, 0
    jne  MilestoneDone
    mov  m3, 1
    mov  edx, OFFSET msgOut
    call ShowMessage
MilestoneDone:
    ret
CheckMilestones ENDP

; =====================================================
;  Stars
; =====================================================
GenStars PROC
    mov  edi, 0
GenLoop:
    movzx eax, scrW                 ; column 1 .. W-2
    sub  eax, 2
    call RandomRange
    inc  eax
    mov  starX[edi], al
    movzx eax, basketRow            ; row 2 .. basketRow-1
    sub  eax, 2
    call RandomRange
    add  eax, 2
    mov  starY[edi], al
    mov  eax, 3
    call RandomRange
    mov  starCh[edi], '.'
    cmp  eax, 0
    jne  GenNext
    mov  starCh[edi], '*'           ; one star in three is a bigger '*'
GenNext:
    inc  edi
    cmp  edi, NSTARS
    jb   GenLoop
    ret
GenStars ENDP

DrawOneStar PROC                    ; EDI = star index
    mov  eax, ATTR_STAR
    call SetTextColor
    mov  dh, starY[edi]
    mov  dl, starX[edi]
    call GotoO
    mov  al, starCh[edi]
    call WriteChar
    ret
DrawOneStar ENDP

DrawStars PROC
    mov  edi, 0
DrawStarsLoop:
    call DrawOneStar
    inc  edi
    cmp  edi, NSTARS
    jb   DrawStarsLoop
    ret
DrawStars ENDP

; RepairStars - redraws stars inside the 3-cell strip at (rsRow, rsCol)
RepairStars PROC
    mov  edi, 0
RepairLoop:
    mov  al, starY[edi]
    cmp  al, rsRow
    jne  RepairNext
    mov  al, starX[edi]
    cmp  al, rsCol
    jb   RepairNext
    mov  bl, rsCol
    add  bl, 3
    cmp  al, bl
    jae  RepairNext
    call DrawOneStar
RepairNext:
    inc  edi
    cmp  edi, NSTARS
    jb   RepairLoop
    ret
RepairStars ENDP

; DrawBackdropStars - random stars over the whole screen (title / game over)
DrawBackdropStars PROC
    mov  starI, 0
BackLoop:
    movzx eax, scrW
    sub  eax, 2
    call RandomRange
    inc  eax
    mov  rsCol, al
    movzx eax, scrH
    sub  eax, 2
    call RandomRange
    inc  eax
    mov  rsRow, al
    mov  eax, 3
    call RandomRange
    movzx ebx, backAttr[eax]
    movzx ecx, backCh[eax]
    mov  eax, ebx
    call SetTextColor
    mov  dh, rsRow
    mov  dl, rsCol
    call GotoO
    mov  al, cl
    call WriteChar
    inc  starI
    cmp  starI, 70
    jb   BackLoop
    ret
DrawBackdropStars ENDP

; =====================================================
;  Basket
; =====================================================
DrawBasket PROC
    cmp  flashTimer, 0
    je   BasketNormal
    movzx eax, flashAttr            ; flashing after a catch
    jmp  BasketGo
BasketNormal:
    mov  eax, ATTR_BASKET
BasketGo:
    call SetTextColor
    mov  dh, basketRow
    mov  dl, basketX
    call GotoO
    mov  edx, OFFSET basketStr
    call WriteString
    ret
DrawBasket ENDP

EraseBasket PROC
    mov  eax, ATTR_NORMAL
    call SetTextColor
    mov  dh, basketRow
    mov  dl, basketX
    call GotoO
    mov  edx, OFFSET eraseStr
    call WriteString
    ret
EraseBasket ENDP

; =====================================================
;  Falling objects  (ESI = object index)
; =====================================================
DrawObject PROC
    movzx ebx, objType[esi]
    movzx eax, objColors[ebx]
    call SetTextColor
    shl  ebx, 2
    add  ebx, OFFSET objNames
    mov  dh, objY[esi]
    mov  dl, objX[esi]
    call GotoO
    mov  edx, ebx
    call WriteString
    ret
DrawObject ENDP

EraseObject PROC
    mov  eax, ATTR_NORMAL
    call SetTextColor
    mov  dh, objY[esi]
    mov  dl, objX[esi]
    call GotoO
    mov  edx, OFFSET objErase
    call WriteString
    mov  al, objY[esi]              ; put back any star that was under it
    mov  rsRow, al
    mov  al, objX[esi]
    mov  rsCol, al
    call RepairStars
    ret
EraseObject ENDP

DrawAllObjects PROC
    mov  esi, 0
DrawAllLoop:
    movzx eax, objCount
    cmp  esi, eax
    jae  DrawAllDone
    call DrawObject
    inc  esi
    jmp  DrawAllLoop
DrawAllDone:
    ret
DrawAllObjects ENDP

; SpawnObject - new random object at the top (ESI = index)
SpawnObject PROC
    movzx eax, scrW                 ; column 1 .. W-4
    sub  eax, 4
    call RandomRange
    inc  eax
    mov  objX[esi], al
    mov  objY[esi], 2               ; first row of the arena

    mov  eax, 100                   ; 0..99 decides the type
    call RandomRange
    movzx ebx, regLimit
    cmp  eax, ebx
    jb   SpawnRegister
    movzx ebx, obsLimit
    cmp  eax, ebx
    jb   SpawnObstacle
    cmp  eax, 94
    jb   SpawnStar
    mov  objType[esi], 7            ; extra life
    ret
SpawnRegister:
    mov  eax, 4                     ; EAX, EBX, ECX or EDX
    call RandomRange
    mov  objType[esi], al
    ret
SpawnObstacle:
    mov  eax, 2                     ; ERR or ???
    call RandomRange
    add  al, 4
    mov  objType[esi], al
    ret
SpawnStar:
    mov  objType[esi], 6
    ret
SpawnObject ENDP

; =====================================================
;  Levels
; =====================================================
; ApplyLevel - sets speed, object count and obstacle chance for 'level'
ApplyLevel PROC
    cmp  level, 2
    je   ApplyTwo
    cmp  level, 3
    je   ApplyThree
    mov  fallDelay, 6               ; Level 1 - STARTER
    mov  objCount, 2
    mov  regLimit, 70
    mov  obsLimit, 88
    mov  levelBase, 0
    mov  levelSpan, 100
    ret
ApplyTwo:
    mov  fallDelay, 4               ; Level 2 - FASTER
    mov  objCount, 3
    mov  regLimit, 58
    mov  obsLimit, 84
    mov  levelBase, 100
    mov  levelSpan, 150
    ret
ApplyThree:
    mov  fallDelay, 3               ; Level 3 - SURVIVAL
    mov  objCount, 4
    mov  regLimit, 45
    mov  obsLimit, 82
    mov  levelBase, 250
    mov  levelSpan, 1
    ret
ApplyLevel ENDP

; UpdateLevel - level 2 at 100 points, level 3 at 250 (never goes back down)
UpdateLevel PROC
    mov  eax, score
    mov  bl, 1
    cmp  eax, 100
    jb   LevelDecided
    mov  bl, 2
    cmp  eax, 250
    jb   LevelDecided
    mov  bl, 3
LevelDecided:
    cmp  bl, level
    jbe  LevelSame
    mov  level, bl
    mov  levelPopup, 1              ; main loop shows the banner
    call ApplyLevel
LevelSame:
    ret
UpdateLevel ENDP

; ShowLevelBanner - pop-up "LEVEL n" in the middle of the arena, then resume
ShowLevelBanner PROC
    movzx eax, scrW
    sub  eax, BANNER_W
    shr  eax, 1
    mov  bannerX, al
    movzx eax, scrH
    sub  eax, BANNER_H
    shr  eax, 1
    mov  bannerY, al

    ; border block, then the inside
    mov  eax, ATTR_BOX_BORDER
    mov  dh, bannerY
    mov  dl, bannerX
    mov  ecx, BANNER_W
    mov  ebx, BANNER_H
    call FillRect
    mov  eax, ATTR_BOX_FILL
    mov  dh, bannerY
    inc  dh
    mov  dl, bannerX
    inc  dl
    mov  ecx, BANNER_W - 2
    mov  ebx, BANNER_H - 2
    call FillRect

    ; "L E V E L   n"
    mov  al, level
    add  al, '0'
    mov  levelText + 12, al
    mov  eax, ATTR_BOX_FILL
    mov  dh, bannerY
    add  dh, 2
    mov  ebx, OFFSET levelText
    call PrintCenter

    ; level name (STARTER / FASTER / SURVIVAL)
    movzx eax, level
    dec  eax
    shl  eax, 2
    mov  ebx, lvlNames[eax]
    mov  eax, ATTR_BOX_TEXT
    mov  dh, bannerY
    add  dh, 3
    call PrintCenter

    ; tip line
    movzx eax, level
    dec  eax
    shl  eax, 2
    mov  ebx, lvlTips[eax]
    mov  eax, ATTR_BOX_TEXT
    mov  dh, bannerY
    add  dh, 4
    call PrintCenter

    cmp  level, 1
    je   BannerNoBell
    call Bell
BannerNoBell:
    call ParkCursor
    mov  eax, 1600                  ; the pop-up stays for 1.6 seconds
    call Delay
    call DrainKeys

    ; erase the pop-up and put everything back
    mov  eax, ATTR_NORMAL
    mov  dh, bannerY
    mov  dl, bannerX
    mov  ecx, BANNER_W
    mov  ebx, BANNER_H
    call FillRect
    call DrawStars
    call DrawBasket
    call DrawAllObjects
    mov  fallTick, 0
    ret
ShowLevelBanner ENDP

; =====================================================
;  CheckCatch - object ESI reached the basket row
;  Object covers columns objX..objX+2, basket covers basketX..basketX+6
; =====================================================
CheckCatch PROC
    movzx eax, objX[esi]
    movzx ebx, basketX
    add  eax, 2                     ; object's right column
    cmp  eax, ebx
    jb   CatchMissed                ; entirely left of the basket
    sub  eax, 2                     ; object's left column
    add  ebx, 6                     ; basket's right column
    cmp  eax, ebx
    ja   CatchMissed                ; entirely right of the basket

    ; ----- caught: what was it? -----
    movzx eax, objType[esi]
    cmp  eax, 4
    jb   CatchRegister              ; 0..3
    je   CatchError                 ; 4  ERR
    cmp  eax, 5
    je   CatchInvalid               ; 5  ???
    cmp  eax, 6
    je   CatchStar                  ; 6  star
    cmp  lives, 5                   ; 7  extra life (max 5)
    jae  CatchLifeFull
    inc  lives
CatchLifeFull:
    mov  flashAttr, ATTR_FLASH_LIFE
    jmp  CatchFlash

CatchRegister:
    add  score, 10
    jmp  CatchUpdate

CatchStar:
    add  score, 30
    mov  flashAttr, ATTR_FLASH_STAR
    jmp  CatchFlash

CatchError:
    dec  lives
    mov  flashAttr, ATTR_FLASH_BAD
    call Bell
    jmp  CatchFlash

CatchInvalid:
    cmp  score, 20
    jb   CatchInvalidZero
    sub  score, 20
    jmp  CatchInvalidDone
CatchInvalidZero:
    mov  score, 0
CatchInvalidDone:
    mov  flashAttr, ATTR_FLASH_BAD

CatchFlash:
    mov  flashTimer, 6
    call DrawBasket
CatchUpdate:
    call UpdateLevel
    call DrawHUD
    call CheckMilestones
CatchMissed:
    ret
CheckCatch ENDP

; =====================================================
;  Title screen
; =====================================================
ShowTitle PROC
    mov  eax, ATTR_NORMAL
    call SetTextColor
    call Clrscr
    call DrawBackdropStars

    ; ----- title band -----
    mov  eax, ATTR_TITLEBAR
    mov  dh, 3
    mov  dl, 0
    movzx ecx, scrW
    mov  ebx, 3
    call FillRect
    mov  eax, ATTR_TITLEBAR
    mov  dh, 4
    mov  ebx, OFFSET tTitle
    call PrintCenter
    mov  eax, lightCyan + (black * 16)
    mov  dh, 7
    mov  ebx, OFFSET tSub
    call PrintCenter

    ; ----- legend panel -----
    movzx eax, scrW
    sub  eax, 58
    shr  eax, 1
    mov  lgX, al
    mov  eax, ATTR_NORMAL
    mov  dh, 9
    mov  dl, lgX
    mov  ecx, 58
    mov  ebx, 8
    call FillRect

    ; row 10: the four registers
    mov  dh, 10
    mov  dl, lgX
    add  dl, 2
    mov  ebx, 0
    call PrintChip
    mov  dh, 10
    mov  dl, lgX
    add  dl, 6
    mov  ebx, 1
    call PrintChip
    mov  dh, 10
    mov  dl, lgX
    add  dl, 10
    mov  ebx, 2
    call PrintChip
    mov  dh, 10
    mov  dl, lgX
    add  dl, 14
    mov  ebx, 3
    call PrintChip
    mov  eax, lightGreen + (black * 16)
    mov  dh, 10
    mov  dl, lgX
    add  dl, 20
    mov  ebx, OFFSET tLine1
    call PrintAt

    ; row 12: ERR
    mov  dh, 12
    mov  dl, lgX
    add  dl, 2
    mov  ebx, 4
    call PrintChip
    mov  eax, lightRed + (black * 16)
    mov  dh, 12
    mov  dl, lgX
    add  dl, 20
    mov  ebx, OFFSET tLine2
    call PrintAt

    ; row 13: ???
    mov  dh, 13
    mov  dl, lgX
    add  dl, 2
    mov  ebx, 5
    call PrintChip
    mov  eax, lightRed + (black * 16)
    mov  dh, 13
    mov  dl, lgX
    add  dl, 20
    mov  ebx, OFFSET tLine3
    call PrintAt

    ; row 14: star
    mov  dh, 14
    mov  dl, lgX
    add  dl, 2
    mov  ebx, 6
    call PrintChip
    mov  eax, yellow + (black * 16)
    mov  dh, 14
    mov  dl, lgX
    add  dl, 20
    mov  ebx, OFFSET tLine4
    call PrintAt

    ; row 15: extra life
    mov  dh, 15
    mov  dl, lgX
    add  dl, 2
    mov  ebx, 7
    call PrintChip
    mov  eax, lightGreen + (black * 16)
    mov  dh, 15
    mov  dl, lgX
    add  dl, 20
    mov  ebx, OFFSET tLine5
    call PrintAt

    ; controls and start prompt
    mov  eax, white + (black * 16)
    mov  dh, 18
    mov  ebx, OFFSET tCtrl
    call PrintCenter
    mov  eax, yellow + (black * 16)
    mov  dh, 20
    mov  ebx, OFFSET tStart
    call PrintCenter

    call ParkCursor
    call ReadChar                   ; wait for any key
    ret
ShowTitle ENDP

; =====================================================
;  Game over screen
;  Out: AL = 1 to play again, 0 to quit
; =====================================================
ShowGameOver PROC
    mov  eax, ATTR_NORMAL
    call SetTextColor
    call Clrscr
    call DrawBackdropStars

    movzx eax, scrW
    sub  eax, 46
    shr  eax, 1
    mov  goX, al
    movzx eax, scrH
    sub  eax, 13
    shr  eax, 1
    mov  goY, al

    ; box
    mov  eax, ATTR_BOX_BORDER
    mov  dh, goY
    mov  dl, goX
    mov  ecx, 46
    mov  ebx, 13
    call FillRect
    mov  eax, ATTR_BOX_FILL
    mov  dh, goY
    inc  dh
    mov  dl, goX
    inc  dl
    mov  ecx, 44
    mov  ebx, 11
    call FillRect

    ; title
    mov  eax, lightRed + (blue * 16)
    mov  dh, goY
    add  dh, 2
    mov  ebx, OFFSET gTitle
    call PrintCenter

    ; rank
    mov  ebx, OFFSET rank1
    cmp  score, 100
    jb   RankChosen
    mov  ebx, OFFSET rank2
    cmp  score, 250
    jb   RankChosen
    mov  ebx, OFFSET rank3
    cmp  score, 400
    jb   RankChosen
    mov  ebx, OFFSET rank4
RankChosen:
    mov  eax, ATTR_BOX_FILL
    mov  dh, goY
    add  dh, 4
    call PrintCenter

    ; final score
    mov  eax, ATTR_BOX_TEXT
    mov  dh, goY
    add  dh, 6
    mov  dl, goX
    add  dl, 10
    mov  ebx, OFFSET gScore
    call PrintAt
    mov  eax, ATTR_BOX_FILL
    call SetTextColor
    mov  eax, score
    call WriteDec

    ; level reached
    mov  eax, ATTR_BOX_TEXT
    mov  dh, goY
    add  dh, 7
    mov  dl, goX
    add  dl, 10
    mov  ebx, OFFSET gLevel
    call PrintAt
    mov  eax, ATTR_BOX_FILL
    call SetTextColor
    movzx eax, level
    call WriteDec

    ; prompt
    mov  eax, ATTR_BOX_TEXT
    mov  dh, goY
    add  dh, 10
    mov  ebx, OFFSET gAgain
    call PrintCenter
    call ParkCursor

    call DrainKeys                  ; ignore keys pressed during the last moments
    mov  eax, 800
    call Delay
    call DrainKeys

WaitKeyLoop:
    call ReadChar
    cmp  al, 'r'
    je   PlayAgain
    cmp  al, 'R'
    je   PlayAgain
    cmp  al, KEY_ESC
    je   QuitGame
    jmp  WaitKeyLoop
PlayAgain:
    mov  al, 1
    ret
QuitGame:
    mov  al, 0
    ret
ShowGameOver ENDP

; =====================================================
;  InitGame - resets everything and draws the first screen
; =====================================================
InitGame PROC
    mov  score, 0
    mov  lives, 3
    mov  level, 1
    mov  fallTick, 0
    mov  msgTimer, 0
    mov  m1, 0
    mov  m2, 0
    mov  m3, 0
    mov  flashTimer, 0
    mov  levelPopup, 1              ; show "LEVEL 1" before play starts
    call ApplyLevel

    movzx eax, scrW                 ; basket starts in the middle
    sub  eax, 7
    shr  eax, 1
    mov  basketX, al

    mov  eax, ATTR_NORMAL
    call SetTextColor
    call Clrscr
    call DrawChrome
    call DrawHUD
    call GenStars
    call DrawStars

    mov  esi, 0
InitSpawnLoop:
    call SpawnObject
    inc  esi
    cmp  esi, MAX_OBJ
    jb   InitSpawnLoop
    mov  objY, 2                    ; stagger the starting heights
    mov  objY + 1, 8
    mov  objY + 2, 5
    mov  objY + 3, 12

    call DrawBasket
    ret
InitGame ENDP

; =====================================================
;  MAIN
; =====================================================
main PROC
    mov  eax, ATTR_NORMAL
    call SetTextColor
    call Clrscr
    call Randomize
    call InitLayout
    call ShowTitle

NewGame:
    call InitGame

GameLoop:
    ; ---------- level pop-up ----------
    cmp  levelPopup, 0
    je   NoPopup
    mov  levelPopup, 0
    call ShowLevelBanner
NoPopup:

    ; ---------- keyboard (does not wait) ----------
    call ReadKey
    jz   NoKey
    cmp  dx, KEY_LEFT
    je   MoveLeft
    cmp  dx, KEY_RIGHT
    je   MoveRight
    cmp  dx, KEY_ESC
    je   ExitGame
    jmp  NoKey

MoveLeft:
    call EraseBasket
    cmp  basketX, MIN_BX + 2
    jae  LeftNormal
    mov  basketX, MIN_BX            ; near the wall: stop at the wall
    jmp  LeftDone
LeftNormal:
    sub  basketX, 2                 ; 2 columns per key press
LeftDone:
    call DrawBasket
    jmp  NoKey

MoveRight:
    call EraseBasket
    mov  al, maxBX
    sub  al, 2
    cmp  basketX, al
    jbe  RightNormal
    mov  al, maxBX                  ; near the wall: stop at the wall
    mov  basketX, al
    jmp  RightDone
RightNormal:
    add  basketX, 2
RightDone:
    call DrawBasket

NoKey:
    ; ---------- falling objects ----------
    inc  fallTick
    mov  al, fallDelay
    cmp  fallTick, al
    jb   SkipFall                   ; not time to fall yet
    mov  fallTick, 0

    mov  esi, 0
ObjLoop:
    call EraseObject
    inc  objY[esi]                  ; one row down
    mov  al, basketRow
    cmp  objY[esi], al
    jb   ShowIt                     ; still above the basket
    call CheckCatch                 ; reached the basket row: caught or missed?
    cmp  lives, 0
    je   GameOver
    call SpawnObject                ; new object at the top
ShowIt:
    call DrawObject
    inc  esi
    movzx eax, objCount
    cmp  esi, eax
    jb   ObjLoop

SkipFall:
    ; ---------- basket flash after a catch ----------
    cmp  flashTimer, 0
    je   NoFlash
    dec  flashTimer
    jne  NoFlash
    call DrawBasket                 ; back to the normal colour
NoFlash:

    ; ---------- hide the encouragement message after a while ----------
    cmp  msgTimer, 0
    je   NoMsg
    dec  msgTimer
    jne  NoMsg
    call ClearMessage
NoMsg:
    call ParkCursor
    mov  eax, 30                    ; wait 30 ms per loop
    call Delay
    jmp  GameLoop

GameOver:
    call ShowGameOver               ; AL = 1 -> play again
    cmp  al, 1
    je   NewGame

ExitGame:
    call ShowCursor
    mov  eax, ATTR_NORMAL
    call SetTextColor
    call Clrscr
    exit
main ENDP
END main