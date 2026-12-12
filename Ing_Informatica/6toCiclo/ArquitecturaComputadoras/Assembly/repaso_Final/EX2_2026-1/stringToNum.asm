%ifndef STRINGTONUM
%define STRINGTONUM

stringToNum:
	push	rbx
	xor 	rax,	rax			; colocamos rax a 0
	xor		rcx,	rcx			; colocamos rcx a 0
	mov		rbx,	10
.bucle:
	mov		cl,		[rdi]		; cargamos el dato
	sub		cl,		'0'			; pasamos a decimal
	mul		rbx					; multiplico por 10
	add		rax,	rcx			; sumamos el dato
	inc		rdi					; aumentamos el puntero
	cmp		byte[rdi], 	0		; vemos si es que ya no hay mas caracteres
	jne		.bucle				; volvemos si es que aun quedan caracteres por leer

	pop 	rbx
	ret							; retornamos al acabar con el valor en rax

%endif