import { Controller } from "@hotwired/stimulus"
export default class extends Controller {
  static targets = ["status"]
  async copy() {
    try { await navigator.clipboard.writeText(window.location.href); this.statusTarget.textContent = "Ссылка скопирована" }
    catch { this.statusTarget.textContent = "Скопируйте адрес страницы из адресной строки" }
  }
}
