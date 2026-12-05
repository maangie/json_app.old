import { Controller } from "@hotwired/stimulus"

/**
 * 本の検索フォームを非同期に送り、JSON で返ってきた本の一覧を表示するコントローラ。
 * 元は jQuery の ajax:success で書いていたものを Stimulus と fetch で書き直している。
 */
export default class extends Controller {
  static targets = ["result"]

  /**
   * フォームの送信を止めて fetch で送り、結果の一覧を表示する。
   * @param {SubmitEvent} event フォームの送信イベント
   * @returns {Promise<void>} 一覧を表示し終えたら解決する
   */
  search = async (event) => {
    event.preventDefault()
    const form = event.target
    const response = await fetch(form.action, {
      method: "POST",
      headers: this.requestHeaders(),
      body: new FormData(form),
    })
    if (!response.ok) return

    const data = await response.json()
    this.resultTarget.replaceChildren(...data.array.map(this.bookItem))
  }

  /**
   * JSON を求めるリクエストヘッダを組み立てる。CSRF トークンがあれば付ける。
   * @returns {Object<string, string>} リクエストヘッダ
   */
  requestHeaders = () => {
    const headers = { Accept: "application/json" }
    const token = document.querySelector('meta[name="csrf-token"]')?.content
    if (token) headers["X-CSRF-Token"] = token
    return headers
  }

  /**
   * 本 1 冊分の一覧の項目 (日本書籍出版協会のページへのリンク) を作る。
   * @param {{isbn: string, title: string}} book 本
   * @returns {HTMLLIElement} 一覧の項目
   */
  bookItem = (book) => {
    const link = document.createElement("a")
    link.href = `http://www.books.or.jp/ResultDetail.aspx?isbn=${encodeURIComponent(book.isbn)}`
    link.textContent = book.title

    const item = document.createElement("li")
    item.append(link)
    return item
  }
}
