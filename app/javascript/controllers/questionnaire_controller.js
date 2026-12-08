import { Controller } from "@hotwired/stimulus"
export default class extends Controller {
  static targets = ["question", "number", "bar", "back", "next", "finish"]
  connect() { this.index = 0; this.show() }
  show(focus = false) {
    this.questionTargets.forEach((question, i) => { question.hidden = i !== this.index; question.disabled = i !== this.index })
    this.numberTarget.textContent = this.index + 1
    this.barTarget.value = this.index + 1
    this.backTarget.hidden = this.index === 0
    this.nextTarget.hidden = this.index === this.questionTargets.length - 1
    this.finishTarget.hidden = !this.nextTarget.hidden
    if (focus) this.questionTargets[this.index].querySelector("legend").focus()
  }
  valid() { return this.questionTargets[this.index].querySelector("input").reportValidity() }
  next() { if (this.valid()) { this.index++; this.show(true) } }
  back() { this.index = Math.max(0, this.index - 1); this.show(true) }
  submit(event) {
    if (!this.valid()) { event.preventDefault(); return }
    this.questionTargets.forEach(question => { question.disabled = false })
  }
}
