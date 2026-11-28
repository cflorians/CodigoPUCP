#define _POSIX_C_SOURCE 200809L
/*
 * ejemplo1_endian.c — Guía previa del laboratorio 6, ejemplo 1.
 * Lee 1, 2 o 4 bytes de un archivo con fread y los interpreta en
 * little-endian (el orden que usa FAT32) y, para comparar, en big-endian.
 * Sin argumentos, muestra cómo queda en memoria el entero 0x12345678.
 *
 * Compilar:
 *   gcc -std=c17 -Wall -Wextra -g ejemplo1_endian.c -o ejemplo1_endian
 * Uso:
 *   ./ejemplo1_endian
 *   ./ejemplo1_endian <archivo> <desplazamiento> <1|2|4>
 */
#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <sys/types.h>

int main(int argc, char *argv[])
{
    if (argc == 1) {
        uint32_t x = 0x12345678u;
        uint8_t b[4];
        memcpy(b, &x, sizeof b);
        printf("0x12345678 en memoria: %02X %02X %02X %02X\n", b[0], b[1], b[2], b[3]);
        printf("Si el primer byte es 78, esta máquina es little-endian.\n");
        return 0;
    }
    if (argc != 4) {
        fprintf(stderr, "uso: %s <archivo> <desplazamiento> <1|2|4>\n", argv[0]);
        return 2;
    }
    long off = strtol(argv[2], NULL, 0);
    int n = atoi(argv[3]);
    if (off < 0 || (n != 1 && n != 2 && n != 4)) {
        fprintf(stderr, "desplazamiento negativo o tamaño distinto de 1, 2 o 4\n");
        return 2;
    }

    FILE *f = fopen(argv[1], "rb");
    if (f == NULL) {
        perror(argv[1]);
        return 1;
    }
    uint8_t b[4] = {0};
    if (fseeko(f, (off_t)off, SEEK_SET) != 0 || fread(b, 1, (size_t)n, f) != (size_t)n) {
        fprintf(stderr, "no se pudieron leer %d bytes en el desplazamiento %ld\n", n, off);
        fclose(f);
        return 1;
    }
    fclose(f);

    uint32_t le = 0, be = 0;
    for (int i = 0; i < n; i++) {
        le |= (uint32_t)b[i] << (8 * i);           /* el primer byte es el menos significativo */
        be = (be << 8) | b[i];                      /* el primer byte es el más significativo  */
    }
    printf("Bytes en el archivo:");
    for (int i = 0; i < n; i++)
        printf(" %02X", b[i]);
    printf("\nLittle-endian: %u (0x%0*X)\n", le, 2 * n, le);
    printf("Big-endian:    %u (0x%0*X)\n", be, 2 * n, be);
    return 0;
}
