INCLUDE Irvine32.inc

; Map dimension constants
MAP_WIDTH = 21
MAP_HEIGHT = 21

; Tile constants
TILE_FREE = 0
TILE_WALL = 1
TILE_ENEMY = 2
TILE_EXIT = 3
TILE_PLAYER = 4

; Virtual key code constants
KEY_W = 57h
KEY_A = 41h
KEY_S = 53h
KEY_D = 44h
KEY_ESCAPE = 1Bh
KEY_RIGHT = 27h
KEY_LEFT = 25h
KEY_DOWN = 28h
KEY_UP = 26h

.data
.data
worldMap DWORD 1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1
         DWORD 1,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,1
         DWORD 1,1,1,0,1,0,1,0,1,1,1,1,1,1,1,0,1,1,1,0,1
         DWORD 1,1,1,0,1,0,1,0,1,1,1,1,1,1,1,0,1,1,1,0,1
         DWORD 1,1,1,0,1,0,1,2,1,1,1,1,1,1,1,0,1,1,1,0,1
         DWORD 1,1,1,0,1,1,1,0,1,1,1,0,1,1,1,0,1,1,1,0,1
         DWORD 1,1,1,0,1,1,1,0,1,1,1,0,1,1,1,0,1,1,1,0,1
         DWORD 1,1,1,0,1,1,1,0,1,1,1,0,1,1,1,0,1,1,1,0,1
         DWORD 1,1,1,0,1,1,1,0,1,1,1,0,1,1,1,0,1,1,1,0,1
         DWORD 1,1,1,0,0,0,0,0,1,1,1,0,0,0,0,0,0,0,0,0,1
         DWORD 1,1,1,0,1,0,1,1,1,1,1,2,1,1,1,1,1,0,1,2,1
         DWORD 1,1,1,0,1,0,1,1,1,1,1,0,1,1,1,1,0,0,1,0,1
         DWORD 1,1,1,0,1,0,1,1,1,1,1,0,1,1,1,1,1,1,1,0,1
         DWORD 1,1,1,0,0,0,1,0,0,0,0,0,0,0,0,0,1,1,1,0,1
         DWORD 1,1,1,0,1,0,1,1,1,1,1,0,1,1,1,1,1,1,1,0,1
         DWORD 1,1,1,0,1,0,1,1,1,1,1,0,0,0,0,0,0,0,0,0,1
         DWORD 1,1,1,0,1,1,1,1,1,0,1,0,1,0,1,1,1,1,1,0,1
         DWORD 1,1,1,0,1,1,1,1,1,0,1,0,1,0,0,1,1,1,1,0,1
         DWORD 1,1,1,0,1,1,1,1,1,0,1,0,1,1,1,1,1,1,1,0,1
         DWORD 1,1,1,0,0,0,0,0,0,0,0,0,1,1,1,1,1,1,1,3,1
         DWORD 1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1

playerX DWORD 1
playerY DWORD 1

.code

FlushBuffer PROC
    FlushLoop:
        call ReadKey
        jnz  FlushLoop
    ret
FlushBuffer ENDP

; function GetIndexFromCoords(xCord: eax, yCord: ebx)
; @ Params
; eax : X coordinate in worldMap
; ebx : Y coordinate in worldMap
;
; @ Returns
; eax containing linear index
;
; @ Description
; Gets the linear index converted from (xCord, yCord)
; Formula: index = yCord * MAP_WIDTH + xCord
GetIndexFromCoords PROC USES ebx
    imul ebx, MAP_WIDTH ; ebx = yCord * MAP_WIDTH
    add eax, ebx ; eax = xCord + yCord * MAP_WIDTH
    ret
GetIndexFromCoords ENDP

; function AddTile(xCord: eax, yCord: ebx)
; @ Params
; eax : X coordinate in worldMap
; ebx : Y coordinate in worldMap
; ecx : Tile value to write (0 = Free, 1 = Wall, 2 = Enemy, 3 = Exit, 4 = Player)
;
; @ Description
; Fills in a tile inside worldMap using coordinates (eax, ebx)
AddTile PROC
    call GetIndexFromCoords
    mov worldMap[eax * TYPE worldMap], ecx
    ret
AddTile ENDP

; function SetTileColor(tile: ebx)
; @ Params
; ebx : The tile to color
;
; @ Description
; Prints a colored tile depending on the number in worldMap
; blue = wall = 1
; yellow = free space = 0
; lightred = enemy = 2
; exit = green = 3
; cyan = player = 4
SetTileColor PROC
    WALL:
        cmp ebx, TILE_WALL
        jne FREE
        mov eax, blue+(blue*16)
        call SetTextColor
        jmp END_IF

    FREE:
        cmp ebx, TILE_FREE
        jne ENEMY
        mov eax, yellow+(yellow*16)
        call SetTextColor
        jmp END_IF

    ENEMY:
        cmp ebx, TILE_ENEMY
        jne EXIT_
        mov eax, lightred+(lightred*16)
        call SetTextColor
        jmp END_IF

    EXIT_:
        cmp ebx, TILE_EXIT
        jne PLAYER_
        mov eax, green+(green*16)
        call SetTextColor
        jmp END_IF

    PLAYER_:
        cmp ebx, TILE_PLAYER
        jne END_IF
        mov eax, cyan+(cyan*16)
        call SetTextColor
        jmp END_IF

    END_IF:
        ; Prints the actual text (0, 1, 2, 3, 4, color added from before)
        mov eax, ebx
        call WriteDec
        mov al, ' '
        call WriteChar
        ret
SetTileColor ENDP

; function DrawMap()
;
; @ Description
; Outputs the contents of worldMap in the terminal, color-coded
DrawMap PROC USES eax ebx ecx esi edi
    mov dl, 0
    mov dh, 0
    call Gotoxy

    mov esi, 0 ; y
    mov ecx, MAP_HEIGHT

    outer_loop:
        push ecx
        mov edi, 0 ; x
        mov ecx, MAP_WIDTH

    inner_loop:
        push ecx

        mov eax, edi
        mov ebx, esi
        call GetIndexFromCoords
        
        ; if ebx = 1 then SetTileColor = blue+(blue*16)
        mov ebx, worldMap[eax * TYPE worldMap]
        call SetTileColor

        inc edi
        pop ecx
        loop inner_loop

        call Crlf

        inc esi
        pop ecx
        loop outer_loop

    ; Reset Color
    mov eax, white+(black*16)
    call SetTextColor
    ret
DrawMap ENDP

; function ClearPlayer()
;
; @ Description
; Gets the current position of the player and sets the corresponding worldMap tile to a free tile
; Clears the player visually on the terminal. Player coordinates remain unchanged
; Useful to use once the player has made a move
ClearPlayer PROC USES eax ebx ecx
    mov eax, playerX
    mov ebx, playerY
    mov ecx, TILE_FREE
    call AddTile
    ret
ClearPlayer ENDP

; function AddPlayer()
;
; @ Description
; Gets the current position of the player and sets the corresponding worldMap tile to a player tile
; Adds player tile in worldMap
AddPlayer PROC USES eax ebx ecx
    mov eax, playerX
    mov ebx, playerY
    mov ecx, TILE_PLAYER
    call AddTile
    ret
AddPlayer ENDP

; function GetTile(xCord: eax, yCord: ebx)
; @ Params
; eax : X coordinate in worldMap
; ebx : Y coordinate in worldMap
;
; @ Returns
; edx containing the tile number corresponding to the coordinates in worldMap
;
; @ Description
; Gets the tile number from (xCord, yCord) in worldmap
GetTile PROC USES eax
    call GetIndexFromCoords
    mov edx, worldMap[eax * TYPE worldMap]
    ret
GetTile ENDP

; function MovePlayer()
;
; @ Returns
; dx : virtual key code for the key used
;
; @ Description
; Moves the player in the worldMap using keyboard key input
MovePlayer PROC USES eax ebx
    call ReadKey

    jz EXIT_

    cmp dx, KEY_W
    je UP
    cmp dx, KEY_A
    je LEFT
    cmp dx, KEY_S
    je DOWN
    cmp dx, KEY_D
    je RIGHT
    jmp EXIT_

    UP:
        call ClearPlayer
        mov ebx, playerY
        dec ebx

        ; If wall above, don't make a move
        mov eax, playerX
        call GetTile
        cmp edx, TILE_WALL
        je EXIT_

        ; Update player coordinates
        mov playerY, ebx
        jmp EXIT_
    LEFT:
        call ClearPlayer
        mov eax, playerX
        dec eax

        ; If wall left, don't make a move
        mov ebx, playerY
        call GetTile
        cmp edx, TILE_WALL
        je EXIT_

        ; Update player coordinates
        mov playerX, eax
        jmp EXIT_
    DOWN:
        call ClearPlayer
        mov ebx, playerY
        inc ebx

        ; If wall down, don't make a move
        mov eax, playerX
        call GetTile
        cmp edx, TILE_WALL
        je EXIT_

        ; Upadate player coordinates
        mov playerY, ebx
        jmp EXIT_
    RIGHT:
        call ClearPlayer
        mov eax, playerX
        inc eax

        ; If wall right, don't make a move
        mov ebx, playerY
        call GetTile
        cmp edx, TILE_WALL
        je EXIT_

        ; Update player coordinates
        mov playerX, eax
        jmp EXIT_

    EXIT_:
    call AddPlayer
    ret
MovePlayer ENDP

GameLoop PROC
    GameLoopTop:
        call MovePlayer
        cmp dx, KEY_ESCAPE
        je GameLoopEnd

        call DrawMap

        jmp GameLoopTop

    GameLoopEnd:
    ret
GameLoop ENDP

main PROC
    call Clrscr

    call GameLoop

    call WaitMsg
    exit
main ENDP
END main