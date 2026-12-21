class HomeController < ApplicationController
  def index
    readable_articles = Article.published
    @sleep_article = readable_articles.find_by(slug: "sleep-and-bipolar") || readable_articles.find_by(title: [
      "Почему сон очень важен и как его правильно наладить",
      "Почему сон очень важен \nи как его правильно наладить",
      "Почему важен режим сна"
    ])
    @episode_article = readable_articles.find_by(slug: "early-signs") || readable_articles.find_by(title: "Как заметить приближение нового эпизода")
    render layout: "home"
  end

  def about
    render layout: "polar"
  end

  def style_guide
    render layout: false
  end
end
