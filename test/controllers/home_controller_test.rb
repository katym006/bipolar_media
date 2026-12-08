require "test_helper"

class HomeControllerTest < ActionDispatch::IntegrationTest
  include Devise::Test::IntegrationHelpers

  test "visitors can explore the homepage and reach existing sections" do
    get root_url

    assert_response :success
    assert_select "html[lang=ru]"
    assert_select "main", count: 1
    assert_select "h1 img[alt=Polar]", count: 1
    assert_select "nav.polar-navigation a[href=?]", screening_tests_path
    assert_select "nav.polar-navigation a[href=?]", articles_path
    assert_select "nav.polar-navigation a[href=?]", mood_entries_path
    assert_select "a.polar-header__account[href=?]", new_user_session_path
    assert_select "form[action=?][method=post]", newsletter_subscriptions_path
    assert_select "input[type=email][required]"
    assert_select "input[type=checkbox][required]"
  end

  test "signed in visitors can reach their account from the homepage" do
    sign_in users(:one)
    get root_url

    assert_response :success
    assert_select "a.polar-header__account[href=?]", mood_entries_path, text: "Личный кабинет"
  end

  test "featured cards link to published articles and never expose drafts" do
    article = articles(:one)
    article.update!(title: "Почему важен режим сна", content_kind: "post", audience: "both",
      published_at: 1.day.ago)
    get root_url
    assert_select "a[aria-label='Читать публикации о сне'][href=?]", article_path(article)

    article.update!(published_at: 1.day.from_now)
    get root_url
    assert_select "a[aria-label='Читать публикации о сне'][href=?]", articles_path
    assert_select "a[aria-label='Читать публикации об эпизодах'][href=?]", articles_path
  end
end
