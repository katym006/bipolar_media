import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["panel", "controls", "dot"]

  connect() {
    this.show(0)
    this.controlsTarget.hidden = false
  }

  choose({ params: { index } }) {
    this.show(index)
  }

  show(index) {
    this.panelTargets.forEach((panel, i) => { panel.hidden = i !== index })
    this.dotTargets.forEach((dot, i) => dot.setAttribute("aria-pressed", String(i === index)))
  }
}
