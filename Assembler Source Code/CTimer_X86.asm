; CTimer.cls model assembler source X86
BITS 32

_callback:
    push ebx                                         ; Preserve nonvolatile register
    call _getbase

_getbase:
    pop ebx                                          ; EBX = address of _getbase
    inc dword [ebx + _depth - _getbase]

    mov eax, [ebx + _ebmode - _getbase]
    test eax, eax
    jz _dispatch                                     ; Compiled mode: no IDE guard
    call eax
    cmp eax, 2
    je _return                                       ; EbMode = 2: break
    test eax, eax
    jz _cancel                                       ; EbMode = 0: stopped

_dispatch:
    mov ecx, [ebx + _owner - _getbase]
    test ecx, ecx
    jz _return
    mov eax, [esp + 20]                              ; DWORD dwTime
    mov edx, eax
    sub eax, [ebx + _lasttime - _getbase]            ; Unsigned DWORD modulo-2^32 delta
    mov [ebx + _lasttime - _getbase], edx
    add [ebx + _elapsedtime - _getbase], eax
    adc dword [ebx + _elapsedtime + 4 - _getbase], 0
    mov eax, [ebx + _elapsedtime - _getbase]
    mov edx, [ebx + _elapsedtime + 4 - _getbase]
    push edx                                         ; 64-bit accumulation
    mov ecx, 10000
    mul ecx
    pop ecx
    imul ecx, ecx, 10000
    add edx, ecx                                     ; Currency scaled integer
    push edx
    push eax
    push dword [ebx + _key - _getbase]
    mov ecx, [ebx + _owner - _getbase]
    push ecx
    mov eax, [ecx]                                   ; ITimer VTable
    call dword [eax + 1Ch]                           ; Call ITimer_Timer
    jmp _return

_cancel:
    push dword [esp + 16]                            ; nIDEvent
    push dword [esp + 12]                            ; hWnd
    mov eax, [ebx + _killtimer - _getbase]
    test eax, eax
    jz _skipkill
    call eax                                         ; stdcall KILLTIMER
    test eax, eax
    jz _return                                       ; Do not free when failed
    mov dword [ebx + _freepending - _getbase], 1
    jmp _return

_skipkill:
    add esp, 8                                       ; Undo arguments if API pointer is null

_return:
    dec dword [ebx + _depth - _getbase]
    jnz _normal_return
    cmp dword [ebx + _freepending - _getbase], 0
    je _normal_return

    mov eax, [ebx + _virtualfree - _getbase]
    test eax, eax
    jz _normal_return                                ; Deliberate leak if missing

    lea edx, [ebx + _callback - _getbase]
    pop ebx
    mov ecx, [esp]
    mov [esp + 4], ecx
    mov [esp + 8], edx
    mov dword [esp + 12], 0
    mov dword [esp + 16], 8000h
    add esp, 4
    jmp eax                                          ; Tail jump into VIRTUALFREE

_normal_return:
    pop ebx
    ret 16                                           ; stdcall TIMERPROC

align 4, db 90h
_owner:       dd 0                                   ; PATCH_OBJECTPOINTER
_key:         dd 0                                   ; PATCH_KEY
_lasttime:    dd 0                                   ; PATCH_STARTTIME
_elapsedtime: dq 0                                   ; PATCH_ELAPSEDTIME
_ebmode:      dd 0                                   ; PATCH_EBMODE (0 skips IDE check)
_killtimer:   dd 0                                   ; PATCH_KILLTIMER
_depth:       dd 0                                   ; PATCH_DEPTH
_freepending: dd 0                                   ; PATCH_FREEPENDING
_virtualfree: dd 0                                   ; PATCH_VIRTUALFREE