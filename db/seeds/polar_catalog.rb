# Catalog copy from Figma. Full licensed questions and scoring keys must be supplied
# before activating these instruments. No clinical score is inferred from mockups.
[
  [ "Опросник расстройств настроения", "Mood Disorder Questionnaire", "Выявление симптомов БАР", "depression,mania" ],
  [ "Уровень тревоги", "STAI", "Оценка уровня тревожности", "anxiety" ],
  [ "Шкала гипомании", "HCL-32", "Оценка форм гипомании в прошлом", "mania" ],
  [ "Шкала диагностики биполярного спектра", "BSDS", "Оценка признаков всего биполярного спектра", "depression,mania" ]
].each do |title, short_name, description, category|
  ScreeningTest.find_or_create_by!(short_name: short_name) do |test|
    test.title = title
    test.description = description
    test.category = category
    test.kind = "screening"
  end
end
