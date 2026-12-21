.MODEL SMALL
.STACK 100H

.DATA
    MSG_TITLE   DB 10,13,'=== MULTIBYTE ARITHMETIC ===$',10,13
    MSG_LEN     DB 10,13,'Enter byte count (1 to 8): $'
    MSG_NUM1    DB 10,13,'--- Enter First Number ---$',10,13
    MSG_NUM2    DB 10,13,'--- Enter Second Number ---$',10,13
    MSG_BYTE    DB 10,13,'Enter byte (2 hex digits): $'
    MSG_ADD     DB 10,13,'Multibyte Addition (A + B)    = $'
    MSG_SUB     DB 10,13,'Multibyte Subtraction (A - B) = $'

    LEN         DW ?
    ARR_A       DB 16 DUP(0)
    ARR_B       DB 16 DUP(0)
    RES_ADD     DB 16 DUP(0)
    RES_SUB     DB 16 DUP(0)

.CODE
MAIN PROC
    MOV AX, @DATA
    MOV DS, AX

    LEA DX, MSG_TITLE
    MOV AH, 09H
    INT 21H

    ; Read Byte Count
    LEA DX, MSG_LEN
    MOV AH, 09H
    INT 21H
    MOV AH, 01H
    INT 21H
    SUB AL, '0'
    MOV AH, 0
    MOV LEN, AX

    ; Read Array A
    LEA DX, MSG_NUM1
    MOV AH, 09H
    INT 21H
    MOV CX, LEN
    LEA SI, ARR_A
INPUT_A_LOOP:
    LEA DX, MSG_BYTE
    MOV AH, 09H
    INT 21H
    CALL INPUT_HEX_8
    MOV [SI], AL
    INC SI
    LOOP INPUT_A_LOOP

    ; Read Array B
    LEA DX, MSG_NUM2
    MOV AH, 09H
    INT 21H
    MOV CX, LEN
    LEA SI, ARR_B
INPUT_B_LOOP:
    LEA DX, MSG_BYTE
    MOV AH, 09H
    INT 21H
    CALL INPUT_HEX_8
    MOV [SI], AL
    INC SI
    LOOP INPUT_B_LOOP

    ; --- Multibyte Addition (from LSB to MSB) ---
    CLC
    MOV CX, LEN
    MOV BX, LEN
    DEC BX                   ; BX points to last byte (LSB)
ADD_LOOP:
    MOV AL, ARR_A[BX]
    ADC AL, ARR_B[BX]
    MOV RES_ADD[BX], AL
    DEC BX
    LOOP ADD_LOOP

    ; --- Multibyte Subtraction (from LSB to MSB) ---
    CLC
    MOV CX, LEN
    MOV BX, LEN
    DEC BX
SUB_LOOP:
    MOV AL, ARR_A[BX]
    SBB AL, ARR_B[BX]
    MOV RES_SUB[BX], AL
    DEC BX
    LOOP SUB_LOOP

    ; Print Addition Result
    LEA DX, MSG_ADD
    MOV AH, 09H
    INT 21H
    MOV CX, LEN
    LEA SI, RES_ADD
PRINT_ADD_LOOP:
    MOV AL, [SI]
    CALL PRINT_HEX_8
    INC SI
    LOOP PRINT_ADD_LOOP

    ; Print Subtraction Result
    LEA DX, MSG_SUB
    MOV AH, 09H
    INT 21H
    MOV CX, LEN
    LEA SI, RES_SUB
PRINT_SUB_LOOP:
    MOV AL, [SI]
    CALL PRINT_HEX_8
    INC SI
    LOOP PRINT_SUB_LOOP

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