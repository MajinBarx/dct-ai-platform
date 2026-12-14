; Win64, DCT build 27358307 only. Every site replaces a stock call, so shadow
; space and stack alignment are already in place.
; ModKit matches the original instructions and owns apply and rollback.
extern collect:proc
extern takesProjects:proc
extern servesCloud:proc
extern serve:proc
public collectSite, platformSite, projectsSite, cloudSite
.code
; The two writes belong to the replaced instructions.
collectEntry proc
    mov dword ptr [rbp+9Ch],80h
    mov dword ptr [rbp+0A0h],-1
    movaps xmm2,xmm10
    movzx r9d,sil
    jmp collect
collectEntry endp
projectsEntry proc
    mov rcx,rsi
    jmp takesProjects
projectsEntry endp
cloudEntry proc
    mov rcx,rbx
    jmp servesCloud
cloudEntry endp

ifdef ACCOUNTING_TEST
; Exercise the actual register handoff with isolated fixture buffers.
; testCollect(projects, array, seconds, paused, frame)
testCollect proc
    push rbp
    push rsi
    push rdi
    sub rsp,48
    movdqu [rsp+32],xmm10
    movaps xmm10,xmm2
    mov rsi,r9
    mov rbp,[rsp+112]
endif
collectSite label byte
    mov rax, offset collectEntry
    call rax
    db (25 - ($ - collectSite)) dup (90h)
ifdef ACCOUNTING_TEST
    movdqu xmm10,[rsp+32]
    add rsp,48
    pop rdi
    pop rsi
    pop rbp
    ret
testCollect endp
testProjects proc
    push rsi
    sub rsp,32
    mov rsi,rcx
endif
projectsSite label byte
    mov rax, offset projectsEntry
    call rax
ifdef ACCOUNTING_TEST
    add rsp,32
    pop rsi
    ret
testProjects endp
testCloud proc
    push rbx
    sub rsp,32
    mov rbx,rcx
endif
cloudSite label byte
    mov rax, offset cloudEntry
    call rax
ifdef ACCOUNTING_TEST
    add rsp,32
    pop rbx
    ret
testCloud endp
testPlatform proc
    push rsi
    push rdi
    sub rsp,40
    mov rsi,rcx
endif
platformSite label byte
    mov rcx, rsi
    mov rax, offset serve
    call rax
    mov rdi, rax
    db (60 - ($ - platformSite)) dup (90h)
    ; Rejoin the normal paid-count path, skipping the failed company debit.
    db 0EBh, 21h
ifdef ACCOUNTING_TEST
    db 33 dup (0CCh)
    mov rax,rdi
    add rsp,40
    pop rdi
    pop rsi
    ret
testPlatform endp
endif
end
