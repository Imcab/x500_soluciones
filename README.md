# x500_soluciones (privado)

Las soluciones de [`x500_retos`](https://github.com/Imcab/vespo_ws/tree/main/src/x500_retos).
Este repo es privado a propósito: el equipo resuelve los retos sin verlas.

## Instalar

Va dentro del workspace, junto a `x500_retos` (`vespo_ws` lo ignora en git):

```bash
cd /data/vespo_ws/src
git clone git@github.com:Imcab/x500_soluciones.git
vespo build
```

## Cómo está hecho

**No editar `src/`**: se genera. La fuente única de cada nodo está en
`master/<nodo>.cpp`: la solución con las partes del reto marcadas

```cpp
// @reto
   ... lo que ve el equipo: TODOs, pistas y un sustituto que compila ...
// @solucion
   ... la solución ...
// @fin
```

`python3 tools/generar.py` escribe `src/<nodo>.cpp` (la solución) y
`../x500_retos/src/<nodo>.cpp` (el reto). Así el reto es siempre la solución
menos las piezas. Después de cambiar algo en `master/`: generar, compilar y
subir los dos repos (este y `vespo_ws` con el reto).

## Correr

```bash
# Nivel 1
ros2 run x500_soluciones estrella_show       # vespo up --sim --world plaza_show
ros2 run x500_soluciones inspeccion_pilar    # --world puente_rio
ros2 run x500_soluciones entrega_domicilio   # --world barrio_entrega
# Nivel 2
ros2 run x500_soluciones guardian_geocerca   # --world plaza_concierto (+ vuelo_prueba)
ros2 launch x500_retos cueva.launch.py paquete:=x500_soluciones      # --world cueva --custom x500_lidar_2d
# Nivel 3
ros2 launch x500_retos caza.launch.py paquete:=x500_soluciones       # --world zona_bodegas --custom x500_cam_abajo
ros2 launch x500_retos estacion.launch.py paquete:=x500_soluciones   # --world base_carga --custom x500_cam_abajo
```

Probar sin ventanas ni QGC: `tools/probar.sh up MUNDO [MODELO]`, luego
`tools/probar.sh sin-qgc` (PX4 no arma sin estación de tierra), correr el
nodo, y al final `tools/probar.sh con-qgc` y `tools/probar.sh down`. La
simulación corre con un tope de 6 GB de RAM para no trabar la computadora.

## Resultados en SITL (PX4 v1.17)

| Misión | Resultado |
|---|---|
| 1 Estrella | 11/11 vértices a < 0.2 m (límite 0.5) |
| 2 Pilar | 3 vueltas, radio ±0.11 m (0.3), yaw < 6.1° (10°) |
| 3 Entrega | completa en ~2 min, termina a 0.01 m de la H (1.5) |
| 4 Geocerca | se detiene dentro de la cerca a 4 y 5.5 m/s (límite 1 m afuera) |
| 5 Cueva | la cruza en 48 s, 1.16 m mínimo de la roca (0.6), 0.16 m de la plataforma |
| 6 Caza | encuentra el ArUco 7 e ignora los señuelos; seguimiento en ajuste (falta la prueba final) |
| 7 Estación | compila; falta probarla en SITL |
