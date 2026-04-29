%include "asmdefs.inc"

section .text
global C_SYM(ft_atoi)

; int ft_atoi(const char *nptr)
; rdi = input string cursor
; rax = accumulated numeric value and return value
; rcx = current character
; r8  = sign, either 1 or -1
C_SYM(ft_atoi):
    xor     rax, rax
    mov     r8, 1

.skip_space:
    movzx   ecx, byte [rdi]
    cmp     cl, ' '
    je      .advance_space
    cmp     cl, 9
    jb      .read_sign
    cmp     cl, 13
    jbe     .advance_space
    jmp     .read_sign

.advance_space:
    inc     rdi
    jmp     .skip_space

.read_sign:
    cmp     cl, '-'
    je      .negative
    cmp     cl, '+'
    je      .positive
    jmp     .digits

.negative:
    mov     r8, -1
    inc     rdi
    jmp     .digits

.positive:
    inc     rdi

.digits:
    movzx   ecx, byte [rdi]
    cmp     cl, '0'
    jb      .finish
    cmp     cl, '9'
    ja      .finish
    imul    rax, rax, 10
    sub     ecx, '0'
    add     rax, rcx
    inc     rdi
    jmp     .digits

.finish:
    imul    rax, r8
    ret
