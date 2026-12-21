json.array! @articles do |article|
  json.extract! article, :id, :title, :summary, :audience
  json.path article_path(article)
  json.tags article.tags.map(&:name)
  cover = article.cover.presence&.url || article.editorial_cover_asset
  json.cover_url(image_path(cover)) if cover
end
