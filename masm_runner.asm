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
GetIndexFromCoords PROC
    imul ebx, MAP_WIDTH ; ebx = yCord * MAP_WIDTH
    add eax, ebx ; eax = xCord + yCord * MAP_WIDTH
    ret
GetIndexFromCoords ENDP

; function AddTile(playerX: eax, playerY: ebx)
; @ Params
; eax : X coordinate in worldMap
; ebx : Y coordinate in worldMap
; ecx : Tile value to write (0 = Free, 1 = Wall, 2 = Enemy, 3 = Exit, 4 = Player)
;
; @ Description
; Fills in a tile inside worldMap using coordinates (eax, ebx)
AddTile PROC
    call GetIndexFromCoords

    ; Storing 4 in (playerX, playerY)
    mov worldMap[eax * TYPE worldMap], ecx
    ret
AddTile ENDP

main PROC
    mov eax, playerX
    mov ebx, playerY
    mov ecx, 4
    call AddTile
    ; Note: Always assume that after each procedure call registers have modified

    mov esi, 0
    L1:
        cmp esi, MAP_WIDTH * MAP_HEIGHT
        jge L1_done

        mov edi, 0
    row_chars:
        cmp edi, MAP_WIDTH
        jge next_row

        mov ebx, worldMap[esi * TYPE worldMap]

        ; if ebx = 1 then SetTextColor = blue+(white*16)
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

        inc esi
        inc edi
        jmp row_chars

    next_row:
        call Crlf
        jmp L1
    L1_done:
        ; Reset Color
        mov eax, white+(black*16)
        call SetTextColor

    call WaitMsg
    exit
main ENDP
END main