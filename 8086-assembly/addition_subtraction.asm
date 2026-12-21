.MODEL SMALL
.STACK 100H

.DATA
    MSG_TITLE  DB 10,13,'=== 8-BIT & 16-BIT ARITHMETIC ===$',10,13
    MSG_A8     DB 10,13,'Enter 8-bit Num A (2 hex digits): $'
    MSG_B8     DB 10,13,'Enter 8-bit Num B (2 hex digits): $'
    MSG_ADD8   DB 10,13,'8-bit Addition (A + B)        = $'
    MSG_SUB8   DB 10,13,'8-bit Subtraction (A - B)     = $'
    
    MSG_A16    DB 10,13,10,13,'Enter 16-bit Num A (4 hex digits): $'
    MSG_B16    DB 10,13,'Enter 16-bit Num B (4 hex digits): $'
    MSG_ADD16  DB 10,13,'16-bit Addition (A + B)       = $'
    MSG_SUB16  DB 10,13,'16-bit Subtraction (A - B)      = $'

    NUM_A8     DB ?
    NUM_B8     DB ?
    NUM_A16    DW ?
    NUM_B16    DW ?

.CODE
MAIN PROC
    MOV AX, @DATA
    MOV DS, AX

    LEA DX, MSG_TITLE
    MOV AH, 09H
    INT 21H

    ; ---------------------------------------------------------
    ; 8-BIT OPERATIONS
    ; ---------------------------------------------------------
    LEA DX, MSG_A8
    MOV AH, 09H
    INT 21H
    CALL INPUT_HEX_8
    MOV NUM_A8, AL

    LEA DX, MSG_B8
    MOV AH, 09H
    INT 21H
    CALL INPUT_HEX_8
    MOV NUM_B8, AL

    ; 8-Bit Addition
    LEA DX, MSG_ADD8
    MOV AH, 09H
    INT 21H
    MOV AL, NUM_A8
    ADD AL, NUM_B8
    CALL PRINT_HEX_8

    ; 8-Bit Subtraction
    LEA DX, MSG_SUB8
    MOV AH, 09H
    INT 21H
    MOV AL, NUM_A8
    SUB AL, NUM_B8
    CALL PRINT_HEX_8

    ; ---------------------------------------------------------
    ; 16-BIT OPERATIONS
    ; ---------------------------------------------------------
    LEA DX, MSG_A16
    MOV AH, 09H
    INT 21H
    CALL INPUT_HEX_16
    MOV NUM_A16, AX

    LEA DX, MSG_B16
    MOV AH, 09H
    INT 21H
    CALL INPUT_HEX_16
    MOV NUM_B16, AX

    ; 16-Bit Addition
    LEA DX, MSG_ADD16
    MOV AH, 09H
    INT 21H
    MOV AX, NUM_A16
    ADD AX, NUM_B16
    CALL PRINT_HEX_16

    ; 16-Bit Subtraction
    LEA DX, MSG_SUB16
    MOV AH, 09H
    INT 21H
    MOV AX, NUM_A16
    SUB AX, NUM_B16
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
    CALL INPUT_HEX_8       ; Read high byte into AL
    MOV AH, AL             ; Put high byte into AH
    CALL INPUT_HEX_8       ; Read low byte into AL
    RET                    ; AX = (AH : AL)
INPUT_HEX_16 ENDP

READ_HEX_CHAR PROC
    MOV AH, 01H
    INT 21H
    CMP AL, '9'
    JLE IS_DIGIT
    AND AL, 0DFH           ; Convert lowercase to uppercase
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
    
    ; High nibble
    SHR AL, 1
    SHR AL, 1
    SHR AL, 1
    SHR AL, 1
    CALL PRINT_NIBBLE
    
    ; Low nibble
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
    CALL PRINT_HEX_8       ; Print high byte
    POP AX
    CALL PRINT_HEX_8       ; Print low byte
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