%include "asmdefs.inc"

section .text
global C_SYM(ft_strdup)
extern EXT_MALLOC

; char *ft_strdup(const char *s)
; rdi = source string on entry
; rbx = saved source pointer, preserved because it is callee-saved
; rcx = length counter, then copy index
; rax = malloc result and final duplicate pointer
; dl  = byte being copied
C_SYM(ft_strdup):
    push    rbp
    mov     rbp, rsp
    push    rbx

    mov     rbx, rdi
    xor     rcx, rcx

.measure:
    cmp     byte [rbx + rcx], 0
    je      .allocate
    inc     rcx
    jmp     .measure

.allocate:
    lea     rdi, [rcx + 1]
    sub     rsp, 8
    CALL_EXTERN EXT_MALLOC
    add     rsp, 8

    test    rax, rax
    je      .done

    mov     rdi, rax
    xor     rcx, rcx

.copy:
    mov     dl, [rbx + rcx]
    mov     [rdi + rcx], dl
    test    dl, dl
    je      .done
    inc     rcx
    jmp     .copy

.done:
    pop     rbx
    pop     rbp
    ret
