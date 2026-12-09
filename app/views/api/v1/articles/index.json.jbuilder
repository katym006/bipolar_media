json.array! @articles do |article|
  json.extract! article, :id, :title, :summary, :audience
  json.path article_path(article)
end
