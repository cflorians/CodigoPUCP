%ifndef IMPRIME
%define IMPRIME

imprimir_numero:
	push 	rbx
	; rdi -> numero a imprimir
	; rsi -> puntero
	mov		rax,	rdi		; movemos para dividir entre 10
	mov		rbx,	10		; tenemos el 10
	mov		ecx,	1		; colocamos en 1, contando ya el '/n'
.bucle:
	dec		rsi				; decrementamos el puntero
	xor		rdx,	rdx		; para la division
	div		rbx				; en rdx tenemos el resto
	add		rdx,	'0'		; pasamos a ascii
	mov		[rsi],	dl		; colocamos en el buffer
	inc		rcx				; incrementamos la cantidad
	cmp		rax,	0		; revisamos si ya acabamos de colocar todo
	jne		.bucle

	; ahora realizamos la impresion
	mov		rdi,	1		; en terminal
	mov		rdx,	rcx		; colocamos el tamaño
	mov		rax,	1		; syscall write
	syscall

	pop 	rbx
	ret

%endif