class RegistrationMailer < ApplicationMailer
  def verification
    @code = params[:code]
    mail(to: params[:email], subject: "Код подтверждения Polar")
  end
end
