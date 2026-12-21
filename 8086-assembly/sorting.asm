.MODEL SMALL
.STACK 100H

.DATA
    MSG_TITLE DB 10,13,'=== ASCENDING & DESCENDING SORT ===$',10,13
    MSG_LEN   DB 10,13,'Enter count of elements (1 to 9): $'
    MSG_IN    DB 10,13,'Enter element (2 hex digits): $'
    MSG_ASC   DB 10,13,'Ascending Order  : $'
    MSG_DESC  DB 10,13,'Descending Order : $'
    SPACE     DB ' $'

    LEN       DW ?
    ARR_ASC   DB 16 DUP(?)
    ARR_DESC  DB 16 DUP(?)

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

    ; Read array elements into ARR_ASC and duplicate to ARR_DESC
    MOV CX, LEN
    LEA SI, ARR_ASC
    LEA DI, ARR_DESC
READ_ARRAY:
    LEA DX, MSG_IN
    MOV AH, 09H
    INT 21H
    CALL INPUT_HEX_8
    MOV [SI], AL
    MOV [DI], AL
    INC SI
    INC DI
    LOOP READ_ARRAY

    ; Check if sorting is needed (N > 1)
    MOV AX, LEN
    CMP AX, 1
    JBE DISPLAY_ALL

    ; ---------------------------------------------------------
    ; BUBBLE SORT - ASCENDING ORDER
    ; ---------------------------------------------------------
    MOV CX, LEN
    DEC CX                   ; Outer loop counter = N - 1
OUTER_ASC:
    PUSH CX
    LEA SI, ARR_ASC
    MOV CX, LEN
    DEC CX                   ; Inner loop counter = N - 1
INNER_ASC:
    MOV AL, [SI]
    MOV BL, [SI+1]
    CMP AL, BL
    JBE NO_SWAP_ASC
    ; Swap elements
    MOV [SI], BL
    MOV [SI+1], AL
NO_SWAP_ASC:
    INC SI
    LOOP INNER_ASC
    POP CX
    LOOP OUTER_ASC

    ; ---------------------------------------------------------
    ; BUBBLE SORT - DESCENDING ORDER
    ; ---------------------------------------------------------
    MOV CX, LEN
    DEC CX                   ; Outer loop counter = N - 1
OUTER_DESC:
    PUSH CX
    LEA SI, ARR_DESC
    MOV CX, LEN
    DEC CX                   ; Inner loop counter = N - 1
INNER_DESC:
    MOV AL, [SI]
    MOV BL, [SI+1]
    CMP AL, BL
    JAE NO_SWAP_DESC
    ; Swap elements
    MOV [SI], BL
    MOV [SI+1], AL
NO_SWAP_DESC:
    INC SI
    LOOP INNER_DESC
    POP CX
    LOOP OUTER_DESC

DISPLAY_ALL:
    ; Display Ascending Array
    LEA DX, MSG_ASC
    MOV AH, 09H
    INT 21H
    MOV CX, LEN
    LEA SI, ARR_ASC
PRINT_ASC_LOOP:
    MOV AL, [SI]
    CALL PRINT_HEX_8
    CALL PRINT_SPACE
    INC SI
    LOOP PRINT_ASC_LOOP

    ; Display Descending Array
    LEA DX, MSG_DESC
    MOV AH, 09H
    INT 21H
    MOV CX, LEN
    LEA SI, ARR_DESC
PRINT_DESC_LOOP:
    MOV AL, [SI]
    CALL PRINT_HEX_8
    CALL PRINT_SPACE
    INC SI
    LOOP PRINT_DESC_LOOP

    MOV AH, 4CH
    INT 21H
MAIN ENDP

; =============================================================
; HELPER PROCEDURES
; =============================================================

PRINT_SPACE PROC
    PUSH DX
    PUSH AX
    LEA DX, SPACE
    MOV AH, 09H
    INT 21H
    POP AX
    POP DX
    RET
PRINT_SPACE ENDP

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