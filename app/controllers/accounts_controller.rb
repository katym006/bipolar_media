class AccountsController < ApplicationController
  before_action :authenticate_user!
  before_action :prepare_profile, only: %i[edit update]

  def show
    if current_user.access_role_admin?
      return redirect_to admin_root_path(section: params[:section].presence)
    end

    @contact = current_user.profile&.trusted_contacts&.order(:id)&.first
    return unless params[:section] == "articles"

    articles = current_user.articles.order(updated_at: :desc)
    groups = {
      "all" => articles,
      "published" => articles.published,
      "pending" => articles.where(published_at: nil, submission_status: "pending"),
      "draft" => articles.where(published_at: nil, submission_status: "draft")
    }
    @counts = groups.transform_values(&:count)
    @filter = groups.key?(params[:filter]) ? params[:filter] : "all"
    @articles = groups.fetch(@filter)
  end

  def edit
  end

  def update
    values = params.require(:profile).permit(:display_name, :avatar, :remove_avatar, :contact_email)
    values.delete(:contact_email) if current_user.access_role_admin?
    contact_provided = values.key?(:contact_email)
    email = values.delete(:contact_email).to_s.strip
    @profile.assign_attributes(values)
    @contact.email = email
    if email.present? && !URI::MailTo::EMAIL_REGEXP.match?(email)
      @profile.errors.add(:base, "Проверьте почту близкого.")
      return render :edit, status: :unprocessable_content
    end

    Profile.transaction do
      @profile.save!
      current_user.update!(name: @profile.display_name)
      if email.present?
        @contact.name ||= "Близкий"
        @contact.profile = @profile
        @contact.share_mood = false if @contact.email_changed?
        @contact.save!
      elsif contact_provided && @contact.persisted?
        @contact.destroy!
      end
    end
    flash[:saved] = "Изменения сохранены."
    redirect_to current_user.access_role_admin? ? admin_root_path : account_path
  rescue ActiveRecord::RecordInvalid => error
    @profile.errors.add(:base, error.message) unless error.record == @profile
    render :edit, status: :unprocessable_content
  end

  private

  def prepare_profile
    @profile = current_user.profile || current_user.build_profile(display_name: current_user.name.presence || current_user.email.split("@").first)
    @contact = @profile.trusted_contacts.order(:id).first || TrustedContact.new
  end
end
