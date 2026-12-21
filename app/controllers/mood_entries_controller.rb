class MoodEntriesController < ApplicationController
  before_action :authenticate_user!
  before_action :set_profile
  before_action :set_mood_entry, only: %i[show edit update destroy]

  def index
    @date = flash[:entry_date] ? Date.iso8601(flash[:entry_date]) : selected_date
    @entries = @profile.mood_entries.where(entry_date: @date.all_month).index_by(&:entry_date)
    @entry = @entries[@date]
  end

  def show
    authorize! :read, @mood_entry
  end

  def new
    @mood_entry = @profile.mood_entries.new(entry_date: selected_date, scale_max: 5, mood_level: 2, anxiety_level: 2, sleep_hours: 8, energy_level: 2)
    authorize! :create, @mood_entry
  end

  def create
    @mood_entry = @profile.mood_entries.new(mood_entry_params.merge(scale_max: 5))
    @mood_entry.energy_level ||= 5
    authorize! :create, @mood_entry
    if @mood_entry.save
      flash[:entry_date] = @mood_entry.entry_date.iso8601
      flash[:saved] = "Запись сохранена."
      flash[:saved_detail] = deliver_mood_share if @mood_entry.share_requested?
      redirect_to mood_entries_path
    else
      render :new, status: :unprocessable_content
    end
  end

  def edit
    authorize! :update, @mood_entry
  end

  def update
    authorize! :update, @mood_entry
    if @mood_entry.update(mood_entry_params)
      flash[:saved] = "Изменения сохранены."
      flash[:entry_date] = @mood_entry.entry_date.iso8601
      redirect_to mood_entries_path
    else
      render :edit, status: :unprocessable_content
    end
  end

  def destroy
    authorize! :destroy, @mood_entry
    @mood_entry.destroy!
    flash[:saved] = "Запись удалена."
    redirect_to mood_entries_path(date: @mood_entry.entry_date.iso8601), status: :see_other
  end

  private

  def deliver_mood_share
    recipient = trusted_contact_email
    if recipient.blank?
      return "Письмо не отправлено. Добавьте почту близкого в настройках профиля."
    end

    unless ActionMailer::Base.perform_deliveries
      return "Письмо не отправлено: почта пока недоступна."
    end

    MoodShareMailer.with(entry: @mood_entry, recipient: recipient).shared_mood.deliver_now
    "Письмо близкому отправлено."
  rescue StandardError => error
    Rails.logger.warn("Polar mood share delivery failed (#{error.class})")
    "Не удалось отправить письмо близкому."
  end

  def trusted_contact_email
    email = @profile.trusted_contacts.order(:id).first&.email.to_s.strip
    email if URI::MailTo::EMAIL_REGEXP.match?(email)
  end
  helper_method :trusted_contact_email

  def selected_date
    date = Date.iso8601(params[:date].to_s)
    date.year.between?(1, 9999) ? date : Date.current
  rescue Date::Error
    Date.current
  end

  def set_profile
    @profile = current_user.profile || current_user.create_profile!(display_name: current_user.name.presence || current_user.email.split("@").first)
  end

  def set_mood_entry
    @mood_entry = @profile.mood_entries.find(params[:id])
  end

  def mood_entry_params
    fields = %i[entry_date mood_level anxiety_level energy_level sleep_hours emotions note]
    fields << :share_requested if action_name == "create" && !current_user.access_role_admin?
    params.require(:mood_entry).permit(*fields)
  end
end
