class MoodShareMailer < ApplicationMailer
  def shared_mood
    @entry = params.fetch(:entry)
    @sender_name = @entry.profile.display_name
    @support_tip = support_tip(@entry)

    mail(to: params.fetch(:recipient), subject: "Самочувствие близкого · Polar")
  end

  private

  def support_tip(entry)
    # These are cues for choosing a message, not clinical thresholds.
    if entry.anxiety_level && entry.anxiety_level >= entry.scale_max * 0.8
      "Напишите: «Я рядом. Хочешь поговорить или лучше, если я напишу чуть позже?» Если близкий захочет рассказать, выслушайте в его темпе."
    elsif entry.mood_level && entry.mood_level <= entry.scale_max * 0.4
      "Скажите, что вы рядом, и предложите что-то конкретное: принести ужин или вместе прогуляться. Пусть близкий сам решит, нужна ли помощь."
    elsif entry.energy_level && entry.energy_level <= entry.scale_max * 0.4
      "Предложите взять на себя одно небольшое дело: зайти за продуктами или помочь с ужином. Можно написать: «Если сил на разговор нет, отвечать сразу не нужно»."
    else
      "Можно просто написать: «Спасибо, что делишься. Как у тебя прошёл день?» Если близкий захочет поговорить, дайте ему выбрать, о чём и когда."
    end
  end
end
