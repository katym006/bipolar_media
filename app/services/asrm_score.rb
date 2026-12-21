class AsrmScore
  QUESTION_COUNT = 5
  ITEM_RANGE = (0..4)
  MAXIMUM = QUESTION_COUNT * ITEM_RANGE.max
  THRESHOLD = 6

  # Polar requires all five answers; it does not prorate a partial response.
  # Altman et al. (1997): https://pubmed.ncbi.nlm.nih.gov/9359982/
  def self.questions
    YAML.safe_load_file(Rails.root.join("db/content/polar_asrm_preview.yml")).fetch("questions")
  end

  def self.matches?(items)
    items.size == QUESTION_COUNT && items.zip(questions).each_with_index.all? do |(question, expected), index|
      question.position == index + 1 && question.text == expected.fetch("text") &&
        question.answer_options == expected.fetch("options")
    end
  end

  def self.call(answers)
    return unless answers.size == QUESTION_COUNT
    return unless answers.all? { |answer| answer.is_a?(Integer) && ITEM_RANGE.cover?(answer) }

    answers.sum
  end
end
