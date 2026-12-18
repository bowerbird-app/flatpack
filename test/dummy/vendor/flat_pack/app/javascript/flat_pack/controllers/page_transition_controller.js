import { Controller } from "@hotwired/stimulus"

const ATTRIBUTE = "data-fp-page-transition"
let activeCount = 0

function clearTransition() {
  document.documentElement.removeAttribute(ATTRIBUTE)
}

// Turbo 8 still emits turbo:visit for a same-page hash. That click should not blank the column.
function sameDocument(url) {
  if (!url) return false
  const next = new URL(url, window.location.href)
  return next.origin === window.location.origin &&
    next.pathname === window.location.pathname &&
    next.search === window.location.search
}

// Hides the page body for a Turbo Drive visit. The layout root opts in.
export default class extends Controller {
  connect() {
    activeCount += 1
    this.onVisit = (event) => {
      if (event.detail?.action === "restore") {
        clearTransition()
        return
      }
      if (sameDocument(event.detail?.url)) return
      document.documentElement.setAttribute(ATTRIBUTE, "clearing")
    }
    this.onRender = () => {
      if (!document.documentElement.hasAttribute("data-turbo-preview")) {
        clearTransition()
      }
    }
    this.onClear = () => clearTransition()
    this.onFetchError = (event) => {
      clearTransition()
      // Turbo would otherwise hard-load the failed URL. Keep the page that is already here.
      event.preventDefault()
    }

    document.addEventListener("turbo:visit", this.onVisit)
    document.addEventListener("turbo:render", this.onRender)
    document.addEventListener("turbo:load", this.onClear)
    document.addEventListener("turbo:fetch-request-error", this.onFetchError)
    document.addEventListener("turbo:before-cache", this.onClear)
  }

  disconnect() {
    document.removeEventListener("turbo:visit", this.onVisit)
    document.removeEventListener("turbo:render", this.onRender)
    document.removeEventListener("turbo:load", this.onClear)
    document.removeEventListener("turbo:fetch-request-error", this.onFetchError)
    document.removeEventListener("turbo:before-cache", this.onClear)
    activeCount = Math.max(0, activeCount - 1)
    if (activeCount === 0) clearTransition()
  }
}
