;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;DEFINITIONS;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;

%define LOAD_ADDRESS 0x00020000 ; pretty much any number >0 works
%define CODE_SIZE END-(LOAD_ADDRESS+0x78) ; everything beyond the HEADER is code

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
	dq CODE_SIZE ; size (bytes) of segment in memory
	dq 0x0000000000000000 ; alignment (doesn't matter, only 1 segment)

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;INCLUDES;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;

	%include "stringToNum.asm"	; external assembly files will be included here
	%include "imprime.asm"

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;INSTRUCTIONS;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;

START:	; address label representing the entry point of our program

	mov		rcx,	[rsp]			; vemos si la cantidad de argumentos es 4
	cmp		rcx,	4
	jne		error

	mov		rdi,	[rsp + 16]		; copia la dirección del primer argumento
	call 	stringToNum
	mov 	r12,	rax				; guarda el valor numerico en r12

	mov 	rdi,	[rsp + 32]		; copia la dirección del segundo argumento
	call 	stringToNum
	mov		r13,	rax				; guarda el valor numerico en r13

	mov 	rdx,	[rsp + 24]		; dirección del caracter del operador
	xor		rax,	rax
	mov 	al,		[rdx]			; obtenemos el operador

	push	rax

	; imprimimos r12
	mov		rdi,	r12
	mov		rsi,	END - 1
	call 	imprimir_numero

	; imprimimox r13
	mov		rdi,	r13
	mov		rsi,	END - 1
	call 	imprimir_numero

	pop		rax

	cmp		rax,	'+'				; ahora evaluamos que tenemos
	je		suma
	cmp		rax,	'-'
	je		resta
	cmp		rax,	'x'
	je 		multiplicacion
	cmp		rax,	'/'
	je		division
	cmp		rax,	'^'
	je		potencia
	cmp		rax,	'!'
	je 		factorial
	jmp		error
suma:
	; sumamos
	mov 	rdi,	r12
	add		rdi,	r13
	; imprimimos el resultado
	jmp 	imprimir_resultado

resta:
	; restamos
	mov		rdi,	r12
	sub		rdi,	r13
	; imprimimos el resultado
	jmp 	imprimir_resultado

multiplicacion:
	mov		rax,	r12
	mul		r13
	; imprimimos el resultado
	mov		rdi,	rax
	jmp 	imprimir_resultado

division:
	xor		rdx,	rdx
	mov		rax,	r12
	div		r13
	; imprimimos el resultado
	mov		rdi,	rax
	jmp		imprimir_resultado
potencia:
	mov		rax,	1
	mov		rcx,	r13
.bucle:
	mul		r12					; multiplica rax por si mismo
	loop	.bucle				; lo multiplica rcx veces
	; imprimimos el resultado
	mov		rdi,	rax
	jmp		imprimir_resultado

factorial:	
	; comprobamos
	add		r13b,	'0'
	cmp		r13b,	'_'
	jne		error	

	mov		rax,	1
	mov		rcx,	r12
.bucle:
	mul 	rcx
	loop	.bucle
	; imprimimos el resultado
	mov		rdi,	rax
	jmp		imprimir_resultado
	

imprimir_resultado:	
	mov		rsi,	END - 1
	call 	imprimir_numero
	jmp		adios

error:
	mov		rdi,	1				; imprimimos el mensaje de error
	mov		rsi,	mensaje_error	
	mov		rdx,	fin_error - mensaje_error 
	mov		rax,	1
	syscall

adios:
	mov		eax,	60
	syscall

mensaje_error:
	db 'Ya fue todoooo', 10
fin_error:

buffer_impresion:
	times 19 db 0
	db 10

END:	; address label representing the end of our program

