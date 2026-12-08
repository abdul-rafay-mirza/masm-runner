INCLUDE Irvine32.inc

MAP_WIDTH = 15
MAP_HEIGHT = 15

.data
; 0 = Free Space
; 1 = Wall
; 2 = Enemny
; 3 = Exit
; 4 = Player
worldMap DWORD 1,1,1,1,1,1,1,1,1,1,1,1,1,1,1
         DWORD 1,0,0,0,1,0,0,0,0,0,2,0,1,2,1
         DWORD 1,1,1,0,1,0,1,0,1,1,1,0,1,0,1
         DWORD 1,0,0,0,1,0,1,0,1,2,1,0,1,0,1
         DWORD 1,0,1,1,1,0,1,0,1,0,1,0,1,0,1
         DWORD 1,0,1,2,0,0,1,0,1,0,1,0,1,0,1
         DWORD 1,0,1,1,1,1,1,0,1,0,1,0,1,0,1
         DWORD 1,0,1,0,0,0,0,0,1,0,0,0,1,0,1
         DWORD 1,0,1,2,1,1,1,1,1,0,1,1,1,0,1
         DWORD 1,0,1,0,0,0,1,0,0,0,1,0,0,0,1
         DWORD 1,2,1,1,1,0,1,2,1,1,1,0,1,0,1
         DWORD 1,0,0,0,1,0,1,0,0,0,0,0,1,0,1
         DWORD 1,1,1,0,1,0,1,1,1,1,1,1,1,0,1
         DWORD 1,0,0,0,0,0,1,0,0,0,0,0,0,0,3
         DWORD 1,1,1,1,1,1,1,1,1,1,1,1,1,1,1

playerX DWORD 1
playerY DWORD 8

.code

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
        cmp ebx, 1
        jne FREE
        mov eax, blue+(blue*16)
        call SetTextColor
        jmp END_IF

    FREE:
        cmp ebx, 0
        jne ENEMY
        mov eax, yellow+(yellow*16)
        call SetTextColor
        jmp END_IF

    ENEMY:
        cmp ebx, 2
        jne EXIT_
        mov eax, lightred+(lightred*16)
        call SetTextColor
        jmp END_IF

    EXIT_:
        cmp ebx, 3
        jne PLAYER_
        mov eax, green+(green*16)
        call SetTextColor
        jmp END_IF

    PLAYER_:
        cmp ebx, 4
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


main PROC
    mov eax, playerX
    mov ebx, playerY
    mov ecx, 4
    call AddTile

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

    call WaitMsg
    exit
main ENDP
END main