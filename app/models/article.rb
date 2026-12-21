class Article < ApplicationRecord
  EDITORIAL_COVERS = {
    "sleep-and-bipolar" => "polar/sleep.png",
    "early-signs" => "polar/episode.png",
    "lamotrigine" => "polar/lamotrigine.webp",
    "mania-aggression" => "polar/mania-aggression.webp"
  }.freeze

  belongs_to :author, class_name: "User", optional: true
  has_many :article_tags, dependent: :destroy
  has_many :tags, through: :article_tags
  has_many :recommendations, dependent: :destroy
  mount_uploader :cover, ArticleCoverUploader

  attribute :content_kind, :string, default: "post"
  attribute :audience, :string, default: "both"
  attr_accessor :publication_consent

  def cover_choice
    EDITORIAL_COVERS.key(editorial_cover_asset)
  end

  def cover_choice=(key)
    return unless EDITORIAL_COVERS.key?(key)

    self.editorial_metadata = editorial_metadata.merge("cover_asset" => EDITORIAL_COVERS.fetch(key))
  end

  validates :title, :body, presence: true
  validates :content_kind, inclusion: { in: %w[post myth guide] }
  validates :audience, inclusion: { in: %w[patient relative both] }
  validates :submission_status, inclusion: { in: %w[draft pending] }
  validates :publication_consent, acceptance: true, if: -> { submission_status == "pending" && submission_status_changed? }

  validates :slug, uniqueness: true, format: { with: /\A[a-z][a-z0-9]*(?:-[a-z0-9]+)*\z/ }, allow_nil: true

  def to_param
    slug.presence || super
  end

  def editorial?
    slug.present? && editorial_metadata.present?
  end

  def editorial_cover_asset
    editorial_metadata["cover_asset"].presence || EDITORIAL_COVERS[slug]
  end

  def editorial_sources
    editorial_metadata.fetch("sources", [])
  end

  def related_articles
    order = editorial_metadata.fetch("related", [])
    index = Article.published.where(slug: order).index_by(&:slug)
    order.filter_map { |slug| index[slug] }
  end

  scope :published, -> { where("published_at <= ?", Time.current) }
end
