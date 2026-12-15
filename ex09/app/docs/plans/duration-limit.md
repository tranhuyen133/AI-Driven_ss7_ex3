# Plan: Giới hạn thời lượng theo phòng

| Task | File sẽ sửa | Kết quả mong đợi | Cách kiểm |
|---|---|---|---|
| 1 | `server/duration.js` | `checkDuration(startTime, endTime, roomName)` cho phép tối đa 240 phút (4 giờ) với `Phòng Mai` và 120 phút (2 giờ) với các phòng khác; tối thiểu 15 phút | Kiểm thử với Phòng Mai (240, 241 phút) và Phòng Sen (120, 121 phút) |
| 2 | `server/index.js` | `POST /api/bookings` lấy tên phòng và truyền vào `checkDuration`; **sửa lỗi ở bước 1**: `PATCH /api/bookings/:id/reschedule` cũng gọi `checkDuration` với tên phòng tương ứng trước khi cập nhật | Đặt mới Phòng Mai 4 giờ thành công; đổi giờ Phòng Sen 2 giờ 1 phút bị từ chối và lịch cũ còn nguyên |
| 3 | không sửa | Build sạch không lỗi | `npm run build` |
