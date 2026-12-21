.MODEL SMALL
.STACK 100H

.DATA
    MSG_TITLE  DB 10,13,'=== SHIFT 8-BIT NUMBER ===$',10,13
    MSG_IN8    DB 10,13,'Enter 8-bit Number (2 hex digits): $'
    MSG_CNT    DB 10,13,'Enter shift count (1 to 7): $'
    MSG_SHL    DB 10,13,'Logical Shift Left  (SHL)        = $'
    MSG_SHR    DB 10,13,'Logical Shift Right (SHR)        = $'

    NUM8       DB ?
    COUNT      DB ?

.CODE
MAIN PROC
    MOV AX, @DATA
    MOV DS, AX

    LEA DX, MSG_TITLE
    MOV AH, 09H
    INT 21H

    LEA DX, MSG_IN8
    MOV AH, 09H
    INT 21H
    CALL INPUT_HEX_8
    MOV NUM8, AL

    LEA DX, MSG_CNT
    MOV AH, 09H
    INT 21H
    MOV AH, 01H
    INT 21H
    SUB AL, '0'
    MOV COUNT, AL

    ; Logical Shift Left
    MOV AL, NUM8
    MOV CL, COUNT
    SHL AL, CL
    LEA DX, MSG_SHL
    MOV AH, 09H
    INT 21H
    CALL PRINT_HEX_8

    ; Logical Shift Right
    MOV AL, NUM8
    MOV CL, COUNT
    SHR AL, CL
    LEA DX, MSG_SHR
    MOV AH, 09H
    INT 21H
    CALL PRINT_HEX_8

    MOV AH, 4CH
    INT 21H
MAIN ENDP

; =============================================================
; HELPER PROCEDURES
; =============================================================

INPUT_HEX_8 PROC
    PUSH CX
    PUSH BX
    CALL READ_HEX_CHAR
    MOV CL, 4
    SHL AL, CL
    MOV BL, AL
    CALL READ_HEX_CHAR
    OR AL, BL
    POP BX
    POP CX
    RET
INPUT_HEX_8 ENDP

READ_HEX_CHAR PROC
    MOV AH, 01H
    INT 21H
    CMP AL, '9'
    JLE IS_DIGIT
    AND AL, 0DFH
    SUB AL, 'A' - 10
    RET
IS_DIGIT:
    SUB AL, '0'
    RET
READ_HEX_CHAR ENDP

PRINT_HEX_8 PROC
    PUSH AX
    PUSH BX
    MOV BL, AL
    SHR AL, 1
    SHR AL, 1
    SHR AL, 1
    SHR AL, 1
    CALL PRINT_NIBBLE
    MOV AL, BL
    AND AL, 0FH
    CALL PRINT_NIBBLE
    POP BX
    POP AX
    RET
PRINT_HEX_8 ENDP

PRINT_NIBBLE PROC
    CMP AL, 9
    JLE NIBBLE_DIGIT
    ADD AL, 'A' - 10
    JMP DISPLAY_NIBBLE
NIBBLE_DIGIT:
    ADD AL, '0'
DISPLAY_NIBBLE:
    MOV DL, AL
    MOV AH, 02H
    INT 21H
    RET
PRINT_NIBBLE ENDP

END MAIN