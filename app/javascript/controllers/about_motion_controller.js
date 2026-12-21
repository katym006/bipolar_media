import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["ring"]

  connect() {
    this.reduced = matchMedia("(prefers-reduced-motion: reduce)")
    this.reduced.addEventListener("change", this.schedule)
    window.addEventListener("scroll", this.schedule, { passive: true })
    this.resize = new ResizeObserver(this.schedule)
    this.resize.observe(this.element)
    this.schedule()
  }

  schedule = () => {
    this.frame ||= requestAnimationFrame(() => {
      this.frame = null
      const ring = this.ringTarget
      if (this.reduced.matches) {
        ring.style.removeProperty("--ring-x")
        ring.style.removeProperty("transform")
        return
      }
      const block = ring.parentElement.getBoundingClientRect()
      const progress = Math.max(0, Math.min(1, (innerHeight - block.bottom) / (innerHeight - ring.offsetWidth)))
      const x = progress * (block.width - ring.offsetWidth)
      ring.style.setProperty("--ring-x", "0px")
      ring.style.transform = `translateX(${x}px) rotate(${2 * x / ring.offsetWidth}rad)`
    })
  }

  disconnect() {
    this.reduced.removeEventListener("change", this.schedule)
    window.removeEventListener("scroll", this.schedule)
    this.resize.disconnect()
    cancelAnimationFrame(this.frame)
    this.frame = null
  }
}
