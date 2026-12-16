#!/usr/bin/env bash
# Chạy 4 tiêu chí nghiệm thu trong docs/specs/duration-limit.md trên dữ liệu mới.
# Cách chạy (từ ex09/app): tắt server đang chạy, xóa server/data.db, rồi: bash evidence/acceptance-check.sh
set -u
API=http://localhost:5191/api
node server/index.js > /dev/null 2>&1 &
PID=$!
trap 'kill $PID' EXIT
sleep 1

post() { # roomId date start end
  printf 'POST phòng %s %s %s-%s -> ' "$1" "$2" "$3" "$4"
  curl -s -w ' [HTTP %{http_code}]\n' -X POST $API/bookings -H 'content-type: application/json' \
    -d "{\"roomId\":$1,\"owner\":\"Test\",\"title\":\"Kiểm thử\",\"date\":\"$2\",\"startTime\":\"$3\",\"endTime\":\"$4\"}"
}
patch() { # id start end
  printf 'PATCH reschedule lịch #%s %s-%s -> ' "$1" "$2" "$3"
  curl -s -w ' [HTTP %{http_code}]\n' -X PATCH $API/bookings/$1/reschedule -H 'content-type: application/json' \
    -d "{\"startTime\":\"$2\",\"endTime\":\"$3\"}"
}

echo '== TC1: Phòng Mai (id 3) tối đa 4 giờ'
post 3 2026-12-21 09:00 13:00   # mong đợi 201
post 3 2026-12-22 09:00 13:01   # mong đợi 400
echo '== TC2: Phòng Sen (id 1) / Phòng Trúc (id 2) tối đa 2 giờ'
post 1 2026-12-21 09:00 11:00   # 201
post 1 2026-12-22 09:00 11:01   # 400
post 2 2026-12-21 09:00 11:00   # 201
post 2 2026-12-22 09:00 11:01   # 400
echo '== TC3: tối thiểu 15 phút'
post 2 2026-12-23 09:00 09:15   # 201
post 2 2026-12-24 09:00 09:14   # 400
echo '== TC4: đổi giờ lịch #1 (Phòng Sen, 09:00-10:00 ngày 14/12) thành 2 giờ 1 phút'
patch 1 09:00 11:01             # 400
echo 'Lịch #1 sau khi bị từ chối:'
curl -s "$API/bookings?owner=Nam" | node -e 'let s="";process.stdin.on("data",d=>s+=d).on("end",()=>console.log(JSON.parse(s).filter(b=>b.id===1)))'
echo '== Bổ sung: lịch dài sẵn có ở Phòng Mai đổi giờ vẫn theo giới hạn 4 giờ'
patch 2 13:00 17:00             # 200 (lịch #2 Phòng Mai, 4 giờ)
patch 4 08:00 12:01             # 400 (lịch 4 giờ tạo ở TC1, đổi thành 4 giờ 1 phút)
