INCLUDE Irvine32.inc

MAP_WIDTH = 15
MAP_HEIGHT = 15

.data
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

.code
main PROC
    mov esi, 0
    L1:
        cmp esi, MAP_WIDTH * MAP_HEIGHT
        jge L1_done

        mov edi, 0
    row_chars:
        cmp edi, MAP_WIDTH
        jge next_row

        ; Colors
        mov eax, blue+(white*16)
        call SetTextColor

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
            mov eax, green+(green*16)
            call SetTextColor
            jmp END_IF

        END_IF:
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

    exit
main ENDP
END main