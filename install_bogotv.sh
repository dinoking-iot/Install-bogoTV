#!/bin/bash
# Bộ gõ tiếng Việt cho Fcitx5 (Lotus / Bamboo / Unikey) - install_bogotv.sh v40
# Hỗ trợ: BigLinux/Arch (pacman), Ubuntu/Debian/Mint/Zorin (apt), Fedora (dnf)
# Log: ~/Documents/bogotv_install.log

export LANG=en_US.UTF-8
LOG_FILE="$HOME/Documents/bogotv_install.log"
mkdir -p "$HOME/Documents" "$HOME/.config/fcitx5/conf"
# Giữ log của lần chạy trước (.old) để không mất log cài đặt khi chạy lại script
[ -f "$LOG_FILE" ] && mv -f "$LOG_FILE" "$LOG_FILE.old"
: > "$LOG_FILE"
log() { echo "[$(date +%T)] $*" >> "$LOG_FILE"; }

# Đọc file mô tả cấu hình của Lotus để lấy ĐÚNG tên khoá + tên chế độ Smooth (sai tên Lotus sẽ lặng lẽ về Preedit)
# In ra: <khoá><TAB><giá trị>
lotus_find_smooth() {
    local desc="" d
    for d in /usr/share/fcitx5/configdesc /usr/local/share/fcitx5/configdesc; do
        [ -r "$d/lotus.desc" ] && desc="$d/lotus.desc" && break
    done
    [ -z "$desc" ] && return 1
    awk '
        /^\[/ { sec=substr($0,2,length($0)-2); next }
        /^Enum\/[0-9]+=/ {
            v=$0; sub(/^Enum\/[0-9]+=/,"",v); sub(/\r$/,"",v)
            if (v ~ /Smooth/ && v !~ /Super/) { if (v=="Uinput (Smooth)" || !(sec in best)) best[sec]=v }
        }
        END { for (s in best) { print s "\t" best[s]; exit } }
    ' "$desc"
}

# Chạy tự động (bỏ qua menu): ./install_bogotv.sh --mode 1|2|3 --engine bamboo|unikey|lotus
ARG_MODE=""; ARG_ENGINE=""
while [ $# -gt 0 ]; do
    case "$1" in
        --mode)   ARG_MODE="$2"; shift 2 ;;
        --engine) ARG_ENGINE="$2"; shift 2 ;;
        *) shift ;;
    esac
done

# Quyền root: dùng pkexec (sudo không hỏi được mật khẩu khi chạy trong zenity)
as_root() { if [ "$(id -u)" -eq 0 ]; then "$@"; else pkexec "$@"; fi; }

SESSION="${XDG_SESSION_TYPE:-x11}"
IS_KDE_WAYLAND=false
if [ "$SESSION" = "wayland" ] && command -v kwriteconfig6 &>/dev/null; then IS_KDE_WAYLAND=true; fi
log "Session: $SESSION | KDE Wayland: $IS_KDE_WAYLAND"

# Zenity
if ! command -v zenity &>/dev/null; then
    if command -v pacman &>/dev/null; then as_root pacman -S --needed --noconfirm zenity
    elif command -v apt-get &>/dev/null; then as_root apt-get install -y zenity
    elif command -v dnf &>/dev/null; then as_root dnf install -y zenity; fi
fi

# Menu
# Nhận biết "đã cài" bằng file đánh dấu do chính script tạo (profile của Fcitx5 có thể bị tự tạo lại)
MARKER="$HOME/.config/fcitx5/.bogotv_installed"
INSTALLED=false; DETECTED=""
if [ -f "$MARKER" ]; then INSTALLED=true; DETECTED="$(cat "$MARKER" 2>/dev/null)"; [ -z "$DETECTED" ] && DETECTED="không rõ"; fi

if $INSTALLED; then
    log "Phát hiện bộ gõ đã cài: $DETECTED -> khoá lựa chọn cài đặt, chỉ cho gỡ"
    if [ -n "$ARG_MODE" ] && [ "$ARG_MODE" != "3" ]; then
        zenity --error --width=460 --text="Đã có bộ gõ <b>$DETECTED</b> trên máy.\nHãy gỡ cài đặt trước (--mode 3), sau đó chạy lại script để cài mới." 2>/dev/null
        exit 1
    fi
    CHOICE="$ARG_MODE"
    [ -z "$CHOICE" ] && CHOICE=$(zenity --list --radiolist --title="Quản lý bộ gõ tiếng Việt" \
        --text="<b>Đã phát hiện bộ gõ: $DETECTED</b>\nĐể tránh xung đột, các lựa chọn cài đặt đã bị khoá.\nHãy gỡ cài đặt, sau đó chạy lại script để cài mới." \
        --column="Chọn" --column="ID" --column="Mô tả" \
        TRUE 3 "Gỡ cài đặt hoàn toàn (sau đó chạy lại script để cài mới)" \
        --width=700 --height=300 --hide-column=2 --print-column=2)
else
    # Mặc định Lotus (Arch/BigLinux); máy dùng apt/dnf không cài tự động được Lotus nên mặc định Bamboo
    if command -v pacman &>/dev/null; then DEF_ENGINE=lotus; else DEF_ENGINE=bamboo; fi
    CHOICE="$ARG_MODE"
    [ -z "$CHOICE" ] && CHOICE=$(zenity --list --radiolist --title="Cài đặt bộ gõ tiếng Việt" \
        --text="<b>Chưa cài bộ gõ tiếng Việt.</b>" \
        --column="Chọn" --column="ID" --column="Mô tả" \
        TRUE 1 "Cài đặt: GIỮ chế độ VN/EN khi đổi ô nhập liệu / đổi cửa sổ" \
        FALSE 2 "Cài đặt: TỰ TRẢ VỀ EN khi đổi ô nhập liệu / đổi cửa sổ" \
        --width=700 --height=300 --hide-column=2 --print-column=2)
fi
[ -z "$CHOICE" ] && exit 0

# ---------- GỠ CÀI ĐẶT ----------
if [ "$CHOICE" = "3" ]; then
    # Bỏ khai báo bàn phím ảo trước để KWin không tự bật lại Fcitx5 và ghi đè lại cấu hình
    if command -v kwriteconfig6 &>/dev/null; then
        kwriteconfig6 --file kwinrc --group Wayland --key InputMethod --delete
        qdbus6 org.kde.KWin /KWin reconfigure >/dev/null 2>&1
    fi
    as_root systemctl disable --now "fcitx5-lotus-server@$(whoami).service" 2>/dev/null
    rm -f ~/.config/autostart/org.fcitx.Fcitx5.desktop
    pkill fcitx5 2>/dev/null; sleep 1.5; pkill -9 fcitx5 2>/dev/null
    # xoá sau khi tiến trình đã thoát hẳn (tránh bị ghi đè khi thoát)
    rm -f ~/.config/fcitx5/conf/lotus.conf ~/.config/fcitx5/conf/lotus-app-rules.conf ~/.config/fcitx5/conf/bamboo.conf ~/.config/fcitx5/conf/unikey.conf \
          ~/.config/fcitx5/profile ~/.config/fcitx5/config ~/.config/fcitx5/conf/classicui.conf \
          ~/.xinputrc ~/.config/environment.d/10-fcitx5.conf "$MARKER"
    log "Đã gỡ cấu hình bộ gõ"
    zenity --info --text="Đã gỡ cấu hình bộ gõ.\n\n1. Đăng xuất rồi đăng nhập lại.\n2. Chạy lại script này để cài bộ gõ mới." --width=400
    exit 0
fi

# Lựa chọn 1 = chia sẻ trạng thái toàn cục, 2 = mỗi cửa sổ/ô nhập tự về mặc định (EN)
if [ "$CHOICE" = "1" ]; then SHARE="All"; else SHARE="No"; fi

# ---------- CHỌN BỘ GÕ ----------
ENGINE="$ARG_ENGINE"
[ -z "$ENGINE" ] && ENGINE=$(zenity --list --radiolist --title="Chọn bộ gõ tiếng Việt" \
    --text="Lotus (khuyên dùng): gõ nhanh, không gạch chân, có chế độ Smooth cho game. Tự cài được trên Arch/BigLinux qua AUR.\nBamboo / Unikey: cài từ kho chính thức." \
    --column="Chọn" --column="ID" --column="Mô tả" \
    $([ "$DEF_ENGINE" = lotus ] && echo TRUE || echo FALSE) lotus "Fcitx5-Lotus (khuyên dùng)" \
    $([ "$DEF_ENGINE" = bamboo ] && echo TRUE || echo FALSE) bamboo "Fcitx5-Bamboo" \
    FALSE unikey "Fcitx5-Unikey" \
    --width=700 --height=340 --hide-column=2 --print-column=2)
[ -z "$ENGINE" ] && exit 0
log "Engine chọn: $ENGINE"

# Lotus: cài trước, trong terminal (AUR cần nhập mật khẩu sudo nên không chạy được trong thanh tiến trình)
if [ "$ENGINE" = "lotus" ]; then
    LOTUS_OK=false
    if command -v pacman &>/dev/null; then
        if pacman -Q fcitx5-lotus &>/dev/null || pacman -Q fcitx5-lotus-bin &>/dev/null || pacman -Q fcitx5-lotus-git &>/dev/null; then
            LOTUS_OK=true
        elif pacman -Si fcitx5-lotus &>/dev/null; then
            as_root pacman -S --needed --noconfirm fcitx5 fcitx5-lotus >> "$LOG_FILE" 2>&1 && LOTUS_OK=true
        else
            HELPER=""
            for h in yay paru; do command -v $h &>/dev/null && HELPER=$h && break; done
            TERM_BIN=""
            for t in konsole gnome-terminal xfce4-terminal xterm; do command -v $t &>/dev/null && TERM_BIN=$t && break; done
            if [ -n "$HELPER" ] && [ -n "$TERM_BIN" ]; then
                if [ "$HELPER" = "yay" ]; then
                    FLAGS="--needed --noconfirm --answerdiff None --answerclean None --answeredit None --removemake --cleanafter --sudoloop"
                else
                    FLAGS="--needed --noconfirm --skipreview --sudoloop"
                fi
                AUR_SCRIPT=$(mktemp /tmp/lotus_aur.XXXXXX.sh)
                cat > "$AUR_SCRIPT" << 'EOS'
#!/bin/bash
# Tự thử lần lượt các gói Lotus; KHÔNG bỏ qua kiểm tra checksum
HELPER="$1"; shift
for p in fcitx5-lotus-bin fcitx5-lotus fcitx5-lotus-git; do
    echo ">>> Thử cài $p"
    if "$HELPER" -S "$@" "$p"; then echo ">>> OK: $p"; break; fi
    echo ">>> $p lỗi, thử gói tiếp theo..."
done
echo; read -rp 'Xong. Nhấn Enter để tiếp tục...'
EOS
                case "$TERM_BIN" in
                    gnome-terminal) gnome-terminal -- bash "$AUR_SCRIPT" "$HELPER" $FLAGS ;;
                    *) $TERM_BIN -e bash "$AUR_SCRIPT" "$HELPER" $FLAGS ;;
                esac
                rm -f "$AUR_SCRIPT"
                for q in fcitx5-lotus fcitx5-lotus-bin fcitx5-lotus-git; do pacman -Q "$q" &>/dev/null && LOTUS_OK=true; done
            fi
        fi
    fi
    if ! $LOTUS_OK; then
        echo "[ERROR] Không cài được Lotus tự động (cần Arch/BigLinux + yay/paru). Quay về Bamboo." >> "$LOG_FILE"
        zenity --warning --width=460 --text="Không tự cài được Lotus trên máy này.\nScript sẽ dùng Bamboo thay thế.\n\nCài Lotus thủ công theo hướng dẫn tại:\nhttps://github.com/LotusInputMethod/fcitx5-lotus"
        ENGINE="bamboo"
    fi
fi

# Gom TẤT CẢ lệnh cần root vào MỘT script, chỉ hỏi mật khẩu 1 lần
ROOT_SH=$(mktemp /tmp/bogotv_root.XXXXXX.sh)
{
    echo '#!/bin/bash'
    echo "exec >> '$LOG_FILE' 2>&1"
    if command -v pacman &>/dev/null; then
        echo "pacman -S --needed --noconfirm fcitx5 fcitx5-im fcitx5-configtool fcitx5-qt fcitx5-gtk"
        [ "$ENGINE" != "lotus" ] && echo "pacman -S --needed --noconfirm fcitx5-$ENGINE"
    elif command -v apt-get &>/dev/null; then
        echo "apt-get update"
        echo "apt-get install -y fcitx5 fcitx5-$ENGINE fcitx5-config-qt fcitx5-frontend-all"
    elif command -v dnf &>/dev/null; then
        echo "dnf install -y fcitx5 fcitx5-$ENGINE fcitx5-configtool fcitx5-qt fcitx5-gtk"
    fi
    # Xoá các dòng bản cũ từng ghi vào /etc/environment
    echo "sed -i -e '/_IM_MODULE/d' -e '/XMODIFIERS/d' /etc/environment 2>/dev/null"
    if [ "$ENGINE" = "lotus" ]; then
        echo "systemctl enable --now fcitx5-lotus-server@$(whoami).service || echo '[ERROR] Không bật được fcitx5-lotus-server'"
    fi
} > "$ROOT_SH"
chmod 644 "$ROOT_SH"

(
echo "10"; echo "# Cài đặt gói (nhập mật khẩu 1 lần)..."
as_root bash "$ROOT_SH"
rm -f "$ROOT_SH"

echo "35"; echo "# Dọn biến môi trường cũ..."
for f in ~/.bashrc ~/.profile ~/.xprofile ~/.bash_profile; do
    [ -f "$f" ] && sed -i -e '/GTK_IM_MODULE/d' -e '/QT_IM_MODULE/d' -e '/XMODIFIERS/d' "$f"
done
echo "run_im fcitx" > ~/.xinputrc

echo "50"; echo "# Ghi biến môi trường..."
mkdir -p ~/.config/environment.d
if $IS_KDE_WAYLAND; then
    # KDE Wayland: để KWin dùng giao thức text-input, KHÔNG đặt GTK/QT_IM_MODULE
    cat > ~/.config/environment.d/10-fcitx5.conf << 'EOF'
XMODIFIERS=@im=fcitx
SDL_IM_MODULE=fcitx
GLFW_IM_MODULE=ibus
EOF
else
    cat > ~/.config/environment.d/10-fcitx5.conf << 'EOF'
GTK_IM_MODULE=fcitx
QT_IM_MODULE=fcitx
XMODIFIERS=@im=fcitx
SDL_IM_MODULE=fcitx
GLFW_IM_MODULE=ibus
EOF
fi

echo "60"; echo "# Dừng Fcitx5 trước khi ghi cấu hình..."
# Fcitx5 tự ghi lại profile khi thoát; nếu tắt SAU khi ta ghi file thì profile (có bộ gõ mới) bị ghi đè mất.
# Trên KDE Wayland, KWin tự bật lại Fcitx5 nên phải bỏ khai báo bàn phím ảo tạm thời.
if $IS_KDE_WAYLAND; then
    kwriteconfig6 --file kwinrc --group Wayland --key InputMethod --delete
    qdbus6 org.kde.KWin /KWin reconfigure >/dev/null 2>&1
    sleep 0.5
fi
pkill fcitx5 2>/dev/null; sleep 1.5; pkill -9 fcitx5 2>/dev/null
pgrep -x fcitx5 >/dev/null && echo "[ERROR] Fcitx5 chưa tắt hẳn, profile có thể bị ghi đè" >> "$LOG_FILE"

echo "65"; echo "# Cấu hình Fcitx5..."
# Popup "en" ở góc trái trên: tắt hẳn bảng thông tin IM
cat > ~/.config/fcitx5/conf/classicui.conf << 'EOF'
ShowInputMethodInformation=True
ShowInputMethodInformationWhenFocusIn=False
CompactInputMethodInformation=True
ShowFirstInputMethodInformation=True
EOF

# Lotus: đặt mặc định chế độ Smooth (uinput) để người dùng mới không phải tự vào cấu hình
if [ "$ENGINE" = "lotus" ]; then
    L_KEY="Mode"; L_VAL="Uinput (Smooth)"
    if R="$(lotus_find_smooth)" && [ -n "$R" ]; then
        L_KEY="${R%%$'\t'*}"; L_VAL="${R#*$'\t'}"
        log "Lotus: đọc từ lotus.desc -> $L_KEY=$L_VAL"
    else
        log "Lotus: không đọc được lotus.desc, dùng giá trị mặc định Mode=Uinput (Smooth)"
    fi
    case "$L_KEY" in
        */*) printf '[%s]\n%s=%s\n' "${L_KEY%/*}" "${L_KEY##*/}" "$L_VAL" > ~/.config/fcitx5/conf/lotus.conf ;;
        *)   printf '%s=%s\n' "$L_KEY" "$L_VAL" > ~/.config/fcitx5/conf/lotus.conf ;;
    esac
fi

# ShareInputState mới là khoá quyết định hành vi lựa chọn 1 / 2
cat > ~/.config/fcitx5/config << EOF
[Hotkey]
TriggerKeys=

[Hotkey/ActivateKeys]
0=Alt+Shift_L

[Hotkey/DeactivateKeys]
0=Alt+Shift_L

[Behavior]
ActiveByDefault=False
ShareInputState=${SHARE}
ShowInputMethodInformation=True
ShowInputMethodInformationWhenFocusIn=False
CompactInputMethodInformation=True
ShowFirstInputMethodInformation=True
EOF

cat > ~/.config/fcitx5/profile << EOF
[Groups/0]
Name=Default
Default Layout=us
DefaultIM=keyboard-us

[Groups/0/Items/0]
Name=keyboard-us
Layout=

[Groups/0/Items/1]
Name=${ENGINE}
Layout=

[GroupList]
0=Default
EOF

echo "$ENGINE" > "$MARKER"

echo "85"; echo "# Khởi động bộ gõ..."
if $IS_KDE_WAYLAND; then
    # Để KWin tự chạy Fcitx5 làm Virtual Keyboard => popup đúng vị trí con trỏ, không kẹt ở góc
    VK_DESKTOP=""
    for c in /usr/share/applications/fcitx5-wayland-launcher.desktop \
             /usr/share/applications/org.fcitx.Fcitx5.desktop \
             /usr/share/applications/fcitx5.desktop; do
        # chỉ nhận file có khai báo VirtualKeyboard
        if [ -r "$c" ] && grep -qs "VirtualKeyboard" "$c"; then VK_DESKTOP="$c"; break; fi
    done
    # dự phòng: nếu không file nào khai báo, dùng launcher nếu tồn tại
    [ -z "$VK_DESKTOP" ] && [ -r /usr/share/applications/fcitx5-wayland-launcher.desktop ] && VK_DESKTOP=/usr/share/applications/fcitx5-wayland-launcher.desktop
    log "Virtual keyboard desktop: ${VK_DESKTOP:-KHÔNG TÌM THẤY}"
    if [ -n "$VK_DESKTOP" ]; then
        kwriteconfig6 --file kwinrc --group Wayland --key InputMethod "$VK_DESKTOP" >> "$LOG_FILE" 2>&1
    else
        echo "[ERROR] Không tìm thấy file bàn phím ảo của Fcitx5 - hãy chọn Fcitx 5 trong System Settings > Virtual Keyboard" >> "$LOG_FILE"
    fi
    rm -f ~/.config/autostart/org.fcitx.Fcitx5.desktop
    qdbus6 org.kde.KWin /KWin reconfigure >/dev/null 2>&1
else
    mkdir -p ~/.config/autostart
    cat > ~/.config/autostart/org.fcitx.Fcitx5.desktop << 'EOF'
[Desktop Entry]
Name=Fcitx 5
Exec=fcitx5 -d
Icon=fcitx
Type=Application
X-KDE-autostart-phase=1
EOF
    nohup fcitx5 -d >> "$LOG_FILE" 2>&1 &
fi
echo "100"; echo "# Hoàn tất!"
) | zenity --progress --title="Đang cài đặt" --percentage=0 --auto-close --width=420

if grep -q "^\[ERROR\]" "$LOG_FILE"; then
    zenity --warning --width=460 --text="Cài xong nhưng có cảnh báo, xem: $LOG_FILE\n\nNếu chưa gõ được tiếng Việt: System Settings > Virtual Keyboard > chọn Fcitx 5."
fi
HINT=""
[ "$ENGINE" = "lotus" ] && HINT="\n\nLotus đã được đặt mặc định chế độ Smooth (uinput), gõ được cả trong game như Roblox."
zenity --info --width=460 --text="Đã cài xong (bộ gõ: ${ENGINE}, ShareInputState=${SHARE}).\n\nHãy ĐĂNG XUẤT rồi đăng nhập lại.\nĐổi VN/EN bằng Alt+Shift.${HINT}\nLog: $LOG_FILE"
