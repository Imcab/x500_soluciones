#!/bin/bash
# probar.sh: PX4 SITL + agente sin ventanas, para probar las misiones a mano o en scripts.
#
#   tools/probar.sh up MUNDO [MODELO]   # Gazebo headless + PX4 + agente XRCE (espera ~40 s)
#   tools/probar.sh sin-qgc             # NAV_DLL_ACT=0: deja armar sin QGroundControl
#   tools/probar.sh con-qgc             # NAV_DLL_ACT al valor por defecto (2)
#   tools/probar.sh down                # apaga todo lo que levantó "up"
#
# Logs en /tmp/x500_probar/. Uso normal (con ventanas y QGC): vespo up --sim.
D=/tmp/x500_probar
mkdir -p $D
WS=/data/vespo_ws
ROOTFS=/data/PX4-Autopilot/build/px4_sitl_default/rootfs
B=../bin

case $1 in
up)
  # Sin cargador la laptop se apaga de golpe a los pocos minutos (Gazebo +
  # PX4 + la GPU piden más de lo que da la batería): mejor no arrancar.
  if [ "$(cat /sys/class/power_supply/A*/online 2>/dev/null | head -1)" = "0" ] && [ -z "$SIN_CARGADOR" ]; then
    echo "La laptop está con batería: conecta el cargador (o SIN_CARGADOR=1 para forzar)."; exit 1
  fi
  cd $WS && source install/setup.bash
  model=${3:+--custom $3}
  # Con tope de memoria (6 GB): si algo se dispara, el sistema mata la
  # simulación y no traba la computadora (una cámara pesada ya lo hizo).
  setsid systemd-run --user --scope -q -p MemoryMax=6G -p MemorySwapMax=512M \
    bash -c "sleep infinity | vespo simulate --world $2 $model --headless --no-follow > $D/sitl.log 2>&1" \
    < /dev/null > /dev/null 2>&1 &
  echo $! > $D/sitl.pid
  ( exec setsid MicroXRCEAgent udp4 -p 8888 > /dev/null 2>&1 < /dev/null ) &
  echo $! > $D/agent.pid
  sleep 40
  grep -a "Preflight Fail" $D/sitl.log | sort -u ;;
sin-qgc)
  cd $ROOTFS && $B/px4-param set NAV_DLL_ACT 0 > /dev/null && echo "NAV_DLL_ACT = 0" ;;
con-qgc)
  cd $ROOTFS && $B/px4-param reset NAV_DLL_ACT > /dev/null; sleep 3
  $B/px4-param show NAV_DLL_ACT | grep NAV_DLL ;;
down)
  kill "$(cat $D/agent.pid 2>/dev/null)" 2>/dev/null
  pg=$(ps -o pgid= -p "$(cat $D/sitl.pid 2>/dev/null)" 2>/dev/null | tr -d ' ')
  [ -n "$pg" ] && kill -TERM -"$pg"
  sleep 4
  # vespo no apaga su servidor de Gazebo con SIGTERM: el de nuestros mundos
  for p in $(pgrep -f "gz sim -r -s $WS/install/x500_retos"); do kill "$p"; done
  sleep 2 ;;
*)
  sed -n 2,9p "$0" ;;
esac
