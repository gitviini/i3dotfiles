#!/usr/bin/env bash
# Abre uma barra do polybar por monitor.
# O monitor primário recebe a barra "main" (com a bandeja do sistema);
# os demais recebem a barra "secondary". Só pode existir uma bandeja por vez.

killall -q polybar
while pgrep -u "$UID" -x polybar >/dev/null; do sleep 0.2; done

PRIMARY=$(xrandr --query | awk '/ connected primary/{print $1}')
[ -z "$PRIMARY" ] && PRIMARY=$(polybar --list-monitors | head -1 | cut -d: -f1)

for m in $(polybar --list-monitors | cut -d: -f1); do
  if [ "$m" = "$PRIMARY" ]; then
    MONITOR=$m polybar --reload main &
  else
    MONITOR=$m polybar --reload secondary &
  fi
done
