#!/data/data/com.termux/files/usr/bin/bash

echo "[*] 7/8 - Sistem başlatıcı (start-dev.sh) oluşturuluyor..."
mkdir -p ~/.shortcuts
cat > ~/.shortcuts/start-dev.sh << EOF
#!/data/data/com.termux/files/usr/bin/bash

termux-wake-lock
pkill -9 -f "termux.x11" 2>/dev/null
pkill -9 -f "pulseaudio" 2>/dev/null
pkill -9 -f "virgl_test_server" 2>/dev/null

pulseaudio --start --exit-idle-time=-1
export PULSE_SERVER=127.0.0.1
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

# ── GPU Sunucusunu Başlat (varsa) ────────────────────────────────
# VirGL sunucusu Termux (host) tarafında çalışır.
# Mali/Immortalis GPU: ANGLE → Vulkan zinciri kullanılır.
if command -v virgl_test_server_android &>/dev/null; then
    echo "    GPU sunucusu başlatılıyor (ANGLE → Vulkan)..."
    virgl_test_server_android --angle-vulkan &
    GPU_PID=\\\$!
    sleep 1
    if kill -0 \\\$GPU_PID 2>/dev/null; then
        echo "    ✓ GPU sunucusu aktif (PID: \\\$GPU_PID)"
    else
        echo "    ⚠️  GPU sunucusu başlatılamadı, --angle-gl deneniyor..."
        virgl_test_server_android --angle-gl &
        GPU_PID=\\\$!
        sleep 1
        if kill -0 \\\$GPU_PID 2>/dev/null; then
            echo "    ✓ GPU sunucusu aktif (ANGLE-GL fallback, PID: \\\$GPU_PID)"
        else
            echo "    ⚠️  GPU sunucusu başlatılamadı. Yazılımsal render ile devam ediliyor."
        fi
    fi
else
    echo "    ℹ️  GPU paketi bulunamadı. Yazılımsal render ile çalışılacak."
    echo "       GPU kurmak için: bash ~/Samsung-Galaxy-Tab-S10-Linux/scripts/06_setup_gpu.sh"
fi

am start --user 0 -n com.termux.x11/com.termux.x11.MainActivity

export DISPLAY=:0
proot-distro login debian --user $USER_NAME --shared-tmp -- bash -c "
    export DISPLAY=:0
    xrdb -nocpp -merge ~/.Xresources
    # Dokunmatik gesture daemon'ı başlat (3 parmak swipe)
    libinput-gestures-setup start 2>/dev/null || true
    dbus-launch --exit-with-session i3
"

# Temizlik: GPU sunucusunu ve diğer arka plan süreçlerini durdur
pkill -f "virgl_test_server" 2>/dev/null
termux-wake-unlock
EOF

chmod +x ~/.shortcuts/start-dev.sh
