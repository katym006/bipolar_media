class EditorialArticleImport
  def self.call(author:, path: Rails.root.join("db/content/polar_articles.yml"))
    data = YAML.safe_load_file(path)
    raise ArgumentError, "Not a draft editorial collection" unless data.fetch("schema_version") == 1 && data.dig("defaults", "status") == "draft"

    Article.transaction do
      data.fetch("articles").map do |entry|
        Article.find_or_create_by!(slug: entry.fetch("slug")) do |article|
          article.assign_attributes(
            title: entry.fetch("title"), summary: entry.fetch("summary"), body: entry.fetch("body"),
            author: author, content_kind: "guide", audience: entry.fetch("slug") == "mania-aggression" ? "relative" : "both",
            publication_consent: false, expert_reviewed: false,
            editorial_metadata: {
              "sources" => entry.fetch("sources"), "related" => entry.fetch("related"),
              "disclaimer" => data.fetch("defaults").fetch("disclaimer")
            }
          )
          article.tags = entry.fetch("tags").map { |name| Tag.find_or_create_by!(name: name) }
        end
      end
    end
  end
end
