class ScreeningTest < ApplicationRecord
  def response_options
    answer_options.presence || [ "Нет", "Да" ]
  end
    has_many :test_questions, dependent: :destroy
has_many :test_attempts, dependent: :restrict_with_error

validates :title, presence: true
validates :kind, inclusion: { in: %w[screening self_check] }
end
