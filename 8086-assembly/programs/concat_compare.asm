.MODEL SMALL
.STACK 100H

.DATA
    MSG_TITLE DB 10,13,'=== CONCATENATE & COMPARE STRINGS ===$',10,13
    MSG_IN1   DB 10,13,'Enter String 1: $'
    MSG_IN2   DB 10,13,'Enter String 2: $'
    MSG_EQUAL DB 10,13,'Comparison Result: Strings are EQUAL.$'
    MSG_NEQ   DB 10,13,'Comparison Result: Strings are NOT EQUAL.$'
    MSG_CAT   DB 10,13,'Concatenated String (Str1 + Str2): $'

    BUF1      DB 40
    LEN1      DB ?
    STR1      DB 80 DUP('$')

    BUF2      DB 40
    LEN2      DB ?
    STR2      DB 40 DUP('$')

.CODE
MAIN PROC
    MOV AX, @DATA
    MOV DS, AX
    MOV ES, AX

    LEA DX, MSG_TITLE
    MOV AH, 09H
    INT 21H

    ; Read String 1
    LEA DX, MSG_IN1
    MOV AH, 09H
    INT 21H
    LEA DX, BUF1
    MOV AH, 0AH
    INT 21H

    ; Read String 2
    LEA DX, MSG_IN2
    MOV AH, 09H
    INT 21H
    LEA DX, BUF2
    MOV AH, 0AH
    INT 21H

    ; ---------------------------------------------------------
    ; STRING COMPARISON
    ; ---------------------------------------------------------
    MOV AL, LEN1
    CMP AL, LEN2
    JNE NOT_EQUAL

    MOV CL, LEN1
    MOV CH, 0
    CMP CX, 0
    JE ARE_EQUAL

    LEA SI, STR1
    LEA DI, STR2
    CLD
    REPE CMPSB
    JNE NOT_EQUAL

ARE_EQUAL:
    LEA DX, MSG_EQUAL
    MOV AH, 09H
    INT 21H
    JMP DO_CONCAT

NOT_EQUAL:
    LEA DX, MSG_NEQ
    MOV AH, 09H
    INT 21H

    ; ---------------------------------------------------------
    ; STRING CONCATENATION (Append STR2 onto STR1)
    ; ---------------------------------------------------------
DO_CONCAT:
    MOV AL, LEN1
    MOV AH, 0
    LEA DI, STR1
    ADD DI, AX              ; DI points to end of STR1

    MOV CL, LEN2
    MOV CH, 0
    CMP CX, 0
    JE SHOW_CAT

    LEA SI, STR2
CAT_LOOP:
    MOV AL, [SI]
    MOV [DI], AL
    INC SI
    INC DI
    LOOP CAT_LOOP

SHOW_CAT:
    MOV BYTE PTR [DI], '$'  ; DOS string terminator

    LEA DX, MSG_CAT
    MOV AH, 09H
    INT 21H
    LEA DX, STR1
    MOV AH, 09H
    INT 21H

    MOV AH, 4CH
    INT 21H
MAIN ENDP
END MAIN