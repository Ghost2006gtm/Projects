.MODEL SMALL
.STACK 100H

.DATA
    MSG_TITLE DB 10,13,'=== 2x2 MATRIX ADDITION & SUBTRACTION ===$',10,13
    MSG_MA    DB 10,13,'--- Enter Matrix A (4 elements, 2 hex digits each) ---$',10,13
    MSG_MB    DB 10,13,'--- Enter Matrix B (4 elements, 2 hex digits each) ---$',10,13
    MSG_ELEM  DB 10,13,'Enter Element: $'
    MSG_ADD   DB 10,13,10,13,'Matrix Addition (A + B):$',10,13
    MSG_SUB   DB 10,13,10,13,'Matrix Subtraction (A - B):$',10,13
    NEWLINE   DB 10,13,'$'
    SPACE     DB '  $'

    MAT_A     DB 4 DUP(?)
    MAT_B     DB 4 DUP(?)
    MAT_ADD   DB 4 DUP(?)
    MAT_SUB   DB 4 DUP(?)

.CODE
MAIN PROC
    MOV AX, @DATA
    MOV DS, AX

    LEA DX, MSG_TITLE
    MOV AH, 09H
    INT 21H

    ; Input Matrix A
    LEA DX, MSG_MA
    MOV AH, 09H
    INT 21H
    MOV CX, 4
    LEA SI, MAT_A
IN_A:
    LEA DX, MSG_ELEM
    MOV AH, 09H
    INT 21H
    CALL INPUT_HEX_8
    MOV [SI], AL
    INC SI
    LOOP IN_A

    ; Input Matrix B
    LEA DX, MSG_MB
    MOV AH, 09H
    INT 21H
    MOV CX, 4
    LEA SI, MAT_B
IN_B:
    LEA DX, MSG_ELEM
    MOV AH, 09H
    INT 21H
    CALL INPUT_HEX_8
    MOV [SI], AL
    INC SI
    LOOP IN_B

    ; Matrix Addition & Subtraction Loop
    MOV CX, 4
    MOV SI, 0
MAT_OPS:
    ; Add
    MOV AL, MAT_A[SI]
    ADD AL, MAT_B[SI]
    MOV MAT_ADD[SI], AL

    ; Sub
    MOV AL, MAT_A[SI]
    SUB AL, MAT_B[SI]
    MOV MAT_SUB[SI], AL

    INC SI
    LOOP MAT_OPS

    ; Display Matrix Addition Result
    LEA DX, MSG_ADD
    MOV AH, 09H
    INT 21H
    LEA BX, MAT_ADD
    CALL PRINT_2X2_MATRIX

    ; Display Matrix Subtraction Result
    LEA DX, MSG_SUB
    MOV AH, 09H
    INT 21H
    LEA BX, MAT_SUB
    CALL PRINT_2X2_MATRIX

    MOV AH, 4CH
    INT 21H
MAIN ENDP

; =============================================================
; HELPER PROCEDURES
; =============================================================

PRINT_2X2_MATRIX PROC
    ; Row 1
    MOV AL, [BX]
    CALL PRINT_HEX_8
    LEA DX, SPACE
    MOV AH, 09H
    INT 21H
    MOV AL, [BX+1]
    CALL PRINT_HEX_8
    LEA DX, NEWLINE
    MOV AH, 09H
    INT 21H

    ; Row 2
    MOV AL, [BX+2]
    CALL PRINT_HEX_8
    LEA DX, SPACE
    MOV AH, 09H
    INT 21H
    MOV AL, [BX+3]
    CALL PRINT_HEX_8
    LEA DX, NEWLINE
    MOV AH, 09H
    INT 21H
    RET
PRINT_2X2_MATRIX ENDP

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