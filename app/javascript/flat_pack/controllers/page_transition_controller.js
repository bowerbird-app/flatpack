import { Controller } from "@hotwired/stimulus"

const ATTRIBUTE = "data-fp-page-transition"
const LOADER_ATTRIBUTE = "data-fp-page-transition-loader"
const LOADER_SELECTOR = ".fp-page-transition-loader"
const LOADER_DELAY_MS = 400
let activeCount = 0
let loaderTimer = null
let visitGeneration = 0
let formTransitionInFlight = false

function loaderNodes() {
  return Array.from(document.querySelectorAll(LOADER_SELECTOR))
}

function loaderVisible() {
  return document.documentElement.getAttribute(LOADER_ATTRIBUTE) === "visible"
}

function cancelLoaderTimer() {
  if (loaderTimer == null) return
  clearTimeout(loaderTimer)
  loaderTimer = null
}

function hideLoader() {
  cancelLoaderTimer()
  document.documentElement.removeAttribute(LOADER_ATTRIBUTE)
  loaderNodes().forEach((node) => {
    node.hidden = true
  })
}

function showLoader() {
  if (loaderNodes().length === 0) return
  document.documentElement.setAttribute(LOADER_ATTRIBUTE, "visible")
  loaderNodes().forEach((node) => {
    node.hidden = false
  })
}

function scheduleLoader() {
  cancelLoaderTimer()
  if (loaderNodes().length === 0) return
  if (loaderVisible()) return

  const generation = visitGeneration
  loaderTimer = setTimeout(() => {
    loaderTimer = null
    if (generation !== visitGeneration) return
    if (document.documentElement.getAttribute(ATTRIBUTE) !== "clearing") return
    showLoader()
  }, LOADER_DELAY_MS)
}

function beginClearing() {
  visitGeneration += 1
  document.documentElement.setAttribute(ATTRIBUTE, "clearing")
  scheduleLoader()
}

function clearTransition() {
  formTransitionInFlight = false
  visitGeneration += 1
  hideLoader()
  document.documentElement.removeAttribute(ATTRIBUTE)
}

function optedIn(element) {
  return typeof element?.getAttribute === "function" &&
    element.getAttribute(ATTRIBUTE) === "clear"
}

function formOptedIn(event) {
  return optedIn(event.target) || optedIn(event.detail?.formSubmission?.submitter)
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
      if (formTransitionInFlight) return
      if (sameDocument(event.detail?.url)) return
      beginClearing()
    }
    this.onSubmitStart = (event) => {
      if (!formOptedIn(event)) return
      formTransitionInFlight = true
      beginClearing()
    }
    this.onSubmitEnd = (event) => {
      if (!formTransitionInFlight) return
      if (event.detail?.success && event.detail?.fetchResponse?.redirected) return
      clearTransition()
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
    document.addEventListener("turbo:submit-start", this.onSubmitStart)
    document.addEventListener("turbo:submit-end", this.onSubmitEnd)
    document.addEventListener("turbo:render", this.onRender)
    document.addEventListener("turbo:load", this.onClear)
    document.addEventListener("turbo:fetch-request-error", this.onFetchError)
    document.addEventListener("turbo:before-cache", this.onClear)
  }

  disconnect() {
    document.removeEventListener("turbo:visit", this.onVisit)
    document.removeEventListener("turbo:submit-start", this.onSubmitStart)
    document.removeEventListener("turbo:submit-end", this.onSubmitEnd)
    document.removeEventListener("turbo:render", this.onRender)
    document.removeEventListener("turbo:load", this.onClear)
    document.removeEventListener("turbo:fetch-request-error", this.onFetchError)
    document.removeEventListener("turbo:before-cache", this.onClear)
    activeCount = Math.max(0, activeCount - 1)
    if (activeCount === 0) clearTransition()
  }
}
