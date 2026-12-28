== Sơ đồ lớp (Class Diagram)

Các sơ đồ dưới đây trình bày một số lớp và mối quan hệ chính của các dịch vụ
`note`, `document`, `ai` và `billing`.

=== Sơ đồ lớp cho note service

Sơ đồ lớp cho `note` service được chia thành hai phần: tầng application và tầng
domain. Tầng application tập trung vào các lớp mô hình dữ liệu và interface của
service, trong khi tầng domain tập trung vào các lớp đại diện cho các aggregate
và logic nghiệp vụ.

==== Sơ đồ lớp tầng application

#figure(
  image("../assets/sync-diagrams/class-diagram-note-application.svg"),
  caption: [Sơ đồ lớp tầng application cho `note` service],
)

Tầng application bao gồm các lớp mô hình dữ liệu _(model)_ cho việc read _(theo
CQRS)_ và các interface của service. Các lớp mô hình dữ liệu đại diện cho các
thực thể trong hệ thống như `Note`, `Folder`, `Workspace`, v.v. Các interface
của service định nghĩa các phương thức mà tầng infrastructure sẽ triển khai.

==== Sơ đồ lớp tầng domain

#figure(
  image("../assets/sync-diagrams/class-diagram-note-domain.svg"),
  caption: [Sơ đồ lớp tầng domain cho `note` service],
)

Tầng domain, áp dụng Domain Driven Design Pattern, bao gồm các lớp đại diện cho
các aggregate như `Note`, `Folder`, `Workspace`, v.v. Các lớp này chứa các thuộc
tính và phương thức liên quan đến logic nghiệp vụ của chúng. Ngoài ra, tầng
domain cũng bao gồm các interface của repository để truy cập dữ liệu. Tuy nhiên,
tầng domain không được trực tiếp gọi service được định nghĩa hay repository
interface được khai báo.

=== Sơ đồ lớp cho document service

#figure(
  image("../assets/sync-diagrams/class-diagram-document.svg"),
  caption: [Sơ đồ lớp cho `document` service],
)

Sơ đồ tinh gọn cho `document` service, bao gồm các thực thể, services, và đối
tượng liên quan. Ở thiết kế này không bao gồm repository vì đã được TypeORM
abstract đi, tức, service sẽ trực tiếp gọi các phương thức của TypeORM để truy
cập dữ liệu.

=== Sơ đồ lớp cho ai service

Sơ đồ trình bày quá trình điều phối, quản lý phiên và các thực thể lưu trữ. Các
phương thức và thuộc tính được chọn lọc từ mã nguồn, không liệt kê đầy đủ. Màu
sắc phân biệt các loại thành phần như controller, service, thực thể, enum và
kiểu dữ liệu của yêu cầu, phản hồi.

#figure(
  image("../assets/sync-diagrams/class-diagram-ai.svg"),
  caption: [Sơ đồ lớp của `ai` service],
)

`AiController` chuyển yêu cầu tới `AiService`; service này phối hợp kiểm tra
quyền, hạn mức, tìm kiếm và quản lý lượt chạy.

`SessionsService` và `SessionRunsService` sử dụng `DataSource` và
`EntityManager` của TypeORM để thao tác dữ liệu, không có lớp repository riêng.

Mỗi tin nhắn thuộc một lượt chạy trong cùng phiên; quan hệ trong hình thể hiện
khóa ngoại, không hàm ý thuộc tính quan hệ được khai báo trên các lớp thực thể.

=== Sơ đồ lớp cho billing service

Tầng domain mô hình hóa tài khoản thanh toán, đăng ký, giá và chính sách. Đăng
ký tham chiếu giá và quản lý các khoản hoàn tiền liên quan.

#figure(
  image("../assets/sync-diagrams/class-diagram-billing-domain.svg"),
  caption: [Sơ đồ lớp domain của `billing` service],
)
