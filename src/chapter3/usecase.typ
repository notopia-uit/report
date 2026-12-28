#import "../lib/usecase.typ": usecase, usecase-figure

== Mô tả các Use Case

Phần này mô tả các trường hợp sử dụng tiêu biểu liên quan đến ghi chú, tài liệu,
trợ lý AI và thanh toán trong không gian làm việc.

=== Mô tả use case Create Note

Use case tạo ghi chú khởi đầu luồng cập nhật dữ liệu tìm kiếm.

#figure(
  image("../assets/diagrams/create-note-seq.svg"),
  caption: [Tạo ghi chú và lưu sự kiện vào outbox],
)

#figure(
  image("../assets/diagrams/create-note-event-seq.svg"),
  caption: [Xử lý bất đồng bộ sau khi tạo ghi chú],
)

#usecase-figure(
  usecase(
    id: [UC01],
    name: [Create Note],
    actors: [Người dùng; dịch vụ `note` và `search-worker`],
    trigger: [Người dùng yêu cầu tạo ghi chú trong một thư mục.],
    pre-conditions: [Người dùng đã đăng nhập; thư mục thuộc không gian làm việc
      có thể truy cập.],
    post-conditions: [Ghi chú được lưu; thông tin của ghi chú có thể được đưa
      vào chỉ mục tìm kiếm qua xử lý sự kiện bất đồng bộ.],
    basic-flow: [
      + Người dùng chọn thư mục, nhập thông tin ghi chú và gửi yêu cầu tạo.
      + Dịch vụ `note` kiểm tra thư mục tồn tại và xác định không gian làm việc
        của thư mục.
      + Dịch vụ kiểm tra quyền ghi của người dùng trong không gian làm việc.
      + Dịch vụ tạo và lưu ghi chú với tên, biểu tượng, thư mục và người tạo;
        kết quả được trả về cho giao diện.
      + Sự kiện tạo ghi chú được chuyển đến `search-worker`; dịch vụ này xử lý
        thông tin ghi chú để cập nhật chỉ mục.
    ],
    alternate-flow: [
      - Ghi chú có thể đã được tạo nhưng chưa xuất hiện trong tìm kiếm khi sự
        kiện chưa được xử lý.
    ],
    exception-flow: [
      - Thư mục không tồn tại hoặc người dùng không có quyền ghi: yêu cầu bị từ
        chối, không tạo ghi chú.
      - Lỗi kiểm tra quyền hoặc lưu dữ liệu được trả về; không kết luận ghi chú
        đã được tạo.
      - Lỗi xử lý sự kiện tìm kiếm không đồng nghĩa thao tác tạo ghi chú ban đầu
        thất bại.
    ],
  ),
  caption: [Mô tả use case Create Note],
)

=== Mô tả use case Get Note

Use case lấy thông tin ghi chú và mở nội dung trong trình soạn thảo cộng tác.

#figure(
  image("../assets/diagrams/get-note-seq.svg"),
  caption: [Sequence diagram mô tả use case Get Note],
)

#usecase-figure(
  usecase(
    id: [UC02],
    name: [Get Note],
    actors: [Người dùng; dịch vụ `note` và `document`],
    trigger: [Người dùng chọn mở một ghi chú.],
    pre-conditions: [Người dùng đã đăng nhập; ghi chú tồn tại trong không gian
      làm việc.],
    post-conditions: [Thông tin ghi chú được trả về và nội dung được đồng bộ tới
      trình soạn thảo nếu kết nối thành công.],
    basic-flow: [
      + Người dùng chọn ghi chú; giao diện gửi mã ghi chú để lấy thông tin.
      + Dịch vụ `note` xác định không gian làm việc và kiểm tra quyền đọc của
        người dùng.
      + Dịch vụ trả thông tin ghi chú phù hợp với yêu cầu; giao diện mở trình
        soạn thảo.
      + Giao diện kết nối Hocuspocus đến `document`; dịch vụ xác thực người dùng
        và kiểm tra quyền truy cập tài liệu.
      + Nội dung được đồng bộ đến trình soạn thảo. Người có quyền ghi có thể
        chỉnh sửa và đồng bộ thay đổi với người cộng tác.
    ],
    alternate-flow: [
      - Người có quyền đọc nhưng không có quyền ghi được kết nối ở chế độ chỉ
        đọc.
      - Yêu cầu có thể loại trừ ghi chú trong thùng rác; khi đó ghi chú bị loại
        trừ không được trả về.
    ],
    exception-flow: [
      - Ghi chú không tồn tại hoặc người dùng không có quyền đọc: hệ thống không
        trả thông tin để mở ghi chú.
      - Nếu xác thực, kiểm tra quyền hoặc kết nối tài liệu thất bại, nội dung
        không được đồng bộ; việc đã lấy thông tin ghi chú không bảo đảm mở tài
        liệu thành công.
    ],
  ),
  caption: [Mô tả use case Get Note],
)

=== Mô tả use case Commit Document

Commit tạo phiên bản lưu trữ _(revision)_ từ nội dung đã lưu, tách biệt với việc
đồng bộ chỉnh sửa trong trình soạn thảo.

#figure(
  image("../assets/diagrams/commit-document-seq.svg"),
  caption: [Sequence diagram mô tả use case Commit Document],
)

#usecase-figure(
  usecase(
    id: [UC03],
    name: [Commit Document],
    actors: [Người dùng; dịch vụ `document`],
    trigger: [Người dùng chọn commit, tài liệu được lưu và đủ điều kiện tự động,
      hoặc tác vụ sweeper chạy.],
    pre-conditions: [Tài liệu tồn tại; người dùng cần quyền ghi khi commit thủ
      công.],
    post-conditions: [Nếu nội dung đủ điều kiện và khác revision gần nhất,
      revision mới được lưu; sự kiện được phát để các dịch vụ khác xử lý.],
    basic-flow: [
      + Người dùng chọn commit thủ công; `document` xác thực và kiểm tra quyền
        ghi trên ghi chú.
      + Dịch vụ đẩy nội dung đang chờ lưu từ phiên cộng tác xuống cơ sở dữ liệu.
      + Trong giao dịch, dịch vụ khóa tài liệu, kiểm tra trạng thái đã sửa và so
        sánh mã băm nội dung với revision gần nhất.
      + Nếu nội dung đủ điều kiện và khác revision gần nhất, dịch vụ lưu
        revision, cập nhật trạng thái tài liệu và phát `DocumentCommittedEvent`.
      + Dịch vụ trả kết quả commit; khi xử lý sự kiện, `note` cập nhật kích
        thước, thẻ và liên kết đi, còn `search-worker` chuyển nội dung thành
        `plainTextContent` để cập nhật chỉ mục.
    ],
    alternate-flow: [
      - Nếu tài liệu không được đánh dấu đã sửa, không tạo revision. Nếu mã băm
        trùng revision gần nhất, không tạo revision và xóa dấu đã sửa của dữ
        liệu đã kiểm tra.
      - Sau khi lưu nội dung, auto-commit kiểm tra quyền lợi của gói và khoảng
        thời gian tối thiểu kể từ lần commit trước; nếu đủ điều kiện thì thực
        hiện cùng logic tạo revision.
      - Sweeper định kỳ chọn tài liệu đã sửa nhưng không hoạt động đủ lâu, kiểm
        tra quyền lợi auto-commit rồi thực hiện commit; nhánh này không áp dụng
        khoảng tối thiểu của auto-commit sau lưu.
      - Gói Free vẫn cho phép commit thủ công khi có quyền. Sau khi nâng lên gói
        có auto-commit, lần lưu đủ điều kiện hoặc sweeper có thể tạo revision;
        nâng gói không tự tạo revision ngay.
    ],
    exception-flow: [
      - Không xác thực, không có quyền ghi hoặc không tìm thấy tài liệu: yêu cầu
        thủ công không tạo revision.
      - Khi billing không khả dụng, auto-commit và sweeper bỏ qua lượt xử lý;
        việc soạn thảo không vì vậy bị chặn.
      - Lỗi lưu hoặc phát sự kiện khiến thao tác commit báo lỗi; không suy ra
        các dịch vụ nhận sự kiện đã được cập nhật.
    ],
  ),
  caption: [Mô tả use case Commit Document],
)

Sự kiện của `document` được phát trong quá trình xử lý giao dịch, nhưng không sử
dụng transactional outbox; không xem việc lưu revision và phát sự kiện là một
thao tác nguyên tử trên hai hệ thống.

=== Mô tả use case sử dụng trợ lý AI

Trợ lý hỗ trợ tra cứu và đề xuất thao tác trong không gian làm việc; người dùng
kiểm soát các thao tác và nội dung chỉnh sửa.

#figure(
  image("../assets/diagrams/assistant-usecase-seq.svg"),
  caption: [Sơ đồ trình tự sử dụng trợ lý AI],
)

#usecase-figure(
  usecase(
    id: [UC04],
    name: [Sử dụng trợ lý AI],
    actors: [Người dùng; dịch vụ AI; mô hình ngôn ngữ],
    trigger: [Người dùng gửi yêu cầu trong trang trợ lý.],
    pre-conditions: [Người dùng đã đăng nhập, có quyền truy cập không gian làm
      việc và còn quyền lợi sử dụng AI.],
    post-conditions: [Phản hồi hoặc kết quả thao tác được hiển thị; thay đổi tài
      liệu chỉ được giữ khi người dùng chấp nhận.],
    basic-flow: [
      + Người dùng gửi yêu cầu trong trang trợ lý cùng ngữ cảnh không gian làm
        việc.
      + Dịch vụ AI kiểm tra ngữ cảnh, quyền truy cập và quyền lợi sử dụng; yêu
        cầu hợp lệ được chuyển đến mô hình và phản hồi được truyền về giao diện.
      + Nếu mô hình yêu cầu công cụ phía máy chủ, giao diện hiển thị nhóm yêu
        cầu chờ duyệt; người dùng duyệt hoặc từ chối cả nhóm.
      + Dịch vụ kiểm tra quyết định khớp tác vụ đang chờ và kiểm tra lại quyền
        khi thực thi công cụ được duyệt; kết quả được đưa vào lượt xử lý của trợ
        lý.
      + Nếu tác vụ cần chỉnh sửa, giao diện mở ghi chú trong trình soạn thảo
        cộng tác được cấp quyền và chuyển trạng thái cần thiết để trợ lý tiếp
        tục đề xuất thao tác.
      + Người dùng xem đề xuất trong trình soạn thảo, chọn Accept để giữ hoặc
        Discard để bỏ thay đổi; có thể commit riêng theo UC03.
    ],
    alternate-flow: [
      - Trợ lý có thể trả lời mà không gọi công cụ hoặc không đề xuất chỉnh sửa.
        Nội dung tìm kiếm dựa trên dữ liệu đã commit, có thể chưa cập nhật hoặc
        bị giới hạn độ dài.
      - Với đề xuất di chuyển ghi chú, giao diện hiển thị vị trí dự kiến trên
        cây; người dùng chọn Confirm hoặc Decline trước khi thực hiện.
      - Duyệt công cụ máy chủ, xác nhận di chuyển, Accept hoặc Discard nội dung
        và commit là bốn cơ chế riêng; không phải yêu cầu nào cũng đi qua tất
        cả.
    ],
    exception-flow: [
      - Ngữ cảnh không hợp lệ, thiếu quyền hoặc không đủ quyền lợi AI: yêu cầu
        tương ứng bị từ chối.
      - Quyết định duyệt không khớp tác vụ đang chờ bị từ chối; công cụ bị từ
        chối không được thực thi theo quyết định đó.
      - Lỗi mô hình, công cụ hoặc kết nối trình soạn thảo được báo về giao diện;
        không suy ra thao tác đã thành công.
    ],
  ),
  caption: [Mô tả use case sử dụng trợ lý AI],
)

=== Mô tả use case quản lý gói đăng ký

Use case mô tả việc xem quyền lợi và đăng ký gói cho không gian làm việc. Stripe
hiện được sử dụng trong môi trường sandbox, không phải thanh toán thực tế.

#figure(
  image("../assets/diagrams/subscription-usecase-seq.svg"),
  caption: [Sơ đồ trình tự quản lý gói đăng ký],
)

#usecase-figure(
  usecase(
    id: [UC05],
    name: [Quản lý gói đăng ký],
    actors: [Người dùng có quyền quản lý thanh toán; Stripe],
    trigger: [Người dùng mở trang thanh toán hoặc yêu cầu đăng ký, quản lý
      gói.],
    pre-conditions: [Người dùng đã đăng nhập và có quyền đọc thông tin thanh
      toán; tạo checkout hoặc mở cổng quản lý cần quyền quản lý thanh toán.],
    post-conditions: [Trạng thái đăng ký và quyền lợi được hiển thị theo dữ liệu
      `billing`; đăng ký mới chỉ được ghi nhận sau xử lý tương ứng.],
    basic-flow: [
      + Người dùng mở trang thanh toán để xem gói, trạng thái đăng ký và quyền
        lợi hiện tại; chọn gói và kỳ thanh toán.
      + `billing` kiểm tra quyền quản lý, giá còn hoạt động và đăng ký hiện có;
        nếu cần, dịch vụ tạo khách hàng Stripe và tài khoản thanh toán.
      + Dịch vụ tạo phiên Stripe Checkout và trả địa chỉ để giao diện chuyển
        người dùng đến trang thanh toán sandbox.
      + Người dùng hoàn tất thanh toán trên Stripe và được chuyển về giao diện.
      + Stripe gửi webhook; `billing` xác thực chữ ký, lấy trạng thái hiện tại
        từ Stripe và xử lý sự kiện.
      + Với sự kiện được xử lý, dịch vụ ghi nhận mã sự kiện, cập nhật trạng thái
        đăng ký và lưu sự kiện outbox trong giao dịch; giao diện có thể xem lại
        quyền lợi theo dữ liệu `billing`.
    ],
    alternate-flow: [
      - Người có quyền quản lý có thể mở Stripe Customer Portal để quản lý gói
        hiện có; thay đổi được đồng bộ qua webhook, không phải chỉ nhờ chuyển
        hướng về ứng dụng.
      - Checkout thông thường bị từ chối nếu đã có đăng ký; mã cho phép trường
        hợp mua trọn đời thay thế đăng ký định kỳ.
      - Webhook trùng mã sự kiện đã xử lý không áp dụng lại thay đổi; loại sự
        kiện không được xử lý có thể được bỏ qua.
    ],
    exception-flow: [
      - Thiếu quyền quản lý, giá không hoạt động hoặc đăng ký hiện có không phù
        hợp: không tạo phiên checkout.
      - Người dùng hủy checkout hoặc quay về ứng dụng chưa chứng minh thanh toán
        thành công.
      - Chữ ký webhook không hợp lệ hoặc việc xử lý chưa hoàn tất: không kết
        luận quyền lợi mới đã có hiệu lực.
    ],
  ),
  caption: [Mô tả use case quản lý gói đăng ký],
)
