#!/bin/bash
set -e

if [ ! -f "/etc/debian_version" ]; then
    echo "⚠️ Lütfen bu betiği Debian ortamında çalıştırın."
    echo "Önce terminalde: proot-distro login debian"
    exit 1
fi

echo "=========================================================="
echo "          ANTIGRAVITY IDE KURULUMU (APT)                  "
echo "=========================================================="

echo "[*] Gerekli bağımlılıklar kuruluyor..."
sudo apt update
sudo apt install -y curl gpg apt-transport-https

echo "[*] Google Antigravity deposu ekleniyor..."
sudo mkdir -p /etc/apt/keyrings
curl -fsSL https://us-central1-apt.pkg.dev/doc/repo-signing-key.gpg | \
  sudo gpg --dearmor --yes -o /etc/apt/keyrings/antigravity-repo-key.gpg

echo "deb [signed-by=/etc/apt/keyrings/antigravity-repo-key.gpg] https://us-central1-apt.pkg.dev/projects/antigravity-auto-updater-dev/ antigravity-debian main" | \
  sudo tee /etc/apt/sources.list.d/antigravity.list > /dev/null

echo "[*] Paket listeleri güncelleniyor..."
sudo apt update

echo "[*] Antigravity indiriliyor ve kuruluyor..."
sudo apt install -y antigravity

echo "[*] PRoot uyumluluğu için (Electron/Chromium) sandbox devre dışı bırakılıyor..."
sudo bash -c 'cat <<EOF > /usr/local/bin/antigravity
#!/bin/bash
exec /usr/bin/antigravity --no-sandbox "\$@"
EOF'
sudo chmod +x /usr/local/bin/antigravity

echo "[+] Kurulum tamamlandı!"
echo "    Uygulamayı başlatmak için terminale 'antigravity' yazabilir"
echo "    veya dmenu (Alt+D) üzerinden aratabilirsiniz."
echo "    (Yeni güncellemeler artık standart 'apt update && apt upgrade' ile yüklenecektir)."
