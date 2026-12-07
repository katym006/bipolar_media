require "application_system_test_case"

class PolarMiniTest < ApplicationSystemTestCase
  setup do
    @previous_forgery_protection = ActionController::Base.allow_forgery_protection
    ActionController::Base.allow_forgery_protection = true
  end

  teardown do
    ActionController::Base.allow_forgery_protection = @previous_forgery_protection
  end

  test "an unsigned visitor cannot save a mood entry from the mobile demo" do
    visit "/polar-mini/index.html"

    assert_selector "h1", text: "Как вы сегодня?"
    fill_in "Настроение", with: 5
    fill_in "Энергия", with: 6
    fill_in "Сон, в часах", with: 8

    assert_no_difference "MoodEntry.count" do
      click_button "Сохранить запись"
      assert_text "Сначала войдите в Polar"
      assert_text "Ответ Rails API: 401"
    end
  end
end
