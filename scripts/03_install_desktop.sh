#!/data/data/com.termux/files/usr/bin/bash

echo "[*] 4/8 - Termux Native XFCE4, i3wm ve Firefox kuruluyor (PRoot'suz, yüksek performans)..."
while true; do
    if pkg install -y \
        xfce4 xfce4-goodies xfce4-genmon-plugin xfce4-terminal thunar mousepad \
        firefox i3 dmenu dbus xorg-xrdb jq python; then
        break
    fi
    echo ""
    echo "⚠️  Termux Native masaüstü paket kurulumu başarısız oldu."
    echo "   Bu genellikle bir internet bağlantı sorunudur."
    read -p "   Tekrar denemek istiyor musunuz? [E/h]: " retry
    retry=${retry:-E}
    if [[ $retry != "e" && $retry != "E" && $retry != "y" && $retry != "Y" ]]; then
        echo "Kurulum iptal edildi."
        exit 1
    fi
done

echo "[*] 4b/8 - XFCE4 Compositor kapatılıyor ve orijinal panele sadece Sleep ON/OFF ekleniyor..."
mkdir -p ~/.config/xfce4/xfconf/xfce-perchannel-xml ~/.config/xfce4/panel
cat > ~/.config/xfce4/xfconf/xfce-perchannel-xml/xfwm4.xml << 'XFWM4EOF'
<?xml version="1.0" encoding="UTF-8"?>
<channel name="xfwm4" version="1.0">
  <property name="general" type="empty">
    <property name="use_compositing" type="bool" value="false"/>
  </property>
</channel>
XFWM4EOF

# Ortak Uyku Kilidi (Hem XFCE4 hem i3wm için)
mkdir -p ~/.config/i3
cat > ~/.config/i3/toggle_sleep.sh << 'SLEEPEOF'
#!/data/data/com.termux/files/usr/bin/bash
FILE="$TMPDIR/sleep_switch_status"
if [ ! -f "$FILE" ]; then
    echo "OFF" > "$FILE"
else
    STATUS=$(cat "$FILE")
    if [ "$STATUS" = "ON" ]; then
        echo "OFF" > "$FILE"
    else
        echo "ON" > "$FILE"
    fi
fi
SLEEPEOF
chmod +x ~/.config/i3/toggle_sleep.sh

# XFCE4 Generic Monitor (genmon) için tıklanabilir Sleep ON/OFF göstergesi
cat > ~/.config/xfce4/sleep_genmon.sh << 'GENMONEOF'
#!/data/data/com.termux/files/usr/bin/bash
FILE="$TMPDIR/sleep_switch_status"
if [ -f "$FILE" ] && [ "$(cat "$FILE")" = "OFF" ]; then
    echo "<txt><span foreground='#FF5555' weight='bold'> Sleep: OFF </span></txt>"
    echo "<txtclick>bash $HOME/.config/i3/toggle_sleep.sh</txtclick>"
    echo "<tool>Uyku engelleme AKTİF — kapatmak için tıklayın</tool>"
else
    echo "<txt><span foreground='#50FA7B' weight='bold'> Sleep: ON </span></txt>"
    echo "<txtclick>bash $HOME/.config/i3/toggle_sleep.sh</txtclick>"
    echo "<tool>Uyku modu normal — engellemek için tıklayın</tool>"
fi
GENMONEOF
chmod +x ~/.config/xfce4/sleep_genmon.sh

# Eski manuel panel dosyalarını temizle ve XFCE4'ün orijinal default.xml'ine SADECE plugin-99 ekle
rm -rf ~/.config/xfce4/panel/launcher-11 ~/.config/xfce4/panel/launcher-12 \
       ~/.config/xfce4/panel/launcher-13 ~/.config/xfce4/panel/launcher-14 \
       ~/.config/xfce4/panel/genmon-99.rc

DEFAULT_PANEL="$PREFIX/etc/xdg/xfce4/panel/default.xml"
TARGET_PANEL="$HOME/.config/xfce4/xfconf/xfce-perchannel-xml/xfce4-panel.xml"
if [ -f "$DEFAULT_PANEL" ]; then
    cp "$DEFAULT_PANEL" "$TARGET_PANEL"
    python3 - "$TARGET_PANEL" "$HOME" << 'PYEOF'
import sys, xml.etree.ElementTree as ET
path, home = sys.argv[1], sys.argv[2]
tree = ET.parse(path)
root = tree.getroot()
for prop in root.findall(".//property[@name='panel-1']/property[@name='plugin-ids']"):
    if not any(v.get("value") == "99" for v in prop.findall("value")):
        el = ET.Element("value", {"type": "int", "value": "99"})
        prop.append(el)
plugins = root.find("./property[@name='plugins']")
if plugins is not None and plugins.find("./property[@name='plugin-99']") is None:
    p99 = ET.SubElement(plugins, "property", {"name": "plugin-99", "type": "string", "value": "genmon"})
    ET.SubElement(p99, "property", {"name": "command", "type": "string", "value": f"bash {home}/.config/xfce4/sleep_genmon.sh"})
    ET.SubElement(p99, "property", {"name": "use-label", "type": "bool", "value": "false"})
    ET.SubElement(p99, "property", {"name": "update-period", "type": "int", "value": "2000"})
    ET.SubElement(p99, "property", {"name": "enable-single-row", "type": "bool", "value": "true"})
    ET.SubElement(p99, "property", {"name": "font", "type": "string", "value": "Sans 10"})
tree.write(path, encoding="UTF-8", xml_declaration=True)
PYEOF
fi

# Termux Native HiDPI ve Klavye (Sağ Alt -> Super_L)
echo 'Xft.dpi: 144' > ~/.Xresources
cat > ~/.Xmodmap << 'XMODMAPEOF'
clear mod4
keycode 108 = Super_L Super_R
add mod4 = Super_L Super_R
XMODMAPEOF

# Termux Native i3bar durum çubuğu (ek paket gerektirmez)
cat > ~/.config/i3/status.sh << 'STATUSEOF'
#!/data/data/com.termux/files/usr/bin/bash
while true; do
    if [ -f "$TMPDIR/sleep_switch_status" ] && [ "$(cat "$TMPDIR/sleep_switch_status")" = "OFF" ]; then
        SLEEP="Sleep: OFF"
    else
        SLEEP="Sleep: ON"
    fi
    if [ -S "$TMPDIR/.virgl_test" ]; then
        GPU="GPU: ON"
    else
        GPU="GPU: OFF"
    fi
    echo "$SLEEP | $GPU | $(date '+%Y-%m-%d %H:%M')"
    sleep 2
done
STATUSEOF
chmod +x ~/.config/i3/status.sh

cat > ~/.config/i3/config << 'I3EOF'
set $mod Mod4
font pango:monospace 10
default_orientation horizontal

bindsym $mod+Return exec xfce4-terminal
bindsym $mod+d      exec dmenu_run
bindsym $mod+Shift+f exec firefox
bindsym $mod+e      exec thunar
bindsym $mod+Shift+q kill
bindsym $mod+f       fullscreen toggle
bindsym $mod+h split h
bindsym $mod+v split v
bindsym $mod+space layout toggle split tabbed stacked
bindsym $mod+Shift+space floating toggle
bindsym $mod+Left  focus left
bindsym $mod+Down  focus down
bindsym $mod+Up    focus up
bindsym $mod+Right focus right
bindsym $mod+Shift+Left  move left
bindsym $mod+Shift+Down  move down
bindsym $mod+Shift+Up    move up
bindsym $mod+Shift+Right move right
bindsym $mod+1 workspace number 1
bindsym $mod+2 workspace number 2
bindsym $mod+3 workspace number 3
bindsym $mod+4 workspace number 4
bindsym $mod+5 workspace number 5
bindsym $mod+Shift+s exec bash ~/.config/i3/toggle_sleep.sh
bindsym $mod+Shift+r reload
bindsym $mod+Shift+e restart

exec --no-startup-id xmodmap ~/.Xmodmap

bar {
    status_command bash ~/.config/i3/status.sh
    position bottom
}
I3EOF

echo "[*] 5/8 - Debian geliştirme katmanı (IDE ve glibc uygulamaları) hazırlanıyor..."
proot-distro login debian --shared-tmp -- bash -c "
    apt update && DEBIAN_FRONTEND=noninteractive apt install -y \
        dbus-x11 build-essential python3 git curl wget sudo \
        fonts-noto-cjk libgtk-3-0 libnss3 libasound2t64 2>/dev/null || \
    DEBIAN_FRONTEND=noninteractive apt install -y \
        dbus-x11 build-essential python3 git curl wget sudo fonts-noto-cjk

    useradd -m -s /bin/bash $USER_NAME 2>/dev/null || true
    usermod -aG sudo,video $USER_NAME
    echo '$USER_NAME:$USER_PASS' | chpasswd
    echo '$USER_NAME ALL=(ALL:ALL) ALL' > /etc/sudoers.d/$USER_NAME
    chmod 0440 /etc/sudoers.d/$USER_NAME

    if ! grep -q '^LANG=' /etc/environment 2>/dev/null; then
        echo 'LANG=C.UTF-8' >> /etc/environment
        echo 'LC_ALL=C.UTF-8' >> /etc/environment
    fi
    if ! grep -q 'JAVA_TOOL_OPTIONS' /etc/environment 2>/dev/null; then
        echo 'JAVA_TOOL_OPTIONS=\"-XX:+UseSerialGC -XX:-UsePerfData -Djava.util.prefs.systemRoot=/tmp -Xverify:none\"' >> /etc/environment
    fi
"

echo "[*] 6/8 - Debian -> Termux Otomatik Uygulama Köprüsü (deb-run & sync-debian-apps) kuruluyor..."
echo "$USER_NAME" > ~/.debian_user

cat > "$PREFIX/bin/deb-run" << 'DEBRUNEOF'
#!/data/data/com.termux/files/usr/bin/bash
DEB_USER=$(cat "$HOME/.debian_user" 2>/dev/null || echo "root")
exec proot-distro login debian --user "$DEB_USER" --shared-tmp -- \
    env DISPLAY="${DISPLAY:-:0}" LANG=C.UTF-8 LC_ALL=C.UTF-8 \
    PULSE_SERVER="${PULSE_SERVER:-127.0.0.1}" "$@"
DEBRUNEOF
chmod +x "$PREFIX/bin/deb-run"

cat > "$PREFIX/bin/sync-debian-apps" << 'SYNCEOF'
#!/data/data/com.termux/files/usr/bin/bash
DEBIAN_ROOT="$PREFIX/var/lib/proot-distro/installed-rootfs/debian"
TARGET_APPS="$PREFIX/share/applications"
mkdir -p "$TARGET_APPS"

[ -d "$DEBIAN_ROOT" ] || exit 0

for src_dir in "$DEBIAN_ROOT/usr/share/applications" "$DEBIAN_ROOT/usr/local/share/applications"; do
    [ -d "$src_dir" ] || continue
    for desktop in "$src_dir"/*.desktop; do
        [ -f "$desktop" ] || continue
        base=$(basename "$desktop")
        # Sadece GUI uygulamaları (NoDisplay=true olanları atla)
        grep -qi '^NoDisplay=true' "$desktop" && continue
        exec_line=$(grep -m1 '^Exec=' "$desktop" | cut -d= -f2- | sed 's/ %[fFuUdDnNickvm]//g')
        [ -z "$exec_line" ] && continue

        # Termux native'de zaten aynı uygulama varsa menüde kopya oluşturma
        bin_name=$(echo "$exec_line" | awk '{print $1}' | xargs basename 2>/dev/null)
        [ -n "$bin_name" ] && [ -x "$PREFIX/bin/$bin_name" ] && continue

        out_file="$TARGET_APPS/debian-$base"
        sed "s|^Exec=.*|Exec=$PREFIX/bin/deb-run $exec_line|" "$desktop" > "$out_file"

        # Terminalden de "deb" yazmadan çağrılabilmesi için otomatik kısayol
        if [ -n "$bin_name" ] && [ ! -e "$PREFIX/bin/$bin_name" ]; then
            cat > "$PREFIX/bin/$bin_name" << WRAPEOF
#!/data/data/com.termux/files/usr/bin/bash
exec "$PREFIX/bin/deb-run" $exec_line "\$@"
WRAPEOF
            chmod +x "$PREFIX/bin/$bin_name"
        fi
    done
done
SYNCEOF
chmod +x "$PREFIX/bin/sync-debian-apps"

# IDE ve Geliştirici Betiklerini hem Debian içine hem Termux'tan tek komutla erişilebilir yap
TMP_INSTALLERS="${TMPDIR:-/data/data/com.termux/files/usr/tmp}/custom_installers"
mkdir -p "$TMP_INSTALLERS"
cp scripts/installers/*.sh "$TMP_INSTALLERS/"

proot-distro login debian --shared-tmp -- bash -c "
    mkdir -p /usr/local/bin
    for script in /tmp/custom_installers/*.sh; do
        if [ -f \"\$script\" ]; then
            filename=\$(basename \"\$script\" .sh)
            cmd_name=\${filename//_/-}
            cp \"\$script\" \"/usr/local/bin/\$cmd_name\"
            chmod +x \"/usr/local/bin/\$cmd_name\"
            sed -i 's/\\r$//' \"/usr/local/bin/\$cmd_name\"
        fi
    done
    rm -rf /tmp/custom_installers
"

# Termux terminalinden de doğrudan install-intellij, install-antigravity, install-nodejs çağırılabilsin
# ve kurulum bitince otomatik sync-debian-apps çalışsın!
for script in scripts/installers/*.sh; do
    [ -f "$script" ] || continue
    filename=$(basename "$script" .sh)
    cmd_name=${filename//_/-}
    cat > "$PREFIX/bin/$cmd_name" << INSTALLEOF
#!/data/data/com.termux/files/usr/bin/bash
"$PREFIX/bin/deb-run" "/usr/local/bin/$cmd_name" "\$@"
"$PREFIX/bin/sync-debian-apps"
INSTALLEOF
    chmod +x "$PREFIX/bin/$cmd_name"
done

"$PREFIX/bin/sync-debian-apps"
