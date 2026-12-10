section .data
; Main menu text shown to the user (includes newline characters)
menu_msg db "Shape Generation System",10, \
          "1. Rectangle",10, \
          "2. Square",10, \
          "3. Triangle",10, \
          "4. Circle",10, \
          "5. Exit",10, \
          "Choose a shape (1-5): ",0
menu_len equ $-menu_msg

; Prompts for shape parameters (single digit 1-9 expected)
rect_prompt_w db "Enter rectangle width (1-9): ",0
rect_prompt_w_len equ $-rect_prompt_w

rect_prompt_h db "Enter rectangle height (1-9): ",0
rect_prompt_h_len equ $-rect_prompt_h

square_prompt db "Enter square size (1-9): ",0
square_prompt_len equ $-square_prompt

tri_prompt db "Enter triangle height (1-9): ",0
tri_prompt_len equ $-tri_prompt

circle_prompt db "Enter circle radius (1-9): ",0
circle_prompt_len equ $-circle_prompt

; Message shown when input is invalid
invalid_choice db "Invalid input or selection. Try again.",10,0
invalid_choice_len equ $-invalid_choice

; Single newline byte
newline db 10,0
newline_len equ $-newline

; Unified visual tokens: star now includes a trailing space for nicer alignment ("* ")
; space is used to draw empty area (two spaces keeps approximate square ratio)
star db "* ",0         ; unified star style for all shapes
space db "  ",0        ; two spaces for proportion

section .bss
choice resb 2      ; store user selection (char + newline)
input resb 2       ; generic single-char input buffer (char + newline)
rect_w resb 1      ; rectangle width (numeric, 1..9 stored as byte)
rect_h resb 1      ; rectangle height
sq_size resb 1     ; square size
tri_height resb 1  ; triangle height
radius resb 1      ; circle radius
diameter resb 1    ; computed diameter (radius*2 + 1)

section .text
global _start

; ======================================
; MAIN ENTRY
; ======================================
_start:

menu:
    ; Print the menu to stdout
    mov eax, 4
    mov ebx, 1
    mov ecx, menu_msg
    mov edx, menu_len
    int 0x80

    ; Read shape choice (we read 2 bytes: expected char + newline)
    ; The code enforces that exactly one visible character was entered followed by newline.
    mov eax, 3
    mov ebx, 0
    mov ecx, choice
    mov edx, 2
    int 0x80

    ; If second byte is not newline, user typed extra characters -> flush rest + error
    cmp byte [choice+1], 10     ; check second byte is newline
    jne flush_input             ; if not, flush buffer to keep stdin clean

    ; Dispatch based on first character of choice
    mov al, [choice]
    cmp al, '1'
    je input_rectangle
    cmp al, '2'
    je input_square
    cmp al, '3'
    je input_triangle
    cmp al, '4'
    je input_circle
    cmp al, '5'
    je exit_program
    jmp invalid_input

; ======================================
; Rectangle Input
; ======================================
input_rectangle:
    mov eax, 4
    mov ebx, 1
    mov ecx, rect_prompt_w
    mov edx, rect_prompt_w_len
    int 0x80

    ; Read width (expect single char + newline)
    mov eax, 3
    mov ebx, 0
    mov ecx, input
    mov edx, 2
    int 0x80
    cmp byte [input+1], 10     ; ensure input is exactly one char + newline
    jne flush_input            ; otherwise flush and treat as invalid

    mov al, [input]
    cmp al, '1'
    jb invalid_input           ; below '1' -> invalid
    cmp al, '9'
    ja invalid_input           ; above '9' -> invalid
    sub al, '0'                ; convert ASCII to numeric value 1..9
    mov [rect_w], al

    ; Prompt for rectangle height
    mov eax, 4
    mov ebx, 1
    mov ecx, rect_prompt_h
    mov edx, rect_prompt_h_len
    int 0x80

    mov eax, 3
    mov ebx, 0
    mov ecx, input
    mov edx, 2
    int 0x80
    cmp byte [input+1], 10
    jne flush_input

    mov al, [input]
    cmp al, '1'
    jb invalid_input
    cmp al, '9'
    ja invalid_input
    sub al, '0'
    mov [rect_h], al

    jmp draw_rectangle

; ======================================
; Square Input
; ======================================
input_square:
    mov eax, 4
    mov ebx, 1
    mov ecx, square_prompt
    mov edx, square_prompt_len
    int 0x80

    mov eax, 3
    mov ebx, 0
    mov ecx, input
    mov edx, 2
    int 0x80
    cmp byte [input+1], 10
    jne flush_input

    mov al, [input]
    cmp al, '1'
    jb invalid_input
    cmp al, '9'
    ja invalid_input
    sub al, '0'
    mov [sq_size], al
    jmp draw_square

; ======================================
; Triangle Input
; ======================================
input_triangle:
    mov eax, 4
    mov ebx, 1
    mov ecx, tri_prompt
    mov edx, tri_prompt_len
    int 0x80

    mov eax, 3
    mov ebx, 0
    mov ecx, input
    mov edx, 2
    int 0x80
    cmp byte [input+1], 10
    jne flush_input

    mov al, [input]
    cmp al, '1'
    jb invalid_input
    cmp al, '9'
    ja invalid_input
    sub al, '0'
    mov [tri_height], al

    jmp draw_triangle

; ======================================
; Circle Input
; ======================================
input_circle:
    mov eax, 4
    mov ebx, 1
    mov ecx, circle_prompt
    mov edx, circle_prompt_len
    int 0x80

    mov eax, 3
    mov ebx, 0
    mov ecx, input
    mov edx, 2
    int 0x80
    cmp byte [input+1], 10
    jne flush_input

    mov al, [input]
    cmp al, '1'
    jb invalid_input
    cmp al, '9'
    ja invalid_input
    sub al, '0'
    mov [radius], al

    jmp draw_circle

; ======================================
; Draw Rectangle
; ======================================
draw_rectangle:
    movzx ecx, byte [rect_h]  ; rows counter in ecx (zero-extends from byte)
rect_row:
    push ecx                  ; save outer counter
    movzx ecx, byte [rect_w]  ; inner counter = width
rect_col:
    push ecx                  ; save inner counter for loop instruction
    mov eax, 4
    mov ebx, 1
    mov ecx, star             ; prints "* " (2 bytes)
    mov edx, 2
    int 0x80
    pop ecx
    loop rect_col             ; decrements ecx and jumps if not zero

    ; print newline at end of row
    mov eax, 4
    mov ebx, 1
    mov ecx, newline
    mov edx, 1
    int 0x80

    pop ecx
    loop rect_row             ; outer loop over rows

    jmp menu

; ======================================
; Draw Square
; ======================================
draw_square:
    movzx ecx, byte [sq_size]
sq_row:
    push ecx
    movzx ecx, byte [sq_size]
sq_col:
    push ecx
    mov eax, 4
    mov ebx, 1
    mov ecx, star
    mov edx, 2
    int 0x80
    pop ecx
    loop sq_col

    mov eax, 4
    mov ebx, 1
    mov ecx, newline
    mov edx, 1
    int 0x80

    pop ecx
    loop sq_row

    jmp menu

; ======================================
; Draw Triangle
; ======================================
draw_triangle:
    mov esi, 1
    movzx ebp, byte [tri_height]

triangle_outer:
    mov edi, esi
triangle_inner:
    mov eax, 4
    mov ebx, 1
    mov ecx, star
    mov edx, 2
    int 0x80
    dec edi
    jnz triangle_inner        ; loop until we've printed 'esi' stars

    ; newline after each row
    mov eax, 4
    mov ebx, 1
    mov ecx, newline
    mov edx, 1
    int 0x80

    inc esi
    cmp esi, ebp
    jle triangle_outer        ; continue until esi > height

    jmp menu

; ======================================
; Draw Circle
; ======================================
draw_circle:
    mov al, [radius]
    add al, [radius]    ; al = radius + radius
    inc al              ; diameter = r*2 + 1 (keeps symmetric center)
    mov [diameter], al

    mov esi, 0          ; row index

circle_row:
    mov al, [diameter]
    cmp esi, eax
    jge circle_done     ; finished all rows

    mov edi, 0          ; column index
circle_col:
    mov al, [diameter]
    cmp edi, eax
    jge circle_newline

    ; compute dx^2 + dy^2 and compare with r^2
    movzx ebx, byte [radius]

    mov eax, esi
    sub eax, ebx
    imul eax, eax       ; eax = (row - r)^2

    mov edx, edi
    sub edx, ebx
    imul edx, edx       ; edx = (col - r)^2

    add eax, edx        ; eax = dx^2 + dy^2
    mov edx, ebx
    imul edx, ebx       ; edx = r^2
    cmp eax, edx
    jg circle_space     ; if > r^2, print space

    ; otherwise print star
    mov eax, 4
    mov ebx, 1
    mov ecx, star
    mov edx, 2
    int 0x80
    jmp circle_next

circle_space:
    mov eax, 4
    mov ebx, 1
    mov ecx, space
    mov edx, 2
    int 0x80

circle_next:
    inc edi
    jmp circle_col

circle_newline:
    mov eax, 4
    mov ebx, 1
    mov ecx, newline
    mov edx, 1
    int 0x80

    inc esi
    jmp circle_row

circle_done:
    jmp menu

; ======================================
; Flush remaining input from buffer
; ======================================
flush_input:
    ; Read and discard bytes from stdin until newline or EOF
.flush_loop:
    mov eax, 3          ; sys_read
    mov ebx, 0          ; stdin
    mov ecx, input
    mov edx, 1
    int 0x80
    cmp eax, 0          ; EOF?
    je invalid_input
    cmp byte [input], 10 ; newline?
    je invalid_input
    jmp .flush_loop

; ======================================
; Invalid Input
; ======================================
invalid_input:
    mov eax, 4
    mov ebx, 1
    mov ecx, invalid_choice
    mov edx, invalid_choice_len
    int 0x80
    jmp menu

; ======================================
; Exit
; ======================================
exit_program:
    ; exiting program
    mov eax, 1
    xor ebx, ebx
    int 0x80
