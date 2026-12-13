#!/data/data/com.termux/files/usr/bin/bash

echo "[*] 7/8 - Termux Native başlatıcılar (start-xfce.sh, start-i3.sh, start-dev.sh) oluşturuluyor..."
mkdir -p ~/.shortcuts

create_native_launcher() {
    local target_file="$1"
    local session_cmd="$2"
    local label="$3"

    cat > "$target_file" << EOF
#!/data/data/com.termux/files/usr/bin/bash

termux-wake-lock

# Eski oturum kalıntılarını temizle (yeni xfce4-session'ın anında kapanmasını önler)
pkill -9 -f "termux.x11" 2>/dev/null || true
pkill -9 -f "xfce4-session" 2>/dev/null || true
pkill -9 -f "xfwm4" 2>/dev/null || true
pkill -9 -f "xfce4-panel" 2>/dev/null || true
pkill -9 -f "pulseaudio" 2>/dev/null || true
pkill -9 -f "virgl" 2>/dev/null || true
rm -f "\$TMPDIR"/.virgl_test "\$TMPDIR"/.X0-lock "\$TMPDIR"/.X11-unix/X0 2>/dev/null || true
sleep 0.5

# ── PulseAudio (Native + Debian için TCP 127.0.0.1 ses köprüsü) ──
pulseaudio --start --load="module-native-protocol-tcp auth-ip-acl=127.0.0.1 auth-anonymous=1" --exit-idle-time=-1
pacmd load-module module-native-protocol-tcp auth-ip-acl=127.0.0.1 auth-anonymous=1 2>/dev/null || true
export PULSE_SERVER=127.0.0.1

# ── GPU Sunucusunu Başlat (varsa) ────────────────────────────────
if command -v virgl_test_server_android &>/dev/null; then
    echo "    GPU sunucusu başlatılıyor (virgl_test_server_android)..."
    virgl_test_server_android &
    sleep 1
    if [ -S "\$TMPDIR/.virgl_test" ]; then
        echo "    ✓ GPU sunucusu aktif (VirGL → Mali GPU)."
    fi
fi

# ── Debian GUI uygulamalarını menüye otomatik senkronize et ──────
command -v sync-debian-apps &>/dev/null && sync-debian-apps &

termux-x11 :0 -ac &
echo "    X11 sunucusu başlatılıyor (Termux Native $label), bekleniyor..."
WAIT=0
until [ -S "\$TMPDIR/.X11-unix/X0" ]; do
    sleep 0.5
    WAIT=\$((WAIT + 1))
    if [ \$WAIT -ge 60 ]; then
        echo "⚠️  X11 sunucusu 30 saniye içinde başlamadı."
        exit 1
    fi
done
sleep 1
echo "    ✓ X11 hazır."

am start --user 0 -n com.termux.x11/com.termux.x11.MainActivity

export DISPLAY=:0
export XDG_RUNTIME_DIR="\$TMPDIR"
export LANG=C.UTF-8
export LC_ALL=C.UTF-8
xrdb -nocpp -merge ~/.Xresources 2>/dev/null || true
$session_cmd

# Temizlik
pkill -f "virgl_test_server_android" 2>/dev/null || true
rm -f "\$TMPDIR"/.virgl_test 2>/dev/null || true
termux-wake-unlock
EOF
    chmod +x "$target_file"
}

create_native_launcher "$HOME/.shortcuts/start-xfce.sh" "dbus-launch --exit-with-session xfce4-session" "XFCE4"
create_native_launcher "$HOME/.shortcuts/start-i3.sh" "dbus-launch --exit-with-session i3" "i3wm"

# Geriye dönük uyumluluk: start-dev.sh -> start-i3.sh
ln -sf "$HOME/.shortcuts/start-i3.sh" "$HOME/.shortcuts/start-dev.sh"
