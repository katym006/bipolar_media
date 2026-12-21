import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["input", "display", "button"]

  connect() {
    this.buttonTarget.hidden = false
    this.refresh()
  }

  refresh() {
    const value = this.inputTarget.value
    this.displayTarget.textContent = value.split("-").reverse().join(".")
    this.displayTarget.hidden = !value
    this.inputTarget.classList.toggle("pm-date-hidden", !!value)
    this.inputTarget.tabIndex = value ? -1 : 0
  }

  open() {
    const input = this.inputTarget
    if (input.showPicker) {
      try { input.showPicker(); return } catch {}
    }
    input.classList.remove("pm-date-hidden")
    input.tabIndex = 0
    this.displayTarget.hidden = true
    input.focus()
  }
}
