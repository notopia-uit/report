# Kế hoạch cập nhật báo cáo đồ án 2

## Mục tiêu và giới hạn

- Cập nhật báo cáo theo hệ thống hiện tại, trình bày ngắn gọn, không kể lại lịch sử thay đổi.
- Tổng số trang từ đầu chương 1 đến hết chương 5 **nhỏ hơn 100**. Không tính trang bìa, lời cảm ơn, mục lục, các danh mục, phần tóm tắt, tài liệu tham khảo và phụ lục. Đây là giới hạn cho toàn bộ năm chương cộng lại, không phải tổng số trang PDF.
- Mốc tham khảo: PDF đang có trong `build/` dài 109 trang vật lý; bản trích xuất hiện tại cho thấy chương 1 bắt đầu ở trang 16, chương 5 kết thúc ở trang 98 và tài liệu tham khảo bắt đầu trang 99, tức 83 trang nội dung. Đây là bản build sẵn, không bảo đảm trùng mã nguồn mới nhất; phải biên dịch và đo lại sau khi sửa.
- Đối chiếu cả báo cáo tiến độ tiếng Việt và mã nguồn hiện tại. Tài liệu tiến độ là chỉ dẫn để tìm thay đổi, không thay thế việc kiểm chứng bằng mã. Khi hai nguồn khác nhau, kiểm tra ngữ cảnh, trạng thái hiện thực và ghi nhận chỗ chưa rõ; không tự khẳng định tính năng chưa được chứng minh.
- Đề xuất ảnh và use case cần cắt trước khi quyết định; giữ hình note links và revision. Không xóa bất kỳ mục nào trong `src/ref.bib`, kể cả khi không còn được trích dẫn.
- Kế hoạch này dành cho một session khác thực hiện; không coi việc có tên tính năng trong kế hoạch là bằng chứng tính năng đã hoàn thiện.

## Nguồn và quy tắc thực hiện

1. Đọc `AGENTS.md` của báo cáo và `../notopia/AGENTS.md`, cùng hướng dẫn cục bộ của các thư mục mã được khảo sát.
2. Bắt đầu từ `../notopia/docs/src/reports/index.md`; đọc **các báo cáo tiếng Việt**, không dùng các báo cáo `*-detail.md` thay cho nguồn tiếng Việt. Tra thêm tài liệu dịch vụ và mã nguồn khi cần.
3. Với từng khẳng định quan trọng, ghi lại vị trí mã, tài liệu hoặc sơ đồ nguồn trong ghi chú thực hiện. Không đưa đường dẫn nội bộ vào văn bản báo cáo nếu không phù hợp.
4. Tra tài liệu chính thức bằng Context7 hoặc web khi cần xác nhận công nghệ và cú pháp Typst; các nguồn tham khảo mới phải khai báo trong `src/ref.bib` và được trích dẫn đúng nơi. Không thêm trích dẫn cho chi tiết riêng của dự án nếu nguồn không chứng minh được.
5. Viết tiếng Việt rõ ràng; chỉ giữ tiếng Anh khi dịch thuật ngữ kỹ thuật dễ gây nhầm lẫn. Nội dung trong ngoặc ở đoạn văn thường dùng chữ nghiêng, trừ trường hợp không phù hợp. Đoạn đầu sau tiêu đề không thụt đầu dòng và giới thiệu nội dung mục.
6. Dùng subagent `openai/gpt-6.1-terra` cho các phần viết, theo chỉ dẫn ban đầu của người dùng. Các subagent khảo sát có thể dùng model mặc định. Chia quyền sửa theo file, tránh sửa đồng thời `src/main.typ`, `src/ref.bib` và các file dùng chung; một người tích hợp chịu trách nhiệm cuối cùng.

## Giai đoạn 1 — Khảo sát và lập bảng đối chiếu

Lập bảng gồm: nội dung, vị trí trong báo cáo, nguồn mã và tài liệu tương ứng, khác biệt, hướng xử lý, mức độ quan trọng và trạng thái xác minh. Tối thiểu bao gồm:

- Kiến trúc tổng thể và từng dịch vụ, giao tiếp đồng bộ/bất đồng bộ, luồng dữ liệu và các phụ thuộc.
- AI và billing: use case, lớp/thành phần, cơ sở dữ liệu, logic và kiến trúc. Phân biệt dữ liệu do dịch vụ quản lý với dữ liệu chỉ sử dụng qua dịch vụ khác.
- AI trong trình soạn thảo; trang assistant; cơ chế người dùng xem xét, xác nhận hoặc từ chối từng thao tác, nếu thực sự được hiện thực. Không đồng nhất xác nhận tool với duyệt chỉnh sửa và commit tài liệu.
- Commit document khi nâng cấp gói: điều kiện, thành phần kích hoạt, thứ tự thao tác, lỗi và tính nhất quán theo mã thực tế.
- Template, đếm từ và cải thiện treeview; xác định chính xác phạm vi đã hoạt động.
- Schema BlockNote và Casbin: cấu hình, chính sách, vai trò, phạm vi workspace, nguồn khởi tạo và các điểm kiểm tra quyền; đối chiếu trực tiếp với phần đang viết.
- Nội dung appendix SQLC, phần thiết kế health check và giới thiệu OpenAPI/Casbin; xác định các include, tham chiếu chéo, hình và danh mục bị ảnh hưởng.

### Kết quả khảo sát AI và billing để tiếp tục kiểm chứng

Mã hiện tại của monorepo tại thời điểm khảo sát là `76fc6119`; working tree monorepo có thay đổi cục bộ, cần ghi cả HEAD lẫn `git status` và xác định phần nào thuộc phiên bản đang khảo sát. Session thực hiện không được ghi đè thay đổi đó. Báo cáo tiến độ tiếng Việt ngày `2026-12-24` có trạng thái cũ hơn mã, do đó không chép nhận định chưa merge thành trạng thái hệ thống hiện tại.

**AI:**

- `../notopia/apps/ai` là NestJS, dùng AI SDK và endpoint model tương thích OpenAI. Điểm vào cần đọc: `apps/ai/src/ai/ai.controller.ts`, `ai.service.ts`, `assistant-stream.ts`, `assistant-approval.ts`; cấu hình và luồng: `docs/src/services/ai/index.md`, `flows.md`. Kiến trúc tích hợp note, authorization, billing qua gRPC; Meilisearch cung cấp nội dung đã commit; Redis giữ quota và trạng thái tiếp diễn; PostgreSQL lưu phiên; event xóa workspace dùng để dọn dữ liệu.
- Schema nguồn: `apps/ai/database/migrations/1796342400000-InitialAiSessions.ts` và `apps/ai/src/database/entities/`: `ai_sessions`, `ai_runs`, `ai_messages`. ID workspace/note/người dùng là tham chiếu logic, không tạo khóa ngoại xuyên dịch vụ. Khi vẽ schema/class, chọn các quan hệ và thành phần chính thay vì liệt kê toàn bộ field.
- Phải phân biệt bốn bước: (1) assistant yêu cầu duyệt nhóm server tool qua `/ai/assistant/approval`; (2) di chuyển note có xem trước và Confirm/Decline ở cây; (3) chỉnh sửa trong editor có Accept/Discard; (4) Commit là thao tác riêng. Inline AI dùng BlockNote `AIExtension`, không đồng nhất với duyệt server tool của assistant. Xem `packages/ui/src/components/assistant-view.tsx`, `assistant-tool-approval.tsx`, `assistant-note-editor.tsx`, `move-preview.tsx`, `editor-core.tsx`, `packages/ui/src/lib/assistant-tools/move-note.ts`.
- Các route giao diện assistant nằm trong `apps/web/app/(workspace)/workspace/[workspaceId]/assistant/`; billing settings nằm ở `apps/web/app/(workspace)/workspace/[workspaceId]/settings/billing/page.tsx`. Không suy ra kiểm thử đầu-cuối đã thành công chỉ từ sự tồn tại của mã hoặc ảnh.
- Không khẳng định tự khôi phục run/review sau reload, hay đã kiểm thử toàn bộ luồng live. `docs/ai/ASSISTANT_NOTE_EDITING.md` ghi các bước smoke còn cần xác minh. Assistant 402 và editor 402 có khác biệt metadata `requiredPlan`; chỉ mô tả chi tiết này nếu cần và đã kiểm tra lại mã.

**Billing:**

- `cmd/billing`, `internal/billing/{domain,app,infra,controller}`; tài liệu `docs/src/services/billing/{index,domain,data,flows}.md`; đặc tả `proto/billing/billing.proto`, `api/billing/`. Billing dùng Go, PostgreSQL/sqlc, Stripe adapter, gRPC và transactional outbox. Không lẫn outbox của billing với cơ chế phát sự kiện của document.
- Các mô hình chính: `Subscription`, `BillingAccount`, `Plan`, `Price`, `BillingPolicy`; DB ở `internal/billing/infra/persistence/pgmigration/00001_init.sql` và `00002_outbox.sql`, gồm `plans`, `billing_policy`, `prices`, `billing_accounts`, `subscriptions`, `refunds`, `processed_provider_events`, `outbox_messages`. Chọn tập bảng có ý nghĩa nhất; workspace ID là tham chiếu logic.
- Luồng nên ưu tiên: xem gói và entitlement, checkout, xác nhận qua webhook, quản lý gói; chỉ thêm hủy/hoàn tiền khi đủ chỗ. Redirect checkout không đủ chứng minh thanh toán thành công. Stripe trong tài liệu hiện tại là sandbox, không trình bày như triển khai thanh toán production.
- Free không bật auto-commit; Plus/Pro bật theo quyền lợi và khoảng tối thiểu cấu hình trong `internal/billing/domain/plan.go`. Không mặc định giá/hạn mức seed bất biến. Một số giới hạn khai báo nhưng chưa được áp dụng, chẳng hạn `published_notes` theo `internal/note/app/cmd_publishnote.go`; không khẳng định tất cả giới hạn đều hoạt động.

**Quan hệ nâng cấp gói và commit:** đọc `apps/document/src/hocuspocus/auto-commit.extension.ts`, `apps/document/src/document/commit-policy.ts`, `document.api.ts`, `document.service.ts`, `apps/document/src/cron/sweeper.cron.ts`. Nâng cấp cho phép auto-commit khi lưu và đủ điều kiện; bản thân nâng cấp không tự tạo revision ngay. Tài liệu đã sửa nhưng chưa commit còn có thể được sweeper xử lý khi đủ điều kiện idle, kể cả không có thao tác lưu mới sau nâng cấp. Gói Free vẫn có thể commit thủ công nếu có quyền. Khi billing không khả dụng, kiểm tra cách auto-commit và sweeper bỏ qua theo mã; không mô tả là chặn soạn thảo. Commit tạo revision và phát sự kiện để note/search cập nhật; cách emit của document không phải transactional outbox atomic như billing. Kiểm tra lại thời điểm và điều kiện từng bước trước khi cập nhật `commit-document-seq.mmd`.

### Kết quả đối chiếu schema, quyền và chức năng khác

| Nội dung | Khác biệt và việc cần làm | Nguồn cần kiểm tra lại |
|---|---|---|
| BlockNote | `src/chapter3/blocknote.typ` gọi sai `BlockNoteReferenceConfig`/`BlockNoteTagConfig` và gọi chúng là block. Mã dùng `ReferenceConfig`/`TagConfig`, là **inline content**; mô tả schema mở rộng phía client/server, cách chèn và trích xuất khi commit ở mức cần thiết. | `packages/lib/src/block-note/{reference,tag}.ts`, `packages/ui/src/block-note/block-note.ts`, `packages/lib-server/src/block-note/`, `apps/document/src/blocknote/blocknote-editor.service.ts` |
| Casbin | Model trong report cơ bản khớp `model.conf`, nhưng policy thiếu `billing_read` cho owner/editor/viewer và `billing_manage` cho owner. Rà ví dụ và UUID fixture ở appendix; không coi policy mẫu như phân quyền được gán cho mọi workspace. | `internal/authorization/policy/{model.conf,policy.csv,policy_fixtures.csv,policy.go,sync.go,guard.go}`, `src/chapter3/casbin.typ`, `src/appendix/casbin.typ` |
| DB authorization | Report/tài liệu nguồn ghi `casbin_rules` và UUID, trong khi `policy/sync.go` cùng adapter cho thấy có thể là `casbin_rule` và ID tự tăng. **Chưa kết luận:** kiểm tra adapter, migration hoặc DB thực tế trước khi sửa tên/kiểu. | `internal/authorization/policy/sync.go`, `docs/src/services/authorization/data.md`, `src/chapter3/database.typ` |
| DB document | Đối chiếu bảng document/revision với migration và entity; report thiếu các trường commit, revision có các trường và tên khác, không mặc định có `deleted_at`. | `apps/document/database/migrations/1793694893185-Init.ts`, `apps/document/src/document/document.entity.ts`, `apps/document/src/revision/revision.entity.ts` |
| Template | Thư mục mẫu workspace và chèn template đã có mã. Nội dung chèn là bản sao của revision mới nhất đã commit, không gắn liên kết với note nguồn; kiểm tra quyền, note hợp lệ và trường hợp không có revision. Tính năng không mặc định yêu cầu gói trả phí. | `internal/note/infra/persistence/pgmigration/00003_workspace_template_folders.sql`, `internal/note/app/{cmd_settemplatefolder,q_getworkspacetemplates,q_checktemplateinsertion}.go`, `apps/document/src/document/document.api.ts`, `packages/ui/src/components/{template-folder-settings,insert-template-dialog,editor-core}.tsx` |
| Đếm từ | Đếm cục bộ body trong editor, có cả thay đổi chưa commit, không lưu thành dữ liệu; loại tiêu đề, attachment và chip tag/reference. Rà phạm vi thực tế ở editor chính, không khẳng định mọi editor/preview đều hiển thị. | `packages/ui/src/block-note/body-count.ts`, `packages/ui/src/components/{editor-body-count,editor-toolbar,editor}.tsx`, `docs/src/services/document/flows.md` |
| Use case commit | Report thiếu manual/auto/sweeper và điều kiện; note consumer cập nhật cả outgoing links; search index dùng `plainTextContent`, không phải `markdownContent`. Không mô tả Hocuspocus broadcast như bước của commit: đồng bộ chỉnh sửa và commit là hai luồng khác nhau. Rà khẳng định lỗi schema bị discard vì chưa thấy bằng chứng. | `src/chapter3/usecase.typ`, `src/assets/diagrams/commit-document-seq.mmd`, `apps/document/src/document/document.service.ts`, `internal/note/app/e_documentcommitted.go`, `apps/search-worker/src/app.service.ts` |
| Chương 1 và 5 | Rà OpenAPI: report ghi 3.0 trong khi đặc tả hiện có khai báo 3.1.2; kiểm tra lại Redux trước khi sửa. Chương 5 còn xếp AI/subscription vào hướng phát triển tương lai và có nhận xét health/telemetry lỗi thời; sửa theo phạm vi đã hiện thực và giới hạn còn lại. | `src/chapter1/index.typ`, `src/chapter5/index.typ`, `api/*/openapi.yaml`, dependencies và source web |

Khi viết use case commit, phân biệt flush store trước manual commit, quyền ghi, khóa/transaction, kiểm tra `modified` và hash để tránh tạo revision trùng; mô tả response 201/200/204 nếu thật sự cần. Auto-commit kiểm tra entitlement và interval; sweeper kiểm tra tài liệu idle; revision retention là cơ chế riêng. Không cần đưa hết chi tiết kỹ thuật vào một biểu đồ nếu làm báo cáo quá dài.

**Sơ đồ:** billing đã có sơ đồ domain và database trong tài liệu dịch vụ. AI cần xác minh xem đã có sơ đồ tương ứng chưa; nếu chưa, tự xây dựng sơ đồ cô đọng từ controller/service và schema thực tế. Sơ đồ tổng quan trong `docs/src/architecture/overview.md` có thể chưa thể hiện PostgreSQL riêng của AI; không đồng bộ và sử dụng nguyên trạng nếu bỏ sót thành phần này.

## Giai đoạn 2 — Chốt phạm vi hình và use case

1. Kiểm kê ảnh được tham chiếu trong `src/assets/ui/`, `src/assets/old-ui/`, các ảnh mới trong `tmp/screens/`, các chú thích và vị trí sử dụng. Xem commit message liên quan đến cập nhật giao diện và đối chiếu nội dung ảnh thực tế, không suy đoán chỉ từ tên file.
2. Lập danh sách **giữ / thay bằng ảnh cụ thể / đề xuất bỏ / chưa đủ bằng chứng**, kèm lý do và vị trí trong báo cáo. Giữ ảnh note links và revision hiện đang dùng, kể cả khi bỏ `old-ui`; kiểm tra nội dung file thực tế và sao chép sang vị trí ổn định nếu cần.
3. Gửi danh sách đề xuất cho người dùng và chờ duyệt **trước khi xóa ảnh cũ hoặc bỏ giao diện**. Không xóa toàn bộ ảnh cũ một cách máy móc khi việc đó ảnh hưởng các hình phải giữ.
4. Tương tự, liệt kê các use case đề xuất giữ, gộp hoặc cắt; ưu tiên luồng nghiệp vụ chính, AI, billing và các luồng liên dịch vụ, không mô tả lặp từng thao tác giao diện.
5. `tmp/screens/` chỉ là nơi cung cấp đầu vào; sau khi được duyệt, đưa ảnh cần dùng vào thư mục tài sản chính thức và kiểm tra toàn bộ đường dẫn Typst.

### Kiểm kê ban đầu — chưa phải quyết định xóa

Chương 4 hiện sử dụng chín ảnh trong `src/assets/ui/`. Các cặp thay thế cần xem và duyệt:

| Ảnh cũ | Ảnh mới đề xuất | Lưu ý |
|---|---|---|
| `landing-page.png` | `landing.png` | Rà chú thích và nội dung |
| `sign-in-page.png` | `sign-in.png` | |
| `workspace-switcher-page.png` | `workspaces.png` | |
| `workspace-page.png` | `workspace-home.png` | Viết lại bảng sidebar |
| `note-page.png` | `note.png` | `note-editor.png` rất cao, không nên thu nhỏ toàn bộ thành hình khó đọc |
| `graph-page.png` | `workspace-graph.png` hoặc `workspace-graph-3d.png` | Chọn một trạng thái tiêu biểu, xác minh 3D |
| `note-graph-page.png` | `note-graph.png` hoặc `note-graph-3d.png` | Chọn một trạng thái tiêu biểu, xác minh 3D |
| `general-setting-page.png` | `settings-general.png` | Mô tả cũ không còn khớp |
| `trash-page.png` | `settings-trash.png` | Người dùng xác nhận ảnh đã cập nhật và có mục trong thùng rác; kiểm tra lại ảnh hiện tại trước khi mô tả |

Ảnh mới nằm trong `tmp/screens/`. Theo quyết định của người dùng, phần billing chỉ dùng `settings-billing.png`; **không thêm `billing-free.png`, `stripe-checkout.png` hoặc `stripe-portal.png`**. Chọn một nhóm nhỏ ảnh assistant minh họa rõ luồng. Khi khảo sát trước đó, `assistant.png`, `assistant-conversation.png` và `assistant-move-preview.png` có trạng thái đang tải/xử lý; kiểm tra lại các file hiện tại trước khi lựa chọn.

Sáu ảnh trong `src/assets/ui/` không còn được chương 4 tham chiếu: `create-workspace-modal.png`, `graph-settings-modal.png`, `member-managment-modal.png`, `note-search.png`, `note-link-modal.png`, `revision-modal.png`. **Giữ hai ảnh note link và revision** theo yêu cầu; bốn ảnh còn lại là ứng viên trình người dùng duyệt xóa, không tự xóa. Thư mục `src/assets/old-ui/` gồm 15 ảnh cũ không được file Typst tham chiếu; theo yêu cầu bỏ thư mục này sau bước kiểm tra và chốt danh sách ảnh. Các bản note link và revision cần giữ đã có ở `src/assets/ui/`.

Lịch sử ảnh đáng xem: `7d2b71d` thay ảnh và lưu bản cũ vào `old-ui`; `e7b5933` loại phần trình bày modal; `e089c52`, `58726a2`, `51ba1bd` cũng thay đổi chương 4. Nhiều bảng hiện tả sidebar, cài đặt và thùng rác cũ; không chỉ thay file ảnh mà phải cập nhật hoặc cắt bảng tương ứng.

## Giai đoạn 3 — Sơ đồ và đồng bộ

- Khảo sát sơ đồ nguồn trong `../notopia/docs` và ảnh trong `src/assets/sync-diagrams/`; chọn bản phản ánh mã hiện tại. Cập nhật sơ đồ kiến trúc tổng thể, các sơ đồ thành phần, lớp và dữ liệu AI/billing ở mức vừa đủ. Chỉ thể hiện liên kết, lớp và bảng đã kiểm chứng.
- `just sync-diagrams` gọi `scripts/sync-diagrams.sh`, lấy SVG từ `../notopia/docs/src/public/diagrams`, xóa nội dung thư mục đích rồi đổi tên bằng cách bỏ tiền tố và hash MD5. Trước khi chạy, kiểm tra thư mục nguồn, số lượng SVG, xung đột tên sau chuẩn hóa và các SVG đang được báo cáo tham chiếu. Không chạy mù vì script hiện xóa file đích trước khi kiểm tra nguồn.
- Nếu sơ đồ mới không được xuất hoặc script không đáp ứng quy ước tên hiện tại, điều tra cách sinh sơ đồ của monorepo và sửa script ở mức tối thiểu, có kiểm tra lỗi, tránh xóa mất dữ liệu khi nguồn thiếu, đồng thời báo rõ va chạm tên. Kiểm tra lại tất cả ảnh tham chiếu sau đồng bộ.
- Khảo sát ban đầu: nguồn có 16 SVG, đích có 13; bốn sơ đồ billing chưa có ở đích gồm `architecture-billing-diagram.svg`, `database-diagram-billing.svg`, `class-diagram-billing-application.svg`, `class-diagram-billing-domain.svg`. Đích còn `architecture-searchworker-diagram.svg` cũ bên cạnh `architecture-search-worker-diagram.svg`. Các SVG đích tương ứng hiện khác nguồn; phải đối chiếu mã hiện tại trước khi coi SVG nguồn là chính xác.
- `just sync-gen-mermaid` gọi `scripts/sync-gen-mermaid.sh`, dùng `mmdc` và hash SHA-256 cho các file `.mmd` dưới `src/assets/diagrams/`. Cập nhật sơ đồ tuần tự commit document nếu có khác biệt; bảo đảm SVG và hash khớp nguồn, kể cả khi SVG bị thiếu. Không giả định hai script giải quyết cùng một loại sơ đồ.

## Giai đoạn 4 — Triển khai nội dung theo nhóm

Sau khi đã phân định file và chốt các quyết định cần duyệt, có thể giao song song:

1. **Kiến trúc và dữ liệu:** sửa `src/chapter3/architecture.typ`, `class.typ`, `database.typ` và sơ đồ liên quan; cập nhật AI/billing, tránh sao chép toàn bộ chi tiết triển khai.
2. **Nghiệp vụ và use case:** sửa `src/chapter3/usecase.typ` và sơ đồ tuần tự; bổ sung các luồng đã xác minh, bao gồm nâng cấp gói và commit document; cân nhắc gộp hoặc cắt các luồng ít quan trọng.
3. **BlockNote và phân quyền:** đối chiếu và cập nhật `src/chapter3/blocknote.typ`, `src/chapter3/casbin.typ`, các appendix liên quan; chỉnh ví dụ đúng với schema, config và policy thực tế.
4. **Giao diện:** cập nhật `src/chapter4/index.typ` và ảnh theo danh sách đã được duyệt; bổ sung AI, billing và treeview; giữ note links và revision.
5. **Rút gọn và tích hợp:** comment thay vì xóa phần giới thiệu OpenAPI và Casbin trong chương 2, bảo đảm include và cú pháp đúng; dọn appendix SQLC có chủ đích; bỏ phần thiết kế health check ở các dịch vụ, rà các tham chiếu và danh mục liên quan. Không xóa các reference trong `.bib`.

Các phụ thuộc cần xử lý cụ thể:

- `src/chapter2/index.typ` đang include `openapi.typ` và `casbin.typ`. Nếu comment include Casbin, `@general-for-casbin` trong `src/chapter3/architecture.typ` và `src/chapter5/index.typ` sẽ mất đích; sửa tham chiếu hoặc giữ phần tối thiểu có label, không để lỗi biên dịch.
- `src/appendix/sqlc.typ` đã bị comment trong `src/appendix/index.typ`; nội dung có `@general-for-sqlc`, trong khi label nằm ở `src/chapter2/database.typ` cũng đang bị comment. Không tự bật appendix khi chưa xử lý reference. Citation `@sqlc_dynamic_filter` ở chương 5 là khóa BibTeX, không phải tham chiếu appendix; phải giữ khóa đó.
- Thiết kế health check được include tại `src/chapter3/index.typ` qua `health.typ`; phần này tham chiếu appendix trong `src/appendix/healthcheck.typ`, được include ở `src/appendix/index.typ`. Xử lý cả hai và rà phần kết luận tại `src/chapter5/index.typ` để không còn nội dung sai hoặc dẫn chứng mồ côi.
- Các chương hiện là `src/chapter1/index.typ`, `src/chapter2/index.typ`, `src/chapter3/index.typ`, `src/chapter4/index.typ` và `src/chapter5/index.typ`. `src/chapter3/architecture.typ`, `class.typ`, `database.typ` hiện chưa mô tả AI/billing; `usecase.typ` hiện chỉ trình bày Create Note, Get Note và Commit Document. `src/chapter4/index.typ` có chín ảnh và nhiều bảng giao diện cần kiểm tra lại.

Người tích hợp rà lại chương 1, 2 và 5, tóm tắt, thuật ngữ, danh mục, tham chiếu, tên dịch vụ và thông tin dự án để bảo đảm thống nhất. Không khẳng định đã hỗ trợ đầy đủ các chức năng chỉ có kế hoạch hoặc đang dở dang.

## Giai đoạn 5 — Kiểm tra và nghiệm thu

1. Biên dịch bằng `just build-pdf` và, nếu môi trường hỗ trợ, `just build-html`; xử lý lỗi, đường dẫn ảnh, tham chiếu chéo và trích dẫn. Chạy `just format` trước khi commit nếu có commit.
2. Xác định **trang vật lý** chứa đầu chương 1 và trang vật lý cuối có nội dung chương 5; đếm bao gồm cả hai trang. Không lấy tổng trang từ `pdfinfo` và không dựa vào số chân trang đã đặt lại tại `src/main.typ`. Nếu tài liệu tham khảo bắt đầu chung trang với phần cuối chương 5, vẫn tính trang đó một lần. Có thể dùng `pdftotext -layout` chia trang theo ký tự form feed, đối chiếu tiêu đề và xem PDF; nếu cần dùng truy vấn vị trí Typst thì `location.page()` là số trang vật lý. Nguồn: <https://typst.app/docs/reference/introspection/location/>.
3. Xác nhận kết quả **tối đa 99 trang**, ghi rõ trang bắt đầu, trang kết thúc, phép tính và số trang tổng PDF. Nếu vượt, ưu tiên gộp use case trùng lặp, rút ngắn giới thiệu, chọn ít ảnh và sơ đồ hơn; không thu nhỏ chữ hoặc lề để lách giới hạn.
4. Rà soát ảnh bắt buộc giữ, danh sách ảnh được duyệt, thư mục `old-ui`, sơ đồ mới, các file SVG bị thiếu, appendix SQLC và health check, các phần công nghệ được comment, và danh sách khóa trong `ref.bib` so với trước khi sửa.
5. Kiểm tra đoạn đầu mỗi mục, cách trình bày tiếng Việt, nội dung trong ngoặc, sự thống nhất giữa hình và văn bản, cũng như các kết luận chưa được mã hỗ trợ. Báo lại phần không kiểm chứng được, công cụ thiếu hoặc quyết định còn chờ người dùng.

## Điểm dừng để xin ý kiến

- Trước khi xóa hình giao diện cũ hoặc cắt các giao diện: trình danh sách chi tiết và chờ duyệt.
- Nếu nguồn và mã mâu thuẫn, thiếu sơ đồ nguồn, ảnh note links/revision chỉ còn trong `old-ui`, hoặc không thể đáp ứng dưới 100 trang mà không cắt nội dung quan trọng: ghi rõ phương án, ảnh hưởng và hỏi người dùng.
