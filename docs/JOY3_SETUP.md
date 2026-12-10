# Joy 3 — Ubuntu proot / Termux

## Môi trường sau khi khôi phục ngày 02/12/2026

- Thiết bị: Joy 3, ADB serial `AMD00403245`, Android arm64.
- Ubuntu 24.04 LTS, tên container proot-distro: `ubuntu`.
- IP Tailscale hiện tại: `100.65.190.110` (tên Tailscale: `nholl`). Địa chỉ `100.71.182.24` thuộc bản đăng ký Joy 3 cũ.
- SSH Termux: `u0_a165`, cổng `8022`; trên HPC đã cấu hình alias `ssh joy3` và xác thực bằng key riêng.
- Module infra trong Ubuntu: `/opt/majormatch/gateway-infra`.
- Python dispatcher: `scripts/joy3_edge_node.py`.

## Vào môi trường

Từ HPC:

```powershell
ssh joy3
```

Trong Termux:

```bash
proot-distro login ubuntu
```

## Khôi phục dependency

Cài proot-distro từ Termux rồi cài Ubuntu. Nếu Termux vừa được khôi phục từ bản cũ, cần cập nhật thư viện OpenSSL tương thích với Python trước.

```bash
pkg install proot-distro
proot-distro install ubuntu:24.04
```

Sau khi chép module vào `/opt/majormatch/gateway-infra`, chạy trong Ubuntu:

```bash
bash /opt/majormatch/gateway-infra/scripts/setup_joy3_ubuntu.sh
```

SSH key AWS được đặt riêng tại `/root/.ssh/device-control-key.pem`, quyền `600`, cùng cấu hình host `13.250.26.54` và known_hosts đã xác minh. Không đưa private key vào repo.

## Chạy dispatcher

Trong Ubuntu:

```bash
majormatch-edge
```

Hoặc từ Termux với launcher đã tạo trên thiết bị:

```bash
~/majormatch-edge
```

Dispatcher lắng nghe cổng `18080`, chuyển tiếp đến HPC `100.123.107.114:8000`, mở reverse tunnel AWS `8000 → Joy 3:18080` và local tunnel `Joy 3:8001 → AWS:8001`.

Phiên chạy nền dùng log Termux `~/majormatch-edge.log`. Kiểm tra trước khi chạy thêm phiên mới:

```bash
pgrep -af joy3_edge_node.py
tail -f ~/majormatch-edge.log
```

Proot dùng chung kernel Android; node này chạy dispatcher trực tiếp bằng Python. Docker Compose trong module dành cho host Docker riêng. Tailscale chạy bằng ứng dụng Android. Sau khi khởi động lại điện thoại, cần bật Tailscale, mở Termux để SSH khởi động và chạy lại dispatcher; chưa cấu hình tự chạy khi boot.

## Kiểm tra kết nối

Trong Ubuntu:

```bash
ssh -o BatchMode=yes ubuntu@13.250.26.54 hostname
curl --connect-timeout 5 --max-time 10 http://100.123.107.114:8000/api/v1/health
curl --connect-timeout 5 --max-time 10 http://127.0.0.1:18080/api/v1/health
```

Nếu HPC chưa chạy FastAPI ở cổng `8000`, dispatcher chưa thể trả health thành công dù SSH và tunnel đã kết nối.

Kết quả khôi phục ngày 02/12/2026: SSH HPC → Termux qua Tailscale và SSH Ubuntu → AWS đã thành công. Dispatcher đã chạy nền; cổng AWS `127.0.0.1:8000` đã mở qua reverse tunnel. HTTP HEAD tới dispatcher từ Ubuntu và qua tunnel AWS cùng trả `501 Unsupported method ('HEAD')`, xác nhận đường kết nối tới đúng Python server, không phải health của ứng dụng. Health tới HPC còn timeout; tại thời điểm kiểm tra máy HPC chưa có listener cổng `8000`.
