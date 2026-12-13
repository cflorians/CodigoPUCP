# CódigoPUCP

Código que resolví como práctica para los laboratorios, prácticas calificadas y exámenes de los cursos con programación de Ingeniería Informática en la PUCP. Cada carpeta corresponde a un curso y, dentro de ella, a un tema o a una evaluación de ciclos anteriores.

> Este repositorio es material de estudio personal. Los enunciados pertenecen a los cursos.

## Estructura

```
CodigoPUCP/
├── EEGGCC/                          # Estudios Generales Ciencias
│   ├── FundaProg/                   # Fundamentos de Programación
│   └── TP/                          # Técnicas de Programación
└── Ing_Informatica/                 # Facultad de Ingeniería Informática
    ├── 5toCiclo/
    │   ├── Algoritmia/
    │   ├── BaseDeDatos/
    │   └── Programacion2/
    └── 6toCiclo/
        ├── AlgoritmosAvanzados/
        ├── ArquitecturaComputadoras/
        └── SistemasOperativos/
```

Las carpetas con nombres como `Lab3_2025-1` o `Ex2_2024-2` son laboratorios o exámenes de ciclos anteriores resueltos como práctica.

## Contenido

| Curso | Carpeta | Lenguaje / herramienta | Temas |
| --- | --- | --- | --- |
| Fundamentos de Programación | [`EEGGCC/FundaProg`](EEGGCC/FundaProg) | PSeInt, C | Estructuras de control, funciones, arreglos |
| Técnicas de Programación | [`EEGGCC/TP`](EEGGCC/TP) | C++ | Arreglos, cadenas, estructuras, archivos CSV/TXT, memoria dinámica, bibliotecas propias, listas, TADs |
| Programación 2 | [`5toCiclo/Programacion2`](Ing_Informatica/5toCiclo/Programacion2) | C++, Java | Punteros y memoria dinámica, POO (herencia, polimorfismo, sobrecarga de operadores), plantillas y STL (`vector`, `list`, `map`), introducción a Java |
| Algoritmia y Estructura de Datos | [`5toCiclo/Algoritmia`](Ing_Informatica/5toCiclo/Algoritmia) | C++ | Fuerza bruta, recursión, divide y vencerás, TADs (pilas, colas, listas), árboles binarios y árboles binarios de búsqueda |
| Base de Datos | [`5toCiclo/BaseDeDatos`](Ing_Informatica/5toCiclo/BaseDeDatos) | Oracle SQL, PL/SQL | DDL y DML, restricciones de integridad, consultas, bloques anónimos, `%TYPE`/`%ROWTYPE`, funciones, procedimientos, cursores, triggers |
| Algoritmos Avanzados | [`6toCiclo/AlgoritmosAvanzados`](Ing_Informatica/6toCiclo/AlgoritmosAvanzados) | C++ | Backtracking, programación dinámica, heurísticas voraces, GRASP, algoritmos genéticos |
| Arquitectura de Computadoras | [`6toCiclo/ArquitecturaComputadoras`](Ing_Informatica/6toCiclo/ArquitecturaComputadoras) | Logisim Evolution, NASM, GDB | Computadora de 8 bits construida en clase (GRIDHO) con periféricos (teclado, pantalla), lenguaje Assembly x86-64 |
| Sistemas Operativos | [`6toCiclo/SistemasOperativos`](Ing_Informatica/6toCiclo/SistemasOperativos) | C (Linux, POSIX) | Procesos (`fork`, `wait`), señales, IPC (pipes, FIFOs, colas de mensajes, memoria compartida, `socketpair`), semáforos y variables de condición, gestión de memoria (mapa de bits, lista libre, reubicación), paginación, sistema de archivos FAT (ejemplos proporcionados en el laboratorio) |

## Cómo compilar y ejecutar

```bash
# C++ (Técnicas de Programación, Programación 2, Algoritmia, Algoritmos Avanzados)
g++ -std=c++17 *.cpp -o programa && ./programa

# Assembly x86-64 (NASM, Linux)
nasm -f elf64 archivo.asm -o archivo.o && ld archivo.o -o exe_archivo && ./exe_archivo
```

## Autor

Carlos Gabriel Florian Silva — estudiante de Ingeniería Informática, PUCP
[LinkedIn](https://linkedin.com/in/carlos-florian-silva)
