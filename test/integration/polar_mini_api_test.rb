require "test_helper"

class PolarMiniApiTest < ActionDispatch::IntegrationTest
  include Devise::Test::IntegrationHelpers

  test "an unsigned visitor receives only published article cards, newest first" do
    older = create_article("Earlier public article", 2.days.ago)
    latest = create_article("Newest public article", 1.minute.ago)
    draft = create_article("Private draft", nil)
    future = create_article("Scheduled article", 1.day.from_now)

    get "/api/v1/articles", as: :json

    assert_response :success
    entries = response.parsed_body
    public_ids = entries.pluck("id")
    assert_equal latest.id, public_ids.first
    assert_includes public_ids, older.id
    refute_includes public_ids, draft.id
    refute_includes public_ids, future.id
    assert_equal %w[audience id path summary tags title], entries.first.keys.sort
    assert_equal article_path(latest), entries.first.fetch("path")
    assert_equal [], entries.first.fetch("tags")
  end

  test "the mini app session endpoint requires an account and is never cached" do
    get "/api/v1/mini_session", as: :json

    assert_response :unauthorized
    assert_equal "authentication_required", response.parsed_body.fetch("error")
    assert_includes response.headers.fetch("Cache-Control"), "no-store"
    refute response.parsed_body.key?("csrf_token")
  end

  test "the mini app obtains a token and writes to the authenticated user's diary" do
    sign_in users(:one)
    previous = ActionController::Base.allow_forgery_protection
    ActionController::Base.allow_forgery_protection = true

    get "/api/v1/mini_session", as: :json

    assert_response :success
    token = response.parsed_body.fetch("csrf_token")
    assert token.present?
    assert_includes response.headers.fetch("Cache-Control"), "no-store"

    payload = { mood_entry: { entry_date: Date.current.iso8601, mood_level: 5, energy_level: 5, sleep_hours: 8 } }
    assert_difference "profiles(:one).mood_entries.count", 1 do
      post "/api/v1/mood_entries", params: payload, headers: { "X-CSRF-Token" => token }, as: :json
    end
    assert_response :created
  ensure
    ActionController::Base.allow_forgery_protection = previous
  end

  private

  def create_article(title, published_at)
    Article.create!(title: title, summary: "Public summary", body: "Article body", published_at: published_at)
  end
end
