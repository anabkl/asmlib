%include "asmdefs.inc"

section .text
global C_SYM(ft_strrchr)

; char *ft_strrchr(const char *s, int c)
; rdi = string cursor
; sil = target character
; al  = stable target byte
; cl  = current byte
; rdx = latest matching pointer, or NULL
; rax = final result
C_SYM(ft_strrchr):
    mov     al, sil
    xor     rdx, rdx

.scan:
    mov     cl, [rdi]
    cmp     cl, al
    jne     .check_end
    mov     rdx, rdi

.check_end:
    test    cl, cl
    je      .done
    inc     rdi
    jmp     .scan

.done:
    mov     rax, rdx
    ret
