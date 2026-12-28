#import "../lib/database.typ": column, db-table

== Thiết kế cơ sở dữ liệu

Các service trong hệ thống sẽ sử dụng cơ sở dữ liệu PostgreSQL để lưu trữ và
quản lý dữ liệu. Dưới đây là thiết kế cơ sở dữ liệu cho các service, bao gồm các
bảng chính và mối quan hệ giữa chúng.

=== Cơ sở dữ liệu cho `note` service

#figure(
  image("../assets/sync-diagrams/database-diagram-note.svg"),
  caption: [Sơ đồ cơ sở dữ liệu cho `note` service],
)

==== Bảng workspaces

#figure(
  db-table(
    column(
      [`id`],
      [`UUID`],
      [Mã workspace],
      key: [`PK`],
    ),
    column([`slug`], [`TEXT`], [URL-friendly slug của workspace], key: [`UQ`]),
    column([`name`], [`TEXT`], [Tên của workspace]),
    column([`created_at`], [`TIMESTAMPTZ`], [Thời gian tạo]),
    column([`updated_at`], [`TIMESTAMPTZ`], [Thời gian cập nhật]),
    column(
      [`deleted_at`],
      [`TIMESTAMPTZ`],
      [`Thời gian xóa (soft delete, Nullable)`],
    ),
  ),
  caption: [Bảng workspaces -- `note` service],
)

==== Bảng folders

#figure(
  db-table(
    column([`id`], [`UUID`], [Mã folder], key: [`PK`]),
    column([`name`], [`TEXT`], [Tên thư mục]),
    column([`icon`], [`TEXT`], [Icon của folder (Nullable)]),
    column(
      [`workspace_id`],
      [`UUID`],
      [ID workspace chứa folder này],
      key: [`FK`],
    ),
    column(
      [`parent_id`],
      [`UUID`],
      [ID folder cha _(nested structure)_ _(Nullable)_],
      key: [`FK`],
    ),
    column([`created_at`], [`TIMESTAMPTZ`], [Thời gian tạo]),
    column([`updated_at`], [`TIMESTAMPTZ`], [Thời gian cập nhật]),
    column([`trashed_by`], [`ENUM`], [Loại xóa _(purpose|parent, Nullable)_]),
    column([`trashed_at`], [`TIMESTAMPTZ`], [Thời gian xóa _(Nullable)_]),
  ),
  caption: [Bảng folders -- `note` service],
)

==== Bảng notes

#figure(
  db-table(
    column([`id`], [`UUID`], [Mã ghi chú], key: [`PK`]),
    column([`name`], [`TEXT`], [Tên của ghi chú]),
    column([`icon`], [`TEXT`], [Icon của ghi chú (Nullable)]),
    column([`folder_id`], [`UUID`], [ID folder chứa ghi chú này], key: [`FK`]),
    column([`tags`], [`TEXT[]`], [Danh sách tag của ghi chú _(Nullable)_]),
    column([`size`], [`INTEGER`], [Kích thước của ghi chú (bytes)]),
    column([`created_at`], [`TIMESTAMPTZ`], [Thời gian tạo]),
    column([`updated_at`], [`TIMESTAMPTZ`], [Thời gian cập nhật]),
    column([`trashed_by`], [`ENUM`], [Loại xóa _(purpose|parent, Nullable)_]),
    column([`trashed_at`], [`TIMESTAMPTZ`], [Thời gian xóa _(Nullable)_]),
  ),
  caption: [Bảng notes -- `note` service],
)

==== Bảng note_links

#figure(
  db-table(
    column([`source_id`], [`UUID`], [ID ghi chú nguồn], key: [`PK`, `FK`]),
    column([`target_id`], [`UUID`], [ID ghi chú đích], key: [`PK`, `FK`]),
  ),
  caption: [Bảng note_links -- `note` service],
)

=== Cơ sở dữ liệu cho `document` service

#figure(
  image("../assets/diagrams/database-document-report.svg"),
  caption: [Sơ đồ cơ sở dữ liệu cho `document` service],
)

Bảng `documents` lưu trạng thái Yjs, cờ chỉnh sửa, thời điểm commit gần nhất và
danh sách người đóng góp đang chờ. Bảng `revisions` lưu nội dung, tác giả, nguồn
kích hoạt _(manual, auto hoặc sweeper)_, người đóng góp và mã băm nội dung. Mỗi
revision có thể tham chiếu đến một document.

==== Bảng documents

#figure(
  db-table(
    column([`id`], [`UUID`], [], key: [`PK`]),
    column([`data`], [`BYTEA`], [Trạng thái Yjs được mã hóa]),
    column([`modified`], [`BOOLEAN`], [Có thay đổi cần xét commit]),
    column(
      [`lastCommittedAt`],
      [`TIMESTAMPTZ`],
      [Thời điểm commit gần nhất; có thể rỗng],
    ),
    column([`updatedAt`], [`TIMESTAMPTZ`], []),
    column(
      [`pendingContributorIds`],
      [`TEXT[]`],
      [Người đóng góp từ lần commit trước],
    ),
  ),
  caption: [Bảng documents -- `document` service],
)

==== Bảng revisions

#figure(
  db-table(
    column([`id`], [`UUID`], [], key: [`PK`]),
    column([`documentId`], [`UUID`], [Có thể rỗng], key: [`FK`]),
    column([`name`], [`TEXT`], [Tên phiên bản; có thể rỗng]),
    column([`content`], [`TEXT`], [Nội dung BlockNote được tuần tự hóa]),
    column([`authorId`], [`TEXT`], [Có thể rỗng]),
    column([`trigger`], [`ENUM`], [`manual`, `auto` hoặc `sweeper`]),
    column([`contributorIds`], [`TEXT[]`], [Người đóng góp vào phiên bản]),
    column([`contentHash`], [`TEXT`], [Mã băm nội dung; có thể rỗng]),
    column([`createdAt`], [`TIMESTAMPTZ`], []),
  ),
  caption: [Bảng revisions -- `document` service],
)

=== Cơ sở dữ liệu cho `authorization` service

Adapter Casbin tạo và quản lý bảng `casbin_rule`; dịch vụ đồng bộ các quy tắc
chính sách với bảng này. Mã định danh là số nguyên lớn tự tăng, không phải UUID.
Các cột `ptype`, `v0` đến `v5` chứa loại và dữ liệu của quy tắc.

#figure(
  image("../assets/diagrams/database-authorization-report.svg", height: 16em),
  caption: [Bảng quy tắc của `authorization` service],
)

==== Bảng casbin_rule

#figure(
  db-table(
    column([`id`], [`BIGINT`], [Tự tăng], key: [`PK`]),
    column(
      [`ptype`],
      [`VARCHAR(100)`],
      [Loại quy tắc, ví dụ `p`, `g` hoặc `g2`],
    ),
    column(
      [`v0`],
      [`VARCHAR(100)`],
      [Các giá trị của quy tắc; ý nghĩa phụ thuộc vào `ptype`],
    ),
    column([`v1`], [`VARCHAR(100)`], []),
    column([`v2`], [`VARCHAR(100)`], []),
    column([`v3`], [`VARCHAR(100)`], []),
    column([`v4`], [`VARCHAR(100)`], []),
    column([`v5`], [`VARCHAR(100)`], []),
  ),
  caption: [Bảng casbin_rule -- `authorization` service],
)

=== Cơ sở dữ liệu cho `ai` service

PostgreSQL của dịch vụ AI lưu phiên, lượt chạy và tin nhắn. Mỗi lượt chạy thuộc
một phiên; tin nhắn tham chiếu phiên và lượt chạy cùng phiên. Workspace, người
sử dụng và ghi chú là các tham chiếu logic, không phải khóa ngoại xuyên dịch vụ.
Sơ đồ chỉ thể hiện các trường chính.

#figure(
  image("../assets/diagrams/database-ai-report.svg"),
  caption: [Các bảng chính của `ai` service],
)

==== Bảng ai_sessions

#figure(
  db-table(
    column([`id`], [`UUID`], [], key: [`PK`]),
    column([`workspaceId`], [`UUID`], []),
    column([`title`], [`VARCHAR(200)`], []),
    column([`createdBy`], [`VARCHAR(200)`], []),
    column([`createdAt`], [`TIMESTAMPTZ`], []),
    column([`updatedAt`], [`TIMESTAMPTZ`], []),
    column([`lastActivityAt`], [`TIMESTAMPTZ`], [Thời điểm hoạt động gần nhất]),
    column([`version`], [`INTEGER`], [Phiên bản dùng để kiểm soát cập nhật]),
  ),
  caption: [Bảng ai_sessions -- `ai` service],
)

==== Bảng ai_runs

#figure(
  db-table(
    column([`id`], [`UUID`], [], key: [`PK`]),
    column([`sessionId`], [`UUID`], [], key: [`FK`]),
    column([`requestedBy`], [`VARCHAR(200)`], []),
    column(
      [`promptMessageId`],
      [`VARCHAR(200)`],
      [Mã tin nhắn yêu cầu trong phiên],
    ),
    column([`status`], [`VARCHAR(20)`], [Trạng thái lượt chạy]),
    column([`targetNoteId`], [`UUID`], [Ghi chú đích tùy chọn]),
    column(
      [`leaseExpiresAt`],
      [`TIMESTAMPTZ`],
      [Thời điểm hết hạn quyền xử lý lượt chạy],
    ),
    column([`revision`], [`INTEGER`], [Phiên bản trạng thái lượt chạy]),
    column([`startedAt`], [`TIMESTAMPTZ`], []),
    column([`finishedAt`], [`TIMESTAMPTZ`], [Có thể rỗng khi chưa kết thúc]),
    column([`errorCode`], [`VARCHAR(100)`], [Có thể rỗng]),
  ),
  caption: [Bảng ai_runs -- `ai` service],
)

==== Bảng ai_messages

#figure(
  db-table(
    column([`id`], [`UUID`], [], key: [`PK`]),
    column([`sessionId`], [`UUID`], [], key: [`FK`]),
    column(
      [`runId`],
      [`UUID`],
      [Cùng `sessionId` tạo khóa ngoại đến lượt chạy trong phiên],
      key: [`FK`],
    ),
    column([`messageId`], [`VARCHAR(200)`], [Mã tin nhắn trong phiên]),
    column([`sequence`], [`BIGINT`], [Thứ tự tin nhắn trong phiên]),
    column([`role`], [`VARCHAR(20)`], [Người dùng hoặc trợ lý]),
    column(
      [`authorId`],
      [`VARCHAR(200)`],
      [Có giá trị với tin nhắn người dùng],
    ),
    column([`parts`], [`JSONB`], [Các phần nội dung của tin nhắn]),
    column([`schemaVersion`], [`INTEGER`], [Phiên bản cấu trúc nội dung]),
    column([`createdAt`], [`TIMESTAMPTZ`], []),
    column([`updatedAt`], [`TIMESTAMPTZ`], []),
  ),
  caption: [Bảng ai_messages -- `ai` service],
)

=== Cơ sở dữ liệu cho `billing` service

Các bảng chính lưu danh mục gói, chính sách thanh toán, giá, tài khoản thanh
toán, đăng ký, hoàn tiền, sự kiện nhà cung cấp đã xử lý và thông điệp outbox.
`workspace_id` tham chiếu logic đến workspace do `note` quản lý; không có khóa
ngoại xuyên dịch vụ.

#figure(
  image("../assets/diagrams/database-billing-report.svg"),
  caption: [Các bảng chính của `billing` service],
)

==== Bảng plans

#figure(
  db-table(
    column([`tier`], [`plan_tier`], [`free`, `plus` hoặc `pro`], key: [`PK`]),
    column([`features`], [`JSONB`], [Các quyền lợi được bật theo gói]),
    column([`limits`], [`JSONB`], [Các hạn mức được cấu hình theo gói]),
    column([`updated_at`], [`TIMESTAMPTZ`], []),
  ),
  caption: [Bảng plans -- `billing` service],
)

==== Bảng billing_policy

#figure(
  db-table(
    column([`id`], [`SMALLINT`], [Chỉ nhận giá trị `1`], key: [`PK`]),
    column(
      [`past_due_grace_days`],
      [`INTEGER`],
      [Số ngày gia hạn khi quá hạn thanh toán],
    ),
    column(
      [`lifetime_refund_window_days`],
      [`INTEGER`],
      [Thời hạn xét hoàn tiền gói trọn đời],
    ),
    column(
      [`portal_configuration_id`],
      [`TEXT`],
      [Cấu hình cổng thanh toán; có thể rỗng],
    ),
    column([`updated_at`], [`TIMESTAMPTZ`], []),
  ),
  caption: [Bảng billing_policy -- `billing` service],
)

==== Bảng prices

#figure(
  db-table(
    column([`id`], [`UUID`], [], key: [`PK`]),
    column([`plan`], [`plan_tier`], [Gói trả phí tương ứng]),
    column(
      [`billing_interval`],
      [`billing_interval`],
      [Theo tháng, năm hoặc trọn đời],
    ),
    column([`amount`], [`BIGINT`], [Giá theo đơn vị nhỏ nhất của tiền tệ]),
    column([`currency`], [`TEXT`], []),
    column([`provider_price_id`], [`TEXT`], [], key: [`UQ`]),
    column([`lookup_key`], [`TEXT`], [Khóa tra cứu giá ở nhà cung cấp]),
    column([`active`], [`BOOLEAN`], [Giá đang được sử dụng]),
    column([`created_at`], [`TIMESTAMPTZ`], []),
    column([`archived_at`], [`TIMESTAMPTZ`], [Có thể rỗng]),
  ),
  caption: [Bảng prices -- `billing` service],
)

==== Bảng billing_accounts

#figure(
  db-table(
    column([`workspace_id`], [`UUID`], [], key: [`PK`]),
    column([`provider_customer_id`], [`TEXT`], [], key: [`UQ`]),
    column([`payer_id`], [`TEXT`], []),
    column([`payer_email`], [`TEXT`], []),
    column([`payer_name`], [`TEXT`], []),
    column(
      [`payer_missing_since`],
      [`TIMESTAMPTZ`],
      [Thời điểm người thanh toán không còn hợp lệ; có thể rỗng],
    ),
    column([`created_at`], [`TIMESTAMPTZ`], []),
    column([`updated_at`], [`TIMESTAMPTZ`], []),
  ),
  caption: [Bảng billing_accounts -- `billing` service],
)

==== Bảng subscriptions

#figure(
  db-table(
    column([`id`], [`UUID`], [], key: [`PK`]),
    column([`workspace_id`], [`UUID`], [], key: [`FK`]),
    column([`plan`], [`plan_tier`], []),
    column([`billing_interval`], [`billing_interval`], []),
    column([`price_id`], [`UUID`], [], key: [`FK`]),
    column([`status`], [`subscription_status`], [Trạng thái đăng ký]),
    column(
      [`provider_subscription_id`],
      [`TEXT`],
      [Có thể rỗng với gói trọn đời],
      key: [`UQ`],
    ),
    column([`provider_payment_id`], [`TEXT`], [Có thể rỗng], key: [`UQ`]),
    column([`current_period_start`], [`TIMESTAMPTZ`], [Có thể rỗng]),
    column([`current_period_end`], [`TIMESTAMPTZ`], [Có thể rỗng]),
    column([`cancel_at_period_end`], [`BOOLEAN`], [Hủy khi kết thúc chu kỳ]),
    column([`canceled_at`], [`TIMESTAMPTZ`], [Có thể rỗng]),
    column([`paid_at`], [`TIMESTAMPTZ`], [Có thể rỗng]),
    column(
      [`provider_synced_at`],
      [`TIMESTAMPTZ`],
      [Lần đồng bộ gần nhất với nhà cung cấp],
    ),
    column([`created_at`], [`TIMESTAMPTZ`], []),
    column([`updated_at`], [`TIMESTAMPTZ`], []),
    column([`past_due_since`], [`TIMESTAMPTZ`], [Có thể rỗng]),
  ),
  caption: [Bảng subscriptions -- `billing` service],
)

==== Bảng refunds

#figure(
  db-table(
    column([`id`], [`UUID`], [], key: [`PK`]),
    column([`subscription_id`], [`UUID`], [], key: [`FK`]),
    column([`provider_refund_id`], [`TEXT`], [Có thể rỗng], key: [`UQ`]),
    column([`payment_ref`], [`TEXT`], [Mã thanh toán tại nhà cung cấp]),
    column(
      [`amount`],
      [`BIGINT`],
      [Số tiền hoàn theo đơn vị nhỏ nhất của tiền tệ],
    ),
    column([`currency`], [`TEXT`], []),
    column([`reason`], [`refund_reason`], [Lý do hoàn tiền]),
    column([`status`], [`refund_status`], [Trạng thái xử lý]),
    column([`failure_message`], [`TEXT`], [Thông tin lỗi; có thể rỗng]),
    column([`created_at`], [`TIMESTAMPTZ`], []),
    column([`updated_at`], [`TIMESTAMPTZ`], []),
  ),
  caption: [Bảng refunds -- `billing` service],
)

==== Bảng processed_provider_events

#figure(
  db-table(
    column([`event_id`], [`TEXT`], [], key: [`PK`]),
    column([`event_type`], [`TEXT`], [Loại sự kiện từ nhà cung cấp]),
    column([`received_at`], [`TIMESTAMPTZ`], []),
  ),
  caption: [Bảng processed_provider_events -- `billing` service],
)

==== Bảng outbox_messages

#figure(
  db-table(
    column([`offset`], [`SERIAL`], [Tự tăng], key: [`PK`]),
    column([`uuid`], [`VARCHAR(36)`], []),
    column([`payload`], [`JSON`], [Nội dung sự kiện; có thể rỗng]),
    column([`metadata`], [`JSON`], [Thông tin kèm theo; có thể rỗng]),
    column([`acked`], [`BOOLEAN`], [Trạng thái xác nhận xử lý]),
    column([`created_at`], [`TIMESTAMPTZ`], []),
  ),
  caption: [Bảng outbox_messages -- `billing` service],
)
