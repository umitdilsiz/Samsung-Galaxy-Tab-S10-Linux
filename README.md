# Galaxy Tab S10+ Termux Linux (XFCE4 + i3wm) Geliştirici Ortamı

Bu depo, Samsung Galaxy Tab S10+ (MediaTek Dimensity 9300+ / Immortalis-G720) gibi Android 14+ cihazlarda Termux ve PRoot kullanarak tam yetkili, GPU hızlandırmalı ve çift masaüstü destekli (**XFCE4** ve **i3wm**) bir Debian Linux ortamı kurmanızı sağlar.

## 🌟 Öne Çıkan Özellikler

* **Çift Masaüstü Seçeneği:** Klasik/tablet uyumlu **XFCE4** (`start-xfce.sh`) ve klavye odaklı **i3wm** (`start-i3.sh`) birlikte kurulur; dilediğiniz arayüzle başlatabilirsiniz.
* **GPU Hızlandırma:** Resmi Termux `virglrenderer-android` (`virgl_test_server_android`) paketi ile doğrudan **Mali-G720-Immortalis MC12** donanım hızlandırması.
* **Sorunsuz Tarayıcı:** proot uyumlu **Firefox ESR** varsayılan tarayıcı olarak gelir; menüden veya kısayoldan açıldığında GPU sunucusu aktifse otomatik olarak GPU ile başlar.
* **Klavye ve Türkçe Desteği:** i3wm için **Sağ Alt (AltGr)** tuşu `Mod4` (Super) olarak eşlenir; sistem genelinde `C.UTF-8` locale aktif edilir.
* **Enerji Tasarrufu:** Ekran kapandığında PRoot/X11 süreçlerini donduran MacroDroid/Tasker uyumlu uyku betikleri.

---

## 📌 1. Ön Hazırlık (Zorunlu)

1. **Uygulamaları İndirin:** Termux ve Termux-X11 uygulamalarını Google Play yerine **F-Droid** veya GitHub üzerinden indirin.
2. **Android İzinleri:**
   * `Ayarlar > Uygulamalar > Termux` → **"Diğer uygulamaların üzerinde görüntüle"** iznini verin.
   * Termux ve Termux-X11 için pil optimizasyonunu **"Kısıtlanmamış / Sınırsız"** yapın.
3. **Termux-X11 Ayarı:**
   * Termux-X11 → `Preferences` → **`Prefer scancodes`** seçeneğini **AÇIK** yapın.
   * `Display resolution mode` ayarını **Scaled** yapın.

---

## 🚀 2. Kurulum

```bash
pkg update && pkg install git -y
git clone https://github.com/umitdilsiz/Samsung-Galaxy-Tab-S10-Linux.git
cd Samsung-Galaxy-Tab-S10-Linux
chmod +x setup.sh
bash setup.sh
```

---

## ⚠️ 3. Android Phantom Process Kısıtlamasını Kaldırma

Android'in arka plan işlem sınırını (`signal 9` çökmesini) kaldırmak için:

### Yöntem 1 (Önerilen — Android 14+ / Galaxy Tab S10+ / One UI 6+)
1. `Ayarlar > Tablet hakkında > Yazılım bilgileri` → `Yapı numarası` yazısına 7 kez dokunup **Geliştirici Seçenekleri**'ni açın.
2. `Ayarlar > Geliştirici Seçenekleri` → **"Alt işlemlerin kısıtlamalarını devre dışı bırak"** (*Disable child process restrictions*) seçeneğini **AÇIK** yapın.
3. Tableti **yeniden başlatın**.

### Yöntem 2 (Yedek — Şalter görünmüyorsa veya Android 12–13)
Termux'ta `pkg install -y android-tools` kurup Kablosuz Hata Ayıklama üzerinden `adb pair` / `adb connect` sonrası şu komutları çalıştırın ve tableti yeniden başlatın:
```bash
adb shell device_config put activity_manager max_phantom_processes 2147483647
adb shell settings put global settings_enable_monitor_phantom_procs false
```

---

## ⌨️ 4. Kullanım ve Kısayollar

Dilediğiniz masaüstünü Termux'tan veya Termux:Widget üzerinden başlatabilirsiniz:

```bash
# Klasik / tablet uyumlu masaüstü (XFCE4)
bash ~/.shortcuts/start-xfce.sh

# Klavye odaklı hafif pencere yöneticisi (i3wm)
bash ~/.shortcuts/start-i3.sh
```
*(Geriye dönük uyumluluk için `start-dev.sh` doğrudan `start-i3.sh` betiğini çalıştırır.)*

### i3wm Kısayolları (**Sağ Alt / AltGr** = Mod tuşu)

| Kısayol | İşlem |
| :--- | :--- |
| `Sağ Alt + Enter` | Terminali Aç (xfce4-terminal) |
| `Sağ Alt + D` | Uygulama Başlatıcıyı Aç (dmenu) |
| `Sağ Alt + E` | Dosya Yöneticisini Aç (Thunar) |
| `Sağ Alt + Shift + F` | Tarayıcıyı Aç (Otomatik GPU + Firefox ESR) |
| `Sağ Alt + Shift + S` | Uyku Engelleyici Aç/Kapat |
| `Sağ Alt + Shift + Q` | Aktif Pencereyi Kapat |
| `Sağ Alt + F` | Tam Ekran Geçişi |
| `Sağ Alt + Yön Tuşları` | Pencereler Arası Geçiş |

---

## 🔋 5. Uyku Modu (Energy Saver) ve Otomasyon

Kurulum sırasında `Debian_uyut.macro` ve `Debian_uyandir.macro` dosyaları tabletinizin **İndirilenler/macrodroid_macros** klasörüne kopyalanır. Ekran kapandığında PRoot/X11 süreçlerini dondurur, açıldığında kaldığınız yerden devam ettirir.

---

## 🎮 6. GPU Hızlandırma (Immortalis-G720)

Termux'un resmi **`virglrenderer-android`** (`virgl_test_server_android`) paketi üzerinden doğrudan Android'in native Mali-G720-Immortalis sürücüsüne bağlanır.

```
Uygulama (proot/Debian) → Mesa virpipe → virgl_test_server_android → Mali-G720-Immortalis MC12
```

### Kurulum (sonradan eklemek için)
```bash
cd ~/Samsung-Galaxy-Tab-S10-Linux
bash scripts/06_setup_gpu.sh
```

### Kullanım
Masaüstü kararlılık için yazılımsal render (`LIBGL_ALWAYS_SOFTWARE=1`) ile çalışır; Firefox otomatik GPU ile açılır, diğer 3D/OpenGL uygulamaları `gpu` komutuyla donanım hızlandırmalı başlatılabilir:

```bash
gpu --info            # GPU ve renderer durumunu doğrular (Mali-G720-Immortalis MC12)
gpu glxgears -info    # OpenGL 4.1 hızlandırma testi
gpu --benchmark       # Performans testi
```

---

## 🛠 7. Geliştirme Araçları (IDE) Kurulumu

Debian terminalinde aşağıdaki komutlarla IDE ve araçları tek komutla kurabilirsiniz:

| IDE / Araç | Komut |
| :--- | :--- |
| **IntelliJ IDEA** | `install-intellij` |
| **VS Code (Antigravity)** | `install-antigravity` |
| **Node.js (LTS)** | `install-nodejs` |
