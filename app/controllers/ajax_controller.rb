# 選択ボックスで出版社を選び、非同期に本を検索して JSON で返す例を示すコントローラ。
# 画面側では book-search (Stimulus) が JSON を受け取って一覧を組み立てる。
class AjaxController < ApplicationController
  # GET / または GET /ajax/search
  # 選択ボックスに表示する出版社名を取得する。
  #
  # 戻り値:: なし
  def search
    @books = Book.select(:publish).distinct
  end

  # POST /ajax/result
  # 選択ボックスで指定された出版社で本を検索し、JSON で返す。
  # JSON でないリクエストは検索画面に戻す。
  #
  # 戻り値:: なし
  def result
    @books = Book.where(publish: params[:publish])

    respond_to do |format|
      format.json
      format.html { redirect_to ajax_search_path }
    end
  end
end
