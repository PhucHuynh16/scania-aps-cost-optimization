# Hướng dẫn chạy Scania APS

Dùng Python 3.11.9 tại thư mục gốc của repository hoặc thư mục vừa giải nén. [Repository nộp bài](https://github.com/PhucHuynh16/scania-aps-cost-optimization)

## Web Demo

Trên Windows, nhấp đúp `run_demo.bat` tại thư mục gốc để cài dependency vào `.venv` và mở Web Demo bằng Python 3.11.9. Chọn **Dự đoán CSV**, sau đó **Chạy CSV mẫu Validation** hoặc tải CSV lên. Dừng bằng Ctrl+C. Nếu cổng 8501 đang bận, chạy `.\run_demo.bat --port 8502` trong PowerShell. [Hướng dẫn chạy thủ công và định dạng CSV](WEB_DEMO.md)

Bộ demo có 10 CSV. Tải `data/examples/demo_cases/demo_capacity.csv` để minh họa Top‑K, `demo_unlabeled.csv` để xem kết quả khi thiếu nhãn hoặc `demo_invalid.csv` để kiểm tra thông báo sai schema. [Danh sách tình huống và kết quả cần đối chiếu](WEB_DEMO.md#bộ-csv-trình-diễn)

## Demo trên terminal

Demo đọc cấu hình và kết quả CSV/JSON đã lưu bằng thư viện chuẩn Python. Các lệnh dưới đây dùng được trên bản ZIP, kể cả khi thư mục không có lịch sử Git.

```powershell
python scripts/demo.py
python scripts/demo.py --verify
python scripts/demo.py --summary
python scripts/demo.py --notes
```

Lệnh mặc định trình bày mô hình hóa, baseline, hội tụ, đánh đổi chi phí–công suất và kết quả Official Test đã lưu. `--verify` kiểm tra công thức và 32 mã băm SHA-256. `--summary` in bảng số liệu, còn `--notes` in dàn ý bảo vệ 5–7 phút. Cả hai chế độ đọc kết quả RF bổ sung đã kiểm tra SHA-256. Lệnh thoát với mã khác 0 nếu phát hiện lỗi kiểm chứng.

### Số liệu cần trình bày khi bảo vệ

- Trên cùng Validation, RF mặc định tại ngưỡng 0,5 đạt 28.190. Quét ngưỡng trên cùng mô hình chọn 0,1 và đạt 5.420, thấp nhất trong các chính sách so sánh.
- Trial 16 đạt 6.330, tốt nhất trong 20 trial Optuna. Đây là cấu hình và ngưỡng đã khóa trước G10. G10 ghi 13.840 trên Official Test. Kết quả 5.420 chỉ áp dụng cho Validation.
- Mục **Phân tích ngưỡng** cho thấy τ=0,04 vượt 114 lượt còn τ=0,05 dư 5 lượt trên Validation. Trong mẫu CSV 12 dòng, ngưỡng mặc định chọn 5 lượt. Với K=1, Top-K giữ dòng 10 và chi phí trên mẫu tăng từ 10 lên 1.500. Mẫu này dùng để minh họa thao tác.

## Môi trường kiểm thử

Windows x64 và Python 3.11.9 là môi trường của thực nghiệm. Dùng lockfile Phase 2 cho kiểm thử và các bộ xác minh bên dưới. Để tái tạo riêng tiền xử lý G3, tạo môi trường khác và cài `configs/scania/g3_requirements.lock.txt`. `requirements.txt` là danh sách thư viện cho phát triển và xuất tài liệu.

```powershell
py -3.11 --version
py -3.11 -m venv .venv
.\.venv\Scripts\python.exe -m pip install -r configs/scania/phase2_requirements.lock.txt
.\.venv\Scripts\python.exe -m pip check
```

Các lệnh sau kiểm hợp đồng toán học, API và artifact đã lưu. Chúng dùng được trên bản ZIP và không huấn luyện lại mô hình.

```powershell
.\.venv\Scripts\python.exe -m pytest -q tests/scania/test_cost_model.py tests/scania/test_constraints.py tests/scania/test_evaluation.py
.\.venv\Scripts\python.exe scripts/run_scania_g10.py verify
```

## Dữ liệu và phạm vi tái lập

Kho đã kèm 12 tệp dữ liệu UCI #421 và dữ liệu tiền xử lý G3. CSV Official Test nằm trong ZIP gốc của UCI. Chi tiết nguồn, mã băm và lệnh tùy chọn để tái tạo Train/Validation có trong tài liệu dữ liệu. Lệnh tái tạo G3 cần chạy trong bản clone có Git. [Dữ liệu Scania APS](data/README.md)

Các lệnh thực nghiệm thật có cơ chế kiểm tra hồ sơ phê duyệt gắn với commit và đường dẫn dữ liệu. Bản ZIP dùng để kiểm và trình diễn số đã lưu. Tái chạy thí nghiệm cần checkout có lịch sử Git, đúng commit và lockfile của giai đoạn, manifest dữ liệu và quyền thực nghiệm tương ứng. Checkpoint bổ sung cho Live Prediction đã đi kèm. Máy chủ kiểm tra SHA-256 của checkpoint và preprocessor trước khi dự đoán.

[Báo cáo PDF](report/Bao_Cao_Scania_APS_FINAL.pdf) · [Báo cáo Word](report/Bao_Cao_Scania_APS_FINAL.docx) · [Release v1.2](https://github.com/PhucHuynh16/scania-aps-cost-optimization/releases/tag/v1.2) · [Lịch sử phát triển](docs/DEVELOPMENT_HISTORY.md)
