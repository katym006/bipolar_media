import { Controller } from "@hotwired/stimulus"

// The diagonal in the original Figma SVG runs from (0, 0) to (1438.98, 78.6806).
const SOURCE = { width: 1475.23, height: 912.809, edgeX: 1438.98, edgeY: 78.6806 }
const RING_PROPERTIES = ["--ring-x", "--ring-y", "--ring-turn"]

export default class extends Controller {
  static targets = ["about", "art", "seam", "upperRing", "lowerRing", "reveal"]

  connect() {
    this.preference = window.matchMedia("(prefers-reduced-motion: reduce)")
    this.motionListeners = new AbortController()
    const { signal } = this.motionListeners
    window.addEventListener("scroll", this.schedule, { passive: true, signal })
    window.addEventListener("resize", this.measure, { passive: true, signal })
    window.addEventListener("pageshow", this.measure, { signal })
    this.preference.addEventListener("change", this.configure, { signal })
    if ("ResizeObserver" in window) {
      this.sizeObserver = new ResizeObserver(this.measure)
      this.sizeObserver.observe(this.aboutTarget)
    }
    document.fonts?.ready.then(() => {
      if (!signal.aborted) this.measure()
    })
    this.configure()
  }

  disconnect() {
    this.motionListeners.abort()
    this.sizeObserver?.disconnect()
    this.reset()
  }

  reset() {
    this.stop()
    this.revealTargets.forEach(target => target.classList.remove("polar-reveal"))
    this.seamTarget.hidden = true
    this.seamTarget.style.removeProperty("clip-path")
    this.aboutTarget.classList.remove("about--extended")
  }

  stop() {
    this.revealObserver?.disconnect()
    if (this.frame) cancelAnimationFrame(this.frame)
    this.frame = null
    this.paths = []
    for (const ring of [this.upperRingTarget, this.lowerRingTarget]) {
      RING_PROPERTIES.forEach(property => ring.style.removeProperty(property))
    }
  }

  configure = () => {
    this.stop()
    this.measure()
    if (this.preference.matches || !("IntersectionObserver" in window)) return

    this.revealObserver = new IntersectionObserver(entries => {
      for (const { target, isIntersecting } of entries) {
        if (!isIntersecting) continue
        this.revealObserver.unobserve(target)
        if (!target.matches(":focus-within")) target.classList.add("polar-reveal")
      }
    }, { threshold: 0.12 })
    this.revealTargets.forEach(target => this.revealObserver.observe(target))
  }

  measure = () => {
    const bounds = this.aboutTarget.getBoundingClientRect()
    const art = this.artTarget.getBoundingClientRect()
    const offsetX = art.left - bounds.left
    const offsetY = art.top - bounds.top
    const edgeX = art.width * SOURCE.edgeX / SOURCE.width
    const edgeY = art.height * SOURCE.edgeY / SOURCE.height
    const slope = edgeY / (edgeX || SOURCE.edgeX)
    const seam = x => offsetY + slope * (x - offsetX)
    const needsExtension = offsetX > 0.1 || offsetX + edgeX < bounds.width - 0.1
    this.seamTarget.hidden = !needsExtension
    this.aboutTarget.classList.toggle("about--extended", needsExtension)
    if (needsExtension) {
      this.seamTarget.style.clipPath =
        `polygon(0 ${seam(0)}px, 100% ${seam(bounds.width)}px, 100% 100%, 0 100%)`
    }

    if (this.preference.matches) return

    const documentTop = bounds.top + window.scrollY
    const viewport = window.innerHeight
    this.paths = [
      { node: this.upperRingTarget, reverse: true },
      { node: this.lowerRingTarget, reverse: false }
    ].map(({ node, reverse }) => {
      const width = node.offsetWidth
      const radius = width / 2
      const limit = Math.max(0, bounds.width - width)
      const from = reverse ? limit : 0
      const to = reverse ? 0 : limit
      const base = getComputedStyle(node)
      const baseX = parseFloat(base.left) || 0
      const baseY = parseFloat(base.top) || 0
      // Perpendicular distance from the ring center to the slope equals its outside radius.
      const ringTop = x => reverse
        ? seam(x + radius) - radius * (1 + Math.hypot(1, slope))
        : bounds.height - width
      const enter = documentTop + ringTop(from) + radius
      const exit = documentTop + ringTop(to) + radius
      const start = Math.max(0, enter - viewport * 0.86)
      const end = Math.max(start + 1, exit - Math.min(viewport * 0.2, Math.max(0, exit - start) * 0.36))
      return { node, from, to, start, end, baseX, baseY, radius, ringTop, reverse }
    }).filter(({ radius }) => radius > 0)
    this.schedule()
  }

  schedule = () => {
    if (!this.frame && !this.preference.matches) this.frame = requestAnimationFrame(this.paint)
  }

  paint = () => {
    this.frame = null
    for (const { node, from, to, start, end, baseX, baseY, radius, ringTop, reverse } of this.paths) {
      const progress = Math.min(1, Math.max(0, (window.scrollY - start) / (end - start)))
      const x = from + (to - from) * progress
      const y = reverse ? ringTop(x) - baseY : 0
      const turn = (x - from) / radius * 180 / Math.PI
      node.style.setProperty("--ring-x", `${(x - baseX).toFixed(2)}px`)
      node.style.setProperty("--ring-y", `${y.toFixed(2)}px`)
      node.style.setProperty("--ring-turn", `${turn.toFixed(2)}deg`)
    }
  }
}
