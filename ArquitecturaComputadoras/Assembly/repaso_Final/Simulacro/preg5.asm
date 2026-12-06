 ;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;DEFINITIONS;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;

%define LOAD_ADDRESS 0x00020000 ; pretty much any number >0 works
%define CODE_SIZE END-(LOAD_ADDRESS+0x78) ; everything beyond the HEADER is code
%define TAM_BUFFER 2048

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;HEADER;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;

BITS 64
org LOAD_ADDRESS
ELF_HEADER:
	db 0x7F,"ELF" ; magic number to indicate ELF file
	db 0x02 ; 0x1 for 32-bit, 0x2 for 64-bit
	db 0x01 ; 0x1 for little endian, 0x2 for big endian
	db 0x01 ; 0x1 for current version of ELF
	db 0x09 ; 0x9 for FreeBSD, 0x3 for Linux (doesn't seem to matter)
	db 0x00 ; ABI version (ignored?)
	times 7 db 0x00 ; 7 padding bytes
	dw 0x0002 ; executable file
	dw 0x003E ; AMD x86-64 
	dd 0x00000001 ; version 1
	dq START ; entry point for our program
	dq 0x0000000000000040 ; 0x40 offset from ELF_HEADER to PROGRAM_HEADER
	dq 0x0000000000000000 ; section header offset (we don't have this)
	dd 0x00000000 ; unused flags
	dw 0x0040 ; 64-byte size of ELF_HEADER
	dw 0x0038 ; 56-byte size of each program header entry
	dw 0x0001 ; number of program header entries (we have one)
	dw 0x0000 ; size of each section header entry (none)
	dw 0x0000 ; number of section header entries (none)
	dw 0x0000 ; index in section header table for section names (waste)
PROGRAM_HEADER:
	dd 0x00000001 ; 0x1 for loadable program segment
	dd 0x00000007 ; read/write/execute flags
	dq 0x0000000000000078 ; offset of code start in file image (0x40+0x38)
	dq LOAD_ADDRESS+0x78 ; virtual address of segment in memory
	dq 0x0000000000000000 ; physical address of segment in memory (ignored?)
	dq CODE_SIZE ; size (bytes) of segment in file image
	dq CODE_SIZE + TAM_BUFFER; size (bytes) of segment in memory
	dq 0x0000000000000000 ; alignment (doesn't matter, only 1 segment)

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;INCLUDES;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;

	; external assembly files will be included here

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;INSTRUCTIONS;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;

START:	; address label representing the entry point of our program

	cmp		byte[rsp],	2		; verificamos la cantidad de argumentos
	jne		error

	; leemos el número
	mov		rsi,	[rsp + 16]
	call	string2num
	mov		r12,	rax			; guardamos el valor en r12

	cmp		r12,	2			; comprobamos los límites
	jb		error
	cmp		r12,	999
	ja		error	

	mov		rdi,	1			; empezamos en rdi 1 
	mov		rsi,	BUFFER		; rsi apunta al inicio del buffer
encuentra_primos:
	inc		rdi					; aumentamos rsi
	cmp		rdi,	r12			; ya pasamos el número final?
	ja		fin_lista
	call	es_primo
	cmp		rax,	0			; si no es primo, pasamos al siguiente
	je		encuentra_primos
	; aqui tenemos un número primo, debemos colocarlo en el buffer
	call 	pone_numero
	mov		[rsi],	' '			; colocamos un espacio
	inc 	rsi
	inc		r13					; contamos el total de primos
	jmp		encuentra_primos

fin_lista:
	mov		[rsi-1],	10		; el último ' ' pasa a ser un fin de linea
	mov		rax,	mensaje_total
.pasa_total:
	mov		dl,		[rax]
	mov		[rsi],	dl
	inc		rsi
	inc		rax
	cmp		rax,	fin_total
	jne		.pasa_total

	mov 	rdi,	r13
	call 	pone_numero
	mov		[rsi],	10
	inc		rsi

	mov		rdi,	1
	mov		rdx,	rsi
	sub		rdx,	BUFFER
	mov		rsi,	BUFFER
	mov		rax,	1
	syscall
	jmp 	adios

pone_numero:
	push 	rbx
	mov		rax,	rdi			; colocamos el número actual en rax
	mov		rcx,	10			; colocamos 10 en rcx para dividir
	xor		rbx,	rbx			; rbx es el contador de dígitos
.divide_coloca:
	xor		rdx,	rdx			; limpiamos rdx
	div		rcx					; rax/rcx
	add		rdx,	'0'			; pasamos a ascii
	push	rdx					; colocamos en la pila
	inc		rbx
	cmp		rax,	0			; si es que rax es 0
	jne		.divide_coloca
.saca:
	pop		rax					; sacamos en orden
	mov		[rsi],	al			; colocamos el número en rsi
	inc		rsi					; aumentamos el puntero
	dec		rbx					; decrementamos la cant de cifras en la pila
	cmp		rbx,	0			; ya no quedan números en la pila?
	jne		.saca
	pop		rbx
	ret

es_primo:
	; en rdi esta el número a evaluar
	push	rbx
	mov		rbx, 	1			; colocamos 1 para empezar las divisiones
	xor		rcx,	rcx			; rcx es nuestra cantidad de divisores
.bucle:
	mov		rax,	rdi			; colocamos en rax para poder dividir
	xor		rdx,	rdx			; colocamos en 0 rdx
	div		rbx					; dividimos rax entre el número actual
	cmp		rdx,	0			; queda resto?
	jne		.sig				; si queda resto, pasamos al siguiente número
	inc		rcx					; aumentamos la cantidad de divisores
.sig:
	cmp		rbx,	rdi			; llegamos al número final?
	je		.fin
	inc		rbx					; aumentamos el divisor
	jmp		.bucle
.fin:
	pop		rbx	
	; analizamos si es primo o no
	cmp		rcx,	2			; tiene 2 divisores?
	je		.si_es
	mov		rax,	0			; no es primo
	ret
.si_es:
	mov		rax,	1			; si es primo
	ret

string2num:
	push	rbx
	push	rdx
	xor		rax,	rax			; limpiamos donde guardaremos el número
	xor		rbx,	rbx			; limpiamos el temp donde estará el ascii
	mov		rcx,	10			; cargamos 10 en rcx
.bucle:
	mov		bl,		[rsi]		; rsi = dirección del texto
	cmp		bl,		0			; fin de la cadena
	je		.fin
	sub		bl,		'0'			; pasamos a número
	cmp		bl,		9			; era un digito?
	ja		error
	mul		rcx					; multiplicamos por 10
	add		rax,	rbx			; sumamos el número actual
	inc		rsi					; pasamos al siguiente carácter
	jmp		.bucle
.fin:
	pop		rdx
	pop		rbx
	ret

error:
	mov		rdi,	1
	mov		rsi,	mensaje_error
	mov		rdx,	END-mensaje_error
	mov		rax,	1
	syscall
adios:
	xor		rdi,	rdi
	mov		rax,	60
	syscall

mensaje_total:
	db 'Total: '
fin_total:
mensaje_error:
	db 'Ya fue todoooo',10
END:	; address label representing the end of our program
BUFFER:
