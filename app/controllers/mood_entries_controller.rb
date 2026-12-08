class MoodEntriesController < ApplicationController
  before_action :authenticate_user!
  before_action :set_profile
  before_action :set_mood_entry, only: %i[show edit update destroy]

  def index
    @mood_entry = @profile.mood_entries.new(entry_date: Date.current, mood_level: 5, anxiety_level: 3, sleep_hours: 8, energy_level: 5)
    load_history
  end

  def show
    authorize! :read, @mood_entry
  end

  def new
    @mood_entry = @profile.mood_entries.new(entry_date: Date.current, mood_level: 5, anxiety_level: 3, sleep_hours: 8, energy_level: 5)
    authorize! :create, @mood_entry
  end

  def create
    @mood_entry = @profile.mood_entries.new(mood_entry_params)
    @mood_entry.energy_level ||= 5
    authorize! :create, @mood_entry
    if @mood_entry.save
      redirect_to mood_entries_path, notice: "Запись сохранена."
    else
      load_history
      render :index, status: :unprocessable_content
    end
  end

  def edit
    authorize! :update, @mood_entry
  end

  def update
    authorize! :update, @mood_entry
    if @mood_entry.update(mood_entry_params)
      redirect_to mood_entries_path, notice: "Запись обновлена."
    else
      render :edit, status: :unprocessable_content
    end
  end

  def destroy
    authorize! :destroy, @mood_entry
    @mood_entry.destroy!
    redirect_to mood_entries_path, notice: "Запись удалена."
  end

  private

  def load_history
    @mood_entries = @profile.mood_entries.order(entry_date: :desc)
    @more_entries = @mood_entries.count > 2
    @mood_entries = @mood_entries.limit(2) unless params[:all] == "1"
  end

  def set_profile
    @profile = current_user.profile || current_user.create_profile!(display_name: current_user.name.presence || current_user.email.split("@").first)
  end

  def set_mood_entry
    @mood_entry = @profile.mood_entries.find(params[:id])
  end

  def mood_entry_params
    params.require(:mood_entry).permit(:entry_date, :mood_level, :anxiety_level, :energy_level, :sleep_hours, :emotions, :note)
  end
end
