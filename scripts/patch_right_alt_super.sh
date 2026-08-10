#!/data/data/com.termux/files/usr/bin/bash
# ============================================================
#  patch_right_alt_super.sh
#  Mevcut Debian kurulumuna Sağ Alt → Super_L yamasını uygular.
#
#  Neden Sağ Alt?
#    Android, Windows/Super tuşunu sistem seviyesinde yakalar;
#    X11'e hiç iletmez. Sağ Alt (AltGr) nadiren kullanılan bir
#    tuştur ve tablet klavyesinde rahatlıkla erişilebilir.
#
#  Ne ETKİLENMEZ?
#    - Caps Lock: Orijinal işlevini korur
#    - Sol Alt (Mod1): Uygulama kısayolları için normal çalışır
#
#  Yeniden setup.sh çalıştırmaya GEREK YOK.
# ============================================================

if [ -z "$USER_NAME" ]; then
    read -p "Debian kullanıcı adınız: " USER_NAME
fi

echo "[*] Sağ Alt → Super_L yaması uygulanıyor..."
echo "    (Caps Lock ve Sol Alt dokunulmaz)"
echo ""

proot-distro login debian --shared-tmp -- bash -c "
    # ~/.Xmodmap: Sağ Alt (keycode 108) → Super_L
    cat > /home/${USER_NAME}/.Xmodmap << 'XMODMAPEOF'
! Sağ Alt (AltGr) → Super_L (Windows tuşu yerine)
! Android, fiziksel Windows/Super tuşunu yakalar; X11'e iletmez.
! Sol Alt (Mod1) ve Caps Lock bu remap'ten ETKİLENMEZ.
clear mod4
keycode 108 = Super_L Super_R
add mod4 = Super_L Super_R
XMODMAPEOF
    chown ${USER_NAME}:${USER_NAME} /home/${USER_NAME}/.Xmodmap

    I3_CONFIG=\"/home/${USER_NAME}/.config/i3/config\"

    # Mod1 → Mod4
    sed -i 's/^set \$mod Mod1/set \$mod Mod4/' \"\$I3_CONFIG\"

    # xmodmap exec satırı yoksa ekle (exec_always picom'dan önce)
    if ! grep -q 'xmodmap ~/.Xmodmap' \"\$I3_CONFIG\"; then
        sed -i '/exec.*libinput-gestures/i exec --no-startup-id xmodmap ~/.Xmodmap\n' \"\$I3_CONFIG\"
    fi

    echo '✅ ~/.Xmodmap oluşturuldu (Sağ Alt → Super_L)'
    echo '✅ i3 config: Mod4 ve xmodmap exec güncellendi'
"

echo ""
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo " ✅ Yama tamamlandı!"
echo ""
echo " Sonraki adım — Linux oturumunda:"
echo "   \$mod+Shift+r   (i3 reload)  veya"
echo "   i3-msg reload"
echo ""
echo " Ardından:"
echo "   Sağ Alt = Windows tuşu (i3 modifier)"
echo "   Sol Alt = Normal Alt (değişmedi)"
echo "   Caps Lock = Normal Caps Lock (değişmedi)"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
