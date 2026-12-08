import { Controller } from "@hotwired/stimulus"
export default class extends Controller {
  static targets = ["input"]
  increase() { this.inputTarget.stepUp(); this.changed() }
  decrease() { this.inputTarget.stepDown(); this.changed() }
  changed() { this.inputTarget.dispatchEvent(new Event("input", { bubbles: true })) }
}
