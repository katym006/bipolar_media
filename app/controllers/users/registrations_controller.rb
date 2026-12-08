class Users::RegistrationsController < Devise::RegistrationsController
  rate_limit to: 5, within: 10.minutes, only: :create, with: -> { redirect_to new_user_registration_path, alert: "Слишком много попыток. Попробуйте через 10 минут." }

  def create
    build_resource(sign_up_params)
    resource.valid?
    unless ActionMailer::Base.perform_deliveries
      resource.errors.add(:base, "Отправка писем пока не настроена. Регистрация станет доступна после подключения почты.")
    end
    if resource.errors.any?
      clean_up_passwords resource
      set_minimum_password_length
      return render :new, status: :unprocessable_content
    end

    pending = PendingRegistration.new(email: resource.email, encrypted_password: resource.encrypted_password)
    code = pending.generate_code
    pending.save!
    begin
      RegistrationMailer.with(email: pending.email, code: code).verification.deliver_now
    rescue StandardError
      pending.destroy!
      resource.errors.add(:base, "Не удалось отправить письмо. Попробуйте позже.")
      clean_up_passwords resource
      set_minimum_password_length
      return render :new, status: :unprocessable_content
    end
    PendingRegistration.where(id: session[:pending_registration_id]).delete_all
    session[:pending_registration_id] = pending.id
    redirect_to registration_verification_path
  end
end
