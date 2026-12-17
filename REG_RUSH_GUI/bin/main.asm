INCLUDE c:\Users\kccq\.vscode\extensions\istareatscreens.masm-runner-1.0.0\native\irvine\Irvine32.inc
INCLUDELIB kernel32.lib
INCLUDELIB user32.lib
INCLUDELIB gdi32.lib

; ---------------------------------------------------------------
;  REGISTER RUSH - CATCH OR CRASH   
;   duo.bmp  (Messi + Ronaldo sprite sheet, 4 frames of 160x190)
;  
; ---------------------------------------------------------------

W_CS_HREDRAW          EQU 0002h
W_CS_VREDRAW          EQU 0001h
W_WS_OVERLAPPEDWINDOW EQU 00CF0000h
W_WS_CLIPCHILDREN     EQU 02000000h
W_WS_CHILD            EQU 40000000h
W_WS_VISIBLE          EQU 10000000h
W_BS_PUSHBUTTON       EQU 00000000h
W_CW_USEDEFAULT       EQU 80000000h
W_SW_SHOWNORMAL       EQU 1

W_WM_DESTROY          EQU 0002h
W_WM_PAINT            EQU 000Fh
W_WM_ERASEBKGND       EQU 0014h
W_WM_COMMAND          EQU 0111h
W_WM_KEYDOWN          EQU 0100h
W_WM_TIMER            EQU 0113h

W_IDC_ARROW           EQU 32512
W_VK_LEFT             EQU 25h
W_VK_RIGHT            EQU 27h
W_TRANSPARENT         EQU 1
W_DC_BRUSH            EQU 18
W_DC_PEN              EQU 19

G_TA_CENTER           EQU 6
G_SRCCOPY             EQU 00CC0020h
G_LR_LOADFROMFILE     EQU 10h
G_FW_BOLD             EQU 700

STY_MAIN              EQU W_WS_OVERLAPPEDWINDOW OR W_WS_CLIPCHILDREN
STY_BUTTON            EQU W_WS_CHILD OR W_WS_VISIBLE OR W_BS_PUSHBUTTON

GID_START             EQU 1001
GID_TIMER             EQU 2001

; ---- screen / layout ----
SCR_W                 EQU 1000
SCR_H                 EQU 700
GROUND_Y              EQU 450
GRASS_BAND            EQU GROUND_Y + 14
GRASS_BLADE_TOP       EQU GROUND_Y + 3
GRASS_BLADE_BOT       EQU GROUND_Y + 16

; ---- falling items ----
ITEM_COUNT            EQU 7
ITEM_W                EQU 100
ITEM_H                EQU 50
BASE_SPEED            EQU 4
ITEM_GAP              EQU 130

; ---- basket ----
BASKET_W              EQU 200
BASKET_Y              EQU 520
BASKET_MIN            EQU 20
BASKET_MAX            EQU 480
CATCH_Y               EQU BASKET_Y - ITEM_H
MISS_Y                EQU 600

; ---- comment bubble / duo sprite ----
MSG_TICKS             EQU 60
CELL_W                EQU 160
CELL_H                EQU 190
DUO_X                 EQU 765
DUO_Y                 EQU 262

; ---- colours (COLORREF = 00BBGGRR) ----
G_WHITE               EQU 00FFFFFFh
G_HUDFILL             EQU 004D2410h
G_HUDEDGE             EQU 00FFA34Ah
G_YELLOW              EQU 004DE1FFh
G_REDTXT              EQU 006B6BFFh

GetModuleHandleA       PROTO :DWORD
RegisterClassExA       PROTO :DWORD
LoadCursorA            PROTO :DWORD, :DWORD
CreateWindowExA        PROTO :DWORD, :DWORD, :DWORD, :DWORD, :DWORD, :DWORD, :DWORD, :DWORD, :DWORD, :DWORD, :DWORD, :DWORD
ShowWindow             PROTO :DWORD, :DWORD
UpdateWindow           PROTO :DWORD
GetMessageA            PROTO :DWORD, :DWORD, :DWORD, :DWORD
TranslateMessage       PROTO :DWORD
DispatchMessageA       PROTO :DWORD
DefWindowProcA         PROTO :DWORD, :DWORD, :DWORD, :DWORD
PostQuitMessage        PROTO :DWORD
SetFocus               PROTO :DWORD
SetWindowTextA         PROTO :DWORD, :DWORD
SetTimer               PROTO :DWORD, :DWORD, :DWORD, :DWORD
KillTimer              PROTO :DWORD, :DWORD
InvalidateRect         PROTO :DWORD, :DWORD, :DWORD
BeginPaint             PROTO :DWORD, :DWORD
EndPaint               PROTO :DWORD, :DWORD
GetStockObject         PROTO :DWORD
SelectObject           PROTO :DWORD, :DWORD
SetDCBrushColor        PROTO :DWORD, :DWORD
SetDCPenColor          PROTO :DWORD, :DWORD
SetBkMode              PROTO :DWORD, :DWORD
TextOutA               PROTO :DWORD, :DWORD, :DWORD, :DWORD, :DWORD
Ellipse                PROTO :DWORD, :DWORD, :DWORD, :DWORD, :DWORD
Rectangle              PROTO :DWORD, :DWORD, :DWORD, :DWORD, :DWORD
RoundRect              PROTO :DWORD, :DWORD, :DWORD, :DWORD, :DWORD, :DWORD, :DWORD
MoveToEx               PROTO :DWORD, :DWORD, :DWORD, :DWORD
LineTo                 PROTO :DWORD, :DWORD, :DWORD

; new GDI calls used for the off-screen canvas, fonts, polygon and sprite
CreateCompatibleDC     PROTO :DWORD
CreateCompatibleBitmap PROTO :DWORD, :DWORD, :DWORD
DeleteDC               PROTO :DWORD
DeleteObject           PROTO :DWORD
BitBlt                 PROTO :DWORD, :DWORD, :DWORD, :DWORD, :DWORD, :DWORD, :DWORD, :DWORD, :DWORD
LoadLibraryA           PROTO :DWORD
GetProcAddress         PROTO :DWORD, :DWORD
SetTextAlign           PROTO :DWORD, :DWORD
CreateFontA            PROTO :DWORD, :DWORD, :DWORD, :DWORD, :DWORD, :DWORD, :DWORD, :DWORD, :DWORD, :DWORD, :DWORD, :DWORD, :DWORD, :DWORD
Polygon                PROTO :DWORD, :DWORD, :DWORD

; your game procedures
UpdateAllItems PROTO
UpdateItem     PROTO :DWORD
ApplyItem      PROTO :DWORD
LoseLife       PROTO
ResetItem      PROTO :DWORD
RandomizeItem  PROTO :DWORD
UpdateHUD      PROTO
UpdateLevel    PROTO
Write3Digits   PROTO :DWORD, :DWORD
ShowMsg        PROTO :DWORD

; drawing procedures
DrawScene      PROTO :DWORD
DrawBackground PROTO :DWORD
DrawItems      PROTO :DWORD
DrawBasket     PROTO :DWORD
DrawEffect     PROTO :DWORD
DrawPanel      PROTO :DWORD
DrawDuo        PROTO :DWORD
DrawHUD        PROTO :DWORD
DrawOverlay    PROTO :DWORD
FillBox        PROTO :DWORD, :DWORD, :DWORD, :DWORD, :DWORD, :DWORD, :DWORD
FillRound      PROTO :DWORD, :DWORD, :DWORD, :DWORD, :DWORD, :DWORD, :DWORD
PutText        PROTO :DWORD, :DWORD, :DWORD, :DWORD, :DWORD, :DWORD

WNDCLASS_EX STRUCT
    wcSize      DWORD ?
    wcStyle     DWORD ?
    wcProc      DWORD ?
    wcClsExtra  DWORD ?
    wcWndExtra  DWORD ?
    wcInst      DWORD ?
    wcIcon      DWORD ?
    wcCursor    DWORD ?
    wcBrush     DWORD ?
    wcMenu      DWORD ?
    wcClass     DWORD ?
    wcIconSm    DWORD ?
WNDCLASS_EX ENDS

MSG_STRUCT STRUCT
    msgHwnd     DWORD ?
    msgMessage  DWORD ?
    msgWParam   DWORD ?
    msgLParam   DWORD ?
    msgTime     DWORD ?
    msgPtX      DWORD ?
    msgPtY      DWORD ?
MSG_STRUCT ENDS

.data

ClassName       BYTE "RegisterRushWindow",0
WindowTitle     BYTE "Register Rush - Catch or Crash",0
ButtonClass     BYTE "BUTTON",0
FontFace        BYTE "Arial",0
DuoFile         BYTE "d:\ASSEMBLY PROJECTS\REG_RUSH_GUI\duo.bmp",0
Gdi32Name       BYTE "gdi32.dll",0
User32Name      BYTE "user32.dll",0
Msimg32Name     BYTE "msimg32.dll",0
LoadImageName   BYTE "LoadImageA",0
TransBltName    BYTE "TransparentBlt",0
SetTextColorName BYTE "SetTextColor",0

GameTitle       BYTE "REGISTER RUSH",0
GameSubtitle    BYTE "CATCH OR CRASH - CATCH REGISTERS!",0
PressStartText  BYTE "CLICK  START GAME  TO PLAY",0
HintText        BYTE "ARROW KEYS or A / D = MOVE BASKET",0

ScoreText       BYTE "SCORE: 000",0
LivesText       BYTE "LIVES: 3",0
LevelText       BYTE "LEVEL: 1",0
HighScoreText   BYTE "HIGH SCORE: 000",0
TargetText      BYTE "NEXT LEVEL TARGET: 100",0
Target2Text     BYTE "NEXT LEVEL TARGET: 250",0
Target3Text     BYTE "LEVEL 3 - SURVIVAL SPEED!",0
BonusBoxText    BYTE "BONUS: +000",0

; text printed on the falling blocks
EAXText         BYTE "EAX",0
EBXText         BYTE "EBX",0
ECXText         BYTE "ECX",0
EDXText         BYTE "EDX",0
ERRText         BYTE "MOV ERROR",0
StarText        BYTE "BONUS +30",0
LifeText        BYTE "+1 LIFE",0
BasketText      BYTE "MEMORY",0

; side panel
DuoTitle        BYTE "THE GOAT SQUAD",0
StatusReady     BYTE "READY?",0
StatusOn        BYTE "GAME ON!",0
StatusOver      BYTE "GAME OVER",0

; speech-bubble comments (only ONE is shown at a time)
EncourageText   BYTE "COME ON!! CATCH THEM!",0
NiceText        BYTE "NICE START!",0
GoodText        BYTE "GOOD! KEEP GOING!",0
ExcellentText   BYTE "EXCELLENT! GOAT MODE!",0
OutstandingText BYTE "OUTSTANDING! SUIIIII!",0
BonusFeedback   BYTE "WHAT A BONUS! +30!",0
LifeFeedback    BYTE "EXTRA LIFE! LET'S GO!",0
ErrorFeedback   BYTE "OH NO! WATCH THE ERROR!",0
GameOverMsg     BYTE "GAME OVER! TRY AGAIN!",0

; floating effect texts
PlusTenText     BYTE "+10",0
PlusThirtyText  BYTE "+30",0
PlusLifeText    BYTE "+1 LIFE",0
CrashText       BYTE "CRASH!",0

FinalScoreText  BYTE "FINAL SCORE: 000",0
FinalLevelText  BYTE "LEVEL REACHED: 1",0
OverTitle       BYTE "GAME OVER",0
PlayAgainText   BYTE "CLICK THE BUTTON TO PLAY AGAIN",0
StartText       BYTE "START GAME",0
StartedText     BYTE "GAME RUNNING!",0
GameOverText    BYTE "GAME OVER - RESTART",0
DuoMissingText  BYTE "duo.bmp NOT FOUND",0

hInst           DWORD ?
hwndGame        DWORD ?
hwndStart       DWORD ?
hSprite         DWORD 0
pSetTextColor   DWORD 0
pLoadImage      DWORD 0
pTransBlt       DWORD 0
hFontHuge       DWORD ?
hFontBig        DWORD ?
hFontMid        DWORD ?
hFontSmall      DWORD ?

paintStruct     BYTE 64 DUP(?)
polyPts         DWORD 16 DUP(0)

basketX         DWORD 250
gameStarted     DWORD 0
gameOver        DWORD 0
score           DWORD 0
lives           DWORD 3
highScore       DWORD 0
level           DWORD 1
catchCount      DWORD 0
bonusPts        DWORD 0
milestone       DWORD 0

grassShift      DWORD 0
animTick        DWORD 0
cheerTicks      DWORD 0
effectTicks     DWORD 0
effectX         DWORD 470
effectY         DWORD 490
effectKind      DWORD 1

msgPtr          DWORD OFFSET EncourageText
msgTicks        DWORD 0
targetPtr       DWORD OFFSET TargetText

; items: type 1=EAX 2=EBX 3=ECX 4=EDX 5=ERROR 6=BONUS 7=EXTRA LIFE
itemX           DWORD 80, 200, 340, 500, 120, 420, 260
itemY           DWORD -60, -210, -360, -510, -660, -810, -960
itemType        DWORD 1, 2, 3, 4, 1, 2, 3

itemColor       DWORD 0040CC2Eh, 00E06F3Bh, 00D0599Bh, 0028BE78h, 002B2BE0h, 0000C8FFh, 008A4CE7h
typeText        DWORD 00FFFFFFh, 00FFFFFFh, 00FFFFFFh, 00FFFFFFh, 00FFFFFFh, 00002D5Ah, 00FFFFFFh
typeLabel       DWORD OFFSET EAXText, OFFSET EBXText, OFFSET ECXText, OFFSET EDXText, OFFSET ERRText, OFFSET StarText, OFFSET LifeText

effTextTbl      DWORD OFFSET PlusTenText, OFFSET PlusThirtyText, OFFSET PlusLifeText, OFFSET CrashText
effColorTbl     DWORD 004DE1FFh, 0000C8FFh, 00B469FFh, 003B3BFFh

bobTable        SDWORD 0, -5, 0, 5
bldTop          DWORD 360, 335, 375, 345, 385, 330, 370, 345, 380, 335, 370, 350, 385, 340, 375

wc              WNDCLASS_EX <>
msg             MSG_STRUCT <>

.code

main PROC
    call Randomize

    INVOKE GetModuleHandleA, 0
    mov hInst, eax

    ; Irvine32 has its own SetTextColor (console), so get the GDI one by name
    INVOKE GetModuleHandleA, ADDR Gdi32Name
    INVOKE GetProcAddress, eax, ADDR SetTextColorName
    mov pSetTextColor, eax

    INVOKE GetModuleHandleA, ADDR User32Name
    INVOKE GetProcAddress, eax, ADDR LoadImageName
    mov pLoadImage, eax

    INVOKE LoadLibraryA, ADDR Msimg32Name
    INVOKE GetProcAddress, eax, ADDR TransBltName
    mov pTransBlt, eax

    mov wc.wcSize, SIZEOF WNDCLASS_EX
    mov wc.wcStyle, W_CS_HREDRAW OR W_CS_VREDRAW
    mov wc.wcProc, OFFSET WndProc
    mov wc.wcClsExtra, 0
    mov wc.wcWndExtra, 0
    mov eax, hInst
    mov wc.wcInst, eax
    mov wc.wcIcon, 0
    INVOKE LoadCursorA, 0, W_IDC_ARROW
    mov wc.wcCursor, eax
    mov wc.wcBrush, 6
    mov wc.wcMenu, 0
    mov wc.wcClass, OFFSET ClassName
    mov wc.wcIconSm, 0
    INVOKE RegisterClassExA, ADDR wc

    INVOKE CreateWindowExA, 0, ADDR ClassName, ADDR WindowTitle, STY_MAIN, W_CW_USEDEFAULT, W_CW_USEDEFAULT, 1000, 700, 0, 0, hInst, 0
    mov hwndGame, eax

    ; the ONLY child control now is the START button - everything else is drawn in DrawScene
    INVOKE CreateWindowExA, 0, ADDR ButtonClass, ADDR StartText, STY_BUTTON, 20, 600, 180, 45, hwndGame, GID_START, hInst, 0
    mov hwndStart, eax

    ; fonts (height, width, esc, orient, weight, italic, underline, strike, charset, outPrec, clipPrec, quality, pitch, face)
    INVOKE CreateFontA, -34, 0, 0, 0, G_FW_BOLD, 0, 0, 0, 1, 0, 0, 4, 0, ADDR FontFace
    mov hFontHuge, eax
    INVOKE CreateFontA, -24, 0, 0, 0, G_FW_BOLD, 0, 0, 0, 1, 0, 0, 4, 0, ADDR FontFace
    mov hFontBig, eax
    INVOKE CreateFontA, -19, 0, 0, 0, G_FW_BOLD, 0, 0, 0, 1, 0, 0, 4, 0, ADDR FontFace
    mov hFontMid, eax
    INVOKE CreateFontA, -15, 0, 0, 0, G_FW_BOLD, 0, 0, 0, 1, 0, 0, 4, 0, ADDR FontFace
    mov hFontSmall, eax

    ; Messi + Ronaldo sprite sheet (BMP, loaded from file)
    push G_LR_LOADFROMFILE
    push 0
    push 0
    push 0
    push OFFSET DuoFile
    push 0
    call pLoadImage
    mov hSprite, eax
    cmp pTransBlt, 0
    jne MainTransOK
    mov hSprite, 0                  ; no TransparentBlt available -> show the missing-picture note
MainTransOK:

    INVOKE ShowWindow, hwndGame, W_SW_SHOWNORMAL
    INVOKE UpdateWindow, hwndGame
    INVOKE SetFocus, hwndGame

    ; timer runs all the time so the duo keeps animating even before the game starts
    INVOKE SetTimer, hwndGame, GID_TIMER, 50, 0

MessageLoop:
    INVOKE GetMessageA, ADDR msg, 0, 0, 0
    cmp eax, 0
    je ExitProgram
    cmp eax, -1
    je ExitProgram
    INVOKE TranslateMessage, ADDR msg
    INVOKE DispatchMessageA, ADDR msg
    jmp MessageLoop

ExitProgram:
    exit
main ENDP

WndProc PROC USES esi hWndParam:DWORD, uMsg:DWORD, wParam:DWORD, lParam:DWORD
    cmp uMsg, W_WM_PAINT
    je PaintWindow
    cmp uMsg, W_WM_ERASEBKGND
    je EraseBackground
    cmp uMsg, W_WM_COMMAND
    je HandleCommand
    cmp uMsg, W_WM_KEYDOWN
    je HandleKey
    cmp uMsg, W_WM_TIMER
    je HandleTimer
    cmp uMsg, W_WM_DESTROY
    je WindowClosing

DefaultMessage:
    INVOKE DefWindowProcA, hWndParam, uMsg, wParam, lParam
    ret

PaintWindow:
    INVOKE DrawScene, hWndParam
    xor eax, eax
    ret

EraseBackground:
    mov eax, 1
    ret

HandleCommand:
    mov eax, wParam
    and eax, 0FFFFh
    cmp eax, GID_START
    jne DefaultMessage

    mov gameStarted, 1
    mov gameOver, 0
    mov score, 0
    mov lives, 3
    mov level, 1
    mov catchCount, 0
    mov bonusPts, 0
    mov milestone, 0
    mov effectTicks, 0
    mov cheerTicks, 0
    mov basketX, 250

    ; give every item a start height (150 px apart) and a random column / type
    xor esi, esi
StartInitItems:
    mov eax, esi
    imul eax, 150
    add eax, 60
    neg eax
    mov itemY[esi*4], eax
    INVOKE RandomizeItem, esi
    inc esi
    cmp esi, ITEM_COUNT
    jb StartInitItems

    INVOKE SetWindowTextA, hwndStart, ADDR StartedText

    INVOKE Write3Digits, bonusPts, OFFSET BonusBoxText + 8
    INVOKE Write3Digits, score, OFFSET FinalScoreText + 13
    mov FinalLevelText[15], '1'

    INVOKE UpdateHUD
    INVOKE UpdateLevel
    INVOKE ShowMsg, ADDR EncourageText

    INVOKE SetFocus, hWndParam
    INVOKE InvalidateRect, hWndParam, 0, 0

    xor eax, eax
    ret

HandleKey:
    cmp gameStarted, 1
    jne DefaultMessage
    cmp wParam, W_VK_LEFT
    je MoveBasketLeft
    cmp wParam, 'A'
    je MoveBasketLeft
    cmp wParam, W_VK_RIGHT
    je MoveBasketRight
    cmp wParam, 'D'
    je MoveBasketRight
    jmp DefaultMessage

MoveBasketLeft:
    mov eax, basketX
    sub eax, 30
    cmp eax, BASKET_MIN
    jge SaveBasket
    mov eax, BASKET_MIN
    jmp SaveBasket

MoveBasketRight:
    mov eax, basketX
    add eax, 30
    cmp eax, BASKET_MAX
    jle SaveBasket
    mov eax, BASKET_MAX

SaveBasket:
    mov basketX, eax
    INVOKE InvalidateRect, hWndParam, 0, 0
    xor eax, eax
    ret

HandleTimer:
    cmp wParam, GID_TIMER
    jne DefaultMessage

    inc animTick

    cmp msgTicks, 0
    jle TimerNoMsg
    dec msgTicks
TimerNoMsg:
    cmp cheerTicks, 0
    jle TimerNoCheer
    dec cheerTicks
TimerNoCheer:
    cmp effectTicks, 0
    jle TimerNoEffect
    dec effectTicks
TimerNoEffect:
    cmp gameStarted, 1
    jne TimerPaint

    add grassShift, 3
    cmp grassShift, 40
    jl TimerGrassOK
    mov grassShift, 0
TimerGrassOK:
    INVOKE UpdateAllItems

TimerPaint:
    INVOKE InvalidateRect, hWndParam, 0, 0
    xor eax, eax
    ret

WindowClosing:
    INVOKE KillTimer, hWndParam, GID_TIMER
    INVOKE PostQuitMessage, 0
    xor eax, eax
    ret
WndProc ENDP

; ===============================================================
;  DRAWING  (everything is painted on an off-screen canvas first,
;  then copied to the window in one go -> no flicker, no mixed text)
; ===============================================================

DrawScene PROC USES ebx esi edi hWndToPaint:DWORD
    LOCAL hdcWin:DWORD
    LOCAL hdcMem:DWORD
    LOCAL hbmMem:DWORD
    LOCAL hbmOld:DWORD
    LOCAL oldBrush:DWORD
    LOCAL oldPen:DWORD

    INVOKE BeginPaint, hWndToPaint, ADDR paintStruct
    mov hdcWin, eax

    INVOKE CreateCompatibleDC, hdcWin
    mov hdcMem, eax
    INVOKE CreateCompatibleBitmap, hdcWin, SCR_W, SCR_H
    mov hbmMem, eax
    INVOKE SelectObject, hdcMem, hbmMem
    mov hbmOld, eax

    INVOKE GetStockObject, W_DC_BRUSH
    INVOKE SelectObject, hdcMem, eax
    mov oldBrush, eax
    INVOKE GetStockObject, W_DC_PEN
    INVOKE SelectObject, hdcMem, eax
    mov oldPen, eax

    INVOKE SetBkMode, hdcMem, W_TRANSPARENT
    INVOKE SetTextAlign, hdcMem, G_TA_CENTER

    INVOKE DrawBackground, hdcMem
    INVOKE DrawItems, hdcMem
    INVOKE DrawBasket, hdcMem
    INVOKE DrawEffect, hdcMem
    INVOKE DrawPanel, hdcMem
    INVOKE DrawHUD, hdcMem
    INVOKE DrawOverlay, hdcMem

    INVOKE BitBlt, hdcWin, 0, 0, SCR_W, SCR_H, hdcMem, 0, 0, G_SRCCOPY

    INVOKE SelectObject, hdcMem, oldPen
    INVOKE SelectObject, hdcMem, oldBrush
    INVOKE SelectObject, hdcMem, hbmOld
    INVOKE DeleteObject, hbmMem
    INVOKE DeleteDC, hdcMem
    INVOKE EndPaint, hWndToPaint, ADDR paintStruct
    ret
DrawScene ENDP

; ---- small helpers ----------------------------------------------------
FillBox PROC hdc:DWORD, bx1:DWORD, by1:DWORD, bx2:DWORD, by2:DWORD, cFill:DWORD, cPen:DWORD
    INVOKE SetDCBrushColor, hdc, cFill
    INVOKE SetDCPenColor, hdc, cPen
    INVOKE Rectangle, hdc, bx1, by1, bx2, by2
    ret
FillBox ENDP

FillRound PROC hdc:DWORD, rx1:DWORD, ry1:DWORD, rx2:DWORD, ry2:DWORD, cFill:DWORD, cPen:DWORD
    INVOKE SetDCBrushColor, hdc, cFill
    INVOKE SetDCPenColor, hdc, cPen
    INVOKE RoundRect, hdc, rx1, ry1, rx2, ry2, 16, 16
    ret
FillRound ENDP

; text is centred horizontally on tx (TA_CENTER is set in DrawScene)
PutText PROC hdc:DWORD, hFnt:DWORD, tx:DWORD, ty:DWORD, pText:DWORD, tColor:DWORD
    INVOKE SelectObject, hdc, hFnt
    push tColor
    push hdc
    call pSetTextColor
    INVOKE Str_length, pText
    INVOKE TextOutA, hdc, tx, ty, pText, eax
    ret
PutText ENDP

; ---- sky, clouds, city, grass ----------------------------------------
DrawBackground PROC USES ebx esi edi hdc:DWORD
    INVOKE FillBox, hdc, 0, 0, SCR_W, SCR_H, 00F5B96Ah, 00F5B96Ah

    ; clouds
    INVOKE SetDCBrushColor, hdc, 00FFFFFFh
    INVOKE SetDCPenColor, hdc, 00FFFFFFh
    INVOKE Ellipse, hdc, 40, 125, 110, 165
    INVOKE Ellipse, hdc, 75, 105, 145, 165
    INVOKE Ellipse, hdc, 115, 125, 180, 165
    INVOKE Ellipse, hdc, 300, 170, 370, 210
    INVOKE Ellipse, hdc, 335, 150, 405, 210
    INVOKE Ellipse, hdc, 375, 170, 440, 210
    INVOKE Ellipse, hdc, 520, 115, 590, 155
    INVOKE Ellipse, hdc, 555, 95, 625, 155
    INVOKE Ellipse, hdc, 595, 115, 660, 155

    ; city skyline: 15 buildings with windows
    xor ebx, ebx
BgBuildLoop:
    mov edi, ebx
    imul edi, 65
    add edi, 20
    mov esi, bldTop[ebx*4]
    lea eax, [edi+55]
    INVOKE FillBox, hdc, edi, esi, eax, GROUND_Y, 00D6A67Fh, 00D6A67Fh
    add esi, 14
BgWinRow:
    cmp esi, GROUND_Y - 26
    jge BgWinDone
    lea eax, [edi+10]
    lea ecx, [edi+20]
    lea edx, [esi+12]
    INVOKE FillBox, hdc, eax, esi, ecx, edx, 00F2D6BCh, 00F2D6BCh
    lea eax, [edi+33]
    lea ecx, [edi+43]
    lea edx, [esi+12]
    INVOKE FillBox, hdc, eax, esi, ecx, edx, 00F2D6BCh, 00F2D6BCh
    add esi, 26
    jmp BgWinRow
BgWinDone:
    inc ebx
    cmp ebx, 15
    jb BgBuildLoop

    ; grass
    INVOKE FillBox, hdc, 0, GROUND_Y, SCR_W, SCR_H, 0000C93Ah, 0000C93Ah
    INVOKE FillBox, hdc, 0, GROUND_Y, SCR_W, GRASS_BAND, 0000E85Ah, 0000E85Ah

    INVOKE SetDCPenColor, hdc, 00007820h
    mov ebx, grassShift
    neg ebx
    add ebx, 10
    mov edi, 26
BgBladeLoop:
    INVOKE MoveToEx, hdc, ebx, GRASS_BLADE_BOT, 0
    INVOKE LineTo, hdc, ebx, GRASS_BLADE_TOP
    add ebx, 40
    dec edi
    jnz BgBladeLoop
    ret
DrawBackground ENDP

; ---- falling registers / error / bonus / life --------------------------
;  each block is ONE shape + ONE label painted together, so text of one
;  block can never be mixed with another block's text.
DrawItems PROC USES ebx esi edi hdc:DWORD
    xor esi, esi
DiLoop:
    mov edi, itemY[esi*4]
    cmp edi, -ITEM_H
    jle DiNext
    mov ebx, itemX[esi*4]

    mov eax, itemType[esi*4]
    cmp eax, 5
    je DiOctagon

    dec eax
    mov edx, itemColor[eax*4]
    lea eax, [ebx+ITEM_W]
    lea ecx, [edi+ITEM_H]
    INVOKE FillRound, hdc, ebx, edi, eax, ecx, edx, G_WHITE
    jmp DiLabel

DiOctagon:
    lea eax, [ebx+14]
    mov polyPts[0], eax
    mov polyPts[4], edi
    lea eax, [ebx+86]
    mov polyPts[8], eax
    mov polyPts[12], edi
    lea eax, [ebx+100]
    mov polyPts[16], eax
    lea eax, [edi+14]
    mov polyPts[20], eax
    lea eax, [ebx+100]
    mov polyPts[24], eax
    lea eax, [edi+36]
    mov polyPts[28], eax
    lea eax, [ebx+86]
    mov polyPts[32], eax
    lea eax, [edi+50]
    mov polyPts[36], eax
    lea eax, [ebx+14]
    mov polyPts[40], eax
    lea eax, [edi+50]
    mov polyPts[44], eax
    mov polyPts[48], ebx
    lea eax, [edi+36]
    mov polyPts[52], eax
    mov polyPts[56], ebx
    lea eax, [edi+14]
    mov polyPts[60], eax
    INVOKE SetDCBrushColor, hdc, 002B2BE0h
    INVOKE SetDCPenColor, hdc, G_WHITE
    INVOKE Polygon, hdc, ADDR polyPts, 8

DiLabel:
    mov eax, itemType[esi*4]
    cmp eax, 4
    ja DiSmallLabel
    dec eax
    lea ecx, [edi+11]
    lea edx, [ebx+ITEM_W/2]
    INVOKE PutText, hdc, hFontBig, edx, ecx, typeLabel[eax*4], typeText[eax*4]
    jmp DiNext
DiSmallLabel:
    dec eax
    lea ecx, [edi+16]
    lea edx, [ebx+ITEM_W/2]
    INVOKE PutText, hdc, hFontSmall, edx, ecx, typeLabel[eax*4], typeText[eax*4]

DiNext:
    inc esi
    cmp esi, ITEM_COUNT
    jb DiLoop
    ret
DrawItems ENDP

; ---- the MEMORY basket -------------------------------------------------
DrawBasket PROC USES ebx edi hdc:DWORD
    mov ebx, basketX

    ; woven body (trapezoid)
    lea eax, [ebx+10]
    mov polyPts[0], eax
    mov polyPts[4], BASKET_Y + 14
    lea eax, [ebx+190]
    mov polyPts[8], eax
    mov polyPts[12], BASKET_Y + 14
    lea eax, [ebx+170]
    mov polyPts[16], eax
    mov polyPts[20], BASKET_Y + 70
    lea eax, [ebx+30]
    mov polyPts[24], eax
    mov polyPts[28], BASKET_Y + 70
    INVOKE SetDCBrushColor, hdc, 002F90D9h
    INVOKE SetDCPenColor, hdc, 001B5A8Ah
    INVOKE Polygon, hdc, ADDR polyPts, 4

    ; weave lines
    INVOKE SetDCPenColor, hdc, 00206FA8h
    lea edi, [ebx+55]
    INVOKE MoveToEx, hdc, edi, BASKET_Y + 16, 0
    lea edi, [ebx+62]
    INVOKE LineTo, hdc, edi, BASKET_Y + 68
    lea edi, [ebx+90]
    INVOKE MoveToEx, hdc, edi, BASKET_Y + 16, 0
    lea edi, [ebx+93]
    INVOKE LineTo, hdc, edi, BASKET_Y + 68
    lea edi, [ebx+125]
    INVOKE MoveToEx, hdc, edi, BASKET_Y + 16, 0
    lea edi, [ebx+122]
    INVOKE LineTo, hdc, edi, BASKET_Y + 68
    lea edi, [ebx+160]
    INVOKE MoveToEx, hdc, edi, BASKET_Y + 16, 0
    lea edi, [ebx+150]
    INVOKE LineTo, hdc, edi, BASKET_Y + 68
    lea edi, [ebx+22]
    INVOKE MoveToEx, hdc, edi, BASKET_Y + 46, 0
    lea edi, [ebx+178]
    INVOKE LineTo, hdc, edi, BASKET_Y + 46

    ; rim
    INVOKE SetDCBrushColor, hdc, 004CA9EAh
    INVOKE SetDCPenColor, hdc, 001B5A8Ah
    lea eax, [ebx+BASKET_W]
    INVOKE Ellipse, hdc, ebx, BASKET_Y, eax, BASKET_Y + 28

    ; label plate + text
    lea eax, [ebx+45]
    lea ecx, [ebx+155]
    INVOKE FillRound, hdc, eax, BASKET_Y + 30, ecx, BASKET_Y + 56, 00B8E3F4h, 0013436Bh
    lea eax, [ebx+100]
    INVOKE PutText, hdc, hFontMid, eax, BASKET_Y + 32, ADDR BasketText, 0008253Ah
    ret
DrawBasket ENDP

; ---- "+10" / "+30" / "+1 LIFE" / "CRASH!" that floats up from the basket ----
DrawEffect PROC hdc:DWORD
    cmp effectTicks, 0
    jle DeDone
    mov eax, 18
    sub eax, effectTicks
    imul eax, 3
    mov ecx, effectY
    sub ecx, eax
    mov eax, effectKind
    dec eax
    INVOKE PutText, hdc, hFontBig, effectX, ecx, effTextTbl[eax*4], effColorTbl[eax*4]
DeDone:
    ret
DrawEffect ENDP

; ---- Messi + Ronaldo animated sprite --------------------------------------
DrawDuo PROC hdc:DWORD
    LOCAL hdcSpr:DWORD
    LOCAL oldBm:DWORD
    LOCAL frameX:DWORD
    LOCAL posY:DWORD

    ; soft shadow on the grass
    INVOKE SetDCBrushColor, hdc, 00207800h
    INVOKE SetDCPenColor, hdc, 00207800h
    INVOKE Ellipse, hdc, 775, 440, 915, 462

    cmp hSprite, 0
    jne DduoHaveSprite
    INVOKE PutText, hdc, hFontSmall, 845, 340, ADDR DuoMissingText, G_WHITE
    jmp DduoDone

DduoHaveSprite:
    mov eax, animTick
    shr eax, 2
    and eax, 3                      ; frame 0..3 (changes every 200 ms)
    mov edx, bobTable[eax*4]        ; little up/down bobbing
    imul eax, CELL_W
    mov frameX, eax
    mov eax, DUO_Y
    add eax, edx
    cmp cheerTicks, 0
    jle DduoNoCheer
    sub eax, 16                     ; jump when you catch something
DduoNoCheer:
    mov posY, eax

    INVOKE CreateCompatibleDC, hdc
    mov hdcSpr, eax
    INVOKE SelectObject, hdcSpr, hSprite
    mov oldBm, eax
    push 00FF00FFh
    push CELL_H
    push CELL_W
    push 0
    push frameX
    push hdcSpr
    push CELL_H
    push CELL_W
    push posY
    push DUO_X
    push hdc
    call pTransBlt
    INVOKE SelectObject, hdcSpr, oldBm
    INVOKE DeleteDC, hdcSpr
DduoDone:
    ret
DrawDuo ENDP

; ---- right-hand panel: ONE speech bubble, duo, bonus / target / status ----
DrawPanel PROC hdc:DWORD
    ; speech bubble (only while msgTicks > 0)
    cmp msgTicks, 0
    jle DpNoBubble
    INVOKE FillRound, hdc, 722, 110, 965, 190, G_WHITE, 00303030h
    mov polyPts[0], 800
    mov polyPts[4], 188
    mov polyPts[8], 850
    mov polyPts[12], 188
    mov polyPts[16], 832
    mov polyPts[20], 250
    INVOKE SetDCBrushColor, hdc, G_WHITE
    INVOKE SetDCPenColor, hdc, 00303030h
    INVOKE Polygon, hdc, ADDR polyPts, 3
    INVOKE FillBox, hdc, 801, 186, 849, 190, G_WHITE, G_WHITE
    INVOKE PutText, hdc, hFontMid, 843, 139, msgPtr, 00201818h
DpNoBubble:

    INVOKE DrawDuo, hdc
    INVOKE PutText, hdc, hFontSmall, 845, 458, ADDR DuoTitle, G_WHITE

    ; bonus box
    INVOKE FillRound, hdc, 722, 485, 965, 527, 00A8E9FFh, 0000A8E0h
    INVOKE PutText, hdc, hFontMid, 843, 495, ADDR BonusBoxText, 00004A7Ah

    ; next level box
    INVOKE FillRound, hdc, 722, 535, 965, 577, 00B53F6Ah, 00FF9BB9h
    INVOKE PutText, hdc, hFontSmall, 843, 547, targetPtr, G_WHITE

    ; status box
    INVOKE FillRound, hdc, 722, 587, 965, 629, 002EB0FFh, 00007BE0h
    mov eax, OFFSET StatusReady
    cmp gameStarted, 1
    jne DpNotRunning
    mov eax, OFFSET StatusOn
    jmp DpStatusPick
DpNotRunning:
    cmp gameOver, 1
    jne DpStatusPick
    mov eax, OFFSET StatusOver
DpStatusPick:
    INVOKE PutText, hdc, hFontMid, 843, 597, eax, 00002D5Ah
    ret
DrawPanel ENDP

; ---- top bar: score / lives / level / high score + keys hint ----------------
DrawHUD PROC hdc:DWORD
    INVOKE FillRound, hdc, 20, 10, 215, 52, G_HUDFILL, G_HUDEDGE
    INVOKE PutText, hdc, hFontMid, 117, 20, ADDR ScoreText, G_YELLOW

    INVOKE FillRound, hdc, 227, 10, 377, 52, G_HUDFILL, G_HUDEDGE
    INVOKE PutText, hdc, hFontMid, 302, 20, ADDR LivesText, G_REDTXT

    INVOKE FillRound, hdc, 389, 10, 539, 52, G_HUDFILL, G_HUDEDGE
    INVOKE PutText, hdc, hFontMid, 464, 20, ADDR LevelText, G_YELLOW

    INVOKE FillRound, hdc, 551, 10, 731, 52, G_HUDFILL, G_HUDEDGE
    INVOKE PutText, hdc, hFontMid, 641, 20, ADDR HighScoreText, G_YELLOW

    INVOKE FillRound, hdc, 215, 603, 545, 643, G_HUDFILL, G_HUDEDGE
    INVOKE PutText, hdc, hFontSmall, 380, 614, ADDR HintText, G_WHITE
    ret
DrawHUD ENDP

; ---- start screen / game over screen ----------------------------------------
DrawOverlay PROC hdc:DWORD
    cmp gameStarted, 1
    je DoDone

    INVOKE FillRound, hdc, 130, 170, 570, 340, G_HUDFILL, G_HUDEDGE
    cmp gameOver, 1
    je DoGameOver

    INVOKE PutText, hdc, hFontHuge, 350, 190, ADDR GameTitle, G_YELLOW
    INVOKE PutText, hdc, hFontMid, 350, 250, ADDR GameSubtitle, G_WHITE
    INVOKE PutText, hdc, hFontMid, 350, 295, ADDR PressStartText, G_YELLOW
    jmp DoDone

DoGameOver:
    INVOKE PutText, hdc, hFontHuge, 350, 185, ADDR OverTitle, 003B3BFFh
    INVOKE PutText, hdc, hFontBig, 350, 242, ADDR FinalScoreText, G_YELLOW
    INVOKE PutText, hdc, hFontBig, 350, 276, ADDR FinalLevelText, G_WHITE
    INVOKE PutText, hdc, hFontSmall, 350, 313, ADDR PlayAgainText, G_WHITE
DoDone:
    ret
DrawOverlay ENDP

; ===============================================================
;  GAME LOGIC
; ===============================================================

UpdateAllItems PROC
    push esi
    xor esi, esi

NextItem:
    INVOKE UpdateItem, esi
    inc esi
    cmp esi, ITEM_COUNT
    jb NextItem

    pop esi
    ret
UpdateAllItems ENDP

UpdateItem PROC USES esi ebx itemIndex:DWORD
    mov esi, itemIndex
    cmp gameStarted, 1
    jne UiDone

    ; every item falls at the same speed (faster each level) so two items
    ; can never catch up with each other and overlap
    mov eax, level
    dec eax
    shl eax, 1
    add eax, BASE_SPEED
    add itemY[esi*4], eax

    mov eax, itemY[esi*4]
    cmp eax, CATCH_Y
    jl UiDone
    cmp eax, CATCH_Y + 40
    jg UiCheckMiss

    ; centre of the block must be over the basket
    mov ebx, itemX[esi*4]
    add ebx, ITEM_W / 2
    mov eax, basketX
    add eax, 10
    cmp ebx, eax
    jl UiCheckMiss
    mov eax, basketX
    add eax, BASKET_W - 10
    cmp ebx, eax
    jg UiCheckMiss

    ; ---- caught ----
    mov eax, itemX[esi*4]
    add eax, ITEM_W / 2
    mov effectX, eax
    mov effectY, BASKET_Y - 30
    mov effectTicks, 18
    mov effectKind, 1

    INVOKE ApplyItem, itemType[esi*4]
    INVOKE ResetItem, esi
    jmp UiDone

UiCheckMiss:
    mov eax, itemY[esi*4]
    cmp eax, MISS_Y
    jle UiDone

    cmp itemType[esi*4], 4
    ja UiMissedSpecial
    INVOKE LoseLife

UiMissedSpecial:
    INVOKE ResetItem, esi

UiDone:
    ret
UpdateItem ENDP

ApplyItem PROC itemKind:DWORD
    mov eax, itemKind
    cmp eax, 4
    jbe RegisterCaught
    cmp eax, 5
    je ErrorCaught
    cmp eax, 6
    je BonusCaught
    cmp eax, 7
    je LifeCaught
    ret

RegisterCaught:
    add score, 10
    inc catchCount
    mov cheerTicks, 8
    INVOKE UpdateLevel
    INVOKE UpdateHUD
    jmp ApplyDone

ErrorCaught:
    mov effectKind, 4
    INVOKE ShowMsg, ADDR ErrorFeedback
    INVOKE LoseLife
    jmp ApplyDone

BonusCaught:
    add score, 30
    add bonusPts, 30
    inc catchCount
    mov effectKind, 2
    mov cheerTicks, 8
    INVOKE Write3Digits, bonusPts, OFFSET BonusBoxText + 8
    INVOKE UpdateLevel
    INVOKE UpdateHUD
    INVOKE ShowMsg, ADDR BonusFeedback
    jmp ApplyDone

LifeCaught:
    inc lives
    mov effectKind, 3
    mov cheerTicks, 8
    INVOKE UpdateHUD
    INVOKE ShowMsg, ADDR LifeFeedback

ApplyDone:
    ret
ApplyItem ENDP

LoseLife PROC
    dec lives
    INVOKE UpdateHUD

    cmp lives, 0
    jg LoseLifeDone

    mov gameStarted, 0
    mov gameOver, 1
    INVOKE SetWindowTextA, hwndStart, ADDR GameOverText

    INVOKE Write3Digits, score, OFFSET FinalScoreText + 13
    mov eax, level
    add al, '0'
    mov FinalLevelText[15], al

    INVOKE ShowMsg, ADDR GameOverMsg
    mov msgTicks, 100000            ; keep the game-over comment on screen

LoseLifeDone:
    ret
LoseLife ENDP

UpdateLevel PROC
    mov eax, score
    cmp eax, 250
    jl CheckLevel2

    mov level, 3
    mov LevelText[7], '3'
    mov targetPtr, OFFSET Target3Text
    ret

CheckLevel2:
    cmp eax, 100
    jl CheckLevel1

    mov level, 2
    mov LevelText[7], '2'
    mov targetPtr, OFFSET Target2Text
    ret

CheckLevel1:
    mov level, 1
    mov LevelText[7], '1'
    mov targetPtr, OFFSET TargetText
    ret
UpdateLevel ENDP

; new random column + random type for one item
RandomizeItem PROC USES esi itemNumber:DWORD
    mov esi, itemNumber

    mov eax, 560
    call RandomRange
    add eax, 20
    mov itemX[esi*4], eax

    mov eax, 24
    call RandomRange
    cmp eax, 16
    jb RiRegister
    cmp eax, 20
    jb RiError
    cmp eax, 23
    jb RiBonus
    mov itemType[esi*4], 7          ; extra life (rare)
    jmp RiDone
RiRegister:
    shr eax, 2
    inc eax                         ; 1..4 = EAX, EBX, ECX, EDX
    mov itemType[esi*4], eax
    jmp RiDone
RiError:
    mov itemType[esi*4], 5
    jmp RiDone
RiBonus:
    mov itemType[esi*4], 6
RiDone:
    ret
RandomizeItem ENDP

; put the item back above the highest item, always ITEM_GAP pixels apart
ResetItem PROC USES esi ebx itemNumber:DWORD
    xor esi, esi
    xor ebx, ebx
RiFindTop:
    mov eax, itemY[esi*4]
    cmp eax, ebx
    jge RiNotHigher
    mov ebx, eax
RiNotHigher:
    inc esi
    cmp esi, ITEM_COUNT
    jb RiFindTop

    sub ebx, ITEM_GAP
    mov esi, itemNumber
    mov itemY[esi*4], ebx
    INVOKE RandomizeItem, esi
    ret
ResetItem ENDP

; show ONE comment in the speech bubble (a new one replaces the old one)
ShowMsg PROC pMsg:DWORD
    mov eax, pMsg
    mov msgPtr, eax
    mov msgTicks, MSG_TICKS
    ret
ShowMsg ENDP

UpdateHUD PROC
    INVOKE Write3Digits, score, OFFSET ScoreText + 7

    mov eax, score
    cmp eax, highScore
    jle KeepHighScore
    mov highScore, eax

KeepHighScore:
    INVOKE Write3Digits, highScore, OFFSET HighScoreText + 12

    mov eax, lives
    cmp eax, 9
    jle LivesDisplay
    mov eax, 9

LivesDisplay:
    cmp eax, 0
    jge LivesPositive
    xor eax, eax
LivesPositive:
    add al, '0'
    mov LivesText[7], al

    ; ---- comments appear ONLY when a score milestone is reached (once each) ----
    mov eax, score
    cmp eax, 250
    jl HudChk100
    cmp milestone, 4
    jge HudMilestoneDone
    mov milestone, 4
    INVOKE ShowMsg, ADDR OutstandingText
    jmp HudMilestoneDone

HudChk100:
    cmp eax, 100
    jl HudChk50
    cmp milestone, 3
    jge HudMilestoneDone
    mov milestone, 3
    INVOKE ShowMsg, ADDR ExcellentText
    jmp HudMilestoneDone

HudChk50:
    cmp eax, 50
    jl HudChk20
    cmp milestone, 2
    jge HudMilestoneDone
    mov milestone, 2
    INVOKE ShowMsg, ADDR GoodText
    jmp HudMilestoneDone

HudChk20:
    cmp eax, 20
    jl HudMilestoneDone
    cmp milestone, 1
    jge HudMilestoneDone
    mov milestone, 1
    INVOKE ShowMsg, ADDR NiceText

HudMilestoneDone:
    ret
UpdateHUD ENDP

Write3Digits PROC numberValue:DWORD, textAddress:DWORD
    push eax
    push ebx
    push ecx
    push edx
    push edi

    mov eax, numberValue
    mov edi, textAddress

    cmp eax, 999
    jle NumberReady
    mov eax, 999

NumberReady:
    mov ebx, 10
    mov ecx, 3

WriteDigit:
    xor edx, edx
    div ebx
    add dl, '0'
    mov [edi+ecx-1], dl
    loop WriteDigit

    pop edi
    pop edx
    pop ecx
    pop ebx
    pop eax
    ret
Write3Digits ENDP

END main