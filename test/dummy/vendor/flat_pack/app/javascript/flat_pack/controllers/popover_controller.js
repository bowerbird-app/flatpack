import { Controller } from "@hotwired/stimulus"
import {
  prefersReducedMotion,
  motionDuration,
  motionTransition,
  overlayOrigin,
  overlayEnterOffset
} from "controllers/flat_pack/reduced_motion"
import { onClickOutside } from "flat_pack/click_outside"
import { applyFixedPosition, place, readEdgeOffset, watchViewport } from "flat_pack/positioning"

const PANEL_GAP = 12

export default class extends Controller {
  static values = {
    triggerId: String,
    placement: { type: String, default: "bottom" },
    gap: { type: Number, default: PANEL_GAP },
    closeOnNavigate: { type: Boolean, default: false }
  }

  connect() {
    this.hideTimeout = null
    this.layoutCollapseListening = false
    this.triggerResize = null
    this.resolvedPlacement = this.placementValue
    this.handleLayoutCollapse = this.handleLayoutCollapse.bind(this)

    this.handleTriggerClick = this.handleTriggerClick.bind(this)
    this.handleEscape = this.handleEscape.bind(this)
    this.handleNavigateClick = this.handleNavigateClick.bind(this)
    this.handleCacheReset = this.handleCacheReset.bind(this)
    this.outsideClick = onClickOutside(document, () => this.close(), {
      capture: true,
      roots: () => [this.trigger, this.element],
      onlyWhen: () => this.isOpen
    })
    this.viewportWatch = watchViewport(() => {
      if (!this.isOpen) return
      this.position()
    })

    this.setupTrigger()
    this.element.addEventListener("click", this.handleNavigateClick)
    document.addEventListener("turbo:before-cache", this.handleCacheReset)
    window.addEventListener("pagehide", this.handleCacheReset)

    this.isOpen = this.panelLooksOpen()
    if (this.isOpen) {
      this.trigger?.setAttribute("aria-expanded", "true")
      this.addListeners()
    }
  }

  disconnect() {
    this.clearHideTimeout()
    this.removeTriggerListener()
    this.removeListeners()
    this.element.removeEventListener("click", this.handleNavigateClick)
    document.removeEventListener("turbo:before-cache", this.handleCacheReset)
    window.removeEventListener("pagehide", this.handleCacheReset)
  }

  panelLooksOpen() {
    return this.element.getAttribute?.("aria-hidden") === "false" && !this.element.classList.contains("hidden")
  }

  setupTrigger() {
    if (!this.triggerIdValue) return

    this.trigger = document.getElementById(this.triggerIdValue)
    if (!this.trigger) return

    this.trigger.addEventListener("click", this.handleTriggerClick)
    this.trigger.setAttribute("aria-haspopup", "dialog")
    this.trigger.setAttribute("aria-expanded", "false")
    this.preparePopoverA11y()
    this.observeTriggerSize()
  }

  observeTriggerSize() {
    if (!this.trigger || typeof ResizeObserver !== "function") return

    this.triggerResize = new ResizeObserver(() => {
      if (!this.isOpen) return
      this.position()
    })
    this.triggerResize.observe(this.trigger)
  }

  stopTriggerSize() {
    this.triggerResize?.disconnect()
    this.triggerResize = null
  }

  removeTriggerListener() {
    this.stopTriggerSize()
    if (!this.trigger) return
    this.trigger.removeEventListener("click", this.handleTriggerClick)
  }

  handleTriggerClick(event) {
    event.preventDefault()
    event.stopPropagation()

    if (this.isOpen) {
      this.close()
    } else {
      this.open()
    }
  }

  open() {
    if (!this.trigger) return

    const wasClosing = Boolean(this.hideTimeout)
    this.clearHideTimeout()
    this.isOpen = true
    this.trigger.setAttribute("aria-expanded", "true")
    this.element.classList.remove("hidden")
    this.element.setAttribute("aria-hidden", "false")

    if (!wasClosing) {
      this.element.style.transition = "none"
      this.element.style.opacity = "0"
      this.element.style.transform = "none"
      this.position()
      this.element.style.transformOrigin = overlayOrigin(this.resolvedPlacement)
      this.element.offsetHeight

      if (!prefersReducedMotion()) {
        this.element.style.transform = overlayEnterOffset(this.resolvedPlacement)
        this.element.offsetHeight
      }
    }

    this.element.style.transition = motionTransition(
      ["opacity", "transform"],
      { duration: "base", easing: "enter" }
    )

    requestAnimationFrame(() => {
      this.element.style.opacity = "1"
      this.element.style.transform = "none"
    })

    this.addListeners()
  }

  close({ immediate = false } = {}) {
    this.isOpen = false
    this.removeListeners()
    this.trigger?.setAttribute("aria-expanded", "false")
    this.clearHideTimeout()

    if (immediate) {
      this.element.classList.add("hidden")
      this.element.setAttribute("aria-hidden", "true")
      this.element.style.transition = ""
      this.element.style.opacity = ""
      this.element.style.transform = ""
      this.element.style.transformOrigin = ""
      return
    }

    this.element.style.transition = motionTransition(
      ["opacity", "transform"],
      { duration: "base", easing: "exit" }
    )
    this.element.style.opacity = "0"
    this.element.style.transform = prefersReducedMotion() ? "none" : overlayEnterOffset(this.resolvedPlacement)

    this.hideTimeout = setTimeout(() => {
      this.hideTimeout = null
      this.element.classList.add("hidden")
      this.element.setAttribute("aria-hidden", "true")
    }, motionDuration("base"))
  }

  handleNavigateClick(event) {
    if (!this.closeOnNavigateValue || !this.isOpen) return
    if (event.defaultPrevented) return
    if (event.button !== 0) return
    if (event.metaKey || event.ctrlKey || event.shiftKey || event.altKey) return

    const start = event.target?.closest ? event.target : event.target?.parentElement
    if (!start?.closest) return

    const button = start.closest("button")
    if (button && this.element.contains(button)) return

    const link = start.closest("a[href]")
    if (!link || !this.element.contains(link)) return
    if (this.ignoreNavigateLink(link)) return

    this.close({ immediate: true })
  }

  ignoreNavigateLink(link) {
    const target = (link.getAttribute("target") || "").trim().toLowerCase()
    if (target && target !== "_self") return true
    if (link.hasAttribute("download")) return true
    if (this.samePageAnchor(link)) return true
    if (this.turboFrameInside(link)) return true
    return false
  }

  samePageAnchor(link) {
    const raw = link.getAttribute("href") || ""
    if (raw.startsWith("#")) return true

    try {
      const url = new URL(link.href || raw, window.location.href)
      const here = window.location
      return url.origin === here.origin &&
        url.pathname === here.pathname &&
        url.search === here.search &&
        url.hash !== "" &&
        url.hash !== here.hash
    } catch {
      return false
    }
  }

  turboFrameInside(link) {
    const frameId = link.getAttribute("data-turbo-frame")
    if (!frameId) return false

    return Array.from(this.element.querySelectorAll("turbo-frame")).some((frame) => frame.id === frameId)
  }

  handleCacheReset() {
    if (!this.isOpen && !this.hideTimeout) return
    this.close({ immediate: true })
  }

  handleEscape(event) {
    if (event.key !== "Escape" || !this.isOpen) return

    event.preventDefault()
    this.close()
    this.trigger?.focus()
  }

  handleLayoutCollapse() {
    if (!this.isOpen) return
    this.position()
  }

  addListeners() {
    this.outsideClick.add()
    document.addEventListener("keydown", this.handleEscape, true)
    this.viewportWatch.add()
    this.watchLayoutCollapse()
  }

  watchLayoutCollapse() {
    if (this.layoutCollapseListening) return
    this.layoutCollapseListening = true
    document.addEventListener("flat-pack--sidebar-layout:collapse", this.handleLayoutCollapse)
  }

  unwatchLayoutCollapse() {
    if (!this.layoutCollapseListening) return
    this.layoutCollapseListening = false
    document.removeEventListener("flat-pack--sidebar-layout:collapse", this.handleLayoutCollapse)
  }

  removeListeners() {
    this.outsideClick?.remove()
    document.removeEventListener("keydown", this.handleEscape, true)
    this.viewportWatch?.remove()
    this.unwatchLayoutCollapse()
  }

  panelGap() {
    const gap = this.gapValue
    return Number.isFinite(gap) ? gap : PANEL_GAP
  }

  position() {
    if (!this.trigger) return

    const placed = place(
      this.trigger.getBoundingClientRect(),
      this.element.getBoundingClientRect(),
      { width: window.innerWidth, height: window.innerHeight },
      {
        placement: this.placementValue,
        gap: this.panelGap(),
        edge: readEdgeOffset(this.element)
      }
    )

    this.resolvedPlacement = placed.placement
    applyFixedPosition(this.element, placed)
    this.element.style.transformOrigin = overlayOrigin(this.resolvedPlacement)
  }

  preparePopoverA11y() {
    if (!this.element.id) {
      this.element.id = `flat-pack-popover-${Math.random().toString(36).slice(2, 10)}`
    }

    this.trigger?.setAttribute("aria-controls", this.element.id)
  }

  clearHideTimeout() {
    if (!this.hideTimeout) return

    clearTimeout(this.hideTimeout)
    this.hideTimeout = null
  }
}
