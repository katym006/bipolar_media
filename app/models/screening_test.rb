class ScreeningTest < ApplicationRecord
  has_many :test_questions, dependent: :destroy
  has_many :test_attempts, dependent: :restrict_with_error

  scope :available, -> { where.not(publication_status: "deleted") }
  scope :published, -> { where(publication_status: "published") }
  validates :publication_status, inclusion: { in: %w[draft pending published deleted] }

  def published?
    publication_status == "published"
  end

  validates :title, presence: true
  validates :kind, inclusion: { in: %w[screening self_check] }

  def response_options
    answer_options.presence || [ "Нет", "Да" ]
  end

  def asrm?
    short_name == "ASRM"
  end

  def ready_to_take?(questions = test_questions.order(:position))
    return questions.any? unless asrm?

    AsrmScore.matches?(questions)
  end
end
