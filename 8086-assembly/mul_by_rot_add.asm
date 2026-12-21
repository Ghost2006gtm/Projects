.MODEL SMALL
.STACK 100H

.DATA
    MSG_TITLE DB 10,13,'=== MULTIPLICATION BY ROTATION & ADDITION ===$',10,13
    MSG_MAND  DB 10,13,'Enter Multiplicand (2 hex digits): $'
    MSG_PLIER DB 10,13,'Enter Multiplier   (2 hex digits): $'
    MSG_PROD  DB 10,13,'Product (16-bit result)          = $'

    MCAND     DW ?
    MPLIER    DB ?
    PRODUCT   DW 0

.CODE
MAIN PROC
    MOV AX, @DATA
    MOV DS, AX

    LEA DX, MSG_TITLE
    MOV AH, 09H
    INT 21H

    LEA DX, MSG_MAND
    MOV AH, 09H
    INT 21H
    CALL INPUT_HEX_8
    MOV AH, 0
    MOV MCAND, AX           ; Zero-extend 8-bit multiplicand to 16 bits

    LEA DX, MSG_PLIER
    MOV AH, 09H
    INT 21H
    CALL INPUT_HEX_8
    MOV MPLIER, AL

    ; ---------------------------------------------------------
    ; MULTIPLICATION ALGORITHM (Rotate & Add)
    ; Inspects 8 bits of Multiplier using ROR
    ; ---------------------------------------------------------
    MOV CX, 8
    MOV BL, MPLIER
    MOV AX, 0000H           ; AX accumulates the running product

MULT_LOOP:
    ROR BL, 1               ; Rotate multiplier right; bit moves to Carry Flag
    JNC SKIP_ADD            ; If CF = 0, do not add multiplicand
    ADD AX, MCAND           ; If CF = 1, add current multiplicand

SKIP_ADD:
    SHL MCAND, 1            ; Multiplicand shifted left for the next bit weight
    LOOP MULT_LOOP

    MOV PRODUCT, AX

    LEA DX, MSG_PROD
    MOV AH, 09H
    INT 21H
    MOV AX, PRODUCT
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