# 8086 Microprocessor Assembly (`.asm`) Guide

A comprehensive guide to the **Intel 8086 Assembly** programs implemented in this repository. These programs target **MASM / TASM / emu8086** using the `.MODEL SMALL` memory model and standard **DOS `INT 21H`** interrupts for console I/O.

---

## Program Structure & Conventions

Most standalone programs in this folder follow the standard 8086 DOS `.MODEL SMALL` template:

```asm
.MODEL SMALL
.STACK 100H

.DATA
    ; String messages (terminated with '$') and variables (DB / DW)

.CODE
MAIN PROC
    MOV AX, @DATA
    MOV DS, AX
    ; ... program logic ...
    MOV AH, 4CH
    INT 21H
MAIN ENDP
END MAIN
```

### Common DOS `INT 21H` Services Used
| `AH` Value | Purpose | Key Registers |
| :--- | :--- | :--- |
| `01H` | Read single character with echo | Output in `AL` |
| `02H` | Display single character | Input in `DL` |
| `09H` | Display `$`-terminated string | Offset in `DX` |
| `0AH` | Buffered string input | Buffer offset in `DX` (`[0]` = max, `[1]` = actual length, `[2..]` = chars) |
| `4CH` | Terminate program and return to DOS | Return code in `AL` |

---

## How to Assemble and Run

### Option 1: MASM / TASM in DOSBox
```bat
masm filename.asm;
link filename.obj;
filename.exe
```
*(Or with TASM: `tasm filename.asm` → `tlink filename.obj` → `filename.exe`)*

### Option 2: emu8086
1. Open any `.asm` file in **emu8086**.
2. Click **Emulate** → **Run**.
3. Enter hexadecimal or string inputs as prompted in the console window.

---

## Program Catalog

### 1. Arithmetic & Expressions
| File | Description |
| :--- | :--- |
| [addition_subtraction.asm](./programs/addition_subtraction.asm) | Performs 8-bit and 16-bit addition and subtraction on hex inputs. |
| [add_sub_8_16.asm](./programs/add_sub_8_16.asm) | Alternate implementation of 8-bit and 16-bit addition and subtraction. |
| [32bit_addition_subtraction.asm](./programs/32bit_addition_subtraction.asm) | Adds and subtracts two 32-bit hex numbers using `ADD`/`ADC` and `SUB`/`SBB`. |
| [multibyte_addition_subtraction.asm](./programs/multibyte_addition_subtraction.asm) | Multi-byte addition and subtraction (1 to 8 bytes) propagating carry/borrow across bytes. |
| [8bit_multiplication.asm](./programs/8bit_multiplication.asm) | Multiplies two 8-bit hex numbers using `MUL`, producing a 16-bit result in `AX`. |
| [8bit_multiplication-1.asm](./programs/8bit_multiplication-1.asm) | Variant of 8-bit multiplication producing a 16-bit result. |
| [16bit_multiplication.asm](./programs/16bit_multiplication.asm) | Multiplies two 16-bit hex numbers, producing a 32-bit result in `DX:AX`. |
| [mul_by_rot_add.asm](./programs/mul_by_rot_add.asm) | 8-bit multiplication implemented via shift/rotate and add (without `MUL`). |
| [division_of_16by8bit.asm](./programs/division_of_16by8bit.asm) | Divides a 16-bit dividend by an 8-bit divisor (`DIV`), outputting 8-bit quotient and remainder. |
| [division_of_32by16bit.asm](./programs/division_of_32by16bit.asm) | Divides a 32-bit dividend (`DX:AX`) by a 16-bit divisor, outputting 16-bit quotient and remainder. |
| [arithmetic_expressions.asm](./programs/arithmetic_expressions.asm) | Evaluates expressions such as `(a + b) * (c + d)` and `(a * b) + (c * d)` from 8-bit inputs. |

---

### 2. Bitwise, Logic & Number Properties
| File | Description |
| :--- | :--- |
| [ones_complement.asm](./programs/ones_complement.asm) | Computes the 1's complement (`NOT`) of 8-bit and 16-bit numbers. |
| [twos_complement.asm](./programs/twos_complement.asm) | Computes the 2's complement (`NEG`) of 8-bit and 16-bit numbers. |
| [masking_4bit.asm](./programs/masking_4bit.asm) | Masks lower/upper nibbles of an 8-bit number using `AND F0H` and `AND 0FH`. |
| [masking_8bit.asm](./programs/masking_8bit.asm) | Masks lower/upper bytes of a 16-bit number using `AND FF00H` and `AND 00FFH`. |
| [shift_8bit.asm](./programs/shift_8bit.asm) | Performs logical left (`SHL`) and right (`SHR`) shifts on an 8-bit number by 1–7 bits. |
| [shift_16bit.asm](./programs/shift_16bit.asm) | Performs logical left (`SHL`) and right (`SHR`) shifts on a 16-bit number by 1–9 bits. |
| [even_or_odd.asm](./programs/even_or_odd.asm) | Checks whether an 8-bit number is even or odd by testing the LSB (`TEST AL, 01H` / `ROR`). |

---

### 3. Series, Recursion, Arrays & Matrices
| File | Description |
| :--- | :--- |
| [fibonacci.asm](./programs/fibonacci.asm) | Generates and prints the first *n* (1–9) terms of the Fibonacci series. |
| [factorial_with_recurrsion.asm](./programs/factorial_with_recurrsion.asm) | Computes `N!` (for `N` = 0–8) recursively using stack frames (`CALL` / `PUSH` / `POP`). |
| [sum_of_series.asm](./programs/sum_of_series.asm) | Sums a series of 8-bit numbers (16-bit total) and 16-bit numbers (32-bit total). |
| [smallest_largest_number.asm](./programs/smallest_largest_number.asm) | Finds the minimum and maximum 8-bit elements in an array. |
| [sorting.asm](./programs/sorting.asm) | Sorts an array of 8-bit numbers in both ascending and descending order. |
| [matrix_add_sub.asm](./programs/matrix_add_sub.asm) | Performs element-wise addition (`A + B`) and subtraction (`A - B`) of two 2×2 matrices. |

---

### 4. String Manipulation
| File | Description |
| :--- | :--- |
| [copy_string.asm](./programs/copy_string.asm) | Copies a source string into a destination buffer. |
| [reverse_string.asm](./programs/reverse_string.asm) | Calculates string length (hex) and prints the reversed string. |
| [change_case.asm](./programs/change_case.asm) | Toggles uppercase/lowercase characters in an input string. |
| [concat_compare.asm](./programs/concat_compare.asm) | Compares two strings for equality and concatenates them (`Str1 + Str2`). |
| [palindrome.asm](./programs/palindrome.asm) | Checks whether an input string is a palindrome. |
| [search_string.asm](./programs/search_string.asm) | Searches for a substring inside a main string and reports the 0-based hex index. |
| [occurances.asm](./programs/occurances.asm) | Counts the number of occurrences (in hex) of a substring within a main string. |

---

### 5. Utilities & Hardware I/O Snippets
| File | Description |
| :--- | :--- |
| [helper.asm](./programs/helper.asm) | Reusable hex input/output procedures (`INPUT_HEX_8`, `READ_HEX_CHAR`, etc.). |
| [temp.asm](./programs/temp.asm) | Low-level 8255 PPI / kit port I/O snippet (`OUT 30/31/32/33`, `IN AL, 31`, `DELAY` loop). |
