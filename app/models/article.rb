class Article < ApplicationRecord
  belongs_to :author, class_name: "User", optional: true
  has_many :article_tags, dependent: :destroy
  has_many :tags, through: :article_tags
  has_many :recommendations, dependent: :destroy
  mount_uploader :cover, ArticleCoverUploader

  attribute :content_kind, :string, default: "post"
  attribute :audience, :string, default: "both"
  attr_accessor :publication_consent

  validates :title, :body, presence: true
  validates :content_kind, inclusion: { in: %w[post myth guide] }
  validates :audience, inclusion: { in: %w[patient relative both] }
  validates :submission_status, inclusion: { in: %w[draft pending] }
  validates :publication_consent, acceptance: true, if: -> { submission_status == "pending" && submission_status_changed? }

  scope :published, -> { where("published_at <= ?", Time.current) }
end
