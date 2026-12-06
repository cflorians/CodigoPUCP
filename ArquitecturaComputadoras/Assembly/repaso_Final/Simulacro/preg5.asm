 ;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;DEFINITIONS;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;

%define LOAD_ADDRESS 0x00020000 ; pretty much any number >0 works
%define CODE_SIZE END-(LOAD_ADDRESS+0x78) ; everything beyond the HEADER is code
%define	TAM_BUFFER 16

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

	; verificamos la cantidad de argumentos
	cmp		byte[rsp],	3				; deben ser 3 argumentos
	jne		error
	; leemos la dirección del texto a imprimir
	mov		r12,	[rsp + 16]			; dirección de inicio del texto
	; ahora leemos la dirección de la cantidad de veces
	mov		r13,	[rsp + 24]			; dirección de la cadena de numeros
	mov		rcx,	10 					; usamos para multiplicar
lee_numero:
	mov		bl,		[r13]
	cmp		bl,		0					; fin de la cadena
	je		.fin
	sub		bl,		'0'					; pasamos a decimal
	mul		rcx
	add		rax,	rbx					; sumamos el num actual
	inc		r13
	jmp 	lee_numero
.fin:
	mov		r13,	rax
	cmp		r13b,	0					; verificamos que no sea 0
	je		error
	; aqui llegamos con todas las verificaciones ya hechas
	; buscamos el fin del texto
	; usaremos 2 punteros, un actual y uno siguiente
	mov		r8,		r12
	mov		r9,		r12
	inc		r9
.busca_fin:
	; r8 es el actual y r9 es el siguiente
	cmp		byte[r9],		0			; si r9 es el fin
	je		sigue						; entonces sale
	; si no es igual
	mov		r8,		r9
	inc		r9
	jmp		.busca_fin
sigue:
	; ahora r8 es el puntero que apunta al fin del texto
	; lo guardamos
	mov		r14,	r8
	; ahora tenemos los siguientes registros
	; r12 = inicio de la cadena
	; r13 = cantidad de veces a imprimir la cadena
	; r14 = fin de la cadena
	xor		rbx,	rbx					; rbx = contador repeticiones
	mov		rdx,	r14					; rdx = puntero de cadena (empieza en la última letra)
	mov		rsi,	BUFFER				; rsi = puntero de buffer

carga_buffer:
	mov		al,		[rdx]				; letra actual
	call	poner						; la pone en el buffer (y lo vacía si se llenó)
	dec		rdx							; letra anterior
	cmp		rdx,	r12					; ¿todavía estoy dentro del texto?
	jae		carga_buffer				; sí: sigo copiando letras
	; terminó una repetición
	mov		al,		10					; salto de línea
	call	poner
	inc		rbx							; una repetición más
	mov		rdx,	r14					; vuelvo a la última letra
	cmp		rbx,	r13					; ¿faltan repeticiones?
	jne		carga_buffer
	; terminamos: imprimimos lo que haya quedado
	cmp		rsi,	BUFFER				; ¿el buffer está vacío?
	je		adios						; sí: no hago un write de 0 bytes
	call	imprimir
	jmp		adios

poner:
	mov		[rsi],	al					; guardo el carácter
	inc		rsi							; avanzo el puntero del buffer
	cmp		rsi,	BUFFER + TAM_BUFFER	; ¿se llenó?
	jne		.no_lleno
	call	imprimir					; sí: lo vacío y rsi vuelve a BUFFER
.no_lleno:
	ret									; vuelvo justo a donde me llamaron

imprimir:
	push	rdx							; syscall usa rdx: lo guardo
	mov		rdi,	1					; salida en terminal
	mov		rdx,	rsi					; rdx = final de lo escrito en el buffer
	sub		rdx,	BUFFER				; rdx = bytes a escribir
	mov		rsi,	BUFFER				; inicio del buffer (y queda así al volver)
	mov		rax,	1					; syscall write
	syscall
	pop		rdx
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

mensaje_error:
	db 'Ya fue todoooo',10	
END:	; address label representing the end of our program
BUFFER:
