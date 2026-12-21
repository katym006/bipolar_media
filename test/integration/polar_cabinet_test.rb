require "test_helper"

class PolarCabinetTest < ActionDispatch::IntegrationTest
  include Devise::Test::IntegrationHelpers
  include ActionMailer::TestHelper

  setup do
    @user = users(:one)
    sign_in @user
  end

  test "password sign in opens the account in the same session" do
    sign_out @user
    password = SecureRandom.hex(16)
    @user.update!(password: password, password_confirmation: password)
    post user_session_path, params: { user: { email: @user.email, password: password } }
    assert_response :redirect
    get account_path
    assert_response :success
  end

  test "profile edits validate the contact before saving and never enable sharing" do
    @user.update!(name: "Исходное имя")
    patch account_path, params: { profile: { display_name: "Новое имя", contact_email: "broken" } }
    assert_response :unprocessable_content
    assert_equal "Исходное имя", @user.reload.name

    patch account_path, params: { profile: { display_name: "Новое имя", contact_email: "friend@example.org" } }
    assert_redirected_to account_path
    assert_equal "Новое имя", @user.reload.name
    contact = @user.profile.trusted_contacts.order(:id).first
    assert_equal "friend@example.org", contact.email
    assert_not contact.share_mood?
  end

  test "calendar scopes entries to the signed in profile and selected day" do
    get mood_entries_path
    date = Date.new(2027, 2, 14)
    @user.reload.profile.mood_entries.create!(entry_date: date, mood_level: 5, energy_level: 7, sleep_hours: 8, note: "Моя заметка")
    get mood_entries_path(date: date)
    assert_select ".pm-history-card p", text: "Моя заметка"
    get mood_entries_path(date: date.next_day)
    assert_select ".pm-history-card", count: 0
    sign_in users(:two)
    get mood_entries_path(date: date)
    assert_select ".pm-history-card", count: 0
    get admin_root_path
    assert_redirected_to root_path
  end

  test "a differently worded ASRM is not scored by matching its short name" do
    scale = ScreeningTest.create!(title: "ASRM", short_name: "ASRM", kind: "screening")
    questions = AsrmScore.questions.each_with_index.map do |item, index|
      scale.test_questions.create!(position: index + 1, text: item.fetch("text"), answer_options: item.fetch("options"))
    end
    questions.last.update!(answer_options: questions.last.answer_options.reverse)
    assert_no_difference "TestAttempt.count" do
      post complete_screening_test_path(scale), params: { answers: questions.to_h { |q| [q.id.to_s, "1"] } }
    end
    assert_redirected_to screening_test_path(scale)
  end

  test "editing a diary entry offers confirmed deletion in a separate form" do
    date = Date.new(2030, 5, 6)
    entry = @user.profile.mood_entries.create!(entry_date: date, mood_level: 5, energy_level: 4, sleep_hours: 8)
    get edit_mood_entry_path(entry)
    assert_response :success
    assert_select "form.pm-mood-form .pm-actions button[aria-controls=delete-mood-entry][type=button] + a", text: "Отменить"
    assert_select "form.pm-mood-form dialog", 0
    assert_select "dialog#delete-mood-entry button[autofocus]", text: "Не удалять"
    assert_select "dialog#delete-mood-entry form[action=?] input[name=_method][value=delete]", mood_entry_path(entry)
    assert entry.reload.persisted?

    assert_difference "MoodEntry.count", -1 do
      delete mood_entry_path(entry)
    end
    assert_response :see_other
    assert_redirected_to mood_entries_path(date: date.iso8601)
    follow_redirect!
    assert_select "dialog h2", text: "Запись удалена."
  end

  test "the deletion prompt renders without changing the user" do
    assert_no_difference "User.count" do
      get edit_account_path
      assert_response :success
      assert_select "dialog form[action=?] input[name=_method][value=delete]", user_registration_path
      assert_select "dialog button[autofocus]", text: "Не удалять"
    end
  end

  test "a saved draft keeps the selected cover, tags and modal" do
    tag = Tag.create!(name: "Тема обложки")
    post articles_path, params: { article: { title: "Тест", body: "Содержание", cover_choice: "early-signs", tag_ids: [tag.id] }, publication_action: "draft" }
    assert_redirected_to account_path
    follow_redirect!
    assert_select "dialog h2", text: "Публикация сохранена."
    article = @user.articles.order(:id).last
    assert_equal "polar/episode.png", article.editorial_cover_asset
    assert_equal [tag.id], article.tag_ids
    assert_nil article.published_at

    patch article_path(article), params: { article: { cover_choice: "invalid" }, publication_action: "draft" }
    assert_equal "polar/episode.png", article.reload.editorial_cover_asset
  end

  test "explicit diary sharing sends only the selected entry scores to the saved contact" do
    patch account_path, params: { profile: { display_name: "Екатерина", contact_email: "relative@example.org" } }
    assert_redirected_to account_path
    get new_mood_entry_path
    assert_select "input.pm-share-checkbox[type=checkbox]", 1
    assert_select "#share-info", text: /relative@example.org/
    assert_select "input.pm-share-checkbox[checked]", 0
    entry = { entry_date: Date.new(2030, 4, 5), mood_level: 3, anxiety_level: 4, energy_level: 2, sleep_hours: 7.5, note: "Личная заметка", share_requested: "1", recipient: "other@example.org" }

    messages = capture_emails { post mood_entries_path, params: { mood_entry: entry } }
    assert_redirected_to mood_entries_path
    assert_equal 1, messages.size
    assert_equal [ "relative@example.org" ], messages.first.to
    body = messages.first.body.decoded
    assert_includes body, "Екатерина делится"
    assert_includes body, "Настроение: 3 из 5"
    assert_includes body, "Тревога: 4 из 5"
    assert_includes body, "Сон: 7,5 ч"
    assert_not_includes body, "Личная заметка"
    follow_redirect!
    assert_select "dialog", text: /Письмо близкому отправлено/

    saved = @user.profile.mood_entries.find_by!(entry_date: entry[:entry_date])
    assert_no_emails do
      patch mood_entry_path(saved), params: { mood_entry: { mood_level: 4, share_requested: "1" } }
      assert_redirected_to mood_entries_path
      post mood_entries_path, params: { mood_entry: entry }
      assert_response :unprocessable_content
      post mood_entries_path, params: { mood_entry: entry.merge(entry_date: entry[:entry_date].next_day, share_requested: "0") }
      assert_redirected_to mood_entries_path
    end
  end

  test "new entries use five levels and never send mail without a saved contact" do
    get new_mood_entry_path
    assert_select "input[type=range][min='1'][max='5']", 3
    assert_select "input[type=checkbox][name='mood_entry[share_requested]']", 1
    entry = { entry_date: Date.new(2030, 3, 10), mood_level: 5, anxiety_level: 4, energy_level: 3, sleep_hours: 8, share_requested: "1", scale_max: 10 }
    assert_no_difference "ActionMailer::Base.deliveries.size" do
      post mood_entries_path, params: { mood_entry: entry }
    end
    saved = @user.reload.profile.mood_entries.find_by!(entry_date: entry[:entry_date])
    assert_equal 5, saved.scale_max
    assert saved.share_requested?
    post mood_entries_path, params: { mood_entry: entry.merge(entry_date: entry[:entry_date].next_day, mood_level: 6) }
    assert_response :unprocessable_content
    assert_select "input[type=checkbox][checked]"
  end

  test "admin cabinet and profile never expose contact details" do
    @user.update!(access_role: :admin)
    get account_path
    assert_redirected_to admin_root_path
    [ admin_root_path, edit_account_path, new_mood_entry_path ].each do |url|
      get url
      assert_response :success
      assert_select "nav[aria-label='Администрирование']"
      assert_select "[name='profile[contact_email]'], [name='mood_entry[share_requested]']", 0
    end
    assert_no_difference "TrustedContact.count" do
      patch account_path, params: { profile: { display_name: "Администратор", contact_email: "ignored@example.org" } }
    end
  end

  test "only administrators can approve pending content and publish immediately" do
    post articles_path, params: { article: { title: "Заявка", body: "Текст", publication_consent: "1" }, publication_action: "submit" }
    article = Article.find_by!(title: "Заявка")
    test = ScreeningTest.create!(title: "Заявка теста", kind: "screening", publication_status: "pending")
    patch admin_publish_article_path(article.id)
    assert_redirected_to root_path
    patch admin_publish_test_path(test)
    assert_redirected_to root_path
    assert_nil article.reload.published_at
    assert_not test.reload.published?
    get screening_test_path(test)
    assert_response :not_found

    @user.update!(access_role: :admin)
    %w[articles tests].each do |section|
      get admin_root_path(section: section)
      assert_response :success
      assert_select "button", text: "Опубликовать", minimum: 1
    end
    patch admin_publish_article_path(article.id)
    assert Article.published.exists?(article.id)
    patch admin_publish_test_path(test)
    assert test.reload.published?
    post articles_path, params: { article: { title: "Сразу", body: "Текст" }, publication_action: "publish" }
    published = Article.published.find_by!(title: "Сразу")
    post screening_tests_path, params: { screening_test: { title: "Новый", kind: "self_check", questions: "Первый
Второй" }, publication_action: "publish" }
    quiz = ScreeningTest.published.find_by!(title: "Новый")
    assert_equal 2, quiz.test_questions.size
    assert_difference "Article.count", -1 do
      delete article_path(published)
    end
    assert_difference "ScreeningTest.count", -1 do
      delete screening_test_path(quiz)
    end
    attempt = @user.test_attempts.create!(screening_test: test, answers: {}, completed_at: Time.current)
    delete screening_test_path(test)
    assert_not ScreeningTest.available.exists?(test.id)
    assert TestAttempt.exists?(attempt.id)
    get take_screening_test_path(test)
    assert_response :not_found
  end
end
