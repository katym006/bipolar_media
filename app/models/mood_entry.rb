class MoodEntry < ApplicationRecord
  belongs_to :profile

  validates :scale_max, inclusion: { in: [ 5, 10 ] }
  validates :mood_level, :energy_level, :anxiety_level,
            inclusion: { in: 1..5 }, if: -> { scale_max == 5 }

  validates :entry_date, presence: true,
                       uniqueness: { scope: :profile_id }
  validates :mood_level, :energy_level,
          numericality: { only_integer: true }
  validates :mood_level, :energy_level, numericality: { greater_than_or_equal_to: 0, less_than_or_equal_to: 10 }
  validates :anxiety_level, numericality: { only_integer: true, greater_than_or_equal_to: 0, less_than_or_equal_to: 10 }, allow_nil: true
  validates :sleep_hours,
          numericality: {
            greater_than_or_equal_to: 0,
            less_than_or_equal_to: 24
          }
end
