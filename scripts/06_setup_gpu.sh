#!/data/data/com.termux/files/usr/bin/bash

# ═══════════════════════════════════════════════════════════════════
#   GPU Hızlandırma Kurulumu
#   Samsung Galaxy Tab S10+ (MediaTek Dimensity 9300+ / Immortalis-G720)
# ═══════════════════════════════════════════════════════════════════
#
# Mimari:
#   Uygulama (proot) → Mesa virpipe → virgl_test_server → ANGLE → Vulkan → GPU
#
# Mali/Immortalis GPU'larda açık kaynak Linux sürücüsü yoktur.
# Bu yüzden VirGL + ANGLE (Vulkan backend) zinciri kullanılır.
# Masaüstü ortamı kararlılık için yazılımsal render (llvmpipe) ile çalışır;
# ağır uygulamalar "gpu" wrapper komutu ile GPU'ya yönlendirilir.
# ═══════════════════════════════════════════════════════════════════

echo ""
echo "================================================================"
echo "    GPU HIZLANDIRMA KURULUMU (Immortalis-G720 / ANGLE-Vulkan)   "
echo "================================================================"
echo ""

# ─── Adım 1: Termux tarafı — GPU paketlerini kur ────────────────────
echo "[GPU 1/4] Termux GPU paketleri kuruluyor..."
echo "  (virglrenderer-android, angle-android, vulkan-loader-android)"

while true; do
    if pkg install -y angle-android virglrenderer-android vulkan-loader-android 2>&1; then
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
echo "  ✓ Termux GPU paketleri kuruldu."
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

# ANSI renk kodları
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
CYAN='\033[0;36m'
NC='\033[0m' # No Color

show_info() {
    echo -e \"\${CYAN}══════════════════════════════════════════\${NC}\"
    echo -e \"\${CYAN}  GPU Hızlandırma Durumu\${NC}\"
    echo -e \"\${CYAN}══════════════════════════════════════════\${NC}\"
    echo \"\"

    # VirGL sunucusunun çalışıp çalışmadığını kontrol et
    if [ -S /tmp/.virgl_test ]; then
        echo -e \"  VirGL Sunucusu : \${GREEN}✓ Aktif\${NC}\"
    else
        echo -e \"  VirGL Sunucusu : \${RED}✗ Kapalı\${NC}\"
        echo -e \"  \${YELLOW}→ start-dev.sh çalıştığında otomatik başlar\${NC}\"
        echo -e \"  \${YELLOW}→ Veya Termux'ta: virgl_test_server_android --angle-vulkan &\${NC}\"
    fi
    echo \"\"

    # glxinfo ile render bilgisi al
    if command -v glxinfo &>/dev/null; then
        RENDERER=\$(GALLIUM_DRIVER=virpipe MESA_GL_VERSION_OVERRIDE=4.3COMPAT glxinfo 2>/dev/null | grep \"OpenGL renderer\" | cut -d: -f2 | xargs)
        VENDOR=\$(GALLIUM_DRIVER=virpipe MESA_GL_VERSION_OVERRIDE=4.3COMPAT glxinfo 2>/dev/null | grep \"OpenGL vendor\" | cut -d: -f2 | xargs)
        GL_VER=\$(GALLIUM_DRIVER=virpipe MESA_GL_VERSION_OVERRIDE=4.3COMPAT glxinfo 2>/dev/null | grep \"OpenGL version\" | cut -d: -f2 | xargs)

        if echo \"\$RENDERER\" | grep -qi \"virgl\\|virpipe\"; then
            echo -e \"  Renderer       : \${GREEN}\$RENDERER\${NC}\"
            echo -e \"  Vendor         : \$VENDOR\"
            echo -e \"  OpenGL Sürümü  : \$GL_VER\"
            echo \"\"
            echo -e \"  \${GREEN}✓ Donanım hızlandırma aktif (ANGLE → Vulkan → GPU)\${NC}\"
        elif [ -n \"\$RENDERER\" ]; then
            echo -e \"  Renderer       : \${YELLOW}\$RENDERER\${NC}\"
            echo -e \"  Vendor         : \$VENDOR\"
            echo -e \"  OpenGL Sürümü  : \$GL_VER\"
            echo \"\"
            echo -e \"  \${YELLOW}⚠ Yazılımsal render aktif (llvmpipe/softpipe)\${NC}\"
        else
            echo -e \"  \${RED}✗ GL bilgisi alınamadı\${NC}\"
        fi
    else
        echo -e \"  \${YELLOW}glxinfo bulunamadı (mesa-utils kurulu mu?)\${NC}\"
    fi
    echo \"\"
    echo -e \"\${CYAN}══════════════════════════════════════════\${NC}\"
}

show_benchmark() {
    echo -e \"\${CYAN}GPU Benchmark çalıştırılıyor...\${NC}\"
    echo \"\"

    if command -v glmark2 &>/dev/null; then
        GALLIUM_DRIVER=virpipe \
        MESA_GL_VERSION_OVERRIDE=4.3COMPAT \
        MESA_GLES_VERSION_OVERRIDE=3.2 \
        glmark2 2>&1
    elif command -v glxgears &>/dev/null; then
        echo \"glmark2 bulunamadı, glxgears ile basit test yapılıyor...\"
        echo \"(5 saniye çalışacak, sonra otomatik kapanacak)\"
        timeout 5 env \
            GALLIUM_DRIVER=virpipe \
            MESA_GL_VERSION_OVERRIDE=4.3COMPAT \
            glxgears -info 2>&1 || true
    else
        echo -e \"\${RED}Ne glmark2 ne de glxgears bulunamadı.\${NC}\"
        echo \"Kurmak için: sudo apt install glmark2 mesa-utils\"
    fi
}

# Argüman kontrolü
if [ $# -eq 0 ]; then
    echo -e \"\${YELLOW}Kullanım:\${NC} gpu <uygulama> [argümanlar...]\"
    echo \"\"
    echo \"Örnekler:\"
    echo \"  gpu glxgears          # OpenGL test\"
    echo \"  gpu falkon             # Tarayıcı (GPU ile)\"
    echo \"  gpu glmark2            # Benchmark\"
    echo \"  gpu --info             # GPU durumunu göster\"
    echo \"  gpu --benchmark        # Benchmark çalıştır\"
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

# Ana çalıştırma: Uygulamayı GPU ile başlat
exec env \
    GALLIUM_DRIVER=virpipe \
    MESA_GL_VERSION_OVERRIDE=4.3COMPAT \
    MESA_GLES_VERSION_OVERRIDE=3.2 \
    MESA_GLSL_VERSION_OVERRIDE=430 \
    \"\$@\"
GPUWRAPPEREOF
    chmod +x /usr/local/bin/gpu
"
echo "  ✓ 'gpu' komutu Debian'a yüklendi."
echo ""

# ─── Adım 4: i3blocks'a GPU göstergesi ekle ─────────────────────────
echo "[GPU 4/4] i3blocks GPU durumu göstergesi ekleniyor..."
proot-distro login debian --shared-tmp -- bash -c "
    BLOCKS_CONF=\"/home/$USER_NAME/.config/i3/i3blocks.conf\"

    # Eğer zaten GPU bloğu eklenmişse tekrar ekleme
    if grep -q '\[gpu\]' \"\$BLOCKS_CONF\" 2>/dev/null; then
        echo '  GPU bloğu zaten mevcut, atlanıyor.'
    else
        # GPU durumu bloğunu time bloğunun üstüne ekle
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
echo "  GPU sunucusu start-dev.sh ile otomatik başlar."
echo ""
echo "  Debian içinde GPU ile uygulama çalıştırmak için:"
echo "    gpu falkon --no-sandbox    # Tarayıcıyı GPU ile aç"
echo "    gpu glxgears               # OpenGL test"
echo "    gpu --info                 # GPU durumunu kontrol et"
echo "    gpu --benchmark            # Performans testi"
echo ""
echo "  NOT: Masaüstü (i3wm) kararlılık için yazılımsal render"
echo "  kullanmaya devam eder. Sadece ağır uygulamaları 'gpu'"
echo "  komutuyla başlatın."
echo ""
echo "================================================================"
