#!/data/data/com.termux/files/usr/bin/bash

# Source env if needed
if [ -f "scripts/env.sh" ]; then source scripts/env.sh; fi

USER_NAME=${1:-"uad"}

echo "[*] Gelişmiş Animasyonlar (FT-Labs Picom) kuruluyor..."
echo "    Bu işlem kaynak koddan derleme yapacağı için 3-5 dakika sürebilir."

proot-distro login debian --shared-tmp -- bash -c "
    apt update
    DEBIAN_FRONTEND=noninteractive apt install -y \
        meson ninja-build gcc git libdbus-1-dev libx11-dev libxext-dev \
        libxml2-dev libx11-xcb-dev libxcb1-dev libxcb-composite0-dev \
        libxcb-damage0-dev libxcb-dpms0-dev libxcb-glx0-dev libxcb-image0-dev \
        libxcb-present-dev libxcb-randr0-dev libxcb-render0-dev \
        libxcb-render-util0-dev libxcb-shape0-dev libxcb-util0-dev \
        libxcb-xfixes0-dev libxcb-xinerama0-dev libxkbcommon-dev libconfig-dev \
        libepoxy-dev libgl1-mesa-dev libpcre2-dev libpcre3-dev libpixman-1-dev libev-dev \
        uthash-dev libevdev-dev
"

proot-distro login debian --shared-tmp -- bash -c "
    rm -rf /tmp/picom-ft-labs
    git clone https://github.com/FT-Labs/picom.git /tmp/picom-ft-labs
    cd /tmp/picom-ft-labs
    meson setup --buildtype=release build
    ninja -C build
    ninja -C build install
"

echo "[*] Picom konfigürasyon dosyası oluşturuluyor..."
proot-distro login debian --shared-tmp -- bash -c "
    mkdir -p /home/$USER_NAME/.config/picom
    cat << 'PICOMEOF' > /home/$USER_NAME/.config/picom/picom.conf
# FT-Labs Picom Animations Configuration
backend = \"glx\";
vsync = true;

animations = true;
animation-stiffness-in-tag = 125;
animation-stiffness-tag-change = 90.0;

animation-window-mass = 0.4;
animation-dampening = 15;
animation-clamping = true;

animation-for-open-window = \"zoom\";
animation-for-unmap-window = \"squeeze\";
animation-for-transient-window = \"slide-up\";

# Geometri Değişimi (Pencere yer değiştirme)
# Pencereleri aynı ekranda yer değiştirdiğinizde pürüzsüzce kayarlar.
fading = true;
fade-in-step = 0.03;
fade-out-step = 0.03;

corner-radius = 12;
rounded-corners-exclude = [
  \"window_type = 'dock'\",
  \"window_type = 'desktop'\"
];
PICOMEOF
    chown -R $USER_NAME:$USER_NAME /home/$USER_NAME/.config/picom
"

echo "[*] Gelişmiş pencereler arası animasyon kurulumu tamamlandı!"
echo "[!] Lütfen i3wm yeniden başlatın (Mod+Shift+R veya Mod+Shift+E)."
