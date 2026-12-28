= Kết luận <conclusion>

Chương này tổng kết kết quả thực hiện, những khó khăn và giới hạn còn lại, đồng
thời đề xuất hướng tiếp tục phát triển hệ thống.

== Kết quả đạt được

Nhóm đã xây dựng ứng dụng web quản lý ghi chú theo không gian làm việc, hỗ trợ
tổ chức thư mục, liên kết ghi chú, tìm kiếm và trực quan hóa quan hệ. Người dùng
có thể cộng tác trong trình soạn thảo, quản lý phiên bản và phân quyền theo vai
trò trong không gian làm việc.

Hệ thống có trợ lý AI, chức năng AI trong trình soạn thảo và quản lý gói dịch
vụ. Trợ lý hỗ trợ xem xét các thao tác và chỉnh sửa trước khi người dùng xác
nhận; commit tài liệu vẫn là thao tác riêng. Tích hợp thanh toán Stripe hiện ở
môi trường thử nghiệm, chưa được trình bày như hệ thống thanh toán thương mại.

Về kỹ thuật, nhóm áp dụng BlockNote, Yjs và Hocuspocus cho tài liệu cộng tác
_(@general-for-blocknote, @blocknote-model-in-system, @general-for-yjs)_; Casbin
cho phân quyền _(@casbin-model-in-system)_; Go và NestJS cho các dịch vụ
_(@general-for-go, @general-for-nestjs)_. Các dịch vụ sử dụng gRPC và sự kiện
bất đồng bộ; Meilisearch hỗ trợ tìm kiếm. Dự án cũng sử dụng Nx để quản lý
monorepo _(@appendix-nx)_ và các công cụ giám sát _(@appendix-observability)_.
Plugin `vtuanjs/sqlc-gen-go` hỗ trợ xây dựng điều kiện truy vấn động
@sqlc_dynamic_filter.

Mã nguồn được công bố tại https://github.com/notopia-uit/notopia và tài liệu kỹ
thuật tại https://notopia-uit.github.io/notopia.

== Nhận xét

Quá trình thực hiện giúp nhóm tìm hiểu kiến trúc dịch vụ, thiết kế API theo hợp
đồng, xử lý sự kiện và đồng bộ nội dung cộng tác. Việc sử dụng các thư viện sẵn
có giúp nhóm tập trung vào các bài toán đặc thù của ứng dụng.

Tuy nhiên, việc vận hành nhiều dịch vụ và các phụ thuộc làm tăng độ phức tạp,
chi phí tài nguyên và yêu cầu quan sát, xử lý lỗi liên dịch vụ. Không phải mọi
giới hạn được khai báo trong gói dịch vụ đều đã được áp dụng. Các luồng AI và
thanh toán cần tiếp tục được kiểm thử đầu cuối; không suy ra tính sẵn sàng
production chỉ từ mã nguồn hoặc ảnh giao diện.

Dữ liệu mẫu từ Obsidian Vault @trshpuppy_obsidian_notes còn có thể bị phân tích
sai thẻ trong một số nội dung mã. Trong quá trình triển khai, nhóm cũng gặp vấn
đề liên quan đến RustFS @rustfs_server_domains_issue.

== Hướng phát triển

Nhóm dự kiến tiếp tục hoàn thiện kiểm thử đầu cuối cho trợ lý AI và thanh toán,
rà soát việc áp dụng các quyền lợi theo gói, cải thiện xử lý lỗi và khả năng
quan sát trong môi trường phân tán. Trước khi triển khai thương mại cần đánh giá
thêm về bảo mật, độ tin cậy và vận hành thanh toán production.

== Lời kết

Dự án là môi trường thực hành để nhóm nghiên cứu và thử nghiệm các công nghệ
phần mềm, không đặt mục tiêu thay thế các sản phẩm ghi chú hiện có. Những kết
quả đạt được là nền tảng cho việc tiếp tục học tập và hoàn thiện hệ thống.
