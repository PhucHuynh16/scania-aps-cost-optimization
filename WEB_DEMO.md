# Web Demo Scania APS

## Môi trường và khởi động

Trên Windows, nhấp đúp `run_demo.bat` trong thư mục có `app.py`. Script dùng Python 3.11.9 trong `.venv`, cài dependency theo lockfile Phase 2 và mở Web Demo trên trình duyệt mặc định. Lần đầu cần có Python 3.11.9 và có thể cần Internet để cài thư viện. Dừng máy chủ bằng Ctrl+C.

Nếu cổng 8501 đang bận, chạy `.\run_demo.bat --port 8502` trong PowerShell. Khi chạy thủ công, kiểm tra dòng đầu trả về `Python 3.11.9` rồi chạy các lệnh còn lại.

```powershell
py -3.11 --version
py -3.11 -m venv .venv
.\.venv\Scripts\python.exe -m pip install -r configs/scania/phase2_requirements.lock.txt
.\.venv\Scripts\python.exe app.py --open-browser
```

Trong VS Code, mở thư mục có `app.py` và chọn `.venv\Scripts\python.exe` trong **Python: Select Interpreter**. Sau khi cài môi trường, ứng dụng hoạt động ngoại tuyến. Sáu mục trình bày lịch sử dùng thư viện chuẩn Python.

Trong mục **Baseline**, màu xanh đánh dấu chính sách có chi phí thấp nhất trong các kết quả Validation. RF mặc định quét ngưỡng đạt 5.420 trên Validation tại τ=0,1. Mục **Optuna TPE** trình bày Trial 16, đạt 6.330 và thấp nhất trong 20 trial. G10 chấm chính sách Trial 16 đã khóa và ghi 13.840 trên Official Test. [Dàn ý Terminal Demo](HUONG_DAN_CHAY.md#demo-tr%C3%AAn-terminal).

## Dự đoán và quyết định bảo trì

1. Mở **Dự đoán CSV** rồi chọn **Chạy CSV mẫu Validation** hoặc tải CSV của mình. Tệp phải dùng UTF-8, dấu phẩy và đúng thứ tự 170 thuộc tính. Cột `class` chứa `pos` hoặc `neg` nếu có nhãn. Ô rỗng và `na` được điền bằng trung vị đã học trên Train. Giới hạn là 4 MiB và 1.000 dòng.
2. Xem điểm APS positive và đề xuất từng dòng. Checkpoint `trial16_refit_20261127_02` dùng ngưỡng mặc định `0.3232440937634324`. Điểm mô hình chưa qua hiệu chỉnh xác suất rủi ro thực tế.
3. Đổi ngưỡng hoặc công suất để tính lại quyết định từ điểm của lô. Ở chế độ phần trăm, `K = floor(N × tỷ lệ)` và mặc định là 10%. Bật ưu tiên để giữ tối đa K trong các đề xuất qua ngưỡng, theo điểm giảm dần và thứ tự CSV khi đồng điểm. Chính sách ưu tiên này dành riêng cho lô hiện tại.
4. Khi có nhãn, bảng hiển thị chi phí `10 × FP + 500 × FN`, Precision, Recall, F1 và ma trận nhầm lẫn của lô. Khi thiếu nhãn, Web Demo chỉ hiển thị điểm và quyết định.
5. Chọn **Xuất CSV kết quả** để lưu mã dòng, điểm, ngưỡng, hai quyết định, công suất, phiên bản mô hình và chính sách. CSV tải lên được xử lý trong bộ nhớ của máy chủ cục bộ.

![Lô Validation minh họa có 12 dòng. Ngưỡng mặc định đề xuất 5 lượt khi công suất chỉ cho phép 1 lượt. Chính sách ưu tiên giữ lại 1 lượt.](figures/web_demo/du-doan-truc-tiep.png)

## Bộ CSV trình diễn

Bộ demo có 10 tệp gồm [mẫu Validation mặc định](data/examples/scania_validation_sample.csv), [8 tình huống tải lên](data/examples/demo_cases/README.md) và [mẫu UCI #414 trùng nguồn](data/examples/external_sources/README.md). Các lô hợp lệ được lấy từ Validation đã khóa. Mẫu UCI #414 cũng trùng dữ liệu nguồn và được lọc theo Validation. Phần kết quả Official Test vẫn đọc từ lượt G10 đã lưu.

- Dùng `demo_capacity.csv` để minh họa công suất. Ở ngưỡng mặc định, lô 200 dòng đề xuất 21 lượt với trần 20. Bật Top‑K để giữ 20 lượt. Chi phí trên lô tăng từ 1.030 lên 1.530. Đặt trần 5% và bật Top‑K để giữ 10 lượt với chi phí 5.000.
- Dùng `demo_missing_values.csv` để xem xử lý ô `na`, `demo_unlabeled.csv` để xem đầu ra khi thiếu nhãn và `demo_invalid.csv` để minh họa từ chối sai schema với HTTP 400. `demo_large_batch.csv` kiểm tra giới hạn 1.000 dòng.

Hai cấu hình dưới đây đính chính bước 3 của hướng dẫn bàn giao và mục 4.3 của báo cáo bàn giao. Cả hai dùng `demo_capacity.csv` với công suất 10% và trần 20 lượt.

- Ở ngưỡng **0,50**, có **19 lượt** đề xuất, Precision **84,21%**, Recall **80%**, **FN = 4** và chi phí **2.030**.
- Ở ngưỡng **0,15**, có **23 lượt** đề xuất với **TP = 18**, **FP = 5**, **FN = 2** và chi phí **1.050**. Bật Top‑K giữ 20 lượt, với **TP = 17**, **FP = 3**, **FN = 3** và chi phí **1.530**.

[Hướng dẫn bàn giao](reports/demo_data_expansion/DEMO_INSTRUCTIONS_VI.md) · [Báo cáo bàn giao](reports/demo_data_expansion/DEMO_DATA_EXPANSION_REPORT.md) · [Kết quả JSON theo từng cấu hình](reports/demo_data_expansion/DEMO_EXECUTION_RESULTS.json)

[Mẫu 12 dòng Validation](data/examples/scania_validation_sample.csv) gồm 4 pos và 8 neg theo thứ tự membership đã khóa. Mẫu minh họa thuộc dữ liệu nghiên cứu đã dùng. [Xuất xứ mẫu](data/examples/sample_provenance.json)

## Kiểm chứng

```powershell
.\.venv\Scripts\python.exe app.py --verify
.\.venv\Scripts\python.exe -m unittest discover -s tests -p test_live_prediction.py -v
.\.venv\Scripts\python.exe -m unittest discover -s tests -p test_web_demo.py -v
```

`--verify` kiểm tra 32 artifact lịch sử, 20 trial và 101 điểm Validation. Mỗi yêu cầu dự đoán xác minh SHA-256 của mô hình nội bộ và preprocessor G3. Các chỉ số Official Test hiển thị riêng từ kết quả G10 đã lưu.
