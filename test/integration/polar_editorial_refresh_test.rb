require "test_helper"

class PolarEditorialRefreshTest < ActionDispatch::IntegrationTest
  include Devise::Test::IntegrationHelpers

  test "editorial import keeps four stable drafts and does not overwrite existing edits" do
    editor = users(:one)
    assert_difference "Article.count", 4 do
      EditorialArticleImport.call(author: editor)
    end

    draft = Article.find_by!(slug: "sleep-and-bipolar")
    assert_nil draft.published_at
    assert_not_includes Article.published, draft
    assert_equal "/articles/sleep-and-bipolar", article_path(draft)
    assert_equal 4, draft.editorial_sources.size

    draft.update!(summary: "Новый лид")
    assert_no_difference "Article.count" do
      EditorialArticleImport.call(author: editor)
    end
    assert_equal "Новый лид", draft.reload.summary

    sign_in editor
    get article_path(draft)
    assert_response :success
    assert_select "section.pm-article__sources li", 4
    assert_select "a[href='#source-1']"
    assert_select ".pm-article__body h2", minimum: 1
    assert_select "h2", text: "Читайте также", count: 0

    sign_out editor
    get articles_path
    assert_response :success
    assert_select "a[href='#{article_path(draft)}']", count: 0
  end

  test "new editorial covers resolve even for previously imported drafts" do
    editor = users(:one)
    sign_in editor
    %w[lamotrigine mania-aggression].each do |slug|
      draft = Article.create!(title: "Черновик", author: editor, slug: slug, body: "Текст",
        editorial_metadata: { "disclaimer" => "Тест", "cover_asset" => nil })

      get article_path(draft)
      assert_response :success
      assert_select "img.pm-article__cover[src*=?]", "/polar/#{slug}"
    end
  end

  test "the three About illustrations follow the card order" do
    get about_path
    assert_response :success
    assert_select ".pm-about-tools .pm-about-tool__art img", 3 do |images|
      %w[publications diary questionnaires].zip(images).each do |name, img|
        assert_match "/polar/about/#{name}", img["src"]
      end
    end
  end

  test "editorial renderer escapes HTML and rejects unsafe external links" do
    sign_in users(:one)
    article = Article.create!(title: "Статья", author: users(:one), slug: "html-check",
      body: "<script>alert(1)</script> [1]", editorial_metadata: {
        "disclaimer" => "Тест", "sources" => [ { "title" => "Плохая ссылка", "url" => "javascript:alert(1)" } ]
      })
    get article_path(article)
    assert_response :success
    assert_select ".pm-article__body script", count: 0
    assert_select ".pm-article__sources li a", count: 0
    assert_select ".pm-article__body p", text: /<script>/
  end

  test "cabinet link marks the right destination on each account screen" do
    sign_in users(:one)
    { account_path => account_path, mood_entries_path => mood_entries_path, new_article_path => account_path(section: "articles") }.each do |screen, active|
      get screen
      assert_response :success
      assert_select "nav.pm-account-tabs a", 3
      assert_select "nav.pm-account-tabs a[aria-current=page][href=?]", active, count: 1
    end
    get articles_path
    assert_select "nav.pm-account-tabs", count: 0
  end

  test "ASRM stores the real sum only after five valid answers" do
    test = ScreeningTest.create!(title: "Тест ASRM", short_name: "ASRM", kind: "screening")
    questions = AsrmScore.questions.each_with_index.map do |item, index|
      test.test_questions.create!(position: index + 1, text: item.fetch("text"), answer_options: item.fetch("options"))
    end
    params = questions.map(&:id).map(&:to_s).zip(%w[1 0 2 0 3]).to_h

    sign_in users(:one)
    assert_no_difference "TestAttempt.count" do
      post complete_screening_test_path(test), params: { answers: params.merge(questions.last.id.to_s => "5") }
    end
    assert_response :unprocessable_content

    assert_difference "TestAttempt.count", 1 do
      post complete_screening_test_path(test), params: { answers: params }
    end
    assert_response :success
    assert_select ".pm-score__number", text: "Ваш результат: 6/20"
    assert_equal 6, TestAttempt.order(:id).last.score

    assert_difference "TestAttempt.count", 1 do
      post complete_screening_test_path(test), params: { answers: params.merge(questions.last.id.to_s => "2") }
    end
    assert_select ".pm-score", text: /ниже порога/
    assert_equal 5, TestAttempt.order(:id).last.score
  end
end
