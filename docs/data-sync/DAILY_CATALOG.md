# Đồng bộ danh mục GenshinHub

Từ 23/12/2026, workflow genshin-data-sync-apply.yml chạy lúc 03:00 UTC (10:00 Việt Nam) trên main. GitHub có thể xếp hàng trễ. Workflow cũng chạy khi sửa chính workflow hoặc refreshCatalog.sh trên main. Có thể chạy thủ công trong Actions. Môi trường staging ở đây kết nối tới dữ liệu đang phục vụ website.

1. npm ci dùng mã đã khóa phiên bản. refreshCatalog.sh chỉ lấy data.min.json từ bản ổn định mới nhất của genshin-db v5. Dừng khi gặp major mới hoặc danh mục thiếu.
2. Kiểm tra endpoint Neon và báo cáo catalog-preview. Trường build do quản trị viên sửa được bảo vệ. Dữ liệu pending chờ nguồn bổ sung.
3. Khi có thay đổi, sao lưu PostgreSQL 18 vào bucket riêng, xác minh, kiểm tra lại endpoint và chạy sync:run với ảnh. Kiểm tra báo cáo genshin-sync-report-staging để phát hiện ảnh lỗi.
4. Gọi API revalidate cho các ngôn ngữ kể cả khi không có thay đổi để thử lại nếu lần trước làm mới cache thất bại.

Workflow genshin-data-sync.yml chỉ kiểm tra thủ công. Không cần quyền mở PR. Để xử lý sự cố, kiểm tra bước thất bại, xem báo cáo và chạy lại sau khi sửa nguyên nhân. Không ghi đè bản sao lưu hoặc chuyển endpoint sang database khác.
