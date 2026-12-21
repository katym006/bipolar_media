module Admin
  class DashboardController < BaseController
    layout "polar"
    include Paginatable

    def show
      @section = { "articles" => :article, "tests" => :tests }.fetch(params[:section], :account)
      return if @section == :account

      collection = @section == :tests ? ScreeningTest.available : Article.includes(:author)
      @pending = if @section == :tests
        collection.where(publication_status: "pending")
      else
        collection.where(published_at: nil, submission_status: "pending")
      end
      @records = paginate(collection.order(created_at: :desc, id: :desc))
    end

    def publish_article
      article = Article.find(params[:id])
      article.update!(published_at: Time.current, submission_status: "draft") unless article.published_at? && article.published_at <= Time.current
      redirect_to admin_root_path(section: "articles"), notice: "Публикация размещена.", status: :see_other
    end

    def publish_test
      test = ScreeningTest.available.find(params[:id])
      test.update!(publication_status: "published")
      redirect_to admin_root_path(section: "tests"), notice: "Тест опубликован.", status: :see_other
    end
  end
end
