== Casbin <appendix-casbin>

Phụ lục minh hoạ cách mô hình Casbin đánh giá quyền trong một không gian làm
việc.

=== Ví dụ minh hoạ quy tắc Casbin trong hệ thống <appendix-casbin-example>

Ví dụ sau trích ba quan hệ gán vai trò từ dữ liệu mẫu _(fixture)_ dành cho môi
trường phát triển. Các quan hệ này không mặc định tồn tại trong mọi không gian
làm việc. Đặt `W` là `workspace:00000000-0000-4000-8000-000000000111`.

```csv
g, user:111, owner, workspace:00000000-0000-4000-8000-000000000111
g, user:112, editor, workspace:00000000-0000-4000-8000-000000000111
g, user:110, viewer, workspace:00000000-0000-4000-8000-000000000111
```

Với ma trận chính sách tại @casbin-model-in-system, các yêu cầu dưới đây dùng
`W` như viết tắt của domain đầy đủ ở trên:

```csv
# sub, dom, obj, act => kết quả
user:111, W, workspace, billing_manage => cho phép
user:112, W, workspace, billing_read   => cho phép
user:112, W, workspace, delete         => từ chối
user:112, W, note, write               => cho phép
user:110, W, note, write               => từ chối
```

Chẳng hạn, `user:112` có vai trò `editor` trong `W`; quan hệ `g2` xác định
`note` thuộc nhóm `workspace_item`, và chính sách cho phép `editor` thực hiện
`write` trên nhóm này. Ngược lại, không có chính sách cho phép `editor` xóa
`workspace`, nên yêu cầu xóa bị từ chối.
