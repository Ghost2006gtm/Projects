.MODEL SMALL
.STACK 100H

.DATA
    MSG_TITLE DB 10,13,'=== 16-BIT BY 8-BIT DIVISION ===$',10,13
    MSG_DIVD  DB 10,13,'Enter 16-bit Dividend (4 hex digits): $'
    MSG_DIVS  DB 10,13,'Enter 8-bit Divisor   (2 hex digits): $'
    MSG_Q     DB 10,13,'Quotient  (8-bit)                   = $'
    MSG_R     DB 10,13,'Remainder (8-bit)                   = $'

    DIVIDEND  DW ?
    DIVISOR   DB ?
    QUOT      DB ?
    REM       DB ?

.CODE
MAIN PROC
    MOV AX, @DATA
    MOV DS, AX

    LEA DX, MSG_TITLE
    MOV AH, 09H
    INT 21H

    LEA DX, MSG_DIVD
    MOV AH, 09H
    INT 21H
    CALL INPUT_HEX_16
    MOV DIVIDEND, AX

    LEA DX, MSG_DIVS
    MOV AH, 09H
    INT 21H
    CALL INPUT_HEX_8
    MOV DIVISOR, AL

    ; Division: AX / DIVISOR -> AL (Quotient), AH (Remainder)
    MOV AX, DIVIDEND
    DIV DIVISOR
    MOV QUOT, AL
    MOV REM, AH

    LEA DX, MSG_Q
    MOV AH, 09H
    INT 21H
    MOV AL, QUOT
    CALL PRINT_HEX_8

    LEA DX, MSG_R
    MOV AH, 09H
    INT 21H
    MOV AL, REM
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

INPUT_HEX_16 PROC
    CALL INPUT_HEX_8
    MOV AH, AL
    CALL INPUT_HEX_8
    RET
INPUT_HEX_16 ENDP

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

PRINT_HEX_16 PROC
    PUSH AX
    MOV AL, AH
    CALL PRINT_HEX_8
    POP AX
    CALL PRINT_HEX_8
    RET
PRINT_HEX_16 ENDP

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