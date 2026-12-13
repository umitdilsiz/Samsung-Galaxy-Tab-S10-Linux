# Galaxy Tab S10+ Termux Native Linux (XFCE4 + i3wm + Hibrit Debian)

Bu branch (`native-desktop`), Samsung Galaxy Tab S10+ (MediaTek Dimensity 9300+ / Immortalis-G720) üzerinde **PRoot gecikmesi olmadan** doğrudan **Termux Native** hızında çalışan **XFCE4**, **i3wm** ve **Firefox** ortamı kurar; glibc / `.deb` gerektiren IDE ve geliştirme araçlarını ise arka plandaki **Debian katmanından** tek tıkla (menüden veya terminalden `deb` yazmadan) aynı ekranda açar.

## 🌟 Öne Çıkan Özellikler

* **Gerçek Native'e Yakın Performans:** XFCE4, i3wm, Firefox, Thunar ve Terminal PRoot olmadan doğrudan Android ARM64 çekirdeğinde çalışır (`ptrace` gecikmesi yok).
* **Sıfır Manuel Ayar:** XFCE4 Compositor (gölge/efekt) kurulumda otomatik kapatılır; tıklanabilir **Sleep: ON/OFF** panel betiği hazır gelir.
* **Otomatik Debian Uygulama Köprüsü (`sync-debian-apps`):** `install-intellij`, `install-antigravity` veya Debian'a kurduğunuz herhangi bir GUI uygulama otomatik olarak XFCE menüsüne ve terminal PATH'ine eklenir — `deb <uygulama>` yazmanıza gerek kalmaz.
* **GPU Hızlandırma:** Resmi Termux `virglrenderer-android` (`virgl_test_server_android`) ile Mali-G720-Immortalis MC12 desteği.

---

## 🚀 Kurulum

```bash
pkg update && pkg install git -y
git clone -b native-desktop https://github.com/umitdilsiz/Samsung-Galaxy-Tab-S10-Linux.git
cd Samsung-Galaxy-Tab-S10-Linux
chmod +x setup.sh
bash setup.sh
```

---

## ⌨️ Başlatma

```bash
# Klasik / tablet uyumlu masaüstü (Termux Native XFCE4)
bash ~/.shortcuts/start-xfce.sh

# Klavye odaklı hafif pencere yöneticisi (Termux Native i3wm)
bash ~/.shortcuts/start-i3.sh
```

> **XFCE4 Sleep: ON/OFF Panel Göstergesi:** Panelde sağ tıklayıp `Panel → Add New Items → Generic Monitor` ekleyin ve komut olarak `bash ~/.config/xfce4/sleep_genmon.sh` (Period: `2` sn) girin.

---

## 🛠 IDE ve Uygulama Kurulumu

Terminalde doğrudan şu komutları yazmanız yeterlidir; kurulum bitince uygulamalar otomatik olarak XFCE menüsüne eklenir:

| Uygulama | Komut | Çalışma Katmanı |
| :--- | :--- | :--- |
| **IntelliJ IDEA** | `install-intellij` | Debian (Otomatik Menü Köprüsü) |
| **VS Code (Antigravity)** | `install-antigravity` | Debian (Otomatik Menü Köprüsü) |
| **Node.js (LTS)** | `install-nodejs` | Debian |
| **Diğer Native Uygulamalar** | `pkg install <paket>` | Termux Native (En Hızlı) |
