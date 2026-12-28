#import "../lib/ui.typ": ui-figure

= Xây dựng ứng dụng <implementation>

#par(first-line-indent: 0pt)[
  Chương trình bày các giao diện chính của ứng dụng, từ truy cập không gian làm
  việc đến soạn thảo, trực quan hóa ghi chú và sử dụng trợ lý.
]

== Trang giới thiệu

#par(first-line-indent: 0pt)[
  Trang giới thiệu trình bày mục đích của Notopia và các đặc điểm chính như cộng
  tác, đồng bộ và đồ thị tri thức. Thanh điều hướng dẫn đến thông tin tính năng,
  gói dịch vụ và tài nguyên; nút bắt đầu đưa người dùng vào ứng dụng.
]

#ui-figure("../assets/ui/landing.png", [Giao diện trang giới thiệu])

== Đăng nhập và chọn không gian làm việc

#par(first-line-indent: 0pt)[
  Màn hình đăng nhập cung cấp nút xác thực qua Authentik và liên kết đến điều
  khoản sử dụng, chính sách riêng tư.
]

#ui-figure("../assets/ui/sign-in.png", [Giao diện đăng nhập])

Sau khi đăng nhập, người dùng chọn không gian làm việc từ danh sách. Mỗi mục thể
hiện tên, đường dẫn và vai trò; nút tạo không gian và menu thao tác nằm trên
cùng màn hình.

#ui-figure("../assets/ui/workspaces.png", [Giao diện chọn không gian làm việc])

== Tổng quan không gian làm việc

#par(first-line-indent: 0pt)[
  Màn hình tổng quan hiển thị thông tin không gian làm việc và các lối tắt để
  tạo ghi chú, mời thành viên, khám phá tính năng và mở cài đặt. Thanh bên gồm
  tìm kiếm, cây thư mục và ghi chú, cùng các lối vào đồ thị và trợ lý.
]

Cây cho phép mở thư mục để duyệt nội dung và thực hiện các thao tác quản lý như
đổi tên hoặc di chuyển theo quyền của người dùng.

#ui-figure(
  "../assets/ui/workspace-home.png",
  [Giao diện tổng quan không gian làm việc],
)

== Soạn thảo ghi chú

#par(first-line-indent: 0pt)[
  Màn hình soạn thảo gồm tiêu đề, nội dung và thanh công cụ. Thanh công cụ hiển
  thị trạng thái kết nối, cộng tác viên và số từ trong phần nội dung; số từ được
  tính tại trình duyệt, kể cả thay đổi chưa commit. Người dùng có thể mở lịch sử
  phiên bản, đồ thị và danh sách liên kết của ghi chú.
]

#ui-figure("../assets/ui/note.png", [Giao diện soạn thảo ghi chú])

Hộp thoại liên kết phân biệt các ghi chú được ghi chú hiện tại tham chiếu và các
ghi chú tham chiếu đến nó.

#ui-figure("../assets/ui/note-link-modal.png", [Danh sách liên kết ghi chú])

Hộp thoại lịch sử cho phép chọn một phiên bản để xem nội dung và áp dụng lại
phiên bản đó. Hai hình hộp thoại sử dụng ảnh giao diện trước đây để minh họa.

#ui-figure("../assets/ui/revision-modal.png", [Lịch sử phiên bản ghi chú])

== Đồ thị tri thức

#par(first-line-indent: 0pt)[
  Đồ thị không gian làm việc biểu diễn các ghi chú và liên kết giữa chúng. Bảng
  cài đặt cho phép điều chỉnh lực đẩy, lực hướng tâm, khoảng cách liên kết và
  cách hiển thị.
]

#ui-figure("../assets/ui/workspace-graph.png", [Đồ thị không gian làm việc])

Đồ thị ghi chú tập trung vào một ghi chú và các kết nối xung quanh. Trường độ
sâu trong bảng cài đặt giới hạn phạm vi các nút được hiển thị.

#ui-figure("../assets/ui/note-graph.png", [Đồ thị của một ghi chú])

== Trợ lý không gian làm việc

#par(first-line-indent: 0pt)[
  Giao diện trợ lý gồm danh sách hội thoại, vùng trao đổi và ô nhập yêu cầu. Khi
  trợ lý đề xuất sửa ghi chú, nội dung được mở ở vùng bên cạnh để người dùng xem
  xét và chọn chấp nhận hoặc loại bỏ thay đổi. Commit là thao tác riêng sau khi
  chấp nhận, không đồng nhất với việc duyệt chỉnh sửa.
]

#ui-figure(
  "../assets/ui/assistant-edit-review.png",
  [Xem xét chỉnh sửa do trợ lý đề xuất],
)

Với yêu cầu di chuyển ghi chú, cây hiển thị vị trí hiện tại và vị trí đích dự
kiến cùng các nút xác nhận hoặc từ chối. Hình minh họa trạng thái xem trước khi
thao tác còn đang xử lý, không phải kết quả di chuyển đã hoàn tất.

#ui-figure(
  "../assets/ui/assistant-move-preview.png",
  [Xem trước thao tác di chuyển ghi chú],
)

== Cài đặt không gian làm việc

#par(first-line-indent: 0pt)[
  Trang cài đặt chung có trường đổi tên không gian làm việc, lựa chọn giao diện
  sáng, tối hoặc theo hệ thống, chức năng xuất dữ liệu và trường đường dẫn thư
  mục mẫu. Thư mục mẫu dùng đường dẫn tương đối trong không gian làm việc; các
  ghi chú trực tiếp trong thư mục được chọn có thể dùng làm mẫu. Khi chèn, hệ
  thống sao chép nội dung của phiên bản mới nhất đã commit, không tạo liên kết
  thường trực đến ghi chú nguồn.
]

#ui-figure(
  "../assets/ui/settings-general.png",
  [Cài đặt chung của không gian làm việc],
)

Mục gói dịch vụ và thanh toán hiển thị gói hiện tại, trạng thái, các gói để so
sánh và lựa chọn chu kỳ thanh toán. Nút quản lý thanh toán được hiển thị tùy
theo trạng thái và quyền của người dùng; các mức giá và quyền lợi trong hình chỉ
minh họa cấu hình tại thời điểm chụp.

#ui-figure(
  "../assets/ui/settings-billing.png",
  [Giao diện gói dịch vụ và thanh toán],
)

== Thùng rác

#par(first-line-indent: 0pt)[
  Thùng rác liệt kê ghi chú và thư mục đã xóa, kèm tên, loại và thời điểm xóa.
  Người dùng có thể chọn các mục để khôi phục hoặc xóa, sử dụng menu thao tác
  từng dòng hay làm trống thùng rác theo quyền được cấp.
]

#ui-figure("../assets/ui/settings-trash.png", [Giao diện thùng rác])
