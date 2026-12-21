.MODEL SMALL
.STACK 100H

.DATA
    MSG_TITLE DB 10,13,'=== FIND SMALLEST & LARGEST NUMBER ===$',10,13
    MSG_LEN   DB 10,13,'Enter count of elements (1 to 9): $'
    MSG_IN    DB 10,13,'Enter element (2 hex digits): $'
    MSG_MIN   DB 10,13,'Smallest (Minimum) Number = $'
    MSG_MAX   DB 10,13,'Largest  (Maximum) Number = $'

    LEN       DW ?
    ARR       DB 16 DUP(?)
    MIN_VAL   DB ?
    MAX_VAL   DB ?

.CODE
MAIN PROC
    MOV AX, @DATA
    MOV DS, AX

    LEA DX, MSG_TITLE
    MOV AH, 09H
    INT 21H

    ; Read array size N (single decimal digit '1'-'9')
    LEA DX, MSG_LEN
    MOV AH, 09H
    INT 21H
    MOV AH, 01H
    INT 21H
    SUB AL, '0'
    MOV AH, 0
    MOV LEN, AX

    ; Read array elements
    MOV CX, LEN
    LEA SI, ARR
READ_ARRAY:
    LEA DX, MSG_IN
    MOV AH, 09H
    INT 21H
    CALL INPUT_HEX_8
    MOV [SI], AL
    INC SI
    LOOP READ_ARRAY

    ; Initialize MIN and MAX with first element
    MOV AL, ARR[0]
    MOV MIN_VAL, AL
    MOV MAX_VAL, AL

    ; If only 1 element, skip comparison loop
    MOV CX, LEN
    DEC CX
    JZ DISPLAY_RESULTS

    ; Comparison Loop
    LEA SI, ARR + 1
CHECK_LOOP:
    MOV AL, [SI]

    ; Check for minimum
    CMP AL, MIN_VAL
    JAE CHECK_MAX
    MOV MIN_VAL, AL
    JMP NEXT_ELEM

CHECK_MAX:
    ; Check for maximum
    CMP AL, MAX_VAL
    JBE NEXT_ELEM
    MOV MAX_VAL, AL

NEXT_ELEM:
    INC SI
    LOOP CHECK_LOOP

DISPLAY_RESULTS:
    ; Print Smallest Number
    LEA DX, MSG_MIN
    MOV AH, 09H
    INT 21H
    MOV AL, MIN_VAL
    CALL PRINT_HEX_8

    ; Print Largest Number
    LEA DX, MSG_MAX
    MOV AH, 09H
    INT 21H
    MOV AL, MAX_VAL
    CALL PRINT_HEX_8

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