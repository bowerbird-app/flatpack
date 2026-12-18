// Disclosure for a collapsing button group. CSS owns the row and the menu.
// Below collapse_at, a full-width panel is pinned to the viewport gutters.
import { Controller } from "@hotwired/stimulus"
import { onClickOutside } from "flat_pack/click_outside"
import { mobileMenuFrame, readCssPx, readEdgeOffset, watchViewport } from "flat_pack/positioning"

const PANEL_FRAME = ["position", "left", "right", "top", "width", "minWidth", "maxWidth", "insetInlineEnd"]

export default class extends Controller {
  static targets = ["trigger", "panel"]

  connect() {
    this.open = this.element.dataset.open === "true"
    this.onKeyDown = this.onKeyDown.bind(this)
    this.outsideClick = onClickOutside(document, () => this.close(), {
      event: "pointerdown",
      roots: () => this.element
    })
    this.viewportWatch = watchViewport(() => {
      if (!this.open) return
      this.placePanel()
    })
    this.triggerTarget.setAttribute("aria-expanded", this.open ? "true" : "false")
    if (this.open) {
      this.bind()
      this.placePanel()
    }
  }

  disconnect() {
    this.unbind()
    this.clearPanelFrame()
  }

  toggle(event) {
    event.preventDefault()
    if (this.open) {
      this.close()
    } else {
      this.show()
    }
  }

  show() {
    this.open = true
    this.element.dataset.open = "true"
    this.triggerTarget.setAttribute("aria-expanded", "true")
    this.bind()
    this.placePanel()
  }

  close() {
    if (!this.open) return

    this.open = false
    this.element.dataset.open = "false"
    this.triggerTarget.setAttribute("aria-expanded", "false")
    this.unbind()
    this.clearPanelFrame()
  }

  onKeyDown(event) {
    if (event.key !== "Escape" || !this.open) return

    event.preventDefault()
    event.stopPropagation()
    this.close()
    this.triggerTarget.focus()
  }

  bind() {
    this.outsideClick.add()
    document.addEventListener("keydown", this.onKeyDown)
    if (typeof globalThis.window !== "undefined" && typeof globalThis.window.addEventListener === "function") {
      this.viewportWatch?.add()
    }
  }

  unbind() {
    this.outsideClick?.remove()
    document.removeEventListener("keydown", this.onKeyDown)
    this.viewportWatch?.remove()
  }

  placePanel() {
    const panel = this.panelTarget
    if (!panel?.style) return

    const frame = this.panelFrame()
    if (!frame) {
      this.clearPanelFrame()
      return
    }

    const trigger = this.triggerTarget
    if (typeof trigger?.getBoundingClientRect !== "function") return

    const rect = trigger.getBoundingClientRect()
    const gap = readCssPx(panel, "--space-2", 8)
    panel.style.position = "fixed"
    panel.style.left = `${frame.left}px`
    panel.style.width = `${frame.width}px`
    panel.style.minWidth = "0"
    panel.style.maxWidth = "none"
    panel.style.right = "auto"
    panel.style.insetInlineEnd = "auto"
    panel.style.top = `${rect.bottom + gap}px`
  }

  panelFrame() {
    if (this.element.dataset.mobileFullWidth === "false") return null

    const collapseAt = Number(this.element.dataset.collapseAt)
    const limit = Number.isFinite(collapseAt) && collapseAt > 0 ? collapseAt : 768
    return mobileMenuFrame(window.innerWidth, readEdgeOffset(this.panelTarget), true, limit)
  }

  clearPanelFrame() {
    const panel = this.panelTarget
    if (!panel?.style) return

    PANEL_FRAME.forEach((name) => {
      panel.style[name] = ""
    })
  }
}
