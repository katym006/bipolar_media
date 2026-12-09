require "application_system_test_case"

class PublicArticlesTest < ApplicationSystemTestCase
  test "a visitor can open a published article without an account" do
    article = Article.create!(title: "Статья для читателей", body: "Текст для проверки.", published_at: Time.current)

    visit articles_path

    assert_selector "h1", text: "Публикации"
    click_link article.title
    assert_current_path article_path(article)
    assert_text "Текст для проверки."
  end
end
