.MODEL SMALL
.STACK 100H

.DATA
    MSG_TITLE DB 10,13,'=== EXPRESSION EVALUATION ===$',10,13
    MSG_A     DB 10,13,'Enter a (2 hex digits): $'
    MSG_B     DB 10,13,'Enter b (2 hex digits): $'
    MSG_C     DB 10,13,'Enter c (2 hex digits): $'
    MSG_D     DB 10,13,'Enter d (2 hex digits): $'

    MSG_EXP1  DB 10,13,'Expression (a + b) * (c + d) = $'
    MSG_EXP2  DB 10,13,'Expression (a * b) + (c * d) = $'

    VAL_A     DW ?
    VAL_B     DW ?
    VAL_C     DW ?
    VAL_D     DW ?
    RES1      DW ?
    RES2      DW ?

.CODE
MAIN PROC
    MOV AX, @DATA
    MOV DS, AX

    LEA DX, MSG_TITLE
    MOV AH, 09H
    INT 21H

    LEA DX, MSG_A
    MOV AH, 09H
    INT 21H
    CALL INPUT_HEX_8
    MOV AH, 0
    MOV VAL_A, AX

    LEA DX, MSG_B
    MOV AH, 09H
    INT 21H
    CALL INPUT_HEX_8
    MOV AH, 0
    MOV VAL_B, AX

    LEA DX, MSG_C
    MOV AH, 09H
    INT 21H
    CALL INPUT_HEX_8
    MOV AH, 0
    MOV VAL_C, AX

    LEA DX, MSG_D
    MOV AH, 09H
    INT 21H
    CALL INPUT_HEX_8
    MOV AH, 0
    MOV VAL_D, AX

    ; --- 1. Evaluate (a + b) * (c + d) ---
    MOV AX, VAL_A
    ADD AX, VAL_B          ; AX = a + b
    MOV BX, VAL_C
    ADD BX, VAL_D          ; BX = c + d
    MUL BX                 ; DX:AX = (a + b) * (c + d)
    MOV RES1, AX

    LEA DX, MSG_EXP1
    MOV AH, 09H
    INT 21H
    MOV AX, RES1
    CALL PRINT_HEX_16

    ; --- 2. Evaluate (a * b) + (c * d) ---
    MOV AX, VAL_A
    MUL VAL_B              ; AX = a * b
    MOV BX, AX             ; Save product in BX

    MOV AX, VAL_C
    MUL VAL_D              ; AX = c * d
    ADD AX, BX             ; AX = (a * b) + (c * d)
    MOV RES2, AX

    LEA DX, MSG_EXP2
    MOV AH, 09H
    INT 21H
    MOV AX, RES2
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