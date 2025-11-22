
segment .data

operation_text db `Enter operation: (+, -, *, /)\n`, 0
operation_text_len equ $ - operation_text

enter_num db "Enter number: ",0
enter_num_len equ $ - enter_num

result_text db "Final result: %d",0
invalid_op db "Invalid operator",0
division_zero db "Division by zero",0

segment .bss
input_buffer: resb 64 

segment .text
extern printf
extern ExitProcess
extern Sleep
extern atoi
extern GetStdHandle
extern WriteConsoleA
extern ReadConsoleA

global main
global get_input

get_input:
    sub rsp, 40

    mov r11, rcx ; save format in r11
    mov r12, rdx ; save format_size in r12
    
    mov rcx, -11 ; set rcx as STD_OUTPUT_HANDLE 
    call GetStdHandle 
    mov r8, rax ; save HANDLE into r8
    
    mov rcx, -10 ; set rcx as STD_INPUT_HANDLE 
    call GetStdHandle
    mov r13, rax ; save HANDLE into 13
    
    mov r10, rdx ; save format_size into r10

    mov rcx, r8 ; set HANDLE as arg1 (STD_OUTPUT_HANDLE)
    mov rdx, r11 ; set format as arg2
    mov r8, r12 ; set format_size as arg3
    lea r9, [rsp+32] ; save lpNumberOfCharsWritten to rsp+32
    mov qword [rsp+32], 0 ; set lpReserved to 0
    call WriteConsoleA

    mov rcx, r13 ; set HANDLE as arg1 (STD_INPUT_HANDLE)
    lea rdx, [rel input_buffer]
    mov r8, 63 ; set nNumberOfCharsToRead to 63 
    lea r9, [rsp+32] ; save lpNumberOfCharsRead to rsp+32
    mov qword [rsp+32], 0 ; set lpReserved to 0
    call ReadConsoleA
    
    lea rax, [rel input_buffer] ; save buffer into rax

    add rsp, 40 
    ret

main:
    sub rsp, 40 ; alloc stack mem

    lea rcx, [rel operation_text] ; push format arg
    mov rdx, operation_text_len ; push format_size arg
    call get_input 
    mov r14b, [rax] ; save first char into al

    ; check if operator is valid
    cmp r14b, 43 ; +
    jz input_handler
    cmp r14b, 45 ; -
    jz input_handler
    cmp r14b, 42 ; *
    jz input_handler
    cmp r14b, 47 ; /
    jz input_handler

    mov rcx, invalid_op ; push string
    call printf
    jmp return ; jump to return

input_handler:
    lea rcx, [rel enter_num] ; push format arg
    mov rdx, enter_num_len ; push format_size arg
    call get_input 

    mov rcx, rax ; push string from get_input into rcx
    call atoi 
    mov rbx, rax ; save int to rbx
    
    lea rcx, [rel enter_num] ; push format arg
    mov rdx, enter_num_len ; push format_size arg
    call get_input

    mov rcx, rax ; push string from get_input into rcx
    call atoi 

    ; jump to operator 
    cmp r14b, 43 ; +
    jz add
    cmp r14b, 45 ; -
    jz sub
    cmp r14b, 42 ; *
    jz multiply
    cmp r14b, 47 ; /
    jz division

add:
    add rax, rbx ; add rax with rbx
    jmp result
sub:
    sub rbx, rax ; sub rbx with rax 
    mov rax, rbx ; move result into rax
    jmp result

multiply:
    imul rax, rbx ; multiply rax with rbx
    jmp result
division: ; check if rbx or rbx is 0
    cmp rax, 0
    jz division_error
    cmp rbx, 0
    jz division_error

    mov rcx, rax ; save second number in rcx
    mov rax, rbx ; save first number in rax 
    cqo ; sign extend rax into rdx:rax                
    idiv rcx 

    jmp result
division_error:

    mov rcx, division_zero ; push string
    mov rdx, rax ; push result
    call printf
    jmp return
result:
    mov rcx, result_text ; push string
    mov rdx, rax ; push result
    call printf
    jmp return ; jump to return

return:
    mov rcx, 0
    call ExitProcess

    add rsp, 40 ; free stack 

    ret
