#!/bin/bash
set -e

if [ ! -f "/etc/debian_version" ]; then
    echo "⚠️ Lütfen bu betiği Debian ortamında çalıştırın."
    echo "Önce terminalde: proot-distro login debian"
    exit 1
fi

echo "=========================================================="
echo "          INTELLIJ IDEA COMMUNITY KURULUMU                "
echo "=========================================================="

echo "[*] Gerekli paketler kuruluyor..."
sudo apt update
sudo apt install -y wget tar default-jdk libxext6 libxrender1 libxtst6 libxi6 libfreetype6

INSTALL_DIR="/opt/intellij"
sudo mkdir -p $INSTALL_DIR

echo "[*] IntelliJ IDEA (Community) indiriliyor..."
wget -O /tmp/idea.tar.gz -c "https://data.services.jetbrains.com/products/download?code=IIC&platform=linuxARM64"

echo "[*] Arşiv çıkartılıyor (Bu biraz sürebilir)..."
sudo tar -xzf /tmp/idea.tar.gz -C $INSTALL_DIR --strip-components=1
rm /tmp/idea.tar.gz

echo "[*] Kısayol oluşturuluyor..."
sudo ln -sf $INSTALL_DIR/bin/idea.sh /usr/local/bin/idea

# i3 menüsü veya dmenu için .desktop dosyası
mkdir -p ~/.local/share/applications
cat <<EOF > ~/.local/share/applications/intellij.desktop
[Desktop Entry]
Version=1.0
Type=Application
Name=IntelliJ IDEA Community
Icon=$INSTALL_DIR/bin/idea.png
Exec="/usr/local/bin/idea" %f
Comment=Develop with pleasure!
Categories=Development;IDE;
Terminal=false
EOF

# ---------------------------------------------------------------
# proot/Android Uyumluluğu: JVM Seçenekleri Düzeltmesi
# ---------------------------------------------------------------
# proot ortamında iki kritik hata oluşur:
#   1. LinuxPowerService -> /sys/class/power_supply/ okunamaz (IOException)
#   2. JVM futex uyumsuzluğu -> SIGABRT (JVM çökmesi)
# Bu blok, IntelliJ'in kullanıcı vmoptions dosyasına gerekli bayrakları ekler.
echo "[*] proot uyumlu JVM seçenekleri uygulanıyor..."

# IntelliJ 2025.x varsayılan config dizini
JETBRAINS_CONFIG_DIR="$HOME/.config/JetBrains"
IDEA_VERSION_DIR=$(ls -d "$JETBRAINS_CONFIG_DIR"/IntelliJIdea* 2>/dev/null | sort -V | tail -1)

if [ -z "$IDEA_VERSION_DIR" ]; then
    # Henüz ilk açılış yapılmamışsa dizini tahmin et
    IDEA_VERSION_DIR="$JETBRAINS_CONFIG_DIR/IntelliJIdea2025.3"
    mkdir -p "$IDEA_VERSION_DIR"
fi

VMOPTIONS_FILE="$IDEA_VERSION_DIR/idea64.vmoptions"

# Daha önce eklenmemişse ekle (idempotent)
if ! grep -q "proot/Android" "$VMOPTIONS_FILE" 2>/dev/null; then
    cat >> "$VMOPTIONS_FILE" << 'VMOPTS'
# proot/Android uyumluluğu - JVM çökmelerini önler
# LinuxPowerService IOException ve futex SIGABRT düzeltmeleri
-Djava.util.prefs.systemRoot=/tmp
-Dide.no.platform.update=true
-XX:+UseSerialGC
-XX:-UsePerfData
-Xverify:none
VMOPTS
    echo "[+] JVM seçenekleri uygulandı: $VMOPTIONS_FILE"
else
    echo "[*] JVM seçenekleri zaten mevcut, atlanıyor."
fi

echo "[+] Kurulum tamamlandı!"
echo "    Uygulamayı başlatmak için terminale 'idea' yazabilir"
echo "    veya dmenu (Alt+D) üzerinden 'idea' aratabilirsiniz."
