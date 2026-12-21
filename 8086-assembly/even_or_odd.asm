.MODEL SMALL
.STACK 100H

.DATA
    MSG_TITLE DB 10,13,'=== EVEN OR ODD CHECK ===$',10,13
    MSG_IN8   DB 10,13,'Enter 8-bit Number (2 hex digits): $'
    MSG_EVEN  DB 10,13,'Result: The given number is EVEN.$'
    MSG_ODD   DB 10,13,'Result: The given number is ODD.$'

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

    ; Test LSB (Bit 0): 0 = Even, 1 = Odd
    TEST AL, 01H
    JNZ IS_ODD

    ; If ZF = 1 (LSB is 0), number is even
    LEA DX, MSG_EVEN
    MOV AH, 09H
    INT 21H
    JMP EXIT_PROG

IS_ODD:
    LEA DX, MSG_ODD
    MOV AH, 09H
    INT 21H

EXIT_PROG:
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

END MAIN