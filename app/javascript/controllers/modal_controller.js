import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["dialog"]
  static values = { auto: Boolean }

  connect() {
    if (this.autoValue) this.open()
  }

  open() { this.dialogTarget.showModal() }
  close() { this.dialogTarget.close() }

  beforeCache() {
    this.close()
    if (this.autoValue) this.element.remove()
  }
}
