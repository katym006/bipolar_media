import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  connect() {
    if (document.documentElement.hasAttribute("data-turbo-preview")) return
    if (window.matchMedia("(prefers-reduced-motion: reduce)").matches) return
    if (typeof this.element.showModal !== "function") return

    this.element.showModal()
    this.timeout = window.setTimeout(() => this.dismiss(), 3000)
  }

  disconnect() {
    this.dismiss()
  }

  dismiss() {
    window.clearTimeout(this.timeout)
    if (this.element.open) this.element.close()
  }
}
