.MODEL SMALL
.STACK 100H

.DATA
    MSG_TITLE   DB 10,13,'=== TWO''S COMPLEMENT (8-BIT & 16-BIT) ===$',10,13
    MSG_IN8     DB 10,13,'Enter 8-bit Number (2 hex digits): $'
    MSG_RES8    DB 10,13,'Two''s Complement (8-bit)        = $'

    MSG_IN16    DB 10,13,10,13,'Enter 16-bit Number (4 hex digits): $'
    MSG_RES16   DB 10,13,'Two''s Complement (16-bit)       = $'

    NUM8        DB ?
    NUM16       DW ?

.CODE
MAIN PROC
    MOV AX, @DATA
    MOV DS, AX

    LEA DX, MSG_TITLE
    MOV AH, 09H
    INT 21H

    ; --- 8-Bit Two's Complement ---
    LEA DX, MSG_IN8
    MOV AH, 09H
    INT 21H
    CALL INPUT_HEX_8
    MOV NUM8, AL

    NEG AL

    LEA DX, MSG_RES8
    MOV AH, 09H
    INT 21H
    CALL PRINT_HEX_8

    ; --- 16-Bit Two's Complement ---
    LEA DX, MSG_IN16
    MOV AH, 09H
    INT 21H
    CALL INPUT_HEX_16
    MOV NUM16, AX

    NEG AX

    LEA DX, MSG_RES16
    MOV AH, 09H
    INT 21H
    CALL PRINT_HEX_16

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