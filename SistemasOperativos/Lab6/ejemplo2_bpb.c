#define _POSIX_C_SOURCE 200809L
/*
 * ejemplo2_bpb.c — Guía previa del laboratorio 6, ejemplo 2.
 * Lee el sector de arranque (BPB) y el sector FSInfo de una imagen FAT32,
 * y calcula dónde empiezan la FAT, el área de datos y un clúster dado.
 *
 * Compilar:
 *   gcc -std=c17 -Wall -Wextra -g ejemplo2_bpb.c -o ejemplo2_bpb
 * Uso:
 *   ./ejemplo2_bpb <imagen> [<clúster>]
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

static int leer_sector(FILE *f, uint64_t off, uint8_t *s)
{
    return fseeko(f, (off_t)off, SEEK_SET) == 0 && fread(s, 1, 512, f) == 512;
}

int main(int argc, char *argv[])
{
    if (argc != 2 && argc != 3) {
        fprintf(stderr, "uso: %s <imagen> [<clúster>]\n", argv[0]);
        return 2;
    }
    FILE *f = fopen(argv[1], "rb");
    if (f == NULL) {
        perror(argv[1]);
        return 1;
    }
    uint8_t s[512];
    if (!leer_sector(f, 0, s) || s[510] != 0x55 || s[511] != 0xAA) {
        fprintf(stderr, "el sector 0 no es un sector de arranque válido\n");
        fclose(f);
        return 1;
    }

    uint16_t bps = le16(s + 0x0B);       /* bytes por sector     */
    uint8_t  spc = s[0x0D];              /* sectores por clúster */
    uint16_t res = le16(s + 0x0E);       /* sectores reservados  */
    uint8_t  nfats = s[0x10];            /* número de FAT        */
    uint32_t tot = le32(s + 0x20);       /* sectores totales     */
    uint32_t fatsz = le32(s + 0x24);     /* sectores por FAT     */
    uint32_t raiz = le32(s + 0x2C);      /* clúster del directorio raíz */
    uint16_t fsinfo = le16(s + 0x30);    /* sector FSInfo        */

    uint64_t ini_fat = (uint64_t)res * bps;
    uint64_t ini_datos = ((uint64_t)res + (uint64_t)nfats * fatsz) * bps;
    uint32_t clusters = (tot - res - nfats * fatsz) / spc;
    uint32_t c = argc == 3 ? (uint32_t)strtoul(argv[2], NULL, 0) : raiz;

    printf("Bytes por sector       %u\n", bps);
    printf("Sectores por clúster   %u\n", spc);
    printf("Sectores reservados    %u\n", res);
    printf("Número de FAT          %u\n", nfats);
    printf("Sectores totales       %" PRIu32 "\n", tot);
    printf("Sectores por FAT       %" PRIu32 "\n", fatsz);
    printf("Clúster raíz           %" PRIu32 "\n", raiz);
    printf("Inicio de la FAT 1     byte %" PRIu64 " (0x%" PRIX64 ")\n", ini_fat, ini_fat);
    printf("Inicio de los datos    byte %" PRIu64 " (0x%" PRIX64 ")\n", ini_datos, ini_datos);
    printf("Clústeres de datos     %" PRIu32 "\n", clusters);
    if (c >= 2) {
        uint64_t off = ini_datos + (uint64_t)(c - 2) * spc * bps;
        printf("Clúster %-8" PRIu32 "       byte %" PRIu64 " (0x%" PRIX64 ")\n", c, off, off);
        printf("Entrada FAT de %-6" PRIu32 "  byte %" PRIu64 " (0x%" PRIX64 ")\n", c,
               ini_fat + 4u * (uint64_t)c, ini_fat + 4u * (uint64_t)c);
    }

    if (!leer_sector(f, (uint64_t)fsinfo * bps, s)) {
        fprintf(stderr, "no se pudo leer el FSInfo\n");
        fclose(f);
        return 1;
    }
    printf("FSInfo: firmas %s, libres = %" PRIu32 ", próximo libre = %" PRIu32 "\n",
           le32(s) == 0x41615252u && le32(s + 484) == 0x61417272u ? "correctas" : "INCORRECTAS",
           le32(s + 488), le32(s + 492));
    fclose(f);
    return 0;
}
