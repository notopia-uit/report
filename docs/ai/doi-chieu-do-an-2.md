# Ghi chú đối chiếu báo cáo đồ án 2

Khảo sát ban đầu tại HEAD `b04df47318ccb71c152d2d9cce5e7c6cb2fd4fcc`.
Trong quá trình thực hiện, monorepo chuyển sang HEAD
`4908e1bede3509d763f28fc513ebef0ef100f47d`; commit mới chủ yếu điều chỉnh kiểm
thử phân quyền và phụ thuộc. Working tree sạch ở cả hai thời điểm. Báo cáo tiến
độ tiếng Việt `2026-12-24` cũ hơn mã hiện tại:
AI tools, template và bộ đếm nội dung đã có các commit tiếp theo. Các kết luận
dưới đây dựa trên kiểm tra tĩnh, không khẳng định đã kiểm thử toàn bộ luồng live.

| Nội dung và vị trí báo cáo | Nguồn đối chiếu trong monorepo | Khác biệt và xử lý | Ưu tiên; xác minh |
|---|---|---|---|
| Kiến trúc và dữ liệu, chương 3 | `docs/src/architecture/overview.md`, `apps/ai/src/ai/`, `internal/billing/`, migration của hai dịch vụ | Bổ sung AI, billing, các phụ thuộc và PostgreSQL riêng của AI; sơ đồ tổng quan nguồn thiếu cơ sở dữ liệu này. | Cao; mã và migration |
| Phiên AI | `apps/ai/database/migrations/1796342400000-InitialAiSessions.ts`, `apps/ai/src/database/entities/` | Ba bảng session/run/message thuộc AI; workspace, note và user là tham chiếu logic, không có khóa ngoại xuyên dịch vụ. | Cao; migration |
| Assistant và editor, chương 3–4 | `apps/ai/src/ai/assistant-approval.ts`, `packages/ui/src/components/{assistant-view,assistant-tool-approval,assistant-note-editor,move-preview,editor-core}.tsx` | Duyệt nhóm server tool, duyệt di chuyển, Accept/Discard và Commit là các thao tác khác nhau; inline AI không phải server tool. | Cao; mã; chưa xác minh live |
| Billing, chương 3–4 | `internal/billing/domain/plan.go`, `internal/billing/infra/persistence/pgmigration/`, `docs/src/services/billing/flows.md` | Checkout và webhook là các bước riêng; Stripe sandbox; billing có transactional outbox; không khẳng định mọi hạn mức được áp dụng. | Cao; mã và migration |
| Commit, chương 3 | `apps/document/src/document/{document.api,document.service,commit-policy}.ts`, `apps/document/src/hocuspocus/auto-commit.extension.ts`, `apps/document/src/cron/sweeper.cron.ts`, `internal/note/app/e_documentcommitted.go`, `apps/search-worker/src/app.service.ts` | Manual, auto và sweeper có điều kiện khác nhau; nâng gói không tạo revision ngay; event của document không phải transactional outbox; chỉ mục dùng `plainTextContent`. | Cao; mã; chưa kiểm thử live |
| Template, chương 4 | `internal/note/app/{cmd_settemplatefolder,q_getworkspacetemplates,q_checktemplateinsertion}.go`, `apps/document/src/document/document.api.ts` | Chèn bản sao của revision mới nhất đã commit; kiểm tra quyền và điều kiện note; không mặc định yêu cầu gói trả phí. | Trung bình; mã |
| Đếm nội dung, chương 4 | `packages/ui/src/block-note/body-count.ts`, `packages/ui/src/components/editor-body-count.tsx` | Đếm cục bộ phần nội dung trong editor chính, kể cả thay đổi chưa commit; không lưu DB; không tính tiêu đề note, attachment và chip tag/reference. | Trung bình; mã và test nguồn |
| BlockNote, chương 3 | `packages/lib/src/block-note/{reference,tag}.ts`, `packages/ui/src/block-note/block-note.ts`, `packages/lib-server/src/block-note/`, `apps/document/src/blocknote/blocknote-editor.service.ts` | `ReferenceConfig`, `TagConfig` là inline content, không phải block; schema client/server phải tương thích. | Cao; mã |
| Casbin, chương 3 và phụ lục | `internal/authorization/policy/{model.conf,policy.csv,policy_fixtures.csv,sync.go}`, `internal/authorization/infra/casbin.go`, `github.com/casbin/gorm-adapter/v3@v3.41.0/adapter.go` trong Go module cache | Bổ sung quyền billing; fixture không đại diện mọi workspace. Adapter mặc định dùng `casbin_rule`, ID tự tăng kiểu số; sơ đồ tài liệu nguồn ghi UUID và tên bảng số nhiều là sai. Trên PostgreSQL theo driver GORM, ID số lớn là bigint. | Cao; adapter, driver và log SQL; chưa truy vấn DB sống |
| Document DB, chương 3 | `apps/document/database/migrations/1793694893185-Init.ts`, `apps/document/src/{document/document.entity,revision/revision.entity}.ts` | Bổ sung trạng thái commit và trường revision; revision không có `deleted_at`. | Cao; migration |
| OpenAPI, chương 1–2 | `api/{ai,billing,document,note,share}/openapi.yaml` | Các đặc tả khai báo 3.1.2 thay vì 3.0; comment phần giới thiệu chương 2 nhưng giữ thông tin sử dụng trong chương 1. | Cao; đặc tả |
| SQLC và health check, chương 2–3 và phụ lục | `src/chapter2/index.typ`, `src/chapter3/index.typ`, `src/appendix/index.typ`, `src/chapter5/index.typ` của báo cáo | SQLC appendix vốn đã comment; không bật khi label đích đang comment. Comment thiết kế health check và phụ lục tương ứng; giữ khóa BibTeX `sqlc_dynamic_filter`. | Cao; nguồn báo cáo |
| Giao diện và hình, chương 4 | `tmp/screens/`, `src/assets/ui/`, `packages/ui/src/components/` | Thay ảnh đã duyệt bằng ảnh hiện tại; giữ hình note links và revision; dùng hai ảnh assistant review/move, billing chỉ settings-billing. | Cao; đã xem ảnh và mã; không chứng minh kiểm thử live |
