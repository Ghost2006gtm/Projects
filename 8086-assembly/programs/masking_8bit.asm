.MODEL SMALL
.STACK 100H

.DATA
    MSG_TITLE    DB 10,13,'=== MASKING 16-BIT NUMBER ===$',10,13
    MSG_IN16     DB 10,13,'Enter 16-bit Number (4 hex digits): $'
    MSG_MASKLSB  DB 10,13,'After Masking LSB 8-bits (AND FF00H) = $'
    MSG_MASKMSB  DB 10,13,'After Masking MSB 8-bits (AND 00FFH) = $'

    NUM16        DW ?

.CODE
MAIN PROC
    MOV AX, @DATA
    MOV DS, AX

    LEA DX, MSG_TITLE
    MOV AH, 09H
    INT 21H

    LEA DX, MSG_IN16
    MOV AH, 09H
    INT 21H
    CALL INPUT_HEX_16
    MOV NUM16, AX

    ; Mask LSB 8-bits (Keep upper byte, zero lower byte)
    MOV AX, NUM16
    AND AX, 0FF00H
    LEA DX, MSG_MASKLSB
    MOV AH, 09H
    INT 21H
    CALL PRINT_HEX_16

    ; Mask MSB 8-bits (Keep lower byte, zero upper byte)
    MOV AX, NUM16
    AND AX, 000FFH
    LEA DX, MSG_MASKMSB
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