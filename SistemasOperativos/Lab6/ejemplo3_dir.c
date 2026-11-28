#define _POSIX_C_SOURCE 200809L
/*
 * ejemplo3_dir.c — Guía previa del laboratorio 6, ejemplo 3.
 * Muestra en crudo las primeras entradas de 32 bytes del directorio raíz de
 * una imagen FAT32: sus bytes en hexadecimal, el campo de nombre (8 + 3) y
 * el byte de atributos decodificado. No interpreta el resto de campos: el
 * primer clúster, el tamaño y las marcas de entrada borrada, de fin de
 * directorio o de nombre largo se leen a mano a partir de los bytes.
 *
 * Compilar:
 *   gcc -std=c17 -Wall -Wextra -g ejemplo3_dir.c -o ejemplo3_dir
 * Uso:
 *   ./ejemplo3_dir <imagen> [<cantidad_de_entradas>]   (por omisión, 6)
 */
#include <inttypes.h>
#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>
#include <sys/types.h>

static uint16_t le16(const uint8_t *p) { return (uint16_t)(p[0] | (p[1] << 8)); }
static uint32_t le32(const uint8_t *p)
{
    return (uint32_t)p[0] | ((uint32_t)p[1] << 8) | ((uint32_t)p[2] << 16) |
           ((uint32_t)p[3] << 24);
}

/* Escribe un byte como carácter si es imprimible y como '.' si no lo es. */
static void imprimible(uint8_t c) { putchar(c >= 0x20 && c < 0x7F ? c : '.'); }

int main(int argc, char *argv[])
{
    if (argc != 2 && argc != 3) {
        fprintf(stderr, "uso: %s <imagen> [<cantidad_de_entradas>]\n", argv[0]);
        return 2;
    }
    FILE *f = fopen(argv[1], "rb");
    if (f == NULL) {
        perror(argv[1]);
        return 1;
    }
    uint8_t s[512];
    if (fread(s, 1, 512, f) != 512) {
        fprintf(stderr, "imagen demasiado corta\n");
        fclose(f);
        return 1;
    }
    uint16_t bps = le16(s + 0x0B);
    uint32_t bpc = (uint32_t)bps * s[0x0D];
    uint64_t ini_datos = ((uint64_t)le16(s + 0x0E) + (uint64_t)s[0x10] * le32(s + 0x24)) * bps;
    uint32_t raiz = le32(s + 0x2C);
    uint64_t ini_raiz = ini_datos + (uint64_t)(raiz - 2) * bpc;

    uint32_t n = argc == 3 ? (uint32_t)strtoul(argv[2], NULL, 10) : 6;
    if (n == 0 || n > bpc / 32)
        n = bpc / 32;   /* solo el primer clúster: no se sigue la cadena */

    uint8_t *d = malloc(bpc);
    if (d == NULL || fseeko(f, (off_t)ini_raiz, SEEK_SET) != 0 || fread(d, 1, bpc, f) != bpc) {
        fprintf(stderr, "no se pudo leer el directorio raíz\n");
        fclose(f);
        free(d);
        return 1;
    }
    fclose(f);

    printf("Directorio raíz: clúster %" PRIu32 ", byte %" PRIu64 " (0x%" PRIX64 ")\n",
           raiz, ini_raiz, ini_raiz);
    static const char letras[6] = {'R', 'H', 'S', 'V', 'D', 'A'};
    for (uint32_t i = 0; i < n; i++) {
        const uint8_t *e = d + 32 * i;
        printf("\nEntrada %" PRIu32 " (byte 0x%" PRIX64 ")\n", i, ini_raiz + 32u * i);
        for (int fila = 0; fila < 2; fila++) {
            printf("  %02X:", 16 * fila);
            for (int k = 0; k < 16; k++)
                printf(" %02x", e[16 * fila + k]);
            putchar('\n');
        }
        printf("  nombre [");
        for (int j = 0; j < 8; j++)
            imprimible(e[j]);
        printf("] ext [");
        for (int j = 8; j < 11; j++)
            imprimible(e[j]);
        printf("]  atributos 0x%02X ", e[11]);
        for (int b = 0; b < 6; b++)   /* bit 0 = R (0x01) … bit 5 = A (0x20) */
            putchar((e[11] >> b) & 1 ? letras[b] : '-');
        putchar('\n');
    }
    free(d);
    return 0;
}
