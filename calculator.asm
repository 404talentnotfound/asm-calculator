%include 'itoa.asm'
global _start

print:
    push eax
    push ebx

    mov eax, 4
    mov ebx, 0
    int 0x80

    pop ebx
    pop eax
    ret

; set string addr on eax
; result is stored on ecx
atoi:
    xor ecx, ecx

    .loop:
        movzx ebx, byte [eax]
        inc eax
    
        cmp ebx, '0'
        jl .exit

        cmp ebx, '9'
        jg .exit

        sub ebx, '0'
        imul ecx, 10
        add ecx, ebx
        jmp .loop

    .exit:
        ret

_start:
    jmp get_first_number

get_first_number:
    .prompt:
        mov ecx, first
        mov edx, first_len
        call print

        mov eax, 3
        mov ebx, 0
        mov ecx, num1
        mov edx, 25
        int 0x80

        mov eax, num1
        call atoi

        cmp ecx, 0
        je .retry

        jmp .finish

    .retry:
        mov ecx, invalid_input
        mov edx, invalid_input_len
        call print

        jmp .prompt

    .finish:
        mov [num1], ecx
        jmp get_second_number

get_second_number:
    .prompt:
        mov ecx, second
        mov edx, second_len
        call print

        mov eax, 3
        mov ebx, 0
        mov ecx, num2
        mov edx, 25
        int 0x80

        mov eax, num2
        call atoi

        cmp ecx, 0
        je .retry

        jmp .finish

    .retry:
        mov ecx, invalid_input
        mov edx, invalid_input_len
        call print

        jmp .prompt

    .finish:
        mov [num2], ecx
        jmp get_operation

get_operation:
    .prompt:
        mov ecx, operation_prompt
        mov edx, operation_prompt_len
        call print

        mov eax, 3
        mov ebx, 0
        mov ecx, operation
        mov edx, 2
        int 0x80
        
        jmp calculate

    .retry:
        mov ecx, invalid_input
        mov edx, invalid_input_len
        call print

        jmp .prompt

calculate:
    movzx edx, byte [operation]

    mov eax, [num1]
    mov ecx, [num2]
    
    cmp edx, '+'
    je .add

    cmp edx, '-'
    je .sub

    cmp edx, '*'
    je .mul

    cmp edx, '/'
    je .div

    jmp get_operation.retry

    .add:
        xor edx, edx
        add eax, ecx
        jmp print_result

    .sub:
        xor edx, edx
        sub eax, ecx
        jmp print_result

    .mul:
        xor edx, edx
        mul eax, ecx
        jmp print_result

    .div:
        xor edx, edx
        div ecx
        jmp print_result

; edx should contain a potential remainder or equal 0
print_result:
    push edx

    mov ecx, result_string
    mov edx, result_string_len
    call print

    pop edx

    .print_whole_number:
        mov ebx, result
        mov ecx, 10
        call _itoa

        push edx
    
        mov ecx, result
        mov edx, 250
        call print
        
        pop edx

        cmp edx, 0
        je .finish

    .print_decimals:
        mov eax, edx
        xor edx, edx
        mul eax, 100

        mov ecx, [num2]
        mul ecx, 10

        div ecx

        mov ebx, result_decimal
        mov ecx, 10
        call _itoa

        mov ecx, dot
        mov edx, 1
        call print

        mov ecx, result_decimal
        mov edx, 250
        call print

        mov ecx, decimal_rounded
        mov edx, decimal_rounded_len
        call print

    .finish:
        mov ecx, newline
        mov edx, 1
        call print

        jmp quit

quit:
    mov eax, 1
    mov ebx, 0
    int 0x80

section .bss
    num1: resb 25
    num2: resb 25
    operation: resb 2
    result: resb 250
    result_decimal: resb 250

section .data
    first: db "Enter the first number: "
    first_len equ $-first

    second: db "Enter the second number: "
    second_len equ $-second

    operation_prompt: db "Enter the operation (+|-|*|/): "
    operation_prompt_len equ $-operation_prompt

    invalid_input: db "Invalid input!!", 10
    invalid_input_len equ $-invalid_input

    result_string: db "The result is "
    result_string_len equ $-result_string

    decimal_rounded: db " (rounded)"
    decimal_rounded_len equ $-decimal_rounded

    dot: db "."
    newline: db 10