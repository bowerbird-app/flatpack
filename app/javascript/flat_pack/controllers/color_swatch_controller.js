// FlatPack Color Swatch Stimulus Controller
import { Controller } from "@hotwired/stimulus"

const HEX = /^#[0-9a-f]{6}$/i
const RGB = /^rgba?\(\s*(\d+)\s*[, ]\s*(\d+)\s*[, ]\s*(\d+)/i

export default class extends Controller {
  static targets = ["input", "swatch", "submitted"]
  static values = {color: String}
  #ignoringInputEvents = false

  connect() {
    if (this.#cssColorToken(this.colorValue)) {
      this.#primePickerFromSwatch()
      return
    }

    this.update()
  }

  update(event) {
    if (this.#ignoringInputEvents && event) return
    if (!this.hasInputTarget) return

    const value = this.inputTarget.value
    this.#setPickerHex(value)

    if (this.hasSwatchTarget) {
      this.swatchTarget.style.backgroundColor = value
    }

    this.#writeSubmitted(value)
    this.#dispatchChange(value)
  }

  reset(event) {
    event?.preventDefault?.()
    if (!this.hasInputTarget) return

    const next = this.#resetColor(event)
    if (HEX.test(next)) {
      this.inputTarget.value = next
      // input and change actions also call update. Skip that re-entry.
      this.#ignoringInputEvents = true
      try {
        this.update()
        this.inputTarget.dispatchEvent(new Event("input", {bubbles: true}))
        this.inputTarget.dispatchEvent(new Event("change", {bubbles: true}))
      } finally {
        this.#ignoringInputEvents = false
      }
      return
    }

    this.#restoreCssColor(next)
    // input and change actions also call update. Skip that re-entry.
    this.#ignoringInputEvents = true
    try {
      this.inputTarget.dispatchEvent(new Event("input", {bubbles: true}))
      this.inputTarget.dispatchEvent(new Event("change", {bubbles: true}))
    } finally {
      this.#ignoringInputEvents = false
    }
  }

  #resetColor(event) {
    const override = event?.detail?.value
    if (override == null || (typeof override === "string" && override.trim() === "")) {
      return this.#requireResetColor(this.colorValue, "reset colour")
    }

    return this.#requireHex(override, "reset colour")
  }

  #requireResetColor(value, label) {
    const token = this.#cssColorToken(value)
    if (token) return token

    return this.#requireHex(value, label)
  }

  #requireHex(value, label) {
    if (typeof value !== "string" || !HEX.test(value.trim())) {
      throw new Error(`Color swatch ${label} must be #rrggbb, got ${JSON.stringify(value)}.`)
    }

    return value.trim().toLowerCase()
  }

  #cssColorToken(value) {
    if (typeof value !== "string") return null

    const token = value.trim()
    if (token === "" || HEX.test(token)) return null

    return token
  }

  #primePickerFromSwatch() {
    const hex = this.#hexFromComputedSwatch()
    if (!hex) return

    this.#setPickerHex(hex)
  }

  #restoreCssColor(token) {
    this.#writeSubmitted(token)

    if (this.hasSwatchTarget) {
      this.swatchTarget.style.backgroundColor = token
    }

    this.#primePickerFromSwatch()
    this.#dispatchChange(token)
  }

  #writeSubmitted(value) {
    if (!this.hasSubmittedTarget) return

    this.submittedTarget.value = value
    this.submittedTarget.setAttribute("value", value)
  }

  #setPickerHex(value) {
    this.inputTarget.value = value
    this.inputTarget.setAttribute("value", value)
  }

  #hexFromComputedSwatch() {
    if (!this.hasSwatchTarget || typeof globalThis.getComputedStyle !== "function") return null

    return this.#cssColorToHex(globalThis.getComputedStyle(this.swatchTarget).backgroundColor)
  }

  #cssColorToHex(color) {
    if (typeof color !== "string") return null

    const trimmed = color.trim()
    if (HEX.test(trimmed)) return trimmed.toLowerCase()

    const rgb = trimmed.match(RGB)
    if (!rgb) return null

    const hex = [1, 2, 3].map((index) => {
      const channel = Math.max(0, Math.min(255, Number(rgb[index])))
      return channel.toString(16).padStart(2, "0")
    }).join("")

    return `#${hex}`
  }

  #dispatchChange(value) {
    this.element.dispatchEvent(
      new CustomEvent("color-swatch:change", {
        detail: {value},
        bubbles: true
      })
    )
  }
}
