import { Controller } from "@hotwired/stimulus"

// Match a whole Russian preposition, including hyphenated ones, only before
// another word or a number. Retain the existing treatment of short conjunctions.
const shortWords = "безо?|благодаря|близ|вблизи|ввиду|вдоль|взамен|включая|вместо|вне|внутри|внутрь|вовне|вокруг|вслед|вследствие|во?|до|для|за|из-за|из-под|изо?|исключая|ко?|кроме|меж|между|мимо|на|надо?|навстречу|накануне|наперекор|наподобие|напротив|насчёт|насчет|о|обо?|около|относительно|ото?|передо?|по|подо?|позади|помимо|поперёк|поперек|после|посреди|посередине|посредством|при|про|против|путём|путем|ради|со?|сверх|свыше|сквозь|согласно|спустя|среди|у|через|и|а|но|не"
const joinWords = gap => new RegExp(
  String.raw`(?<![\p{L}\p{M}\p{N}_-])(?:${shortWords})(${gap})(?=[«„“‘"'(]*[\p{L}\p{N}])`,
  "giu"
)
const collapsedGap = joinWords(String.raw`[ \t\r\n\f]+`)
const preservedGap = joinWords(String.raw`[ \t]`)
const untouched = "script, style, svg, math, pre, code, textarea, select, input, template, [contenteditable], [data-no-typography], [data-turbo-permanent]"

export default class extends Controller {
  connect() {
    this.format()
    this.observer = new MutationObserver(records => {
      if (!records.some(({ target }) => !(target.parentElement?.closest(untouched)))) return
      this.format()
      // Ignore our own character data edits, not later Turbo or Stimulus changes.
      this.observer.takeRecords()
    })
    this.observer.observe(this.element, { subtree: true, childList: true, characterData: true })
  }

  disconnect() {
    this.observer?.disconnect()
  }

  format() {
    let run = []
    let collapse = true
    const styles = new WeakMap()
    const styleFor = element => {
      if (!styles.has(element)) styles.set(element, getComputedStyle(element))
      return styles.get(element)
    }

    const flush = () => {
      if (!run.length) return
      const value = run.map(node => node.data).join("")
      const gaps = []
      for (const match of value.matchAll(collapse ? collapsedGap : preservedGap)) {
        const start = match.index + match[0].length - match[1].length
        gaps.push({ start, end: start + match[1].length })
      }

      let offset = 0
      let gapIndex = 0
      // Keep every character in its original HTML text node; only replace spaces.
      for (const node of run) {
        if (gapIndex >= gaps.length) break
        const original = node.data
        const end = offset + original.length
        let formatted = ""
        let cursor = 0
        while (gapIndex < gaps.length && gaps[gapIndex].start < end) {
          const gap = gaps[gapIndex]
          const from = Math.max(0, gap.start - offset)
          const to = Math.min(original.length, gap.end - offset)
          formatted += original.slice(cursor, from)
          if (gap.start >= offset) formatted += "\u00a0"
          cursor = to
          if (gap.end > end) break
          gapIndex++
        }
        formatted += original.slice(cursor)
        if (formatted !== original) node.data = formatted
        offset = end
      }
      run = []
    }

    const walk = (node, parentStyle) => {
      if (node.nodeType === Node.TEXT_NODE) {
        if (!node.data) return
        const collapses = ["normal", "nowrap"].includes(parentStyle.whiteSpace)
        if (collapse !== collapses) flush()
        collapse = collapses
        run.push(node)
        return
      }

      if (node.nodeType !== Node.ELEMENT_NODE) return
      if (node.matches(untouched) || ["BR", "WBR", "IMG", "VIDEO", "AUDIO", "IFRAME", "CANVAS"].includes(node.tagName)) {
        flush()
        return
      }

      const style = styleFor(node)
      const inline = ["inline", "contents"].includes(style.display) && !/flex|grid/.test(parentStyle?.display || "")
      if (!inline) flush()
      node.childNodes.forEach(child => walk(child, style))
      if (!inline) flush()
    }

    walk(this.element)
    flush()
  }
}
