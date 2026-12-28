<div align="center">
<h1>⌨️ Install-bogoTV</h1>
<p>
<img src="https://img.shields.io/badge/Platform-Linux_Distros-FCC624?style=for-the-badge&logo=linux&logoColor=black" alt="Platform" />
<img src="https://img.shields.io/badge/Core-Shell_Script_%2B_Fcitx5-4EAA25?style=for-the-badge&logo=gnubash&logoColor=white" alt="Core" />
<img src="https://img.shields.io/github/v/release/dinoking-iot/install-bogotv?style=for-the-badge&label=Version&color=blue&display_name=release" alt="Version" />
<img src="https://img.shields.io/badge/Display-X11_%2B_KDE_Wayland-brightgreen?style=for-the-badge" alt="Display" />
<img src="https://img.shields.io/badge/Action-Install_%26_Uninstall-orange?style=for-the-badge" alt="Action" />
</p>
</div>


> EN: A one-click automated utility to set up or cleanly remove Vietnamese typing engines (Lotus, Bamboo, Unikey) on major Linux distributions with full X11 and KDE Wayland optimization.

> VI: Công cụ tự động hóa chỉ với một cú nhấp chuột để cài đặt hoặc gỡ bỏ hoàn toàn bộ gõ tiếng Việt (Lotus, Bamboo, Unikey) trên các bản phân phối Linux phổ biến, tối ưu hóa sâu cho cả X11 và KDE Wayland.

---

📊 Technical Specs / Thông số kỹ thuật

---

• OS Support / Hệ điều hành: Arch, BigLinux, Ubuntu, Debian, Mint, Zorin OS, Fedora

• Display Servers / Môi trường đồ họa: X11 & KDE Wayland (KWin Virtual Keyboard)

• Input Engines / Bộ gõ tích hợp: Fcitx5-Lotus, Fcitx5-Bamboo, Fcitx5-Unikey

• Toggle Shortcut / Phím tắt chuyển đổi: Alt + Shift

• Diagnostic Log / Nhật ký lỗi: ~/Documents/bogotv_install.log

---

✨ Key Highlights / Điểm nổi bật

---

• Multi-Distro Automation / Tự động hóa đa nền tảng: Detects your Linux base and handles packages automatically via pacman (with yay/paru AUR helpers), apt, or dnf. (Tự động nhận diện hệ điều hành và cài đặt gói qua pacman kèm trình hỗ trợ AUR, apt hoặc dnf.)

• Pre-Tuned Typing Engines / Tối ưu sẵn bộ gõ: Configures Fcitx5-Lotus with uinput smooth mode so Vietnamese typing works seamlessly even inside games like Roblox, alongside stable Bamboo and Unikey options. (Kích hoạt sẵn chế độ mượt cho Lotus giúp gõ ổn định cả trong trò chơi như Roblox, đi kèm tùy chọn Bamboo và Unikey.)

• Wayland & X11 Fixes / Sửa lỗi hiển thị Wayland và X11: Cleans conflicting legacy variables, applies standard environment.d rules, and binds KWin Virtual Keyboard so candidate popups follow your cursor properly. (Dọn dẹp biến cũ gây xung đột, thiết lập chuẩn environment.d và liên kết bàn phím ảo KWin giúp khung gợi ý bám đúng vị trí con trỏ.)

• Smart Input Behavior / Quản lý thói quen gõ linh hoạt: Lets you choose between keeping VN/EN states across windows or resetting to English per text field, plus CLI flags (--mode, --engine) for automation. (Cho phép giữ trạng thái gõ xuyên suốt các cửa sổ hoặc tự trả về tiếng Anh khi chuyển ô nhập liệu, hỗ trợ tham số dòng lệnh tự động.)

• One-Click Clean Removal / Gỡ cài đặt sạch sẽ: Re-running the tool switches to removal mode to wipe configs and packages without leaving system conflicts. (Chạy lại tệp thực thi lần nữa sẽ tự chuyển sang chế độ gỡ bỏ toàn bộ cấu hình và gói cài đặt để tránh xung đột.)

---

🚀 Installation Guide / Hướng dẫn sử dụng

---

1. Download Script / Tải tệp cài đặt: Grab the latest install_bogotv.sh package from the Releases page or repository files. (Tải tệp install_bogotv.sh mới nhất từ mục Releases hoặc danh sách tệp của kho lưu trữ.)
   
2. Grant Permission & Run / Cấp quyền và khởi chạy: Open a terminal in the download folder, run `chmod +x install_bogotv.sh && ./install_bogotv.sh` (or double-click), and pick your preferred options. (Mở dòng lệnh tại thư mục tải về, chạy lệnh cấp quyền thực thi hoặc nhấp đúp để mở giao diện và chọn cấu hình mong muốn.)

3. Re-Login / Đăng nhập lại: Log out of your current desktop session and sign back in to start typing Vietnamese immediately. (Đăng xuất khỏi phiên làm việc hiện tại và đăng nhập lại để bắt đầu gõ tiếng Việt.)

---

<div align="center">
<a href="https://github.com/dinoking-iot/Install-bogoTV/releases/latest">
<img src="https://img.shields.io/badge/DOWNLOAD_LATEST_SCRIPT-GitHub_Releases-2ea44f?style=for-the-badge&logo=github&logoColor=white" alt="Download Latest Script" />
</a>
</div>

---

🤝 Community & Feedback / Cộng đồng & Phản hồi

• Developer / Tác giả: dinoking

• Issue Reports / Báo cáo sự cố: Check the generated log file inside your Documents folder and share details with the community if troubleshooting is needed. (Kiểm tra tệp nhật ký được tạo tự động trong thư mục Documents và chia sẻ thông tin khi cần hỗ trợ xử lý sự cố.)

---

If you find this project helpful, please click Star at the top to support future updates! / Nếu thấy dự án hữu ích, hãy nhấn Star ở góc trên để ủng hộ các bản cập nhật tiếp theo!
