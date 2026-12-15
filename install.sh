#!/usr/bin/env bash
# Instala as configs do i3dotfiles em ~/.config.
#
# - Não usa sudo e não instala pacotes (veja o README para o comando apt).
# - Faz backup de qualquer arquivo que já exista antes de substituí-lo.
# - Pede confirmação antes de copiar. Use -y para pular a confirmação.

set -euo pipefail

REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
SRC_DIR="$REPO_DIR/config"
CONFIG_DIR="${XDG_CONFIG_HOME:-$HOME/.config}"
BACKUP_DIR="$HOME/.i3dotfiles-backup/$(date +%Y%m%d-%H%M%S)"

FILES=(
  i3/config
  polybar/config.ini
  polybar/launch.sh
  polybar/hdmi-brightness.sh
  picom.conf
  gtk-3.0/settings.ini
  gtk-4.0/settings.ini
  gsimplecal/config
)

DEPS=(i3 polybar rofi picom feh brightnessctl ddcutil gpaste-client
      gnome-screenshot dex xss-lock i3lock xrandr arandr
      udiskie gsimplecal)

ASSUME_YES=false
[ "${1:-}" = "-y" ] && ASSUME_YES=true

echo "== Dependências"
missing=()
for d in "${DEPS[@]}"; do
  command -v "$d" >/dev/null 2>&1 || missing+=("$d")
done
if [ ${#missing[@]} -gt 0 ]; then
  echo "Faltando: ${missing[*]}"
  echo "Instale os pacotes listados no README antes de continuar."
  $ASSUME_YES || { read -r -p "Continuar mesmo assim? [s/N] " r; [[ "$r" =~ ^[sSyY]$ ]] || exit 1; }
else
  echo "Todas presentes."
fi

echo
echo "== Arquivos que serão instalados em $CONFIG_DIR"
for f in "${FILES[@]}"; do
  if [ -e "$CONFIG_DIR/$f" ]; then
    if cmp -s "$SRC_DIR/$f" "$CONFIG_DIR/$f"; then
      echo "  igual      $f"
    else
      echo "  substituir $f (backup em $BACKUP_DIR)"
    fi
  else
    echo "  criar      $f"
  fi
done

if ! $ASSUME_YES; then
  echo
  read -r -p "Aplicar? [s/N] " r
  [[ "$r" =~ ^[sSyY]$ ]] || { echo "Nada foi alterado."; exit 0; }
fi

for f in "${FILES[@]}"; do
  src="$SRC_DIR/$f"
  dst="$CONFIG_DIR/$f"
  if [ -e "$dst" ] && ! cmp -s "$src" "$dst"; then
    mkdir -p "$BACKUP_DIR/$(dirname "$f")"
    cp -p "$dst" "$BACKUP_DIR/$f"
  fi
  mode=644
  [[ "$f" == *.sh ]] && mode=755
  install -D -m "$mode" "$src" "$dst"
done

echo
echo "Pronto."
[ -d "$BACKUP_DIR" ] && echo "Backups em: $BACKUP_DIR"
cat <<'EOF'

Próximos passos:
  1. Adicione seu usuário aos grupos video e i2c (veja o README) e REINICIE o computador.
  2. Na tela de login, escolha a sessão "i3".
  3. Defina um papel de parede: feh --bg-fill /caminho/da/imagem.png
  4. Revise os nomes de hardware no polybar (bateria e backlight), se necessário.
Se já estiver no i3: Super+Shift+R reinicia o i3 no lugar.
EOF
