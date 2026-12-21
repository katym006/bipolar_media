module ArticlesHelper
  def editorial_article_body(article)
    blocks = article.body.to_s.split(/\r?\n\s*\r?\n/)
    safe_join(blocks.map { |block| editorial_block(block, article.editorial_sources.size) })
  end

  def editorial_source_url(value)
    uri = URI.parse(value.to_s)
    uri.to_s if uri.is_a?(URI::HTTPS) && uri.host.present? && uri.userinfo.nil?
  rescue URI::InvalidURIError
    nil
  end

  private

  def editorial_block(block, source_count)
    lines = block.lines.map(&:strip)
    if lines.size == 1 && lines.first.start_with?("## ")
      tag.h2(editorial_inline(lines.first.delete_prefix("## "), source_count))
    elsif lines.all? { |line| line.start_with?("- ") }
      tag.ul(safe_join(lines.map { |line| tag.li(editorial_inline(line.delete_prefix("- "), source_count)) }))
    elsif lines.all? { |line| line.start_with?("> ") }
      tag.aside(editorial_inline(lines.map { |line| line.delete_prefix("> ") }.join(" "), source_count), class: "pm-notice")
    else
      tag.p(editorial_inline(lines.join(" "), source_count))
    end
  end

  def editorial_inline(text, source_count)
    # Only the emphasis and reference forms used by db/content/polar_articles.yml.
    # All other text is escaped by safe_join, including pasted HTML.
    chunks = text.split(/(\*\*[^*]+\*\*|\[\d+(?:(?:,\s*|–|-)\d+)*\])/)
    safe_join(chunks.map do |chunk|
      if chunk.start_with?("**") && chunk.end_with?("**")
        tag.strong(chunk[2...-2])
      elsif (match = /\A\[(\d+).*\]\z/.match(chunk)) && match[1].to_i.between?(1, source_count)
        link_to(chunk, "#source-#{match[1]}", class: "pm-article__reference", data: { turbo: false })
      else
        chunk
      end
    end)
  end
end
