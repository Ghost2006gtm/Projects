.MODEL SMALL
.STACK 100H

.DATA
    MSG_TITLE DB 10,13,'=== CHANGE CASE OF STRING ===$',10,13
    MSG_IN    DB 10,13,'Enter string: $'
    MSG_RES   DB 10,13,'String with Toggled Case: $'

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

    MOV CL, ACT_LEN
    MOV CH, 0
    CMP CX, 0
    JE EXIT_PROG

    LEA SI, STR_DATA
CASE_LOOP:
    MOV AL, [SI]

    ; Check if uppercase 'A' <= char <= 'Z'
    CMP AL, 'A'
    JB NEXT_CHAR
    CMP AL, 'Z'
    JA CHECK_LOWER
    ADD AL, 32              ; Convert uppercase to lowercase
    MOV [SI], AL
    JMP NEXT_CHAR

CHECK_LOWER:
    ; Check if lowercase 'a' <= char <= 'z'
    CMP AL, 'a'
    JB NEXT_CHAR
    CMP AL, 'z'
    JA NEXT_CHAR
    SUB AL, 32              ; Convert lowercase to uppercase
    MOV [SI], AL

NEXT_CHAR:
    INC SI
    LOOP CASE_LOOP

    ; Terminate string for DOS display
    MOV AL, ACT_LEN
    MOV AH, 0
    LEA SI, STR_DATA
    ADD SI, AX
    MOV BYTE PTR [SI], '$'

    LEA DX, MSG_RES
    MOV AH, 09H
    INT 21H
    LEA DX, STR_DATA
    MOV AH, 09H
    INT 21H

EXIT_PROG:
    MOV AH, 4CH
    INT 21H
MAIN ENDP
END MAIN