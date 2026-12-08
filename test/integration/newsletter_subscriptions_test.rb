require "test_helper"

class NewsletterSubscriptionsTest < ActionDispatch::IntegrationTest
  test "a visitor can subscribe with consent and gets confirmation" do
    assert_difference "NewsletterSubscription.count", 1 do
      post newsletter_subscriptions_path, params: {
        newsletter_subscription: { email: "  Reader@Example.com ", consent: "1" }
      }
    end

    subscription = NewsletterSubscription.find_by!(email: "reader@example.com")
    assert subscription.consented_at.present?
    assert_redirected_to root_path(anchor: "subscribe")
    follow_redirect!
    assert_select "#subscription-feedback", text: "Спасибо! Ваш адрес добавлен в список рассылки."
  end

  test "duplicate subscriptions are idempotent and do not reveal membership" do
    2.times do
      post newsletter_subscriptions_path, params: {
        newsletter_subscription: { email: "Reader@Example.com", consent: "1" }
      }
      assert_equal "Спасибо! Ваш адрес добавлен в список рассылки.", flash[:subscription_notice]
    end
    assert_equal 1, NewsletterSubscription.where(email: "reader@example.com").count
  end

  test "missing consent and invalid email cannot create a subscription" do
    [ { email: "reader@example.com", consent: "0" },
      { email: "reader@example.com" },
      { email: "not-an-email", consent: "1" } ].each do |attributes|
      assert_no_difference "NewsletterSubscription.count" do
        post newsletter_subscriptions_path, params: { newsletter_subscription: attributes }
      end
      assert_redirected_to root_path(anchor: "subscribe")
      assert flash[:subscription_error].present?
    end
  end
end
