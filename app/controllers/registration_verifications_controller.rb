class RegistrationVerificationsController < ApplicationController
  before_action :set_pending
  rate_limit to: 10, within: 10.minutes, only: :create, with: -> { redirect_to registration_verification_path, alert: "Слишком много попыток. Попробуйте позже." }

  def show
  end

  def create
    user = nil
    @pending.with_lock do
      if @pending.valid_code?(params[:code])
        user = User.new(email: @pending.email, encrypted_password: @pending.encrypted_password)
        # Email and password were validated before staging; only the password hash is retained.
        user.save!(validate: false)
        @pending.destroy! if user.persisted?
      else
        @pending.increment!(:attempts)
      end
    end
    if user&.persisted?
      session.delete(:pending_registration_id)
      sign_in(:user, user)
      redirect_to account_path, notice: "Аккаунт создан."
    else
      flash.now[:alert] = @pending.expires_at.past? || @pending.attempts >= 5 ? "Код больше не действует. Зарегистрируйтесь заново." : "Не удалось подтвердить код. Проверьте его и попробуйте ещё раз."
      render :show, status: :unprocessable_content
    end
  rescue ActiveRecord::RecordNotUnique
    redirect_to new_user_session_path, alert: "Этот email уже зарегистрирован. Войдите в аккаунт."
  end

  private

  def set_pending
    @pending = PendingRegistration.find_by(id: session[:pending_registration_id])
    redirect_to new_user_registration_path unless @pending
  end
end
