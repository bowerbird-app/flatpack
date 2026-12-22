// FlatPack Search Input Stimulus Controller
import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["input", "clearButton"]
  static values = {
    submitOnClear: { type: Boolean, default: false },
    collapsible: { type: Boolean, default: false },
    clearLabel: { type: String, default: "" },
    closeLabel: { type: String, default: "" }
  }

  connect() {
    this.toggleClearButton()
  }

  occupied() {
    return this.inputTarget.value.trim() !== ""
  }

  clear(event) {
    event.preventDefault()

    if (this.collapsibleValue && !this.occupied()) {
      this.dispatch("close")
      return
    }

    this.inputTarget.value = ""
    this.inputTarget.focus()
    this.toggleClearButton()
    this.inputTarget.dispatchEvent(new Event("input", { bubbles: true }))

    if (this.submitOnClearValue) {
      this.inputTarget.form?.requestSubmit()
    }
  }

  toggleClearButton() {
    if (!this.hasClearButtonTarget) return

    if (this.collapsibleValue) {
      this.clearButtonTarget.classList.remove("hidden")
      const occupied = this.occupied()
      const label = occupied ? this.clearLabelValue : this.closeLabelValue
      if (label) this.clearButtonTarget.setAttribute("aria-label", label)
      return
    }

    const hasValue = this.inputTarget.value.length > 0

    if (hasValue) {
      this.clearButtonTarget.classList.remove("hidden")
    } else {
      this.clearButtonTarget.classList.add("hidden")
    }
  }
}
