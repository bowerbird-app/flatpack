import { Controller } from "@hotwired/stimulus"

// While this element is on the page, same-origin full-page navigations
// keep `anchor` as `return_to`. The value is the page nav anchor.
// A link or form that already has `return_to` is left alone.
// The anchor's own path is left alone, so arriving there drops the param.
export default class extends Controller {
  static values = { anchor: String }

  connect() {
    if (!this.hasAnchorValue || this.anchorValue === "") return

    this.onClick = (event) => this.carryClick(event)
    this.onSubmit = (event) => this.carrySubmit(event)
    document.addEventListener("click", this.onClick, true)
    document.addEventListener("submit", this.onSubmit, true)
    this.listening = true
  }

  disconnect() {
    if (!this.listening) return

    document.removeEventListener("click", this.onClick, true)
    document.removeEventListener("submit", this.onSubmit, true)
    this.listening = false
  }

  carryClick(event) {
    if (event.defaultPrevented) return

    const link = event.target?.closest?.("a[href]")
    if (!link || this.opensElsewhere(event, link) || !this.fullPage(link)) return

    const next = this.withReturnTo(link.href)
    if (!next) return

    link.href = next
  }

  carrySubmit(event) {
    const form = event.target
    if (!form || String(form.nodeName).toUpperCase() !== "FORM") return
    if (this.opensNewTab(form, event.submitter)) return
    if (!this.fullPage(form, event.submitter)) return

    const destination = this.submitDestination(form, event.submitter)
    if (!this.withReturnTo(destination)) return
    if (typeof form.querySelector === "function" && form.querySelector("[name='return_to']")) return

    this.appendReturnTo(form)
  }

  withReturnTo(raw) {
    const url = this.parseUrl(raw)
    if (!url) return null
    if (url.origin !== window.location.origin) return null
    if (url.searchParams.has("return_to")) return null
    if (this.samePath(url, this.anchorUrl())) return null
    if (this.fragmentOnly(url)) return null

    url.searchParams.append("return_to", this.anchorValue)
    return url.toString()
  }

  opensElsewhere(event, link) {
    if (event.button !== 0) return true
    if (event.metaKey || event.ctrlKey || event.shiftKey || event.altKey) return true
    if (link.hasAttribute("download")) return true

    return this.opensNewTab(link)
  }

  opensNewTab(element, submitter) {
    const target = submitter?.getAttribute("formtarget") || element.getAttribute("target") || ""
    return target.toLowerCase() === "_blank"
  }

  // A named Turbo frame stays on this page. `_top` and `data-turbo="false"`
  // are full-page navigations.
  fullPage(element, submitter) {
    if (element.getAttribute("data-turbo") === "false") return true
    if (submitter?.getAttribute("data-turbo") === "false") return true

    const named = submitter?.getAttribute("data-turbo-frame") || element.getAttribute("data-turbo-frame")
    if (named) return named === "_top"

    return !element.closest?.("turbo-frame")
  }

  // Without a formaction attribute, formAction is the current document URL.
  // That URL often already has return_to, which would skip the hidden field.
  submitDestination(form, submitter) {
    if (submitter?.getAttribute?.("formaction")) return submitter.formAction

    return form.action
  }

  appendReturnTo(form) {
    const input = document.createElement("input")
    input.type = "hidden"
    input.name = "return_to"
    input.value = this.anchorValue
    form.appendChild(input)
  }

  anchorUrl() {
    return this.parseUrl(this.anchorValue)
  }

  samePath(left, right) {
    if (!left || !right) return false

    return this.pathName(left) === this.pathName(right)
  }

  pathName(url) {
    const path = url.pathname.replace(/\/+$/, "")
    return path || "/"
  }

  fragmentOnly(url) {
    const current = new URL(window.location.href)
    return url.pathname === current.pathname && url.search === current.search && url.hash !== current.hash
  }

  parseUrl(raw) {
    if (!raw) return null

    try {
      return new URL(raw, window.location.href)
    } catch {
      return null
    }
  }
}
