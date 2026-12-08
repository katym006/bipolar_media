import { Controller } from "@hotwired/stimulus"
export default class extends Controller {
  static targets = ["input", "toggle"]
  toggle() {
    const shown = this.inputTarget.type === "password"
    this.inputTarget.type = shown ? "text" : "password"
    this.toggleTarget.setAttribute("aria-label", shown ? "Скрыть пароль" : "Показать пароль")
    this.toggleTarget.setAttribute("aria-pressed", String(shown))
  }
}
