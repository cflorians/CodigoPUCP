#define _POSIX_C_SOURCE 200809L
/*
 * ejemplo4_recuperar.c — Guía previa del laboratorio 6, ejemplo 4.
 * Recupera un archivo borrado con rm de una imagen FAT32, suponiendo que
 * sus clústeres eran contiguos. El primer clúster y el tamaño se leen a mano
 * de la entrada borrada (por ejemplo, en la salida de ejemplo3_dir) y se
 * pasan como argumentos. El programa comprueba en la FAT que esos clústeres
 * estén libres (si no, otro archivo pudo haberlos reutilizado).
 * No modifica la imagen: copia los datos a un archivo nuevo.
 *
 * Compilar:
 *   gcc -std=c17 -Wall -Wextra -g ejemplo4_recuperar.c -o ejemplo4_recuperar
 * Uso:
 *   ./ejemplo4_recuperar <imagen> <primer_cluster> <tamaño> <salida>
 */
#include <inttypes.h>
#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>
#include <sys/types.h>

static FILE *img;

static uint16_t le16(const uint8_t *p) { return (uint16_t)(p[0] | (p[1] << 8)); }
static uint32_t le32(const uint8_t *p)
{
    return (uint32_t)p[0] | ((uint32_t)p[1] << 8) | ((uint32_t)p[2] << 16) |
           ((uint32_t)p[3] << 24);
}

static void leer(uint64_t off, void *buf, size_t n)
{
    if (fseeko(img, (off_t)off, SEEK_SET) != 0 || fread(buf, 1, n, img) != n) {
        fprintf(stderr, "lectura fuera de la imagen (byte %" PRIu64 ")\n", off);
        exit(1);
    }
}

int main(int argc, char *argv[])
{
    if (argc != 5) {
        fprintf(stderr, "uso: %s <imagen> <primer_cluster> <tamaño> <salida>\n", argv[0]);
        return 2;
    }
    img = fopen(argv[1], "rb");
    if (img == NULL) {
        perror(argv[1]);
        return 1;
    }
    uint8_t s[512];
    leer(0, s, sizeof s);
    uint16_t bps = le16(s + 0x0B);
    uint32_t bpc = (uint32_t)bps * s[0x0D];
    uint64_t ini_fat = (uint64_t)le16(s + 0x0E) * bps;
    uint64_t ini_datos = ini_fat + (uint64_t)s[0x10] * le32(s + 0x24) * bps;
    uint32_t total = (uint32_t)((le32(s + 0x20) * (uint64_t)bps - ini_datos) / bpc);

    uint32_t primero = (uint32_t)strtoul(argv[2], NULL, 0);
    uint32_t tamano = (uint32_t)strtoul(argv[3], NULL, 0);
    uint32_t n = (tamano + bpc - 1) / bpc;
    if (primero < 2 || tamano == 0 || primero + n > total + 2) {
        fprintf(stderr, "primer clúster o tamaño fuera del volumen\n");
        return 2;
    }
    printf("Primer clúster %" PRIu32 ", %" PRIu32 " bytes, %" PRIu32 " clústeres\n",
           primero, tamano, n);

    /* rm deja en 0 las entradas de la FAT; si alguna no es 0, el clúster se reutilizó */
    for (uint32_t c = primero; c < primero + n; c++) {
        uint8_t b[4];
        leer(ini_fat + 4u * (uint64_t)c, b, 4);
        uint32_t v = le32(b) & 0x0FFFFFFFu;
        printf("  FAT[%" PRIu32 "] = 0x%08" PRIX32 "%s\n", c, v, v == 0 ? " (libre)" : "  <-- ocupado");
        if (v != 0)
            fprintf(stderr, "aviso: el clúster %" PRIu32 " ya pertenece a otro archivo\n", c);
    }

    FILE *out = fopen(argv[4], "wb");
    uint8_t *buf = malloc(bpc);
    if (out == NULL || buf == NULL) {
        perror(argv[4]);
        return 1;
    }
    uint32_t resta = tamano;
    for (uint32_t c = primero; c < primero + n; c++) {
        uint32_t trozo = resta < bpc ? resta : bpc;
        leer(ini_datos + (uint64_t)(c - 2) * bpc, buf, bpc);
        if (fwrite(buf, 1, trozo, out) != trozo) {
            perror("fwrite");
            return 1;
        }
        resta -= trozo;
    }
    free(buf);
    fclose(img);
    if (fclose(out) != 0) {
        perror("fclose");
        return 1;
    }
    printf("Recuperados %" PRIu32 " bytes en %s\n", tamano, argv[4]);
    return 0;
}
