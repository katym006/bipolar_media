class ScreeningTestsController < ApplicationController
  include Paginatable

  before_action :authenticate_user!, except: %i[index show take complete]
  before_action :set_screening_test, only: %i[show edit update destroy take complete]

  def index
    screening_tests = ScreeningTest.published.includes(:test_questions).order(created_at: :desc, id: :asc)

    query = params[:q].to_s.strip
    if query.present?
      pattern = "%#{ScreeningTest.sanitize_sql_like(query)}%"
      screening_tests = screening_tests.where(
        "screening_tests.title LIKE :query OR screening_tests.description LIKE :query OR screening_tests.short_name LIKE :query",
        query: pattern
      )
    end

    if %w[screening self_check].include?(params[:kind])
      screening_tests = screening_tests.where(kind: params[:kind])
    end

    if %w[depression mania anxiety].include?(params[:category])
      screening_tests = screening_tests.where("category LIKE ?", "%#{params[:category]}%")
    end
    @screening_tests = paginate(screening_tests, per_page: 4)
  end

  def show
    @questions = @screening_test.test_questions.order(:position).to_a
  end

  def take
    @questions = @screening_test.test_questions.order(:position).to_a
    redirect_to @screening_test unless @screening_test.ready_to_take?(@questions)
  end

  def complete
    @questions = @screening_test.test_questions.order(:position).to_a
    return redirect_to @screening_test unless @screening_test.ready_to_take?(@questions)

    raw_answers = params[:answers]
    @answers = if raw_answers.is_a?(ActionController::Parameters)
      raw_answers.permit(*@questions.map { |question| question.id.to_s }).to_h
    else
      {}
    end

    valid = @questions.all? do |question|
      allowed = question.response_options.each_index.map(&:to_s)
      allowed.include?(@answers[question.id.to_s])
    end
    unless valid
      flash.now[:alert] = "Ответьте на все вопросы."
      return render :take, status: :unprocessable_content
    end

    if @screening_test.asrm?
      @score = AsrmScore.call(@questions.map { |question| @answers.fetch(question.id.to_s).to_i })
      @related_article = Article.published.find_by(slug: "early-signs")
    end

    if user_signed_in?
      current_user.test_attempts.create!(screening_test: @screening_test, answers: @answers, score: @score, completed_at: Time.current)
    end
  end

  def new
    @screening_test = ScreeningTest.new
    authorize! :create, @screening_test
  end

  def create
    @screening_test = ScreeningTest.new(screening_test_params)
    authorize! :create, @screening_test

    @screening_test.publication_status = publication_status
    params.dig(:screening_test, :questions).to_s.lines.map(&:strip).reject(&:blank?).each_with_index do |text, index|
      @screening_test.test_questions.build(text: text, position: index + 1)
    end
    if @screening_test.save
      redirect_to admin_root_path(section: "tests"), notice: "Тест создан.", status: :see_other
    else
      render :new, status: :unprocessable_entity
    end
  end

  def edit
    authorize! :update, @screening_test
  end

  def update
    authorize! :update, @screening_test

    @screening_test.publication_status = publication_status if params[:publication_action].present?
    if @screening_test.update(screening_test_params)
      redirect_to admin_root_path(section: "tests"), notice: "Тест обновлён.", status: :see_other
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    authorize! :destroy, @screening_test
    # Keep completed attempts and their original questions intact.
    if @screening_test.test_attempts.exists?
      @screening_test.update!(publication_status: "deleted")
    else
      @screening_test.destroy!
    end
    redirect_to admin_root_path(section: "tests"), notice: "Тест удалён.", status: :see_other
  end

  private

  def set_screening_test
    scope = current_user&.access_role_admin? ? ScreeningTest.available : ScreeningTest.published
    @screening_test = scope.find(params[:id])
  end

  def publication_status
    { "draft" => "draft", "submit" => "pending", "publish" => "published" }.fetch(params[:publication_action], "draft")
  end

  def screening_test_params
    params.require(:screening_test).permit(:title, :description, :kind)
  end
end
