class ArticlesController < ApplicationController
  include Paginatable
  before_action :authenticate_user!, except: %i[index show]
  before_action :set_article, only: %i[show edit update destroy]

  def index
    articles = Article.published.includes(:tags).order(published_at: :desc, id: :desc)
    @tags = Tag.order(:id)
    query = params[:q].to_s.strip
    if query.present?
      pattern = "%#{Article.sanitize_sql_like(query)}%"
      articles = articles.where("articles.title LIKE :query OR articles.summary LIKE :query OR articles.body LIKE :query", query: pattern)
    end
    articles = articles.where(audience: params[:audience]) if %w[patient relative both].include?(params[:audience])
    articles = articles.where(content_kind: params[:content_kind]) if %w[post myth guide].include?(params[:content_kind])
    articles = articles.where(id: ArticleTag.where(tag_id: params[:tag]).select(:article_id)) if params[:tag].present?
    @articles = paginate(articles, per_page: 4)
  end

  def show
    authorize! :read, @article
  end

  def new
    @article = Article.new(content_kind: "post", audience: "both")
    authorize! :create, @article
  end

  def create
    @article = current_user.articles.new(article_params)
    authorize! :create, @article
    save_article(:new)
  end

  def edit
    authorize! :update, @article
  end

  def update
    authorize! :update, @article
    @article.assign_attributes(article_params)
    save_article(:edit)
  end

  def destroy
    authorize! :destroy, @article
    @article.destroy!
    redirect_to articles_path, notice: "Публикация удалена"
  end

  private

  def save_article(template)
    @article.submission_status = params[:publication_action] == "submit" ? "pending" : "draft"
    if @article.save
      redirect_to account_path, notice: @article.submission_status == "pending" ? "Публикация отправлена на модерацию." : "Черновик сохранён."
    else
      render template, status: :unprocessable_content
    end
  end

  def set_article
    @article = Article.find(params[:id])
  end

  def article_params
    attributes = params.require(:article).permit(:title, :summary, :body, :content_kind, :audience, :cover, :publication_consent, tag_ids: [])
    attributes[:published_at] = params[:article][:published_at] if current_user.access_role_editor? || current_user.access_role_admin?
    attributes
  end
end
