import { Controller } from "@hotwired/stimulus"

let turboVisitCount = 0
let trackingTurboVisits = false

function trackTurboVisits() {
  if (trackingTurboVisits) return
  if (typeof document === "undefined" || typeof document.addEventListener !== "function") return

  trackingTurboVisits = true
  document.addEventListener("turbo:visit", () => {
    turboVisitCount += 1
  })
}

trackTurboVisits()

export default class extends Controller {
  static values = {
    fallbackUrl: String,
    reload: { type: Boolean, default: false }
  }

  connect() {
    trackTurboVisits()
  }

  back(event) {
    if (this.modifiedClick(event)) return

    if (this.hasInAppHistory()) {
      event.preventDefault()
      this.historyBack()
      return
    }

    const target = event.currentTarget
    if (target?.tagName === "A" && target.getAttribute("href")) return

    if (this.fallbackUrlValue) {
      event.preventDefault()
      this.visitFallback()
      return
    }

    event.preventDefault()
    this.historyBack()
  }

  hasInAppHistory() {
    if (window.history.length <= 1) return false
    if (turboVisitCount > 0) return true

    const referrer = document.referrer
    if (!referrer) return false

    try {
      return new URL(referrer).origin === window.location.origin
    } catch {
      return false
    }
  }

  modifiedClick(event) {
    return event.metaKey || event.ctrlKey || event.shiftKey || event.altKey || event.button !== 0
  }

  historyBack() {
    if (this.reloadValue) window.Turbo?.cache?.clear()
    window.history.back()
  }

  visitFallback() {
    if (window.Turbo?.visit) {
      window.Turbo.visit(this.fallbackUrlValue)
    } else {
      window.location.assign(this.fallbackUrlValue)
    }
  }
}
