.MODEL SMALL
.STACK 100H

.DATA
    MSG_TITLE DB 10,13,'=== PALINDROME CHECK ===$',10,13
    MSG_IN    DB 10,13,'Enter string: $'
    MSG_PAL   DB 10,13,'Result: The given string IS a PALINDROME.$'
    MSG_NPAL  DB 10,13,'Result: The given string is NOT a palindrome.$'

    BUFFER    DB 80
    ACT_LEN   DB ?
    STR_DATA  DB 80 DUP('$')

.CODE
MAIN PROC
    MOV AX, @DATA
    MOV DS, AX

    LEA DX, MSG_TITLE
    MOV AH, 09H
    INT 21H

    LEA DX, MSG_IN
    MOV AH, 09H
    INT 21H

    LEA DX, BUFFER
    MOV AH, 0AH
    INT 21H

    MOV AL, ACT_LEN
    CMP AL, 1
    JBE IS_PALINDROME       ; Length 0 or 1 is always a palindrome

    MOV AH, 0
    LEA SI, STR_DATA        ; SI points to start
    LEA DI, STR_DATA
    ADD DI, AX
    DEC DI                  ; DI points to end

CHECK_LOOP:
    CMP SI, DI
    JAE IS_PALINDROME       ; Pointers met or crossed: success

    MOV AL, [SI]
    MOV BL, [DI]
    CMP AL, BL
    JNE NOT_PALINDROME

    INC SI
    DEC DI
    JMP CHECK_LOOP

IS_PALINDROME:
    LEA DX, MSG_PAL
    MOV AH, 09H
    INT 21H
    JMP EXIT_PROG

NOT_PALINDROME:
    LEA DX, MSG_NPAL
    MOV AH, 09H
    INT 21H

EXIT_PROG:
    MOV AH, 4CH
    INT 21H
MAIN ENDP
END MAIN
