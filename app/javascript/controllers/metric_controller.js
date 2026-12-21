import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["slider", "tick"]

  connect() { this.change() }

  change() {
    const index = this.sliderTarget.valueAsNumber - Number(this.sliderTarget.min)
    this.element.style.setProperty("--progress", ((index + 0.5) / this.tickTargets.length * 100) + "%")
    this.tickTargets.forEach((tick, i) => tick.classList.toggle("is-current", i === index))
  }
}
