require "test_helper"

# AjaxController のテスト。
class AjaxControllerTest < ActionDispatch::IntegrationTest
  # 出版社の選択ボックスが重複なく表示され、SBクリエイティブが選ばれていることを確かめる。
  #
  # 戻り値:: なし
  test "出版社の選択ボックスを表示する" do
    get root_url

    assert_response :success
    assert_select "[data-controller=book-search]" do
      assert_select "form#ajax_form[action=?][data-action=?]", ajax_result_path, "submit->book-search#search"
      assert_select "select[name=publish] option", 2
      assert_select "select[name=publish] option[selected]", "SBクリエイティブ"
      assert_select "ul#result[data-book-search-target=result]"
    end
  end

  # 検索すると、その出版社の本の ISBN とタイトルを {"array": [...]} の形の JSON で返すことを確かめる。
  #
  # 戻り値:: なし
  test "出版社で検索すると本の一覧を JSON で返す" do
    post ajax_result_url, params: { publish: "技術評論社" }, as: :json

    assert_response :success
    assert_equal(
      { "array" => [
        { "isbn" => "9784774158792", "title" => "パーフェクトRuby" },
        { "isbn" => "9784774164106", "title" => "Ruby on Rails 4アプリケーションプログラミング" }
      ] },
      response.parsed_body.tap { |body| body["array"].sort_by! { |book| book["isbn"] } }
    )
  end

  # 該当する本が無ければ空の一覧を返すことを確かめる。
  #
  # 戻り値:: なし
  test "該当する本が無ければ空の一覧を返す" do
    post ajax_result_url, params: { publish: "存在しない出版社" }, as: :json

    assert_response :success
    assert_equal({ "array" => [] }, response.parsed_body)
  end

  # JSON でないリクエストは検索画面に戻すことを確かめる。
  #
  # 戻り値:: なし
  test "HTML で検索すると検索画面に戻す" do
    post ajax_result_url, params: { publish: "技術評論社" }

    assert_redirected_to ajax_search_url
  end
end
