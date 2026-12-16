# Roda o AI Buddy (build Linux desktop) num display virtual, acessível pelo
# navegador via noVNC. Uso (ver docker-compose.yml):
#   VNC_PASSWORD=uma-senha docker compose up --build ai-buddy
#   Abra http://localhost:6080/vnc.html e informe a senha.
#
# Imagem base fixada por versão + digest (builds reproduzíveis). Ela fornece as
# toolchains; o Flutter em si é instalado abaixo, na versão do projeto.
FROM ghcr.io/cirruslabs/flutter:3.44.0@sha256:46691e311715845de03a3ba4753a475476936805b29431b1f00f1816981033f8

ENV DEBIAN_FRONTEND=noninteractive

# Toolchain Linux desktop + display virtual + VNC/noVNC + GL por software
RUN apt-get update && apt-get install -y --no-install-recommends \
      clang cmake ninja-build pkg-config \
      libgtk-3-dev liblzma-dev libx11-dev libxi-dev \
      xvfb x11vnc fluxbox dbus-x11 xauth xdotool xcompmgr \
      novnc websockify \
      libgl1-mesa-dri libegl1 libgles2 mesa-utils \
      fonts-noto-color-emoji \
      ca-certificates openssl \
 && rm -rf /var/lib/apt/lists/*

# Ainda não há imagem publicada com o Flutter 3.50: trocamos o SDK da base pelo
# pacote oficial da versão, conferido por SHA-256 (o build falha se não bater).
# Hash em https://storage.googleapis.com/flutter_infra_release/releases/releases_linux.json
ADD --checksum=sha256:2e33e549e2dc61593bad95296ca55da2bae072c2d84e9c010d80a982037364ce \
    https://storage.googleapis.com/flutter_infra_release/releases/stable/linux/flutter_linux_3.50.3-stable.tar.xz /tmp/flutter.tar.xz
RUN rm -rf /sdks/flutter \
 && tar -xJf /tmp/flutter.tar.xz -C /sdks \
 && rm /tmp/flutter.tar.xz \
 && git config --global --add safe.directory '*' \
 && flutter --version

RUN flutter config --enable-linux-desktop

WORKDIR /app
COPY . /app

# Gera a pasta nativa linux/, resolve deps pelo lockfile e compila em release.
# A janela inicial do runner Linux é ajustada para o tamanho do mascote.
RUN rm -rf linux build .dart_tool .flutter-plugins .flutter-plugins-dependencies \
 && flutter create --org com.diego --project-name ai_buddy --platforms=linux . \
 && sed -i -E 's/gtk_window_set_default_size\(window, [0-9]+, [0-9]+\)/gtk_window_set_default_size(window, 176, 190)/' linux/runner/my_application.cc \
 && flutter pub get --enforce-lockfile \
 && flutter build linux --release

# Usuário sem privilégios para rodar o app e os serviços de display.
RUN useradd --create-home --shell /usr/sbin/nologin buddy \
 && chown -R buddy:buddy /app/build

# Script de inicialização: display virtual, WM, VNC (com senha, só local),
# noVNC e o app.
RUN cat <<'SCRIPT' > /usr/local/bin/run-app.sh
#!/usr/bin/env bash
set -euo pipefail
export DISPLAY=:99
export LIBGL_ALWAYS_SOFTWARE=1
export GDK_BACKEND=x11
rm -f /tmp/.X99-lock 2>/dev/null || true

# Senha do VNC: use VNC_PASSWORD; sem ela, gera uma aleatória e mostra no log.
if [ -z "${VNC_PASSWORD:-}" ]; then
  VNC_PASSWORD="$(openssl rand -base64 12)"
  echo "VNC_PASSWORD não definida — senha gerada para esta sessão: ${VNC_PASSWORD}"
fi
mkdir -p "$HOME/.vnc"
x11vnc -storepasswd "$VNC_PASSWORD" "$HOME/.vnc/passwd" >/dev/null 2>&1
unset VNC_PASSWORD

Xvfb :99 -screen 0 1280x800x24 +extension GLX +render -noreset >/tmp/xvfb.log 2>&1 &
sleep 2
fluxbox >/tmp/fluxbox.log 2>&1 &
sleep 1
# Compositor: faz a janela transparente do overlay compor de verdade.
xcompmgr -n >/tmp/xcompmgr.log 2>&1 &
sleep 1
# -localhost: o VNC só aceita conexões de dentro do contêiner (do websockify).
x11vnc -display :99 -forever -shared -localhost -rfbauth "$HOME/.vnc/passwd" -rfbport 5900 -bg -o /tmp/x11vnc.log
websockify --web=/usr/share/novnc 6080 localhost:5900 >/tmp/novnc.log 2>&1 &
sleep 1

# Dispensa o aviso do fbsetbg (fluxbox sem wallpaper-setter) nos primeiros segundos.
( for i in 1 2 3 4 5; do pkill -f xmessage 2>/dev/null || true; sleep 1; done ) &

echo "============================================================"
echo "  AI Buddy rodando. Abra no navegador:"
echo "    http://localhost:6080/vnc.html   (informe a senha do VNC)"
echo "============================================================"

cd /app
BIN="$(ls build/linux/*/release/bundle/ai_buddy | head -n1)"
echo "==> Executando: $BIN"
"$BIN" &
APP_PID=$!

# Posicionamento da janela sob o fluxbox (o setAlignment do window_manager é
# instável aqui). Nos primeiros ~8s ANCORA no canto inferior direito; depois
# fica PASSIVO, só corrigindo se a janela vazar a tela.
( SW=1280; SH=800; MR=34; MB=56; i=0
  while true; do
    WID=""
    for w in $(xdotool search --name buddy 2>/dev/null); do
      [ "$(xdotool getwindowname "$w" 2>/dev/null)" = "ai_buddy" ] && WID="$w"
    done
    if [ -n "$WID" ]; then
      eval "$(xdotool getwindowgeometry --shell "$WID" 2>/dev/null)"
      if [ -n "${WIDTH:-}" ]; then
        nx=$X; ny=$Y
        if [ "$i" -lt 20 ]; then
          nx=$(( SW - WIDTH - MR )); ny=$(( SH - HEIGHT - MB ))
        else
          orr=$(( X + WIDTH - (SW - 4) )); [ "$orr" -gt 0 ] && nx=$(( X - orr ))
          orb=$(( Y + HEIGHT - (SH - 4) )); [ "$orb" -gt 0 ] && ny=$(( Y - orb ))
        fi
        [ "$nx" -lt 0 ] && nx=0
        [ "$ny" -lt 0 ] && ny=0
        { [ "$nx" -ne "$X" ] || [ "$ny" -ne "$Y" ]; } && xdotool windowmove "$WID" "$nx" "$ny" 2>/dev/null || true
      fi
    fi
    i=$(( i + 1 ))
    sleep 0.4
  done ) &

wait "$APP_PID"
SCRIPT
RUN chmod 0755 /usr/local/bin/run-app.sh

USER buddy
ENV HOME=/home/buddy

# Só o noVNC é exposto; o VNC (5900) fica interno ao contêiner.
EXPOSE 6080
CMD ["/usr/local/bin/run-app.sh"]
