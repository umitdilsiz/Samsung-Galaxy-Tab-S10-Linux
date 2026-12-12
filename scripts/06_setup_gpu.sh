#!/data/data/com.termux/files/usr/bin/bash

# ═══════════════════════════════════════════════════════════════════
#   GPU Hızlandırma Kurulumu
#   Samsung Galaxy Tab S10+ (MediaTek Dimensity 9300+ / Immortalis-G720)
# ═══════════════════════════════════════════════════════════════════
#
# Mimari:
#   Uygulama (proot) → Mesa virpipe → virgl_test_server_android → Mali GPU
#
# Termux'un resmi virglrenderer-android paketi, ek ANGLE/Vulkan
# katmanına gerek kalmadan doğrudan Android'in native Mali-G720
# OpenGL ES sürücüsüne bağlanır. Masaüstü ortamı kararlılık için
# yazılımsal render (LIBGL_ALWAYS_SOFTWARE=1) ile çalışır; ağır
# uygulamalar "gpu" wrapper komutu ile GPU'ya yönlendirilir.
# ═══════════════════════════════════════════════════════════════════

echo ""
echo "================================================================"
echo "    GPU HIZLANDIRMA KURULUMU (Immortalis-G720 / VirGL-Android)  "
echo "================================================================"
echo ""

# ─── Adım 1: Termux tarafı — paket güncelleme ve virglrenderer-android ──
echo "[GPU 1/4] Termux paketleri güncelleniyor ve virglrenderer-android kuruluyor..."

while true; do
    if pkg upgrade -y && pkg install -y virglrenderer-android 2>&1; then
        break
    fi
    echo ""
    echo "⚠️  GPU paket kurulumu başarısız oldu."
    echo "   Bu genellikle bir internet bağlantı sorunudur."
    read -p "   Tekrar denemek istiyor musunuz? [E/h]: " retry
    retry=${retry:-E}
    if [[ $retry != "e" && $retry != "E" && $retry != "y" && $retry != "Y" ]]; then
        echo "GPU kurulumu atlanıyor. Sistem yazılımsal render ile çalışmaya devam edecek."
        exit 0
    fi
done

echo "  ✓ virglrenderer-android kuruldu."
echo ""

# ─── Adım 2: Debian tarafı — Mesa ve GL araçlarını kur ──────────────
echo "[GPU 2/4] Debian içine Mesa/GL araçları kuruluyor..."
proot-distro login debian --shared-tmp -- bash -c "
    DEBIAN_FRONTEND=noninteractive apt install -y \
        mesa-utils libgl1-mesa-dri libglu1-mesa \
        2>/dev/null || true
"
echo "  ✓ Debian GL araçları kuruldu."
echo ""

# ─── Adım 3: GPU wrapper betiği oluştur ─────────────────────────────
echo "[GPU 3/4] GPU wrapper betiği (gpu komutu) oluşturuluyor..."
proot-distro login debian --shared-tmp -- bash -c "
    cat > /usr/local/bin/gpu << 'GPUWRAPPEREOF'
#!/bin/bash
# ═══════════════════════════════════════════════════════════════
#  GPU Wrapper — Uygulamayı donanım hızlandırmalı olarak başlatır
# ═══════════════════════════════════════════════════════════════
#
# Kullanım:
#   gpu <uygulama> [argümanlar...]
#   gpu glxgears
#   gpu falkon --no-sandbox
#   gpu glmark2
#   gpu --info            # GPU durumunu göster
#   gpu --benchmark       # Hızlı benchmark çalıştır
#
# ═══════════════════════════════════════════════════════════════

RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
CYAN='\033[0;36m'
NC='\033[0m'

show_info() {
    echo -e \"\${CYAN}══════════════════════════════════════════\${NC}\"
    echo -e \"\${CYAN}  GPU Hızlandırma Durumu\${NC}\"
    echo -e \"\${CYAN}══════════════════════════════════════════\${NC}\"
    echo \"\"

    if [ -S /tmp/.virgl_test ]; then
        echo -e \"  VirGL Sunucusu : \${GREEN}✓ Aktif\${NC}\"
    else
        echo -e \"  VirGL Sunucusu : \${RED}✗ Kapalı\${NC}\"
        echo -e \"  \${YELLOW}→ start-dev.sh çalıştığında otomatik başlar\${NC}\"
        echo -e \"  \${YELLOW}→ Veya Termux'ta: virgl_test_server_android &\${NC}\"
    fi
    echo \"\"

    RENDERER=\"\"
    VENDOR=\"\"
    GL_VER=\"\"

    if command -v glxgears &>/dev/null; then
        GEAR_OUT=\$(timeout 2 env -u LIBGL_ALWAYS_SOFTWARE \
            GALLIUM_DRIVER=virpipe \
            MESA_GL_VERSION_OVERRIDE=4.1COMPAT \
            MESA_GLSL_VERSION_OVERRIDE=410 \
            glxgears -info 2>&1 || true)
        RENDERER=\$(echo \"\$GEAR_OUT\" | grep -i \"GL_RENDERER\" | head -n1 | cut -d= -f2- | xargs)
        VENDOR=\$(echo \"\$GEAR_OUT\" | grep -i \"GL_VENDOR\" | head -n1 | cut -d= -f2- | xargs)
        GL_VER=\$(echo \"\$GEAR_OUT\" | grep -i \"GL_VERSION\" | head -n1 | cut -d= -f2- | xargs)
    fi

    if [ -z \"\$RENDERER\" ] && command -v glxinfo &>/dev/null; then
        GLX_OUT=\$(env -u LIBGL_ALWAYS_SOFTWARE \
            GALLIUM_DRIVER=virpipe \
            MESA_GL_VERSION_OVERRIDE=4.1COMPAT \
            MESA_GLSL_VERSION_OVERRIDE=410 \
            glxinfo 2>/dev/null || true)
        RENDERER=\$(echo \"\$GLX_OUT\" | grep \"OpenGL renderer\" | cut -d: -f2- | xargs)
        VENDOR=\$(echo \"\$GLX_OUT\" | grep \"OpenGL vendor\" | cut -d: -f2- | xargs)
        GL_VER=\$(echo \"\$GLX_OUT\" | grep \"OpenGL version\" | cut -d: -f2- | xargs)
    fi

    if echo \"\$RENDERER\" | grep -qi \"virgl\" && echo \"\$RENDERER\" | grep -qiE \"mali|immortalis|angle|vulkan\"; then
        echo -e \"  Renderer       : \${GREEN}\$RENDERER\${NC}\"
        [ -n \"\$VENDOR\" ] && echo -e \"  Vendor         : \$VENDOR\"
        [ -n \"\$GL_VER\" ] && echo -e \"  OpenGL Sürümü  : \$GL_VER\"
        echo \"\"
        echo -e \"  \${GREEN}✓ Donanım hızlandırma aktif (VirGL → Mali GPU)\${NC}\"
    elif echo \"\$RENDERER\" | grep -qi \"virgl\|virpipe\"; then
        echo -e \"  Renderer       : \${YELLOW}\$RENDERER\${NC}\"
        [ -n \"\$VENDOR\" ] && echo -e \"  Vendor         : \$VENDOR\"
        [ -n \"\$GL_VER\" ] && echo -e \"  OpenGL Sürümü  : \$GL_VER\"
        echo \"\"
        echo -e \"  \${YELLOW}⚠ VirGL aktif (donanım adı doğrulanamadı)\${NC}\"
    elif [ -n \"\$RENDERER\" ]; then
        echo -e \"  Renderer       : \${YELLOW}\$RENDERER\${NC}\"
        [ -n \"\$VENDOR\" ] && echo -e \"  Vendor         : \$VENDOR\"
        [ -n \"\$GL_VER\" ] && echo -e \"  OpenGL Sürümü  : \$GL_VER\"
        echo \"\"
        echo -e \"  \${YELLOW}⚠ Yazılımsal render aktif (llvmpipe/softpipe)\${NC}\"
    else
        echo -e \"  \${RED}✗ GL bilgisi alınamadı (mesa-utils kurulu mu?)\${NC}\"
    fi
    echo \"\"
    echo -e \"\${CYAN}══════════════════════════════════════════\${NC}\"
}

show_benchmark() {
    echo -e \"\${CYAN}GPU Benchmark çalıştırılıyor...\${NC}\"
    echo \"\"

    if command -v glmark2 &>/dev/null; then
        env -u LIBGL_ALWAYS_SOFTWARE \
            GALLIUM_DRIVER=virpipe \
            MESA_GL_VERSION_OVERRIDE=4.1COMPAT \
            MESA_GLSL_VERSION_OVERRIDE=410 \
            glmark2 2>&1
    elif command -v glxgears &>/dev/null; then
        echo \"glmark2 bulunamadı, glxgears ile basit test yapılıyor...\"
        echo \"(5 saniye çalışacak, sonra otomatik kapanacak)\"
        timeout 5 env -u LIBGL_ALWAYS_SOFTWARE \
            GALLIUM_DRIVER=virpipe \
            MESA_GL_VERSION_OVERRIDE=4.1COMPAT \
            MESA_GLSL_VERSION_OVERRIDE=410 \
            glxgears -info 2>&1 || true
    else
        echo -e \"\${RED}Ne glmark2 ne de glxgears bulunamadı.\${NC}\"
        echo \"Kurmak için: sudo apt install glmark2 mesa-utils\"
    fi
}

if [ \$# -eq 0 ]; then
    echo -e \"\${YELLOW}Kullanım:\${NC} gpu <uygulama> [argümanlar...]\"
    echo \"\"
    echo \"Örnekler:\"
    echo \"  gpu glxgears            # OpenGL test\"
    echo \"  gpu falkon --no-sandbox # Tarayıcı (GPU ile)\"
    echo \"  gpu glmark2             # Benchmark\"
    echo \"  gpu --info              # GPU durumunu göster\"
    echo \"  gpu --benchmark         # Benchmark çalıştır\"
    exit 0
fi

case \"\$1\" in
    --info|-i)
        show_info
        exit 0
        ;;
    --benchmark|-b)
        show_benchmark
        exit 0
        ;;
esac

exec env -u LIBGL_ALWAYS_SOFTWARE \
    GALLIUM_DRIVER=virpipe \
    MESA_GL_VERSION_OVERRIDE=4.1COMPAT \
    MESA_GLSL_VERSION_OVERRIDE=410 \
    \"\$@\"
GPUWRAPPEREOF
    chmod +x /usr/local/bin/gpu
"
echo "  ✓ 'gpu' komutu Debian'a yüklendi."
echo ""

# ─── Adım 4: i3blocks'a GPU göstergesi ekle ─────────────────────────
echo "[GPU 4/4] i3blocks GPU durumu göstergesi ekleniyor..."
proot-distro login debian --shared-tmp -- bash -c "
    TARGET_USER=\"$USER_NAME\"
    if [ -z \"\$TARGET_USER\" ]; then
        TARGET_USER=\$(ls /home 2>/dev/null | head -n 1)
    fi
    BLOCKS_CONF=\"/home/\$TARGET_USER/.config/i3/i3blocks.conf\"

    if grep -q '\[gpu\]' \"\$BLOCKS_CONF\" 2>/dev/null; then
        echo '  GPU bloğu zaten mevcut, atlanıyor.'
    elif [ -f \"\$BLOCKS_CONF\" ]; then
        cat >> \"\$BLOCKS_CONF\" << 'GPUBLOCKEOF'

[gpu]
command=if [ -S /tmp/.virgl_test ]; then printf "GPU: ON\n\n#50FA7B\n"; else printf "GPU: OFF\n\n#6272A4\n"; fi
interval=5
GPUBLOCKEOF
        echo '  ✓ GPU durumu i3blocks çubuğuna eklendi.'
    fi
"
echo ""

echo "================================================================"
echo "  ✓ GPU HIZLANDIRMA KURULUMU TAMAMLANDI"
echo "================================================================"
echo ""
echo "KULLANIM REHBERİ:"
echo "────────────────────────────────────────────────────────────────"
echo ""
echo "  GPU sunucusu start-dev.sh ile otomatik başlar (virgl_test_server_android)."
echo ""
echo "  Debian içinde GPU ile uygulama çalıştırmak için:"
echo "    gpu falkon --no-sandbox    # Tarayıcıyı GPU ile aç"
echo "    gpu glxgears -info         # OpenGL ve Mali GPU doğrulaması"
echo "    gpu --info                 # GPU durumunu kontrol et"
echo "    gpu --benchmark            # Performans testi"
echo ""
echo "  NOT: Masaüstü (i3wm) kararlılık için yazılımsal render"
echo "  (LIBGL_ALWAYS_SOFTWARE=1) kullanır. Ağır uygulamaları 'gpu'"
echo "  komutuyla başlatın."
echo ""
echo "================================================================"
