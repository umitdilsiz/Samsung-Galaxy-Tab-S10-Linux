#!/data/data/com.termux/files/usr/bin/bash

echo "[1/2] TEMEL ANDROID VE KLAVYE İZİNLERİ"
echo "----------------------------------------------------------------"
echo "Lütfen devam etmeden önce şu ayarları yaptığınızdan emin olun:"
echo "1. Ayarlar > Uygulamalar > Termux için 'Diğer uygulamaların"
echo "   üzerinde görüntüle' iznini açın."
echo "2. Termux ve Termux-X11 için pil optimizasyonunu kapatın"
echo "   (Kısıtlanmamış / Sınırsız yapın)."
echo "3. Termux-X11 uygulamasını açıp 'Preferences' menüsünden"
echo "   'Prefer scancodes' seçeneğini AÇIK hale getirin."
echo "----------------------------------------------------------------"
read -p "Bu temel ayarları tamamladınız mı? [E/h]: " base_confirm
base_confirm=${base_confirm:-E}

if [[ $base_confirm != "e" && $base_confirm != "E" && $base_confirm != "y" && $base_confirm != "Y" ]]; then
    echo "Lütfen önce ayarları yapın ve betiği tekrar çalıştırın."
    exit 1
fi

echo ""
echo "[2/2] ANDROID PHANTOM PROCESS (ÇÖKME) KISITLAMASI"
echo "----------------------------------------------------------------"
echo "Android'in arka plan işlem sınırını (signal 9 çökmesini) kaldırmak"
echo "için cihazınızın Android sürümüne göre aşağıdaki yöntemlerden birini"
echo "uygulayın:"
echo ""
echo "YÖNTEM 1 (ÖNERİLEN — Android 14+ / Galaxy Tab S10+ / One UI 6+):"
echo "  1. Ayarlar > Tablet hakkında > Yazılım bilgileri > 'Yapı numarası'"
echo "     yazısına 7 kez dokunup Geliştirici Seçeneklerini açın."
echo "  2. Ayarlar > Geliştirici Seçenekleri > 'Alt işlemlerin kısıtlamalarını"
echo "     devre dışı bırak' (Disable child process restrictions) seçeneğini"
echo "     AÇIK konuma getirin."
echo "  3. Değişikliğin işlemesi için TABLETİNİZİ YENİDEN BAŞLATIN."
echo ""
echo "YÖNTEM 2 (YEDEK — Şalter görünmüyorsa veya Android 12-13):"
echo "  1. Yeni bir Termux sekmesinde: pkg install -y android-tools"
echo "  2. Ayarlar ve Termux'u ekranı ikiye bölerek yan yana açın."
echo "  3. Geliştirici Seçenekleri > Kablosuz hata ayıklama > Eşleştirme kodu:"
echo "     adb pair 127.0.0.1:<ESLESME_PORTU>"
echo "  4. Ana Kablosuz hata ayıklama ekranındaki portla bağlanın:"
echo "     adb connect 127.0.0.1:<BAGLANTI_PORTU>"
echo "  5. Sınırı kaldırın:"
echo "     adb shell device_config put activity_manager max_phantom_processes 2147483647"
echo "     adb shell settings put global settings_enable_monitor_phantom_procs false"
echo "  6. TABLETİNİZİ YENİDEN BAŞLATIN."
echo "----------------------------------------------------------------"
read -p "Bu adımı (Yöntem 1 veya Yöntem 2) tamamladınız mı? [E/h]: " adb_confirm
adb_confirm=${adb_confirm:-E}

if [[ $adb_confirm != "e" && $adb_confirm != "E" && $adb_confirm != "y" && $adb_confirm != "Y" ]]; then
    echo "Lütfen önce Phantom Process kısıtlamasını kapatıp tableti yeniden başlatın."
    exit 1
fi
