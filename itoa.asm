section .rodata
__itoacvt:
    db '0123456789ABCDEFGHIJKLMNOPQRSTUVWXYZ'

section .text
_itoa:
    .start:
        push eax
        push ebx
        push ecx
        push edx
        mov edx, ecx
        mov ecx, ebx
    .checknegative:
        test eax, eax
        jns .divrem
        mov byte [ecx], 0x2D
        inc ecx
        mov ebx, ecx
        neg eax
    .divrem:
        push edx
        push ecx
        mov ecx, edx
        xor edx, edx
        div ecx
        mov byte dl, [__itoacvt + edx]
        pop ecx
        mov byte [ecx], dl
        pop edx
        inc ecx
        cmp eax, 0x00
        jne .divrem
        mov byte [ecx], 0x00
        dec ecx
    .reverse:
        cmp ebx, ecx
        jge .end
        mov byte dl, [ebx]
        mov byte al, [ecx]
        mov byte [ebx], al
        mov byte [ecx], dl
        inc ebx
        dec ecx
        jmp .reverse
    .end:
        pop edx
        pop ecx
        pop ebx
        pop eax
        ret