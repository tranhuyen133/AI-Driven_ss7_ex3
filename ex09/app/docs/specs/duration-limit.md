# Spec: Giới hạn thời lượng một lịch

## Vấn đề
Có người giữ phòng cả ngày rồi chỉ dùng một tiếng. Tuy nhiên, Phòng Mai hay dùng cho đào tạo nên cần thời lượng dài hơn các phòng họp thường.

## Phạm vi
- Làm: mỗi lịch dài tối thiểu 15 phút; thời lượng tối đa theo từng phòng:
  - **Phòng Mai**: tối đa 4 giờ (240 phút).
  - **Các phòng còn lại (Phòng Sen, Phòng Trúc)**: tối đa 2 giờ (120 phút).
  - Áp dụng khi **đặt mới** và khi **đổi giờ**.
- Không làm: hạn mức theo người; tự động sửa hoặc hủy các lịch đã đặt trước đây.
- Trường hợp bổ sung (ngoài tin nhắn): nếu một lịch đã đặt trước đó (kể cả lịch dài) được người dùng thao tác **đổi giờ**, giờ mới vẫn phải tuân thủ giới hạn tối thiểu/tối đa của phòng đó; nếu không đạt thì từ chối và giữ nguyên lịch cũ.

## Hành vi
Lịch quá ngắn hoặc quá dài so với giới hạn của phòng thì không lưu, hiện lời báo nói rõ giới hạn (ví dụ: tối thiểu 15 phút, tối đa 4 giờ cho Phòng Mai hoặc 2 giờ cho các phòng khác).

## Tiêu chí nghiệm thu
1. Phòng Mai: đặt mới 09:00-13:00 (4 giờ) thì thành công; đặt 09:00-13:01 (4 giờ 1 phút) thì bị từ chối.
2. Phòng Sen / Phòng Trúc: đặt mới 09:00-11:00 (2 giờ) thì thành công; đặt 09:00-11:01 (2 giờ 1 phút) thì bị từ chối.
3. Đặt 09:00-09:15 thì thành công; đặt 09:00-09:14 thì bị từ chối.
4. Đổi giờ một lịch ở Phòng Sen thành 2 giờ 1 phút (ví dụ 09:00-11:01) thì bị từ chối, lịch cũ giữ nguyên.
