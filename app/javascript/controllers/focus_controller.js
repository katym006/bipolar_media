import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  keyboard() { this.element.classList.remove("using-pointer") }
  pointer() { this.element.classList.add("using-pointer") }
}
