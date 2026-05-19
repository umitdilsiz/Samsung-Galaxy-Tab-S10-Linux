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

echo "[+] Kurulum tamamlandı!"
echo "    Uygulamayı başlatmak için terminale 'idea' yazabilir"
echo "    veya dmenu (Alt+D) üzerinden 'idea' aratabilirsiniz."
