import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  outside(event) {
    if (!this.element.contains(event.target)) this.element.open = false
  }

  close(event) {
    if (!this.element.open) return
    this.element.open = false
    if (event.type === "keydown") this.element.querySelector("summary").focus()
  }
}
