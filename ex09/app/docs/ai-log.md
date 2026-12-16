# Nhật ký giao việc — Bài 09: Giới hạn thời lượng theo phòng

## 1. Lời giao đã dùng

| Lần | Lời giao (chép nguyên văn) | Agent trả về gì | Bạn kiểm thế nào |
|---|---|---|---|
| 1 | _(Sinh viên tự chép nguyên văn lời giao đã dùng khi cập nhật spec/plan — không có trong repo nên không điền thay.)_ | Spec có hạn mức theo phòng (Mai 240 phút, Sen/Trúc 120 phút), áp dụng cả đặt mới và đổi giờ, không đụng lịch cũ; plan 3 task, ghi lỗi bản cũ: `reschedule` không gọi `checkDuration`. Mã nguồn **không** được sửa. | Đối chiếu từng câu trong tin nhắn với mục Phạm vi của spec. |
| 2 | Dán nhận xét của giảng viên: "…mã nguồn hoàn toàn không được sửa theo spec/plan: checkDuration vẫn cố định 2 giờ cho mọi phòng và endpoint đổi giờ không có kiểm tra thời lượng… ai-log.md không được điền và thư mục evidence/ không tồn tại…" | Sửa `server/duration.js` (`checkDuration(startTime, endTime, roomName)`, bảng `ROOM_MAX_MINUTES`, lời báo nêu tên phòng và số giờ) và `server/index.js` (POST tra tên phòng theo `roomId`; reschedule JOIN `rooms` lấy tên phòng và kiểm **trước** khi hủy dòng cũ). Tạo `evidence/` và nhật ký này. | `git diff` chỉ đổi 2 file server; chạy `evidence/acceptance-check.sh` trên DB mới; `npm run build`. |

## 2. Quyết định đã chốt

| Tình huống | Bạn chọn | Lý do |
|---|---|---|
| Lịch dài đã có (đặt trước khi có luật) bị đổi giờ | Giờ mới phải theo giới hạn của phòng; vượt thì từ chối, lịch cũ giữ nguyên | Chị Linh chỉ nói "đừng đụng vào" lịch đã đặt, tức là không tự sửa/hủy. Đổi giờ là người dùng tạo giờ mới nên phải theo luật mới; nếu không, đổi giờ thành kẽ hở để vượt hạn mức. |
| Xác định phòng theo tên hay theo id | Theo tên phòng (`Phòng Mai`), tra từ bảng `rooms` | Khớp cách chị Linh nói và cách plan viết; phòng không có trong bảng hạn mức thì dùng mặc định 2 giờ. |
| `roomId` gửi lên không tồn tại | Trả 400 "Thông tin chưa hợp lệ" | Trước đây sẽ lưu lịch mồ côi; giờ cần tên phòng để kiểm nên chặn luôn. |
| Kiểm thời lượng ở giao diện | Không thêm, dựa vào lời báo của server | Form và màn Đổi giờ đã hiện `result.error` từ server; tránh lặp luật ở hai nơi. |

## 3. Một chỗ agent làm lệch, làm thiếu hoặc tự đoán

- Lệch gì: Ở lượt 1 agent chỉ sửa tài liệu và ghi trong plan là sẽ sửa `reschedule`, nhưng mã nguồn vẫn là bản cũ: `checkDuration` cố định 120 phút cho mọi phòng, `PATCH /reschedule` không kiểm thời lượng. Nghĩa là sản phẩm chưa có hạn mức mới dù tài liệu đã đúng.
- Phát hiện bằng cách nào: Giảng viên nhận xét; đọc lại `server/duration.js` (`MAX_MINUTES = 120` cố định, hàm không nhận phòng) và `server/index.js` (nhánh `reschedule` không gọi `checkDuration`) thì xác nhận đúng. Theo mã cũ, đặt Phòng Mai 4 giờ sẽ bị từ chối và đổi giờ Phòng Sen thành 2 giờ 1 phút sẽ lọt.
- Đã xử lý và kiểm lại ra sao: Lượt 2 sửa đúng task 1-2 của plan, rồi chạy toàn bộ tiêu chí nghiệm thu trên DB mới. Cả 4 tiêu chí và trường hợp bổ sung đều cho kết quả đúng, build sạch.

## 4. Bằng chứng tự kiểm (`evidence/`)

| Tiêu chí (spec) | Mong đợi | Kết quả |
|---|---|---|
| 1. Phòng Mai 09:00-13:00 / 09:00-13:01 | 201 / 400 | 201 / 400 "Phòng Mai chỉ cho đặt tối đa 4 giờ mỗi lịch" |
| 2. Phòng Sen, Phòng Trúc 09:00-11:00 / 09:00-11:01 | 201 / 400 | 201 / 400 cho cả hai phòng |
| 3. 09:00-09:15 / 09:00-09:14 | 201 / 400 | 201 / 400 "Mỗi lịch cần dài ít nhất 15 phút" |
| 4. Đổi giờ lịch Phòng Sen thành 09:00-11:01 | 400, lịch cũ còn nguyên | 400; lịch #1 vẫn 09:00-10:00 |
| Bổ sung: đổi giờ lịch Phòng Mai 4 giờ / 4 giờ 1 phút | 200 / 400 | 200 / 400 |
| Plan task 3: `npm run build` | Không lỗi | `✓ built` (`evidence/build.txt`) |

Chạy lại: tắt server, xóa `server/data.db`, rồi từ `ex09/app` chạy `bash evidence/acceptance-check.sh`.
