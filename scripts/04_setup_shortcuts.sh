#!/data/data/com.termux/files/usr/bin/bash

echo "[*] 7/8 - Sistem başlatıcı (start-dev.sh) oluşturuluyor..."
mkdir -p ~/.shortcuts
cat > ~/.shortcuts/start-dev.sh << EOF
#!/data/data/com.termux/files/usr/bin/bash

termux-wake-lock
pkill -9 -f "termux.x11" 2>/dev/null || true
pkill -9 -f "pulseaudio" 2>/dev/null || true
[ -x "\$HOME/vgl" ] && "\$HOME/vgl" q 2>/dev/null || true
pkill -9 -f "virgl" 2>/dev/null || true
rm -f "\$TMPDIR"/.virgl_test 2>/dev/null || true

pulseaudio --start --exit-idle-time=-1
export PULSE_SERVER=127.0.0.1

# ── GPU Sunucusunu Başlat (varsa) ────────────────────────────────
# Mali/Immortalis GPU: ~/vgl angle=vulkan (ANGLE → Vulkan → Mali)
if [ -x "\$HOME/vgl" ]; then
    echo "    GPU sunucusu başlatılıyor (vgl angle=vulkan)..."
    "\$HOME/vgl" angle=vulkan
    sleep 2
    if [ -S "\$TMPDIR/.virgl_test" ]; then
        echo "    ✓ GPU sunucusu aktif (ANGLE → Vulkan)."
    else
        echo "    ⚠️  GPU soketi oluşmadı. Yazılımsal render ile devam ediliyor."
    fi
else
    echo "    ℹ️  ~/vgl bulunamadı. Yazılımsal render ile çalışılacak."
    echo "       GPU kurmak için: bash ~/Samsung-Galaxy-Tab-S10-Linux/scripts/06_setup_gpu.sh"
fi

termux-x11 :0 -ac &
echo "    X11 sunucusu başlatılıyor, bekleniyor..."
WAIT=0
until [ -S "\$TMPDIR/.X11-unix/X0" ]; do
    sleep 0.5
    WAIT=\$((WAIT + 1))
    if [ \$WAIT -ge 60 ]; then
        echo "⚠️  X11 sunucusu 30 saniye içinde başlamadı. Kurulum durduruluyor."
        exit 1
    fi
done
echo "    ✓ X11 hazır."

am start --user 0 -n com.termux.x11/com.termux.x11.MainActivity

export DISPLAY=:0
proot-distro login debian --user $USER_NAME --shared-tmp -- bash -c "
    export DISPLAY=:0
    export LIBGL_ALWAYS_SOFTWARE=1
    xrdb -nocpp -merge ~/.Xresources
    # Dokunmatik gesture daemon'ı başlat (3 parmak swipe)
    libinput-gestures-setup start 2>/dev/null || true
    dbus-launch --exit-with-session i3
"

# Temizlik: GPU sunucusunu ve soketi durdur
[ -x "\$HOME/vgl" ] && "\$HOME/vgl" q 2>/dev/null || true
pkill -f "virgl" 2>/dev/null || true
rm -f "\$TMPDIR"/.virgl_test 2>/dev/null || true
termux-wake-unlock
EOF

chmod +x ~/.shortcuts/start-dev.sh
