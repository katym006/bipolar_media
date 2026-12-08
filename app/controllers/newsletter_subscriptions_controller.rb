class NewsletterSubscriptionsController < ApplicationController
  def create
    attributes = params.expect(newsletter_subscription: [ :email, :consent ])
    email = attributes[:email].to_s.strip.downcase

    unless attributes[:consent] == "1"
      return subscription_error("Подтвердите согласие на обработку персональных данных.", email)
    end

    subscription = NewsletterSubscription.find_or_initialize_by(email: email)
    subscription.consent = attributes[:consent]
    subscription.consented_at ||= Time.current

    if subscription.save
      subscription_success
    else
      subscription_error("Проверьте адрес электронной почты.", email)
    end
  rescue ActiveRecord::RecordNotUnique
    subscription_success
  end

  private

  def subscription_success
    flash[:subscription_notice] = "Спасибо! Ваш адрес добавлен в список рассылки."
    redirect_to root_path(anchor: "subscribe"), status: :see_other
  end

  def subscription_error(message, email)
    flash[:subscription_error] = message
    flash[:subscription_email] = email.first(254)
    redirect_to root_path(anchor: "subscribe"), status: :see_other
  end
end
