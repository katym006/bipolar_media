import { Controller } from "@hotwired/stimulus"
export default class extends Controller {
  static targets = ["title", "summary", "body", "preview", "previewTitle", "previewSummary", "previewBody", "consent", "rules", "file", "image"]
  preview() {
    this.previewTitleTarget.textContent = this.titleTarget.value || "Без заголовка"
    this.previewSummaryTarget.textContent = this.summaryTarget.value
    this.previewBodyTarget.textContent = this.bodyTarget.value
    this.previewTarget.showModal()
  }
  close() { this.previewTarget.close() }
  rules() { this.rulesTarget.showModal() }
  closeRules() { this.rulesTarget.close() }
  clearConsent() { this.consentTarget.setCustomValidity("") }
  validateConsent(event) {
    this.consentTarget.setCustomValidity(this.consentTarget.checked ? "" : "Подтвердите согласие с правилами публикации")
    if (!this.consentTarget.reportValidity()) event.preventDefault()
  }
  image() {
    if (this.imageUrl) URL.revokeObjectURL(this.imageUrl)
    const file = this.fileTarget.files[0]
    this.fileTarget.setCustomValidity(file && (!["image/jpeg","image/png"].includes(file.type) || file.size > 10 * 1024 * 1024) ? "Выберите JPG или PNG размером до 10 МБ" : "")
    this.imageTarget.hidden = !file || !this.fileTarget.reportValidity()
    if (!this.imageTarget.hidden) { this.imageUrl = URL.createObjectURL(file); this.imageTarget.src = this.imageUrl }
  }
  disconnect() { if (this.imageUrl) URL.revokeObjectURL(this.imageUrl) }
}
