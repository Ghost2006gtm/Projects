.MODEL SMALL
.STACK 100H

.DATA
    MSG_TITLE    DB 10,13,'=== SUM OF SERIES (8-BIT & 16-BIT) ===$',10,13
    MSG_N8       DB 10,13,'Enter count of 8-bit elements (1 to 9): $'
    MSG_IN8      DB 10,13,'Enter 8-bit value (2 hex digits): $'
    MSG_RES8     DB 10,13,'Sum of 8-bit Series (16-bit total) = $'

    MSG_N16      DB 10,13,10,13,'Enter count of 16-bit elements (1 to 9): $'
    MSG_IN16     DB 10,13,'Enter 16-bit value (4 hex digits): $'
    MSG_RES16    DB 10,13,'Sum of 16-bit Series (32-bit total) = $'

    SUM8         DW 0
    SUM16_L      DW 0
    SUM16_H      DW 0

.CODE
MAIN PROC
    MOV AX, @DATA
    MOV DS, AX

    LEA DX, MSG_TITLE
    MOV AH, 09H
    INT 21H

    ; ---------------------------------------------------------
    ; SUM OF 8-BIT SERIES
    ; ---------------------------------------------------------
    LEA DX, MSG_N8
    MOV AH, 09H
    INT 21H
    MOV AH, 01H
    INT 21H
    SUB AL, '0'
    MOV CL, AL
    MOV CH, 0
    MOV SUM8, 0

LOOP_SERIES_8:
    PUSH CX
    LEA DX, MSG_IN8
    MOV AH, 09H
    INT 21H
    CALL INPUT_HEX_8          ; Byte returned in AL
    MOV AH, 0                 ; Zero-extend to 16 bits
    ADD SUM8, AX              ; Accumulate without overflow
    POP CX
    LOOP LOOP_SERIES_8

    LEA DX, MSG_RES8
    MOV AH, 09H
    INT 21H
    MOV AX, SUM8
    CALL PRINT_HEX_16

    ; ---------------------------------------------------------
    ; SUM OF 16-BIT SERIES
    ; ---------------------------------------------------------
    LEA DX, MSG_N16
    MOV AH, 09H
    INT 21H
    MOV AH, 01H
    INT 21H
    SUB AL, '0'
    MOV CL, AL
    MOV CH, 0
    MOV SUM16_L, 0
    MOV SUM16_H, 0

LOOP_SERIES_16:
    PUSH CX
    LEA DX, MSG_IN16
    MOV AH, 09H
    INT 21H
    CALL INPUT_HEX_16         ; Word returned in AX
    ADD SUM16_L, AX
    ADC SUM16_H, 0            ; Propagate carry into upper word
    POP CX
    LOOP LOOP_SERIES_16

    LEA DX, MSG_RES16
    MOV AH, 09H
    INT 21H
    MOV AX, SUM16_H
    CALL PRINT_HEX_16         ; High word
    MOV AX, SUM16_L
    CALL PRINT_HEX_16         ; Low word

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