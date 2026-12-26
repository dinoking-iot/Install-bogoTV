# 🚀 Cài đặt Bộ Gõ Tiếng Việt (Fcitx5: Lotus / Bamboo / Unikey) siêu tốc chỉ với 1 click trên Linux! 🇻🇳🐧

> Bạn mới chuyển sang Linux và thấy việc cài đặt bộ gõ tiếng Việt, thiết lập biến môi trường hay cấu hình Wayland/X11 quá rắc rối? Script install_bogotv.sh sẽ tự động hóa toàn bộ quy trình từ A đến Z với giao diện trực quan, dễ dùng cho cả người mới lẫn người dùng lâu năm!

---

✨ Điểm nổi bật của script:

---

👉 Hỗ trợ đa nền tảng Linux phổ biến: Tự động nhận diện và cài đặt mượt mà trên Arch / BigLinux (pacman, tự động kéo AUR qua yay/paru), Ubuntu / Debian / Linux Mint / Zorin OS (apt), và Fedora (dnf).

👉 Đầy đủ 3 bộ gõ tốt nhất hiện nay:

• Fcitx5-Lotus (Khuyên dùng): Gõ cực nhanh, không bị gạch chân khó chịu. Script tự động kích hoạt sẵn chế độ Smooth (uinput) giúp bạn gõ tiếng Việt mượt mà ngay cả trong game (như Roblox) mà không cần chỉnh tay.

• Fcitx5-Bamboo & Fcitx5-Unikey: Cài đặt trực tiếp từ kho chính thức, ổn định và nhẹ nhàng.

👉 Tối ưu sâu cho từng môi trường đồ họa (X11 & KDE Wayland):

• Tự động cấu hình KWin Virtual Keyboard trên KDE Wayland để bảng gợi ý hiển thị đúng vị trí con trỏ, không bị kẹt ở góc màn hình hay lỗi gạch chân.

• Tự động dọn dẹp các biến môi trường cũ xung đột và thiết lập chuẩn environment.d.

👉 Tùy chọn thói quen gõ linh hoạt & Quản lý thông minh:

• Cho phép chọn Giữ nguyên trạng thái VN/EN xuyên suốt các cửa sổ hoặc Tự động trả về EN mỗi khi chuyển ô nhập liệu.
```bash
• Phím tắt chuyển đổi nhanh Alt + Shift quen thuộc.
```
• Tích hợp sẵn tính năng Gỡ cài đặt sạch sẽ chỉ bằng 1 cú click để tránh xung đột khi muốn đổi bộ gõ khác.

• Hỗ trợ chạy dòng lệnh tự động (--mode và --engine) cho anh em thích vọc vạch hoặc đóng gói hệ thống.

---

🛠️ Hướng dẫn sử dụng cực đơn giản:

---

1. Tải file install_bogotv.sh về máy.
 
2. Mở Terminal tại thư mục chứa file và cấp quyền chạy:
   
  ```bash
  chmod +x install_bogotv.sh
  ./install_bogotv.sh
   ```
3. Chạy lệnh ./install_bogotv.sh (hoặc click đúp để chạy) và chọn tùy chọn trên giao diện cửa sổ hiện ra.
   
4. Đăng xuất (Log out) và đăng nhập lại là có thể gõ tiếng Việt ngay!
   
📂 File log chi tiết được lưu tự động tại ~/Documents/bogotv_install.log giúp dễ dàng kiểm tra nếu có sự cố phát sinh.

✨ Chạy lại script lần nữa là uninstall

---

Download 

https://github.com/dinoking-iot/Install-bogoTV/releases/tag/bogotvV40up17122026
