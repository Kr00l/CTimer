; CTimer.cls model assembler source X86
BITS 32

_callback:
    push ebx                            ; Preserve nonvolatile register
    call _getbase
_getbase:
    pop ebx                             ; EBX = address of _getbase

    mov eax, [ebx + _ebmode - _getbase]
    test eax, eax
    jz _dispatch                        ; Compiled mode: no IDE guard
    call eax
    cmp eax, 2
    je _return                          ; EbMode = 2: break
    test eax, eax
    jz _cancel                          ; EbMode = 0: stopped

_dispatch:
    mov ecx, [ebx + _owner - _getbase]
    test ecx, ecx
    jz _return

    mov eax, [esp + 20]                 ; TIMERPROC dwTime (after push ebx)
    sub eax, [ebx + _start - _getbase]  ; DWORD modulo-2^32 delta
    mov ecx, 10000
    mul ecx                             ; EDX:EAX = currency scaled integer
    push edx
    push eax
    push dword [ebx + _key - _getbase]
    mov ecx, [ebx + _owner - _getbase]
    push ecx
    mov eax, [ecx]                      ; ITimer VTable
    call dword [eax + 1Ch]              ; Call ITimer_Timer
    jmp _return

_cancel:
    push dword [esp + 16]               ; TIMERPROC nIDEvent (after push ebx)
    push dword [esp + 12]               ; TIMERPROC hWnd (after first push)
    mov eax, [ebx + _killtimer - _getbase]
    test eax, eax
    jz _skipkill
    call eax                            ; stdcall KILLTIMER
    jmp _return

_skipkill:
    add esp, 8                          ; Undo arguments if API pointer is null

_return:
    pop ebx
    ret 16                              ; stdcall TIMERPROC

align 4, db 90h
_owner:     dd 0                        ; PATCH_OBJECTPOINTER
_key:       dd 0                        ; PATCH_KEY
_start:     dd 0                        ; PATCH_STARTTIME
_ebmode:    dd 0                        ; PATCH_EBMODE (0 skips IDE check)
_killtimer: dd 0                        ; PATCH_KILLTIMER