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

	; external assembly files will be included here

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;INSTRUCTIONS;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;

START:	; address label representing the entry point of our program
	
	mov		rax,	1
	cmp		byte[rsp],	3			; comprobamos la cantidad de argumentos
	jne		adios

	; argv[1] <- nombre del archivo
	; argv[2] <- indice
	mov		r12,	[rsp + 16]		; leemos la dirección de argv[1]

	mov		rax,	[rsp + 24]		; leemos la dirección de argv[2]
	mov		r13b,	[rax]			; obtenemos el indice del arreglo
	sub		r13b,	'0'				; pasamos a decimal
	mov		rsi,	salida			; nos colocamos al inicio de la salida
	mov		rbx,	arreglo			; en rbx esta el inicio del arreglo

.bucle:
	; vamos a mover del arreglo a la salida
	mov		dl,		[rbx]			; ponemos en un registro el dato
	inc		rbx						; avanzamos el puntero del arreglo
	add		dl,		'0'				; lo pasamos a ascii
	mov		[rsi],	dl				; colocamos en la salida
	inc		rsi						; avanzamos rsi
	mov		[rsi],	' '				; colocamos un espacio
	inc		rsi						; volvemos a incrementar rsi
	cmp		cl,		r13b			; comprobamos si falta
	je		.fin_bucle
	inc		cl						; sumamos uno al contador
	jmp		.bucle					; volvemos al bucle
.fin_bucle:
	; colocamos un salto de linea
	mov		[rsi],	10
	inc		rsi

	; guardamos mientras rsi
	push 	rsi
	; abrimos el archivo
	mov		rdi,	r12				; nombre del archivo				
	mov		rsi,	0x441			; Escribir, crear y agregar al final
	mov		rdx,	644o			; permisos
	mov		rax,	2				; syscall open
	syscall

	pop		rdx						; colocamos en rdx el fin del texto
	push	rax						; guardamos el fd del archivo
	; escribimos en el archivo
	mov		rdi,	rax				; fd
	mov		rsi,	salida			; texto
	sub		rdx,	rsi				; fin del texto - inicio del texto
	mov		rax,	1				; syscall write
	syscall		

	; cerramos el archivo
	pop 	rdi						; sacamos el fd
	mov		rax,	3				; syscall close
	syscall

adios:
	mov		rdi,	rax
	mov		rax,	60
	syscall

arreglo:
	db	3,1,4,1,5,9,2,6,5,3
salida:
	times 21 db 0

END:	; address label representing the end of our program

