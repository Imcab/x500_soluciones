#!/usr/bin/env python3
"""Genera los nodos de x500_retos y x500_soluciones desde master/.

    python3 tools/generar.py

Cada archivo de master/ es la solución con las partes del reto marcadas:

    código común
    // @reto
    lo que ve el equipo: TODOs, pistas y un sustituto que compila
    // @solucion
    la solución
    // @fin

Un bloque puede ser solo `// @reto ... // @fin` o solo `// @solucion ... // @fin`.
@PAQUETE@ se cambia por "retos" o "soluciones" (para los `ros2 run`).

Salida:
    ../x500_retos/src/<nodo>.cpp       (se sube a git: el equipo lo resuelve)
    src/<nodo>.cpp                     (git lo ignora: queda en esta máquina)

Así el reto es SIEMPRE la solución menos las piezas, sin copiar a mano.
"""
import pathlib
import re
import sys

HERE = pathlib.Path(__file__).resolve().parents[1]
RETOS = HERE.parent / 'x500_retos' / 'src'
SOLUCIONES = HERE / 'src'
MARK = re.compile(r'^\s*//\s*@(reto|solucion|fin)\s*$')


def split(path):
    """Regresa (líneas del reto, líneas de la solución)."""
    reto, sol, mode = [], [], 'both'
    for n, line in enumerate(path.read_text().splitlines(keepends=True), 1):
        m = MARK.match(line)
        if m:
            tag = m.group(1)
            expected = {'both': ('reto', 'solucion'), 'reto': ('solucion', 'fin'), 'solucion': ('fin',)}
            if tag not in expected[mode]:
                sys.exit(f'{path.name}:{n}: @{tag} fuera de lugar (estado {mode})')
            mode = 'both' if tag == 'fin' else tag
            continue
        if mode in ('both', 'reto'):
            reto.append(line)
        if mode in ('both', 'solucion'):
            sol.append(line)
    if mode != 'both':
        sys.exit(f'{path.name}: falta un // @fin')
    return ''.join(reto), ''.join(sol)


def main():
    RETOS.mkdir(parents=True, exist_ok=True)
    SOLUCIONES.mkdir(parents=True, exist_ok=True)
    for src in sorted((HERE / 'master').glob('*.cpp')):
        reto, sol = split(src)
        (RETOS / src.name).write_text(reto.replace('@PAQUETE@', 'retos'))
        (SOLUCIONES / src.name).write_text(
            '// Solución: generado desde master/ con tools/generar.py, no editar aquí.\n'
            + sol.replace('@PAQUETE@', 'soluciones'))
        print(f'{src.name}: reto {reto.count(chr(10))} líneas, solución {sol.count(chr(10))} líneas')


if __name__ == '__main__':
    main()
