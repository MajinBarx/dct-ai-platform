; Win64, DCT build 27393617 only. Every site replaces a stock call, so shadow
; space and stack alignment are already in place.
; ModKit matches the original instructions and owns apply and rollback.
extern collect:proc
extern takesProjects:proc
extern servesCloud:proc
extern serve:proc
extern addOption:proc
extern chooseModel:proc
extern mixedText:qword
extern fillBadge:proc
extern screenStock:qword, screenExit:qword
public rackOptionsSite
public screenSite
public collectSite, platformSite, projectsSite, cloudSite, optionsSite, countSite, selectedSite, modelSite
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
; The option list is at [rsp+50h] of the game's frame, its length still in edx.
; Afterwards rcx, rdx, r8d and eax are what the game passes to the selector.
optionsEntry proc
    push rbx
    sub rsp,32
    mov rbx,rcx
    mov [rsp+48+58h],edx
    lea rcx,[rsp+48+50h]
    call addOption
    mov rcx,rbx
    add rsp,32
    pop rbx
    mov r8d,-1
    lea rdx,[rsp+8+50h]
    mov eax,[rsp+8+58h]
    ret
optionsEntry endp
; The same for the rack menu: list at [rsp+60h], selected mode in r8d, selector in rcx.
rackOptionsEntry proc
    push rbx
    push rsi
    sub rsp,40
    mov rbx,rcx
    mov esi,r8d
    lea rcx,[rsp+64+60h]
    call addOption
    mov rcx,rbx
    mov r8d,esi
    add rsp,40
    pop rsi
    pop rbx
    lea rdx,[rsp+8+60h]
    mov eax,[rsp+8+6Ch]
    ret
rackOptionsEntry endp
; r12d: the mode all racks of a group share, or -1. r13: the group's counts.
; Not zero on return: show that mode. Zero: rax is the text for mixed modes.
selectedEntry proc
    cmp r12d,-1
    jne done
    mov eax,[r13+14h]
    or eax,[r13+18h]
    or eax,[r13+1Ch]
    jnz mixed
    mov r12d,3
    cmp r12d,-1
done:
    ret
mixed:
    sub rsp,40
    lea rcx,[rbp-30h]
    call mixedText
    add rsp,40
    cmp r12d,-1
    ret
selectedEntry endp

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
; testOptions(list, selector, out)
testOptions proc
    push rbx
    push rsi
    sub rsp,88h
    mov rsi,r8
    mov rbx,rdx
    mov rax,[rcx]
    mov [rsp+50h],rax
    mov edx,[rcx+8]
    mov eax,[rcx+12]
    mov [rsp+7Ch],eax
    mov rcx,rbx
endif
optionsSite label byte
    mov rax, offset optionsEntry
    call rax
    db (13 - ($ - optionsSite)) dup (90h)
ifdef ACCOUNTING_TEST
    mov [rsp+5Ch],eax
    cmp rcx,rbx
    jne broken
    cmp r8d,-1
    jne broken
    mov rax,[rdx]
    mov [rsi],rax
    mov rax,[rdx+8]
    mov [rsi+8],rax
broken:
    add rsp,88h
    pop rsi
    pop rbx
    ret
testOptions endp
; testRackOptions(list, selected, out)
testRackOptions proc
    push rbx
    push rsi
    push rdi
    sub rsp,80h
    mov rsi,r8
    mov edi,edx
    mov rax,[rcx]
    mov [rsp+60h],rax
    mov eax,[rcx+8]
    mov [rsp+68h],eax
    mov eax,[rcx+12]
    mov r8d,edx
    lea rdx,[rsp+60h]
    mov rbx,rcx
endif
rackOptionsSite label byte
    mov [rsp+34h],edi
    mov rax, offset rackOptionsEntry
    call rax
    db (28 - ($ - rackOptionsSite)) dup (90h)
ifdef ACCOUNTING_TEST
    mov [rsp+6Ch],eax
    cmp rcx,rbx
    jne rackBroken
    cmp r8d,edi
    jne rackBroken
    cmp [rsp+34h],edi
    jne rackBroken
    mov rax,[rdx]
    mov [rsi],rax
    mov rax,[rdx+8]
    mov [rsi+8],rax
rackBroken:
    add rsp,80h
    pop rdi
    pop rsi
    pop rbx
    ret
testRackOptions endp
testCount proc
    push rbx
    push rdi
    mov rbx,rcx
    mov rdi,rdx
endif
countSite label byte
    movzx eax,byte ptr [rbx+5D2h]
    cmp al,2
    ja countedNow
    inc dword ptr [rdi+rax*4+8]
countedNow:
    movzx eax,byte ptr [rbx+5D3h]
    cmp al,2
    ja countedNext
    inc dword ptr [rdi+rax*4+14h]
countedNext:
    xor ecx,ecx
    db (53 - ($ - countSite)) dup (90h)
ifdef ACCOUNTING_TEST
    pop rdi
    pop rbx
    ret
testCount endp
; testSelected(selected, counts)
testSelected proc
    push rbp
    push r12
    push r13
    sub rsp,64
    lea rbp,[rsp+96]
    mov r12d,ecx
    mov r13,rdx
endif
selectedSite label byte
    mov rax, offset selectedEntry
    call rax
    db 75h, 11h                ; jne: past the "mixed" part
    db 90h
ifdef ACCOUNTING_TEST
    mov r12d,-5                ; only the "mixed" part comes by here
    db 10 dup (90h)
    mov eax,r12d
    add rsp,64
    pop r13
    pop r12
    pop rbp
    ret
testSelected endp
; testModel(first, end)
testModel proc
    push rdi
    sub rsp,32
    xor edi,edi
endif
; rcx and rdx hold the first model and the end of the list, the choice belongs in rdi.
modelSite label byte
    mov rax, offset chooseModel
    call rax
    mov rdi, rax
    db (39 - ($ - modelSite)) dup (90h)
ifdef ACCOUNTING_TEST
    mov rax,rdi
    add rsp,32
    pop rdi
    ret
testModel endp
endif

; The rack screen, right after it knows the rack is neither Projects nor Mining:
;     cmp byte ptr [rbx+548h],4 / jne screenStock
; A running platform rack gets its label from platform.dll and leaves with al=1,
; like the game after its own label. rbx is the rack, rdi the label.
screenEntry proc
    cmp byte ptr [rbx+548h],4
    jne stockBranch
    cmp byte ptr [rbx+5D2h],3
    jne done
    sub rsp,40
    mov rcx,rdi
    call fillBadge
    add rsp,40
    mov al,1
    mov rcx,screenExit
    mov [rsp],rcx
    ret
stockBranch:
    mov rcx,screenStock
    mov [rsp],rcx
done:
    ret
screenEntry endp

ifdef ACCOUNTING_TEST
; testScreen(rack, label): 0 falls through, 1 took the game's branch, 2 left with a label
testScreen proc
    push rbx
    push rdi
    sub rsp,40
    mov rbx,rcx
    mov rdi,rdx
    lea rax,screenStockTest
    mov screenStock,rax
    lea rax,screenExitTest
    mov screenExit,rax
endif
screenSite label byte
    mov rax, offset screenEntry
    call rax
    db (13 - ($ - screenSite)) dup (90h)
ifdef ACCOUNTING_TEST
    xor eax,eax
    jmp screenDone
screenStockTest:
    mov eax,1
    jmp screenDone
screenExitTest:
    movzx eax,al
    inc eax
screenDone:
    add rsp,40
    pop rdi
    pop rbx
    ret
testScreen endp
endif
end
