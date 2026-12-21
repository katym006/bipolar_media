namespace :polar do
  desc "Import Polar editorial articles as unpublished drafts assigned to the specified admin or editor"
  task import_articles: :environment do
    author = User.find_by!(email: ENV.fetch("POLAR_EDITOR_EMAIL"))
    abort "POLAR_EDITOR_EMAIL must belong to an admin or editor" unless author.access_role_admin? || author.access_role_editor?

    EditorialArticleImport.call(author: author).each { |article| puts article.slug }
  end
end

namespace :polar do
  desc "Load the approved local ASRM preview without replacing existing questions"
  task import_asrm: :environment do
    abort "Local preview only" unless Rails.env.development?
    questions = AsrmScore.questions

    ScreeningTest.transaction do
      test = ScreeningTest.find_or_initialize_by(short_name: "ASRM")
      abort "ASRM already has questions; edit them after reviewing saved attempts" if test.test_questions.exists?

      test.update!(title: "Шкала самооценки мании", description: "Оценка признаков за последние 7 дней", kind: "screening", category: "mania")
      questions.each_with_index do |item, index|
        test.test_questions.create!(position: index + 1, text: item.fetch("text"), answer_options: item.fetch("options"))
      end
    end
  end
end
