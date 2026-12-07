require "test_helper"

class PolarPasswordMailTest < ActionDispatch::IntegrationTest
  include ActionMailer::TestHelper

  test "password reset sends a reset link to the test account" do
    user = users(:one)
    messages = capture_emails do
      post user_password_path, params: { user: { email: user.email } }
    end

    assert_response :redirect
    assert_equal 1, messages.size
    assert_equal [ user.email ], messages.first.to
    assert_includes messages.first.body.decoded, "reset_password_token="
  end
end
