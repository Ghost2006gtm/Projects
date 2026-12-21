.MODEL SMALL
.STACK 100H

.DATA
    MSG_TITLE DB 10,13,'=== 32-BIT BY 16-BIT DIVISION ===$',10,13
    MSG_DIVDH DB 10,13,'Enter Dividend High Word (4 hex digits): $'
    MSG_DIVDL DB 10,13,'Enter Dividend Low Word  (4 hex digits): $'
    MSG_DIVS  DB 10,13,'Enter 16-bit Divisor     (4 hex digits): $'
    MSG_ERR0  DB 10,13,'Error: Division by zero!$',10,13
    MSG_Q     DB 10,13,'Quotient  (32-bit)                     = $'
    MSG_R     DB 10,13,'Remainder (16-bit)                     = $'

    DIVD_H    DW ?
    DIVD_L    DW ?
    DIVISOR   DW ?
    QUOT_H    DW 0
    QUOT_L    DW 0
    REM       DW 0

.CODE
MAIN PROC
    MOV AX, @DATA
    MOV DS, AX

    LEA DX, MSG_TITLE
    MOV AH, 09H
    INT 21H

    LEA DX, MSG_DIVDH
    MOV AH, 09H
    INT 21H
    CALL INPUT_HEX_16
    MOV DIVD_H, AX

    LEA DX, MSG_DIVDL
    MOV AH, 09H
    INT 21H
    CALL INPUT_HEX_16
    MOV DIVD_L, AX

    LEA DX, MSG_DIVS
    MOV AH, 09H
    INT 21H
    CALL INPUT_HEX_16
    MOV DIVISOR, AX

    ; Check for divide by zero
    CMP AX, 0
    JE DIV_BY_ZERO

    ; ---------------------------------------------------------
    ; 2-STAGE DIVISION (Avoids 8086 16-bit quotient overflow)
    ; ---------------------------------------------------------
    ; Stage 1: Divide High Word (0:DIVD_H / DIVISOR)
    XOR DX, DX
    MOV AX, DIVD_H
    DIV DIVISOR
    MOV QUOT_H, AX          ; High 16-bits of quotient (DX holds remainder)

    ; Stage 2: Divide Low Word ((Remainder:DIVD_L) / DIVISOR)
    ; DX is already the remainder from Stage 1
    MOV AX, DIVD_L
    DIV DIVISOR
    MOV QUOT_L, AX          ; Low 16-bits of quotient
    MOV REM, DX             ; Final 16-bit remainder

    ; Display 32-bit Quotient (QUOT_H : QUOT_L)
    LEA DX, MSG_Q
    MOV AH, 09H
    INT 21H
    MOV AX, QUOT_H
    CALL PRINT_HEX_16
    MOV AX, QUOT_L
    CALL PRINT_HEX_16

    ; Display 16-bit Remainder
    LEA DX, MSG_R
    MOV AH, 09H
    INT 21H
    MOV AX, REM
    CALL PRINT_HEX_16
    JMP FINISH

DIV_BY_ZERO:
    LEA DX, MSG_ERR0
    MOV AH, 09H
    INT 21H

FINISH:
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