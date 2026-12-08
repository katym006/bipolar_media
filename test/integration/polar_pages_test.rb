require "test_helper"

class PolarPagesTest < ActionDispatch::IntegrationTest
  include Devise::Test::IntegrationHelpers

  test "public pages render the shared layout" do
    [ about_path, articles_path, screening_tests_path, new_user_session_path, new_user_registration_path ].each do |path|
      get path
      assert_response :success
      assert_select ".pm-header"
      assert_select ".pm-footer"
    end
  end

  test "reader can save a private draft but cannot publish it" do
    sign_in users(:one)
    get new_article_path
    assert_response :success
    post articles_path, params: { article: { title: "Моя история", body: "Текст", published_at: Time.current }, publication_action: "draft" }
    assert_redirected_to account_path
    article = Article.order(:id).last
    assert_nil article.published_at
    assert_equal users(:one), article.author
    sign_out users(:one)
    assert_raises(CanCan::AccessDenied) { get article_path(article) }
  end

  test "submission requires consent" do
    sign_in users(:one)
    assert_no_difference "Article.count" do
      post articles_path, params: { article: { title: "История", body: "Текст", publication_consent: "0" }, publication_action: "submit" }
    end
    assert_response :unprocessable_content
  end

  test "account and tracker render and keep anxiety separately" do
    sign_in users(:one)
    get account_path
    assert_response :success
    get mood_entries_path
    assert_response :success
    post mood_entries_path, params: { mood_entry: { entry_date: "2027-01-03", mood_level: 5, anxiety_level: 3, sleep_hours: 8 } }
    assert_redirected_to mood_entries_path
    assert_equal 3, users(:one).profile.mood_entries.find_by!(entry_date: "2027-01-03").anxiety_level
  end

  test "questionnaire rejects incomplete answers and saves no invented score" do
    test = ScreeningTest.create!(title: "Самонаблюдение", kind: "self_check")
    question = test.test_questions.create!(text: "Как вы себя чувствуете?", position: 1)
    sign_in users(:one)
    get take_screening_test_path(test)
    assert_response :success
    post complete_screening_test_path(test), params: { answers: {} }
    assert_response :unprocessable_content
    assert_difference "TestAttempt.count", 1 do
      post complete_screening_test_path(test), params: { answers: { question.id.to_s => "1" } }
    end
    assert_response :success
    assert_nil TestAttempt.order(:id).last.score
  end

  test "registration only creates a user after a valid emailed code" do
    previous = ActionMailer::Base.perform_deliveries
    ActionMailer::Base.perform_deliveries = true
    assert_no_difference "User.count" do
      post user_registration_path, params: { user: { email: "new-polar@example.com", password: "password123" } }
    end
    assert_redirected_to registration_verification_path
    code = ActionMailer::Base.deliveries.last.body.decoded[/\d{6}/]
    post registration_verification_path, params: { code: "invalid" }
    assert_response :unprocessable_content
    assert_difference "User.count", 1 do
      post registration_verification_path, params: { code: code }
    end
    assert_redirected_to account_path
    assert_equal "reader", User.find_by!(email: "new-polar@example.com").access_role
  ensure
    ActionMailer::Base.perform_deliveries = previous
  end
end
