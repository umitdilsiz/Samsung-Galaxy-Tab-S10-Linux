#!/data/data/com.termux/files/usr/bin/bash

set -euo pipefail

check_internet() {
    while true; do
        if curl -fsS --max-time 5 https://github.com >/dev/null 2>&1; then
            return 0
        fi
        echo ""
        echo "⚠️  İnternet bağlantısı algılanamadı!"
        echo "   Lütfen Wi-Fi bağlantınızı kontrol edin."
        read -p "   Tekrar denemek istiyor musunuz? [E/h]: " retry
        retry=${retry:-E}
        if [[ $retry != "e" && $retry != "E" && $retry != "y" && $retry != "Y" ]]; then
            echo "Kurulum iptal edildi."
            exit 1
        fi
    done
}

echo "================================================================"
echo "    GALAXY TAB S10+ | XFCE4 + i3wm PRO DEV-SETUP                "
echo "================================================================"
echo ""
echo "[*] Depolama izni kontrol ediliyor..."
if [ ! -d ~/storage ]; then
    echo "    MacroDroid dosyalarını İndirilenler klasörüne kopyalamak için"
    echo "    depolama iznine ihtiyacımız var."
    termux-setup-storage
    echo "    Lütfen açılan izin penceresinde 'İzin Ver' tuşuna basın ve"
    read -p "    ardından devam etmek için Enter'a basın..."
fi
echo ""

echo "[*] İnternet bağlantısı kontrol ediliyor..."
check_internet
echo "    ✓ Bağlantı başarılı."
echo ""

source ./scripts/01_pre_checks.sh

echo ""
echo "================================================================"
echo "                   KULLANICI BİLGİLERİ                          "
echo "================================================================"
read -p "Oluşturulacak Linux kullanıcı adını girin (küçük harf, boşluksuz): " USER_NAME
read -s -p "$USER_NAME için sudo şifresi belirleyin (yazarken görünmez): " USER_PASS
echo ""
echo ""

export USER_NAME
export USER_PASS

source ./scripts/02_install_base.sh
source ./scripts/03_install_desktop.sh
source ./scripts/04_setup_shortcuts.sh
source ./scripts/05_energy_saver.sh

echo ""
echo "================================================================"
echo "        GPU HIZLANDIRMA (İsteğe Bağlı - Önerilen)               "
echo "================================================================"
echo ""
echo "GPU hızlandırma, ağır uygulamalarda (tarayıcı, IDE, 3D) belirgin"
echo "performans artışı sağlar. Ağır uygulamaları 'gpu' komutuyla"
echo "başlatırsınız."
echo ""
read -p "GPU hızlandırma kurulsun mu? [E/h]: " gpu_confirm
gpu_confirm=${gpu_confirm:-E}
if [[ $gpu_confirm == "e" || $gpu_confirm == "E" || $gpu_confirm == "y" || $gpu_confirm == "Y" ]]; then
    source ./scripts/06_setup_gpu.sh
else
    echo "GPU kurulumu atlandı. İstediğiniz zaman 'bash scripts/06_setup_gpu.sh' ile kurabilirsiniz."
fi

echo ""
echo "================================================================"
echo "[+] KURULUM KUSURSUZ TAMAMLANDI!"
echo ""
echo "Masaüstünü başlatmak için dilediğiniz arayüzü seçin:"
echo "  XFCE4 (Klasik / Tablet uyumlu) : bash ~/.shortcuts/start-xfce.sh"
echo "  i3wm  (Klavye odaklı / Hızlı)  : bash ~/.shortcuts/start-i3.sh"
echo "================================================================"
echo ""
echo "i3wm KISAYOL REHBERİ (Samsung Klavye: SAĞ ALT / AltGr = Mod tuşu)"
echo "================================================================"
echo "Terminal Aç         : Sağ Alt + Enter"
echo "Uygulama Başlatıcı  : Sağ Alt + D"
echo "Dosya Yöneticisi    : Sağ Alt + E"
echo "Tarayıcı (Firefox)  : Sağ Alt + Shift + F"
echo "Pencereyi Kapat     : Sağ Alt + Shift + Q"
echo "Tam Ekran (Geçiş)   : Sağ Alt + F"
echo "Uyku Engelleyici    : Sağ Alt + Shift + S"
echo "================================================================"
