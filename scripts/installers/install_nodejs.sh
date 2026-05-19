#!/bin/bash
set -e

if [ ! -f "/etc/debian_version" ]; then
    echo "⚠️ Lütfen bu betiği Debian ortamında çalıştırın."
    echo "Önce terminalde: proot-distro login debian"
    exit 1
fi

echo "=========================================================="
echo "          NODE.JS (LTS) KURULUMU                          "
echo "=========================================================="

echo "[*] Gerekli bağımlılıklar kuruluyor..."
sudo apt update
sudo apt install -y curl ca-certificates gnupg

echo "[*] NodeSource deposu (LTS - 20.x) ekleniyor..."
sudo mkdir -p /etc/apt/keyrings
curl -fsSL https://deb.nodesource.com/gpgkey/nodesource-repo.gpg.key | sudo gpg --dearmor -o /etc/apt/keyrings/nodesource.gpg --yes
echo "deb [signed-by=/etc/apt/keyrings/nodesource.gpg] https://deb.nodesource.com/node_20.x nodistro main" | sudo tee /etc/apt/sources.list.d/nodesource.list > /dev/null

echo "[*] Node.js yükleniyor..."
sudo apt update
sudo apt install -y nodejs

echo "[*] Sürüm kontrolleri:"
echo -n "Node.js Sürümü: "
node -v
echo -n "NPM Sürümü: "
npm -v

echo "[+] Kurulum tamamlandı!"
