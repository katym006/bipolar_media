require "test_helper"

class MoodShareMailerTest < ActionMailer::TestCase
  test "a high anxiety score suggests listening without pressure" do
    assert_includes message_text(mood_level: 1, anxiety_level: 5, energy_level: 1), "лучше, если я напишу чуть позже"
  end

  test "a low mood score suggests offering concrete help" do
    assert_includes message_text(mood_level: 2), "принести ужин или вместе прогуляться"
  end

  test "a low energy score suggests offering to take over a task" do
    assert_includes message_text(energy_level: 2), "взять на себя одно небольшое дело"
  end

  test "other scores give a gentle invitation to talk without interpreting them" do
    body = message_text
    assert_includes body, "Спасибо, что делишься"
    assert_includes body, "По ним нельзя судить о состоянии в целом"
  end

  private

  def message_text(**scores)
    values = { mood_level: 4, anxiety_level: 2, energy_level: 4 }.merge(scores)
    entry = MoodEntry.new(
      profile: Profile.new(display_name: "Демо"), entry_date: Date.current,
      scale_max: 5, sleep_hours: 8, **values
    )
    MoodShareMailer.with(entry: entry, recipient: "relative@example.org").shared_mood.body.decoded
  end
end
