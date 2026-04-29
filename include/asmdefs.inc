; Platform glue for NASM sources.
; The public C names differ between ELF/Linux and Mach-O/macOS:
;   Linux:  ft_strlen
;   macOS: _ft_strlen

%ifndef ASMLIB_ASMDEFS_INC
%define ASMLIB_ASMDEFS_INC

%ifdef MACOS
    %define C_SYM(name) _ %+ name
    %define EXT_MALLOC _malloc
    %define EXT_ERRNO ___error
    %define SYS_READ 0x02000003
    %define SYS_WRITE 0x02000004

    %macro CALL_EXTERN 1
        call %1
    %endmacro
%else
    %ifdef LINUX
        %define C_SYM(name) name
        %define EXT_MALLOC malloc
        %define EXT_ERRNO __errno_location
        %define SYS_READ 0
        %define SYS_WRITE 1

        %macro CALL_EXTERN 1
            call %1 wrt ..plt
        %endmacro
    %else
        %error "Define either MACOS or LINUX when assembling asmlib."
    %endif
%endif

%endif
