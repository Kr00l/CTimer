; CTimer.cls model assembler source X64
BITS 64
DEFAULT REL

_callback:
    sub rsp, 56                                      ; 32-byte shadow + locals, align stack
    mov [rsp + 32], rcx                              ; Save hWnd
    mov [rsp + 40], r8                               ; Save nIDEvent
    mov [rsp + 48], r9d                              ; Save dwTime
    inc dword [rel _depth]

    mov rax, [rel _ebmode]
    test rax, rax
    jz _dispatch                                     ; Compiled mode: no IDE guard
    call rax
    cmp eax, 2
    je _return                                       ; EbMode = 2: break
    test eax, eax
    jz _cancel                                       ; EbMode = 0: stopped

_dispatch:
    mov rcx, [rel _owner]
    test rcx, rcx
    jz _return
    mov r8d, [rsp + 48]
    mov eax, r8d
    sub r8d, [rel _lasttime]                         ; Unsigned DWORD modulo-2^32 delta
    mov [rel _lasttime], eax
    add [rel _elapsedtime], r8                       ; 64-bit accumulation
    mov r8, [rel _elapsedtime]
    imul r8, r8, 10000                               ; Currency scaled integer
    mov rdx, [rel _key]
    mov rax, [rcx]                                   ; ITimer VTable
    call qword [rax + 38h]                           ; Call ITimer_Timer
    jmp _return

_cancel:
    mov rax, [rel _killtimer]
    test rax, rax
    jz _return
    mov rcx, [rsp + 32]                              ; hWnd
    mov rdx, [rsp + 40]                              ; nIDEvent
    call rax                                         ; KILLTIMER
    test eax, eax
    jz _return                                       ; Do not free when failed
    mov dword [rel _freepending], 1

_return:
    dec dword [rel _depth]
    jnz _normal_return
    cmp dword [rel _freepending], 0
    je _normal_return

    mov rax, [rel _virtualfree]
    test rax, rax
    jz _normal_return                                ; Deliberate leak if missing

    lea rcx, [rel _callback]                         
    xor edx, edx
    mov r8d, 8000h
    add rsp, 56
    jmp rax                                          ; Tail jump into VIRTUALFREE

_normal_return:
    add rsp, 56
    ret

align 8, db 90h
_owner:       dq 0                                   ; PATCH_OBJECTPOINTER
_key:         dq 0                                   ; PATCH_KEY
_lasttime:    dd 0                                   ; PATCH_STARTTIME
align 8, db 90h
_elapsedtime: dq 0                                   ; PATCH_ELAPSEDTIME
_ebmode:      dq 0                                   ; PATCH_EBMODE (0 skips IDE check)
_killtimer:   dq 0                                   ; PATCH_KILLTIMER
_depth:       dd 0                                   ; PATCH_DEPTH
_freepending: dd 0                                   ; PATCH_FREEPENDING
_virtualfree: dq 0                                   ; PATCH_VIRTUALFREE