require "test_helper"

class PolarHomeTest < ActionDispatch::IntegrationTest
  include Devise::Test::IntegrationHelpers

  test "homepage wires the designed cards and navigation to Rails routes" do
    get root_path

    assert_response :success
    assert_select "nav[aria-label='Основная навигация'] a[href=?]", about_path
    assert_select "header .polar-button[href=?]", new_user_session_path
    assert_select "#start .guide", count: 3
    assert_select "#start .guide:nth-child(2) a[href=?]", screening_tests_path
    assert_select "#start .guide:nth-child(3) a[href=?]", articles_path(audience: "relative")
    assert_select ".tracker a[href=?]", mood_entries_path
    assert_select ".article .tags li", count: 4
    assert_select ".article .tags a", count: 0
    assert_select "form[action=?] input[name='newsletter_subscription[email]']", newsletter_subscriptions_path
    assert_select "[data-home-motion-target='upperRing'], [data-home-motion-target='lowerRing']", count: 2
  end

  test "homepage links signed-in visitors to the account" do
    sign_in users(:one)

    get root_path

    assert_response :success
    assert_select "header .polar-button[href=?]", account_path
  end
end
