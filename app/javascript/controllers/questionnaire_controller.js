import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["question", "number", "bar", "back", "next", "finish"]

  connect() {
    const unanswered = this.questionTargets.findIndex(question => !question.querySelector(":checked"))
    this.index = Math.max(0, unanswered)
    this.show()
  }

  show(focus = false) {
    this.questionTargets.forEach((question, i) => {
      question.hidden = question.disabled = i !== this.index
    })
    this.numberTarget.textContent = this.index + 1
    this.barTarget.value = this.index + 1
    this.backTarget.hidden = this.index === 0
    this.nextTarget.hidden = this.index === this.questionTargets.length - 1
    this.finishTarget.hidden = !this.nextTarget.hidden
    this.refresh()
    if (focus) this.questionTargets[this.index].querySelector("legend").focus()
  }

  refresh() {
    const answered = this.questionTargets[this.index].querySelector(":checked")
    this.nextTarget.disabled = this.finishTarget.disabled = !answered
  }

  next() {
    if (this.nextTarget.disabled || this.nextTarget.hidden) return
    this.index++
    this.show(true)
  }

  back() {
    this.index = Math.max(0, this.index - 1)
    this.show(true)
  }

  submit(event) {
    if (!this.nextTarget.hidden || this.finishTarget.disabled) {
      event.preventDefault()
      this.next()
      return
    }
    // Include previous steps in the normal Rails form submission.
    this.questionTargets.forEach(question => { question.disabled = false })
  }
}
