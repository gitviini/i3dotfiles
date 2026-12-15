# i3dotfiles

Configuração do **i3** sobre o **Linux Mint (Cinnamon)**, mantendo os apps e as
configurações do Cinnamon disponíveis. O Cinnamon continua instalado: na tela
de login você escolhe entre a sessão "Cinnamon" e a sessão "i3".

O que está incluído:

| Componente | Função |
|---|---|
| i3 | gerenciador de janelas *tiling* |
| polybar | barra de status (uma por monitor, bandeja no monitor primário) |
| rofi | lançador de apps (Super + D) |
| picom | compositor (sem *tearing*; transparência opcional) |
| feh | papel de parede |
| brightnessctl | brilho da tela do notebook |
| ddcutil | brilho do monitor externo via DDC/CI |
| arandr | posição, resolução e layouts dos monitores (manual) |
| udiskie | montagem automática de pendrives, com ícone na bandeja |
| gsimplecal | calendário ao clicar na data |
| GPaste | histórico da área de transferência |
| gnome-screenshot | capturas de tela |
| GTK settings | tema escuro do Mint nos apps quando rodando no i3 |

Testado com: Linux Mint 22 (base Ubuntu 24.04), X11, LightDM, i3 4.23,
polybar 3.7.1, picom v10, ddcutil 1.4.1, brightnessctl 0.5.1, arandr 0.1.11.

---

## Instalação rápida

```bash
# 1. Pacotes
sudo apt update
sudo apt install i3 rofi picom polybar feh brightnessctl ddcutil arandr udiskie gsimplecal gpaste-2 gnome-screenshot x11-xserver-utils

# 2. Permissões para controlar o brilho (tela do notebook e monitor externo)
sudo usermod -aG video,i2c $USER

# 3. Configs
git clone <url-deste-repositorio> ~/i3dotfiles
cd ~/i3dotfiles
./install.sh
```

4. **Reinicie o computador** (não basta sair da sessão; veja
   [Solução de problemas](#solução-de-problemas)).
5. Na tela de login, clique no ícone de sessão e escolha **i3**.
6. Defina um papel de parede (veja [Papel de parede](#papel-de-parede)).
7. Confira os [ajustes por máquina](#ajustes-por-máquina).

O `install.sh` não usa `sudo`, mostra o que vai fazer, pede confirmação e faz
backup de qualquer arquivo existente em `~/.i3dotfiles-backup/<data>/`.

---

## Estrutura do repositório

```
config/
├── i3/config                  -> ~/.config/i3/config
├── polybar/config.ini         -> ~/.config/polybar/config.ini
├── polybar/launch.sh          -> ~/.config/polybar/launch.sh
├── polybar/hdmi-brightness.sh -> ~/.config/polybar/hdmi-brightness.sh
├── picom.conf                 -> ~/.config/picom.conf
├── gtk-3.0/settings.ini       -> ~/.config/gtk-3.0/settings.ini
├── gtk-4.0/settings.ini       -> ~/.config/gtk-4.0/settings.ini
└── gsimplecal/config          -> ~/.config/gsimplecal/config
install.sh                     instala as configs com backup
```

---

## Atalhos

`Super` é a tecla Windows (`$mod` no config).

### Básico

| Atalho | Ação |
|---|---|
| Super + Enter | terminal |
| Super + D | lançador de apps (rofi); Ctrl + Tab alterna apps/comandos |
| Super + Shift + Q | fechar janela |
| Super + 1…0 | ir para o workspace 1…10 |
| Super + Shift + 1…0 | mover janela para o workspace |
| Super + J / K / L / Ç (ou setas) | mover o foco |
| Super + Shift + J / K / L / Ç (ou setas) | mover a janela |
| Super + H / Super + V | próxima janela abre ao lado / abaixo |
| Super + F | tela cheia |
| Super + S / W / E | layout empilhado / em abas / dividido |
| Super + Shift + Espaço | alternar janela flutuante |
| Super + R | modo de redimensionar (Esc sai) |
| Super + Shift + C | recarregar config |
| Super + Shift + R | reiniciar o i3 no lugar (mantém as janelas) |
### Extras deste repositório

| Atalho | Ação |
|---|---|
| Super + Escape | bloquear a tela |
| Super + Tab | lista de janelas abertas (rofi) |
| Super + Shift + E | menu de sistema: (B) bloquear, (S) suspender, (E) sair do i3, (R) reiniciar, (D) desligar; Esc cancela |
| Print | captura da tela inteira (salva em `~/Imagens`) |
| Shift + Print | captura de uma área |
| Super + Print | captura da janela ativa |
| Ctrl + Shift + Print | área direto para a área de transferência |
| Fn + brilho | brilho da tela do notebook |
| Shift + Fn + brilho | brilho do monitor externo (DDC/CI) |
| rolagem sobre `BRI` na barra | brilho do monitor daquela barra |
| `VOL` na barra | rolagem: volume; clique: silenciar; botão direito: configurações de som |
| clique na data da barra | calendário |
| Super + Shift + V | histórico da área de transferência (GPaste) |
| Super + G | ligar/desligar espaços entre janelas (todos os workspaces) |
| Super + Shift + G | ligar/desligar espaços (só no workspace atual) |
| teclas de volume | volume (pactl) |

---

## Passo a passo: como esta configuração foi montada

Esta seção explica cada parte, na ordem em que foi feita, para que você possa
reproduzir ou adaptar manualmente sem o `install.sh`.

### 1. i3 no Linux Mint

```bash
sudo apt install i3
```

O pacote `i3` traz também `i3status`, `i3lock`, `dmenu` (pacote
`suckless-tools`), `dunst` (notificações), `dex` e `xss-lock`.

Saia da sessão, escolha **i3** na tela de login e, no assistente da primeira
execução, gere o config com **Win** como `$mod`. O assistente detecta o layout
do teclado: num teclado ABNT2, a tecla à direita do L vira `ccedilla` (Ç) nos
atalhos de foco/movimento.

O config deste repositório parte desse arquivo gerado. Os blocos adicionados
ficam no fim de `config/i3/config`.

Linhas importantes do config padrão que continuam valendo:

- `exec --no-startup-id dex --autostart --environment i3`: o `dex` abre os
  apps de inicialização automática do sistema (`/etc/xdg/autostart` e
  `~/.config/autostart`), os mesmos do Cinnamon. É por isso que blueman,
  ibus, picom e outros aparecem sozinhos no i3.
- `exec --no-startup-id nm-applet`: ícone de rede na bandeja.
- `xss-lock ... i3lock`: bloqueia a tela antes de suspender.

### 2. Tema escuro nos apps GTK

No Cinnamon, quem aplica o tema aos apps é o serviço de configurações do
próprio Cinnamon, que **não roda no i3**. Sem ele, os apps GTK leem o tema de
`~/.config/gtk-3.0/settings.ini` e `~/.config/gtk-4.0/settings.ini`:

```ini
[Settings]
gtk-theme-name=Mint-Y-Dark-Aqua
gtk-icon-theme-name=Mint-Y-Sand
gtk-cursor-theme-name=Bibata-Modern-Classic
gtk-application-prefer-dark-theme=1
```

Use os mesmos nomes de tema, ícones e cursor que você usa no Cinnamon:

```bash
gsettings get org.cinnamon.desktop.interface gtk-theme
gsettings get org.cinnamon.desktop.interface icon-theme
gsettings get org.cinnamon.desktop.interface cursor-theme
```

Temas disponíveis: `ls /usr/share/themes`. Os apps precisam ser reabertos para
pegar o tema. Os apps de configuração do Cinnamon continuam funcionando no i3
(`cinnamon-settings`, `cinnamon-settings sound`, `cinnamon-settings display`…).

### 3. Lançador: rofi

```bash
sudo apt install rofi
```

```
bindsym $mod+d exec --no-startup-id "rofi -modi drun,run -show drun"
```

**Atenção às aspas:** no i3, a vírgula separa comandos. Sem as aspas, o
`drun,run` é quebrado e o i3 mostra um erro do tipo
`Expected one of these tokens`. O `i3 -C` (validação do config) **não**
detecta esse erro, porque o conteúdo do `exec` só é interpretado na hora de
executar.

Tema do rofi (opcional): `rofi-theme-selector`.

### 4. Barra: polybar

```bash
sudo apt install polybar
```

Arquivos: `config/polybar/config.ini` e `config/polybar/launch.sh`.

- O `launch.sh` abre **uma barra por monitor**: a barra `main` no monitor
  primário (com a bandeja do sistema) e a `secondary` nos demais.
- No polybar 3.7, a bandeja é um **módulo** (`[module/tray]`,
  `type = internal/tray`) que precisa estar em `modules-right`. Configs antigos
  da internet usam `tray-position = right`, que não funciona mais.
- **Só um programa pode ter a bandeja.** Por isso o bloco `bar { … }` do i3bar
  foi comentado no config do i3. Se o i3bar estiver aberto, o polybar avisa
  `Systray selection already managed` e a bandeja fica vazia.
- O i3 abre o polybar com:

  ```
  exec_always --no-startup-id ~/.config/polybar/launch.sh
  ```

- O `--reload` faz o polybar se recarregar sozinho quando o `config.ini` é
  salvo.

Módulos: workspaces do i3, volume, brilho, bateria, disco livre, memória, CPU,
data e bandeja. Clique na data para abrir o calendário (seção 14).

Depois de trocar o i3bar pelo polybar, **reinicie o i3 no lugar**
(Super + Shift + R): só recarregar não fecha o i3bar já aberto.

### 5. Brilho da tela do notebook

```bash
sudo apt install brightnessctl
sudo usermod -aG video $USER
# reinicie o computador
```

O valor do brilho fica em `/sys/class/backlight/<card>/brightness`, que por
padrão só o root pode alterar. O pacote `brightness-udev` (dependência do
`brightnessctl`) libera a escrita para o grupo `video`; por isso o usuário
precisa estar nesse grupo.

No i3:

```
bindsym XF86MonBrightnessUp exec --no-startup-id brightnessctl set +5%
bindsym XF86MonBrightnessDown exec --no-startup-id brightnessctl set 5%-
```

No polybar, o módulo `backlight` usa `enable-scroll = true` para mudar o
brilho com a rolagem do mouse.

Teste: `brightnessctl set 50%` (sem sudo). Se aparecer
`Permission denied`, o grupo `video` ainda não está ativo na sessão (`id -nG`).

### 6. Brilho do monitor externo (DDC/CI)

Monitores externos não têm o arquivo de backlight: o brilho é ajustado pelo
cabo, via **DDC/CI**.

```bash
sudo apt install ddcutil
sudo usermod -aG i2c $USER
# reinicie o computador
ddcutil detect      # deve listar o monitor externo com um "I2C bus"
ddcutil getvcp 10   # lê o brilho atual
```

Se o `detect` não encontrar o monitor, ative a opção DDC/CI no menu do próprio
monitor. Alguns monitores não suportam.

O script `config/polybar/hdmi-brightness.sh` (`get` / `up` / `down`) detecta o
barramento I2C na primeira execução e guarda em cache em
`$XDG_RUNTIME_DIR/i3dotfiles-ddc-bus`. Para fixar um barramento, defina
`DDC_BUS`; para mudar o passo, `DDC_STEP` (padrão 5).

- No polybar, a barra `secondary` mostra o módulo `hdmi-brightness`
  (`custom/ipc`), com rolagem para ajustar. O script avisa a barra via
  `polybar-msg`, por isso `enable-ipc = true` no `[bar/main]`.
- No i3, Shift + Fn de brilho chama o mesmo script.

Limitações: cada ajuste leva cerca de meio segundo; mudanças feitas pelos
botões do monitor só aparecem na barra no próximo ajuste. Com mais de um
monitor externo, o script controla o primeiro que o `ddcutil detect` listar.

### 7. Aparência: bordas, espaços e cores

Bloco "Aparência" no fim do config do i3:

```
set $destaque #645394

default_border normal 2          # barra de título + borda de 2 px
default_floating_border normal 2

gaps inner 8                     # espaço entre janelas
gaps outer 0                     # extra até a borda da tela

# class                 borda     fundo     texto   indicador filho
client.focused          $destaque $destaque #ffffff #c084fc   $destaque
client.focused_inactive #333333   #222222   #aaaaaa #333333   #333333
client.unfocused        #333333   #222222   #888888 #333333   #333333
client.urgent           #e06c75   #e06c75   #ffffff #e06c75   #e06c75
```

- No i3 ≥ 4.22 os espaços são nativos (não precisa de i3-gaps). O espaço até a
  borda da tela é `inner + outer`; com `outer 0`, fica igual ao espaço entre
  janelas.
- `default_border` vale só para janelas abertas depois da mudança.
- Colunas das cores: borda da barra de título, fundo da barra, texto,
  indicador (lado onde a próxima janela abre) e borda da janela ("filho").
  Sem a 5ª coluna, o i3 usa a cor do fundo.

No polybar, a cor de destaque do workspace ativo é `primary` em `[colors]`.

Para ligar e desligar os espaços:

```
bindsym $mod+g gaps inner all toggle 8
bindsym $mod+Shift+g gaps inner current toggle 8
```

O atalho vale até o próximo recarregamento do i3.

### 8. Compositor e transparência: picom

```bash
sudo apt install picom
```

O pacote instala `/etc/xdg/autostart/picom.desktop`, então o `dex` abre o
picom sozinho, lendo `~/.config/picom.conf`. O config deste repositório deixa
tudo **opaco** e só ativa o `vsync`. Para usar transparência, ajuste:

```
active-opacity = 1.0;    # janela em foco
inactive-opacity = 1.0;  # janelas sem foco (ex.: 0.90)
frame-opacity = 1.0;     # barras de título e bordas (ex.: 0.80)
```

Janelas em tela cheia ficam sempre opacas (`opacity-rule`). O picom não separa
barra de título e borda: as duas formam a "moldura" (`frame-opacity`).

Para aplicar sem sair da sessão:

```bash
pkill -x picom; picom -b --config ~/.config/picom.conf
```

No polybar, cores com 8 dígitos (`#AARRGGBB`) têm opacidade, por exemplo
`background = #d9222222` (85%).

### 9. Papel de parede

```bash
sudo apt install feh
feh --bg-fill /caminho/da/imagem.png
```

O `feh` grava o último comando em `~/.fehbg`, e o i3 restaura o fundo ao
entrar na sessão com:

```
exec --no-startup-id ~/.fehbg
```

Opções: `--bg-fill` (preenche e corta), `--bg-scale` (estica), `--bg-center`,
`--bg-max`. Com dois monitores, passe duas imagens para usar uma em cada.
Imagens do Mint: `/usr/share/backgrounds/linuxmint-wallpapers/`.

### 10. Histórico da área de transferência: GPaste

O GPaste 45 não tem mais um applet de bandeja próprio; o ícone do Cinnamon é
um applet do painel do Cinnamon, que não roda no i3. No i3:

```
exec --no-startup-id gpaste-client start
bindsym $mod+Shift+v exec --no-startup-id gpaste-client ui
```

### 11. Capturas de tela

O `gnome-screenshot` já vem no Mint. Atalhos na tabela acima. As capturas vão
para `~/Imagens` (ou `~/Pictures`).

### 12. Bloqueio de tela e suspensão

No i3 não existe o gerenciador de energia do Cinnamon. O comportamento vem de
três peças:

| Peça | Papel |
|---|---|
| `xss-lock` | chama o `i3lock` quando a tela fica ociosa e antes de suspender |
| `i3lock` | a tela de bloqueio |
| `systemd-logind` | suspende ao fechar a tampa |

Linha do config (já vem no config padrão do i3; aqui com fundo escuro, porque
sem `-c` o `i3lock` mostra uma tela branca):

```
exec --no-startup-id xss-lock --transfer-sleep-lock -- i3lock --nofork -c 1e1e1e
```

Comportamento resultante:

| Situação | O que acontece |
|---|---|
| 10 min sem usar | a tela bloqueia e desliga (padrão do X: `xset q`) |
| fechar a tampa | suspende, bloqueando antes |
| fechar a tampa com monitor externo | não suspende (padrão do logind) |
| Super + Escape | bloqueia na hora (`loginctl lock-session`, que passa pelo `xss-lock`) |

Para desbloquear, digite a senha e aperte Enter: o `i3lock` não mostra campo
de senha; o círculo pisca em vermelho se a senha estiver errada.

**Menu de sistema** (Super + Shift + E): um `mode` do i3 que substitui o aviso
padrão de sair. Enquanto ele está ativo, o polybar mostra as opções:

```
set $sistema (b) bloquear  (s) suspender  (e) sair  (r) reiniciar  (d) desligar
mode "$sistema" {
    bindsym b exec --no-startup-id loginctl lock-session, mode "default"
    bindsym s exec --no-startup-id systemctl suspend, mode "default"
    bindsym e exec --no-startup-id i3-msg exit, mode "default"
    bindsym r exec --no-startup-id systemctl reboot, mode "default"
    bindsym d exec --no-startup-id systemctl poweroff, mode "default"
    bindsym Escape mode "default"
    bindsym Return mode "default"
}
bindsym $mod+Shift+e mode "$sistema"
```

Aqui a vírgula é intencional: separa os dois comandos (executar a ação e
voltar ao modo normal).

Ajustes:

- Tempo até bloquear (em segundos): `xset s 300 300` (vale até o próximo
  login; para fixar, adicione um `exec --no-startup-id xset s 300 300` ao
  config).
- Comportamento da tampa: `HandleLidSwitch=` em `/etc/systemd/logind.conf`
  (exige sudo e reiniciar o `systemd-logind`).
- Depois de trocar a linha do `xss-lock`, reinicie-o (ou saia e entre de novo):

  ```bash
  pkill -x xss-lock
  i3-msg 'exec --no-startup-id xss-lock --transfer-sleep-lock -- i3lock --nofork -c 1e1e1e'
  ```

### 13. Monitores: arandr

O layout salvo nas configurações de tela do Cinnamon
(`~/.config/cinnamon-monitors.xml`) só é aplicado pelo Cinnamon. No i3, sem
nada configurado, os monitores ficam lado a lado na ordem padrão do X.

Aqui os layouts são escolhidos **manualmente** com o `arandr`, uma interface
gráfica para o `xrandr`:

```bash
sudo apt install arandr
arandr   # ou pelo rofi (Super + D)
```

- **Arrumar:** arraste os retângulos dos monitores para a posição desejada (ex.:
  externo em cima e notebook embaixo). Clique com o botão direito num monitor
  para mudar resolução, rotação, ligar/desligar ou torná-lo primário.
  **Aplicar** (ícone ✓) aplica na hora.
- **Salvar um layout:** *Layout → Salvar como*. O arandr grava um script em
  `~/.screenlayout/` (ex.: `empilhado.sh`, `notebook.sh`) com o comando
  `xrandr` correspondente.
- **Alternar:** *Layout → Abrir*, escolha o layout salvo e clique em
  **Aplicar**. O script também pode ser executado direto no terminal.

O layout **não é aplicado sozinho no login**. Se quiser um layout padrão ao
entrar, adicione ao config do i3 (antes do polybar):

```
exec --no-startup-id ~/.screenlayout/padrao.sh
```

Polybar depois de mudar o layout:

- Mover ou redimensionar monitores: a barra se reposiciona sozinha
  (`screenchange-reload = true`).
- Ligar ou desligar um monitor: reinicie o i3 (Super + Shift + R) para o
  `launch.sh` abrir ou fechar a barra daquele monitor.
- A barra com a bandeja fica no monitor **primário**; defina-o no arandr.

Por que não o `autorandr`: ele salva perfis e troca o layout sozinho ao
conectar ou desconectar monitores. Esta configuração prefere escolher o layout
à mão; se instalar o autorandr, não use os dois ao mesmo tempo. Ao salvar um
perfil do autorandr logo depois de desconectar um monitor, ele pode recusar
com "is not off … but is disconnected": desligue a saída antes
(`xrandr --output <SAIDA> --off`).

### 14. Equivalentes dos applets do Cinnamon

Os applets do painel do Cinnamon só rodam dentro do Cinnamon. No i3 cada um
tem um substituto:

| Applet do Cinnamon | No i3 |
|---|---|
| Menu, Favoritos | rofi (Super + D) |
| Lista de janelas | rofi em modo janela (Super + Tab) |
| Bandeja / xapp-status | bandeja do polybar (`[module/tray]`) |
| Notificações | dunst (vem com o pacote i3) |
| Rede | `nm-applet` |
| Teclado | ibus (indicador na bandeja) |
| Impressoras | applet do system-config-printer (aberto pelo `dex`) |
| Som | módulo `pulseaudio` do polybar |
| Energia | módulo `battery` do polybar |
| Calendário | clique na data do polybar abre o `gsimplecal` |
| Dispositivos removíveis | `udiskie` |
| Seletor de workspaces | módulo `i3` do polybar |
| Monitor do sistema | módulos `cpu` e `memory` do polybar |
| GPaste | Super + Shift + V |

```bash
sudo apt install udiskie gsimplecal
```

**Som** (`[module/pulseaudio]`): mostra `VOL 50%`. Rolagem muda o volume,
clique silencia e o botão direito abre `cinnamon-settings sound`. Funciona com
PipeWire (via `pipewire-pulse`, padrão no Mint 22) e controla a saída padrão
atual, inclusive fones Bluetooth.

**Calendário:** o rótulo da data usa uma ação de clique do polybar:

```ini
label = %{A1:gsimplecal &:}%date%%{A}
```

Clicar de novo fecha o calendário. A posição e o fechamento ao clicar fora
ficam em `~/.config/gsimplecal/config`:

```
mainwindow_position = mouse
close_on_unfocus = 1
```

**Dispositivos removíveis:** o `udiskie` monta pendrives e HDs externos ao
conectar e, com `--smart-tray`, mostra um ícone na bandeja só quando há
dispositivo conectado (menu para abrir e ejetar).

```
exec --no-startup-id udiskie --smart-tray
```

**Lista de janelas:**

```
bindsym $mod+Tab exec --no-startup-id "rofi -show window"
```

Applets de terceiros: verifique o que cada um fazia antes de trocar de sessão.
Um applet que dispara uma tarefa (por exemplo, iniciar um serviço `systemd
--user` no login) deixa de fazer isso no i3; nesse caso, adicione um `exec` ao
config do i3 que faça o mesmo.

---

## Ajustes por máquina

| O quê | Onde | Como descobrir |
|---|---|---|
| Bateria e carregador | `[module/battery]` no polybar (`battery`, `adapter`) | `ls /sys/class/power_supply` |
| Backlight | `[module/backlight]` no polybar (`card`) | `ls /sys/class/backlight` |
| Barramento do monitor externo | automático; ou `DDC_BUS` | `ddcutil detect` |
| Layout do teclado | atalhos com `ccedilla` no config do i3 | ABNT2; em outro layout use a tecla equivalente (ex.: `semicolon`) |
| Tema GTK | `config/gtk-*/settings.ini` | `gsettings get org.cinnamon.desktop.interface gtk-theme` |
| Monitor primário e posições | `launch.sh` usa o primário do `xrandr`; posições pelo arandr | `xrandr --query` |

Notebook sem bateria: remova `battery` de `modules-right`. Sem monitor externo:
a barra `secondary` simplesmente não é aberta.

---

## Solução de problemas

**Brilho: `Permission denied` mesmo após sair e entrar de novo.**
O LightDM pode continuar usando a lista de grupos antiga. Reinicie o
computador. Confira com `id -nG` (precisa listar `video` e `i2c`).

**Erro `Expected one of these tokens` ao usar um atalho.**
Algum `exec` tem vírgula sem aspas. Coloque o comando entre aspas.

**A bandeja do polybar está vazia.**
O i3bar ainda está aberto (`pgrep i3bar`). Comente o bloco `bar { … }` e
reinicie o i3 (Super + Shift + R).

**O polybar não aparece.**
Rode `~/.config/polybar/launch.sh` num terminal para ver os erros. Confira se
o script é executável (`chmod +x`).

**Brilho do monitor externo mostra `BRI ?%`.**
Rode `ddcutil detect`. Se o barramento mudou (outra porta ou monitor), apague
o cache: `rm "$XDG_RUNTIME_DIR/i3dotfiles-ddc-bus"`.

**Validar o config do i3 antes de recarregar:**

```bash
i3 -C -c ~/.config/i3/config
```

---

## Desfazer

- Para usar o Cinnamon, escolha a sessão "Cinnamon" na tela de login: nada
  deste repositório altera o Cinnamon.
- Os arquivos substituídos pelo `install.sh` estão em
  `~/.i3dotfiles-backup/<data>/`.
