.MODEL SMALL
.STACK 100H

.DATA
    MSG_TITLE  DB 10,13,'=== 32-BIT ARITHMETIC ===$',10,13
    MSG_A32    DB 10,13,'Enter 32-bit Num A (8 hex digits): $'
    MSG_B32    DB 10,13,'Enter 32-bit Num B (8 hex digits): $'
    MSG_ADD32  DB 10,13,'32-bit Addition (A + B)       = $'
    MSG_SUB32  DB 10,13,'32-bit Subtraction (A - B)    = $'

    A_HIGH     DW ?
    A_LOW      DW ?
    B_HIGH     DW ?
    B_LOW      DW ?

    RES_HIGH   DW ?
    RES_LOW    DW ?

.CODE
MAIN PROC
    MOV AX, @DATA
    MOV DS, AX

    LEA DX, MSG_TITLE
    MOV AH, 09H
    INT 21H

    ; Read Num A (High word then Low word)
    LEA DX, MSG_A32
    MOV AH, 09H
    INT 21H
    CALL INPUT_HEX_16
    MOV A_HIGH, AX
    CALL INPUT_HEX_16
    MOV A_LOW, AX

    ; Read Num B (High word then Low word)
    LEA DX, MSG_B32
    MOV AH, 09H
    INT 21H
    CALL INPUT_HEX_16
    MOV B_HIGH, AX
    CALL INPUT_HEX_16
    MOV B_LOW, AX

    ; --- 32-bit Addition ---
    MOV AX, A_LOW
    ADD AX, B_LOW
    MOV RES_LOW, AX

    MOV AX, A_HIGH
    ADC AX, B_HIGH
    MOV RES_HIGH, AX

    LEA DX, MSG_ADD32
    MOV AH, 09H
    INT 21H
    MOV AX, RES_HIGH
    CALL PRINT_HEX_16
    MOV AX, RES_LOW
    CALL PRINT_HEX_16

    ; --- 32-bit Subtraction ---
    MOV AX, A_LOW
    SUB AX, B_LOW
    MOV RES_LOW, AX

    MOV AX, A_HIGH
    SBB AX, B_HIGH
    MOV RES_HIGH, AX

    LEA DX, MSG_SUB32
    MOV AH, 09H
    INT 21H
    MOV AX, RES_HIGH
    CALL PRINT_HEX_16
    MOV AX, RES_LOW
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