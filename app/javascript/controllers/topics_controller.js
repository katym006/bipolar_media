import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  connect() {
    const current = this.element.querySelector(".polar-tag--pressed")
    if (!current) return
    const row = this.element.getBoundingClientRect()
    const tag = current.getBoundingClientRect()
    if (tag.right > row.right || tag.left < row.left) {
      this.element.scrollLeft += tag.left - row.left - (row.width - tag.width) / 2
    }
  }
}
