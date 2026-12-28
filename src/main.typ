#import "./lib/metadata.typ": project-metadata

#set document(
  title: project-metadata.vietnamese-report-title,
  author: project-metadata.students.map(student => student.name),
  keywords: project-metadata.keywords,
)

#set page(paper: "a4", margin: 2cm)

#set text(
  font: "SVN-Times New Roman 2",
  size: 13pt,
  lang: "vi",
)

#show table.cell.where(y: 0): set table.cell(fill: gray.lighten(30%))

#show table: set par(justify: false)

#set par(
  justify: true,
  leading: 1em,
  spacing: 1em,
  first-line-indent: 1em,
)

#show link: set text(fill: blue.darken(30%))

#show raw: set text(size: 9pt)

#show heading.where(level: 1): set text(size: 14pt)

#show heading.where(level: 1): set block(below: 0.65em)

#show heading.where(level: 1): it => context {
  let is-chapter = type(it.numbering) == str
  // Đặt lại bộ đếm để mỗi loại hình, bảng và mã nguồn bắt đầu từ 1 trong từng chương.
  if is-chapter {
    counter(figure.where(kind: image)).update(0)
    counter(figure.where(kind: table)).update(0)
    counter(figure.where(kind: raw)).update(0)
  }
  pagebreak()
  align(center, [
    #if is-chapter [
      #it.supplement #counter(heading).display(it.numbering)
    ]
    #upper(it.body)
  ])
}

#show heading.where(level: 2).or(heading.where(level: 3)): set block(
  below: 1.1em,
)

#show heading: it => {
  if it.level > 1 {
    set text(size: 13pt)
    it
  } else {
    it
  }
}

#set figure(
  numbering: (..num) => {
    numbering("1.1", counter(heading).get().first(), num.pos().first())
  },
)

#show figure.caption: emph

#show figure.caption: set text(gray.darken(50%), size: 11pt)

#show figure.where(kind: table): set figure.caption(position: top)

#show figure.caption: set block(sticky: true)

#include "./coverpage.typ"

#set page(
  margin: (
    top: 3cm,
    bottom: 3.5cm,
    left: 3.5cm,
    right: 2cm,
  ),
)

#include "./thanks.typ"

#context {
  // Các danh mục dùng mốc này để phân biệt nội dung chính và phụ lục.
  let end-content = query(<end-content>).first().location()

  // Chỉ thêm dấu hai chấm trong danh mục để giữ nguyên tham chiếu chéo.
  let coloned-entry = it => {
    let prefix = it.prefix()
    let new-prefix = if prefix != none { [#prefix:] } else { none }
    show link: set text(fill: luma(0%))
    link(it.element.location(), it.indented(new-prefix, it.inner()))
  }

  {
    show outline.entry.where(level: 1): set text(weight: "bold")
    show outline.entry.where(level: 1): it => {
      let elem = it.element

      let new-prefix = if elem.numbering != none {
        [#elem.supplement #it.prefix()]
      } else {
        none
      }

      show link: set text(fill: luma(0%))
      link(
        elem.location(),
        it.indented(new-prefix, upper(it.inner())),
      )
    }
    outline(
      depth: 3,
      indent: 1em,
      target: selector(heading).before(end-content),
    )
  }
  {
    show outline.entry: coloned-entry
    for (kind, title) in (
      (image, "Danh mục hình ảnh"),
      (table, "Danh mục bảng biểu"),
      (raw, "Danh mục bảng chương trình"),
    ) {
      outline(
        title: title,
        target: figure.where(kind: kind).before(end-content, inclusive: false),
      )
    }

    outline(
      title: "Phụ lục",
      depth: 2,
      target: heading
        .where(supplement: [Phụ lục], level: 2)
        .or(heading.where(supplement: [Phụ lục], level: 3))
        .after(end-content),
    )
  }
}

#import "@preview/codly:1.3.0": *
#show: codly-init.with()
#codly(
  zebra-fill: none,
)

#include "./glossaries.typ"

#set page(
  numbering: "1",
  footer: context {
    align(center)[
      #box(width: 100%, stroke: (top: 0.5pt), inset: (top: 1em))[
        #counter(page).display()
      ]
    ]
  },
)

// Bắt đầu đánh số trang từ phần tóm tắt.
#counter(page).update(1)

#include "summary.typ"

#{
  set heading(numbering: "1.", supplement: [Chương])

  show heading: it => context {
    if it.level <= 3 {
      it
    } else {
      it.body
    }
  }
  include "./chapter1/index.typ"

  include "./chapter2/index.typ"

  include "./chapter3/index.typ"

  include "./chapter4/index.typ"

  include "./chapter5/index.typ"

  bibliography(
    "./ref.bib",
    title: "Tài liệu tham khảo",
    style: "ieee",
  )

  [#metadata(none)<end-content>]
}

#include "./appendix/index.typ"
