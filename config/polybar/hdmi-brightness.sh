#!/usr/bin/env bash
# Brilho do monitor externo via DDC/CI (ddcutil).
#
# Uso: hdmi-brightness.sh get | up | down
#
# O barramento I2C do monitor é detectado automaticamente na primeira
# execução e guardado em cache. Para fixar um barramento, defina DDC_BUS
# (veja "ddcutil detect"). Para forçar nova detecção, apague o cache:
#   rm "${XDG_RUNTIME_DIR:-/tmp}/i3dotfiles-ddc-bus"

STEP="${DDC_STEP:-5}"
CACHE="${XDG_RUNTIME_DIR:-/tmp}/i3dotfiles-ddc-bus"

detect_bus() {
  ddcutil detect --brief 2>/dev/null \
    | awk '/^Display/{d=1} d && /I2C bus:/{sub("/dev/i2c-","",$3); print $3; exit}'
}

BUS="${DDC_BUS:-}"
if [ -z "$BUS" ]; then
  [ -s "$CACHE" ] && BUS=$(cat "$CACHE")
  if [ -z "$BUS" ]; then
    BUS=$(detect_bus)
    [ -n "$BUS" ] && echo "$BUS" > "$CACHE"
  fi
fi

refresh_bar() {
  polybar-msg action "#hdmi-brightness.hook.0" >/dev/null 2>&1
}

if [ -z "$BUS" ]; then
  [ "$1" = "get" ] && echo "BRI ?%"
  exit 1
fi

case "$1" in
  get)  v=$(ddcutil --bus "$BUS" getvcp 10 --brief 2>/dev/null | awk '{print $4}')
        echo "BRI ${v:-?}%" ;;
  up)   ddcutil --bus "$BUS" --noverify setvcp 10 + "$STEP"; refresh_bar ;;
  down) ddcutil --bus "$BUS" --noverify setvcp 10 - "$STEP"; refresh_bar ;;
  *)    echo "Uso: $0 get|up|down" >&2; exit 2 ;;
esac
