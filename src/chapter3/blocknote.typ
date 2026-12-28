== Mô hình BlockNote tuỳ chỉnh trong hệ thống <blocknote-model-in-system>

BlockNote cho phép mở rộng schema như trình bày tại @general-for-blocknote và
@blocknote_custom_schemas_docs. Hệ thống bổ sung hai loại nội dung inline
`reference` và `tag` để biểu diễn liên kết và thẻ trong ghi chú. Schema phía
client và server đều được mở rộng với hai loại này.

=== Mô hình BlockNote Reference tuỳ chỉnh

#figure(
  [
    ```ts
    import { CustomInlineContentConfig } from '@blocknote/core';

    export const ReferenceConfig = {
      type: 'reference',
      propSchema: {
        noteId: { default: 'unknown' },
      },
      content: 'none',
    } as const satisfies CustomInlineContentConfig;
    ```
  ],
  caption: [Cấu hình schema BlockNote tuỳ chỉnh cho reference],
)

Nội dung inline `reference` chứa `noteId` để xác định ghi chú được tham chiếu.
Người dùng có thể chọn ghi chú để chèn liên kết vào nội dung.

#figure(
  [
    ```json
    {
      "type": "reference",
      "props": {
        "noteId": "156390b6-4b24-54c5-ae7f-77e462d7f106"
      }
    }
    ```
  ],
  caption: [Minh hoạ nội dung inline reference trong BlockNote],
)

=== Mô hình BlockNote Tag tuỳ chỉnh

```ts
import { CustomInlineContentConfig } from '@blocknote/core';

export const TagConfig = {
  type: 'tag',
  propSchema: {
    tag: { default: '' },
  },
  content: 'none',
} as const satisfies CustomInlineContentConfig;
```

Nội dung inline `tag` chứa thuộc tính `tag` để lưu tên thẻ. Người dùng có thể
chọn hoặc nhập tên thẻ để chèn vào ghi chú. Khi commit tài liệu, dịch vụ
document duyệt nội dung các khối để trích xuất các thẻ và mã ghi chú được tham
chiếu.

#figure(
  [
    ```json
    {
      "type": "tag",
      "props": {
        "tag": "important"
      }
    }
    ```
  ],
  caption: [Minh hoạ nội dung inline tag trong BlockNote],
)
