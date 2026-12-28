// Nguồn: https://github.com/maucejo/elsearticle/blob/main/src/els-environment.typ

#let appendix(body) = {
  // Chỉ đánh số tiêu đề cấp 2–4 theo mẫu A, A.1, A.1.1.
  set heading(
    numbering: (..nums) => {
      let n = nums.pos()
      if n.len() == 1 {
        none
      } else if n.len() == 2 {
        numbering("A", n.at(1))
      } else if n.len() == 3 {
        numbering("A.1", n.at(1), n.at(2))
      } else if n.len() == 4 {
        numbering("A.1.1", n.at(1), n.at(2), n.at(3))
      } else {
        none
      }
    },
    supplement: [Phụ lục],
  )
  // Bắt đầu lại từ A và không mang số hình, bảng, mã nguồn từ chương cuối sang.
  counter(heading).update(0)
  counter(figure.where(kind: image)).update(0)
  counter(figure.where(kind: table)).update(0)
  counter(figure.where(kind: raw)).update(0)

  show heading.where(level: 2): it => context {
    let idx = counter(heading).get().at(1)
    if idx > 1 { pagebreak() }

    // Đánh số hình, bảng và mã nguồn từ 1 trong từng phụ lục.
    counter(figure.where(kind: image)).update(0)
    counter(figure.where(kind: table)).update(0)
    counter(figure.where(kind: raw)).update(0)

    let letter = numbering("A", idx)
    text(size: 14pt, weight: "bold", [Phụ lục #letter. #upper(it.body)])
  }

  let numbering-eq = (..n) => {
    let h = counter(heading).get()
    let idx = if h.len() >= 2 { h.at(1) } else { h.first() }
    numbering("(A.1a)", idx, ..n)
  }
  set math.equation(numbering: numbering-eq)

  let numbering-fig = n => {
    let h = counter(heading).get()
    let idx = if h.len() >= 2 { h.at(1) } else { h.first() }
    numbering("A", idx) + "." + str(n)
  }
  set figure(numbering: numbering-fig)

  body
}
