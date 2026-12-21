module Api
  module V1
    class ArticlesController < ApplicationController
      def index
        @articles = Article.published.includes(:tags).order(published_at: :desc, id: :desc).limit(12)
      end
    end
  end
end
