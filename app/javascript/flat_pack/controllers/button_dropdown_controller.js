// FlatPack Button Dropdown Stimulus Controller
import { Controller } from "@hotwired/stimulus"
import { prefersReducedMotion, motionDuration, motionTransition } from "controllers/flat_pack/reduced_motion"
import { onClickOutside } from "flat_pack/click_outside"
import { focusableElements } from "flat_pack/focus_trap"
import { mobileMenuFrame, place, readEdgeOffset, watchViewport } from "flat_pack/positioning"

const ITEM_HOOK = '[data-flat-pack-dropdown-item], [role="menuitem"]'

const MENU_GAP = 8

// Same shape as StyleRegistry::NAME_PATTERN. The registry itself stays in Ruby.
const STYLE_NAME = /^[a-z][a-z0-9_]*$/

export default class extends Controller {
  static targets = ["trigger", "menu", "chevron", "triggerState"]
  static values = {
    maxHeight: String,
    placement: { type: String, default: "bottom_right" },
    mobileFullWidth: { type: Boolean, default: true }
  }

  connect() {
    this.isOpen = false
    this.closeTimeout = null
    this.menuElement = this.menuTarget
    this.originalMenuParent = this.menuElement.parentNode
    this.originalMenuNextSibling = this.menuElement.nextSibling
    this.contextControllerElements = this.collectContextControllerElements()

    this.handleEscape = this.handleEscape.bind(this)
    this.handleFocusOut = this.handleFocusOut.bind(this)
    this.handleMenuItemClick = this.handleMenuItemClick.bind(this)
    this.handleSubmitStart = this.handleSubmitStart.bind(this)
    this.outsideClick = onClickOutside(document, () => this.close(), {
      capture: true,
      roots: () => [this.element, this.menuElement]
    })
    this.viewportWatch = watchViewport(() => {
      if (!this.isOpen) return
      this.positionMenu()
    })

    if (this.hasTriggerStateTarget) this.applyTriggerState(this.triggerStateTarget)
  }

  // A host replaces this node with turbo_stream.replace. The trigger element
  // stays mounted, so an open menu and its focus survive the restyle.
  triggerStateTargetConnected(node) {
    this.applyTriggerState(node)
  }

  applyTriggerState(node) {
    if (!node?.dataset || !this.triggerTarget) return

    const { style, press, label } = node.dataset
    this.applyTriggerStyle(style)
    this.applyTriggerPress(press)
    this.applyTriggerLabel(label)
  }

  applyTriggerStyle(style) {
    if (typeof style !== "string" || !STYLE_NAME.test(style)) return

    this.triggerTarget.setAttribute("data-fp-style", style)
  }

  applyTriggerPress(press) {
    if (press !== "flat" && press !== "raised") return

    const trigger = this.triggerTarget
    trigger.classList.remove("fp-button-flat", "fp-button-raised")
    trigger.classList.add(press === "flat" ? "fp-button-flat" : "fp-button-raised")
  }

  applyTriggerLabel(label) {
    if (typeof label !== "string" || label.length === 0) return

    this.writeTriggerLabel(label)
    this.triggerTarget.setAttribute("aria-label", label)

    const menu = this.menuElement || this.menuTarget
    if (menu?.getAttribute("role") === "dialog") menu.setAttribute("aria-label", label)
  }

  writeTriggerLabel(label) {
    const trigger = this.triggerTarget
    if (typeof trigger.querySelectorAll !== "function") return

    for (const span of trigger.querySelectorAll(":scope > span")) {
      if (span.getAttribute("aria-hidden") === "true") continue
      if (typeof span.querySelector === "function" && span.querySelector("svg")) continue

      span.textContent = label
      return
    }
  }

  disconnect() {
    this.clearCloseTimeout()
    this.removeListeners()
    this.restoreMenu()
  }

  toggle(event) {
    event.preventDefault()
    event.stopPropagation()
    
    if (this.isOpen) {
      this.close()
    } else {
      this.open()
    }
  }

  // Enter and Space on a button fire a click after the key. preventDefault
  // on keydown stops that click, so the menu opens once. A repeated key
  // must not open it again. An open trigger leaves the key alone so the
  // click can close it.
  openFromKey(event) {
    if (event.repeat) {
      event.preventDefault()
      return
    }
    if (this.isOpen) return

    event.preventDefault()
    this.open()
  }

  open() {
    this.clearCloseTimeout()
    this.isOpen = true

    this.ensureMenuInBody()
    
    // Update ARIA state
    this.triggerTarget.setAttribute("aria-expanded", "true")
    
    // Show menu with animation
    this.menuElement.classList.remove("hidden")
    this.menuElement.setAttribute("aria-hidden", "false")
    this.positionMenu()

    this.menuElement.offsetHeight
    this.menuElement.style.transition = motionTransition(
      ["opacity", "transform"],
      { duration: "base", easing: "enter" }
    )

    this.menuElement.classList.remove("opacity-0", "scale-95")
    this.menuElement.classList.add("opacity-100", "scale-100")
    
    // Rotate chevron
    if (this.hasChevronTarget) {
      this.chevronTarget.style.transform = "rotate(180deg)"
    }
    
    // Focus first menu item
    setTimeout(() => {
      this.focusFirstItem()
    }, 0)
    
    // Add event listeners
    this.addListeners()
  }

  close({ returnFocus = true } = {}) {
    this.clearCloseTimeout()
    this.isOpen = false
    
    // Update ARIA state
    this.triggerTarget.setAttribute("aria-expanded", "false")
    
    // Hide menu with animation
    this.menuElement.style.transition = motionTransition(
      ["opacity", "transform"],
      { duration: "base", easing: "exit" }
    )
    this.menuElement.classList.remove("opacity-100", "scale-100")
    this.menuElement.classList.add("opacity-0")
    if (!prefersReducedMotion()) {
      this.menuElement.classList.add("scale-95")
    }
    
    // Rotate chevron back
    if (this.hasChevronTarget) {
      this.chevronTarget.style.transform = "rotate(0deg)"
    }
    
    // Hide after animation completes
    this.closeTimeout = window.setTimeout(() => {
      this.menuElement.classList.add("hidden")
      this.menuElement.setAttribute("aria-hidden", "true")
      this.restoreMenu()
    }, motionDuration("base"))
    
    // Return focus to trigger
    if (returnFocus) {
      this.triggerTarget.focus()
    }
    
    // Remove event listeners
    this.removeListeners()
  }

  handleEscape(event) {
    if (!this.isOpen) return

    if (event.key === "Escape") {
      event.preventDefault()
      event.stopPropagation()
      this.close()
      return
    }

    if (event.key === "Tab") {
      if (this.tabKeepsMenuOpen(event)) return

      event.preventDefault()
      this.close()
      return
    }

    if (!this.isActionMenu()) return

    if (this.keepsMenuOpen(event.target) && this.isFormField(event.target)) {
      return
    }

    if (event.key === "ArrowDown") {
      event.preventDefault()
      this.focusNextItem()
    } else if (event.key === "ArrowUp") {
      event.preventDefault()
      this.focusPreviousItem()
    } else if (event.key === "Home") {
      event.preventDefault()
      this.focusFirstItem()
    } else if (event.key === "End") {
      event.preventDefault()
      this.focusLastItem()
    }
  }

  // Focus leaving the panel closes it. Tab on a role=menu also closes, and
  // returns focus to the trigger. A dialog stays open while the next stop is
  // still inside it. Tab past the last stop closes the dialog.
  handleFocusOut(event) {
    if (!this.isOpen) return

    const next = event.relatedTarget
    if (next) {
      if (this.focusStaysInMenu(next)) return

      this.close({ returnFocus: false })
      return
    }

    const source = event.target
    requestAnimationFrame(() => {
      if (!this.isOpen) return
      if (this.focusStaysInMenu(document.activeElement)) return
      // Turbo disables the submit button for the request, so focus drops
      // onto the document. A keep-open item asked to stay open.
      if (this.keepsMenuOpen(source) && this.focusOnDocument(document.activeElement)) return
      if (this.submittingKeepOpen(source)) return

      this.close({ returnFocus: false })
    })
  }

  // Turbo's default submitter sets disabled, which blurs the button and
  // would close the menu. A keep-open control stays able to take focus.
  handleSubmitStart(event) {
    const submitter = event.detail?.formSubmission?.submitter
    if (!submitter || !this.keepsMenuOpen(submitter)) return

    if (submitter.disabled) submitter.disabled = false
    if (typeof submitter.removeAttribute === "function") submitter.removeAttribute("aria-disabled")
    if (document.activeElement !== submitter && typeof submitter.focus === "function") {
      submitter.focus()
    }
  }

  submittingKeepOpen(node) {
    if (!this.keepsMenuOpen(node)) return false

    return node.disabled === true || node.getAttribute("aria-disabled") === "true"
  }

  // A role=menu closes on Tab even when the current item, or the next stop,
  // is keep_open. A dialog stays open on a keep-open control, or when the
  // next stop is still in the panel. No next stop closes it.
  tabKeepsMenuOpen(event) {
    if (this.isActionMenu()) return false

    if (this.keepsMenuOpen(event.target)) return true

    const next = this.tabStop(event.target, event.shiftKey)
    if (next && this.keepsMenuOpen(next)) return true
    if (next && this.menuElement.contains(next)) return true

    return false
  }

  focusOnDocument(node) {
    if (!node) return true

    return node === document.body || node === document.documentElement
  }

  focusStaysInMenu(node) {
    if (!node) return false
    if (node === this.triggerTarget) return true
    if (typeof this.element?.contains === "function" && this.element.contains(node)) return true
    if (typeof this.menuElement?.contains === "function" && this.menuElement.contains(node)) return true

    return this.keepsMenuOpen(node)
  }

  isActionMenu() {
    return this.menuElement.getAttribute("role") === "menu"
  }

  tabStop(from, shiftKey) {
    const stops = this.getTabStops()
    const index = stops.indexOf(from)
    if (index === -1) return null

    return stops[shiftKey ? index - 1 : index + 1] || null
  }

  getTabStops() {
    return focusableElements(this.menuElement, { modal: true }).filter((item) => {
      if (typeof item.closest === "function" && item.closest("[hidden]")) return false
      if (typeof item.getAttribute === "function" && item.getAttribute("tabindex") === "-1") return false
      if (typeof item.getAttribute === "function" && item.getAttribute("aria-disabled") === "true") return false

      return true
    })
  }

  handleMenuItemClick(event) {
    if (this.keepsMenuOpen(event.target)) return

    const menuItem = event.target.closest(ITEM_HOOK)
    if (menuItem && this.menuElement.contains(menuItem)) {
      if (menuItem.matches("[disabled], [aria-disabled='true']")) return

      this.dispatchDetachedActions(menuItem, event)
      this.closeAfterAction()
      return
    }

    // A disclosure inside the menu calls preventDefault on its header.
    // An action row does not, so choosing it closes this menu.
    if (event.defaultPrevented) return

    const action = event.target.closest("a, button")
    if (!action || !this.menuElement.contains(action)) return
    if (action.matches("[disabled], [aria-disabled='true']")) return

    this.closeAfterAction()
  }

  keepsMenuOpen(node) {
    if (!node || typeof node.closest !== "function") return false
    if (!this.menuElement.contains(node)) return false

    return Boolean(node.closest("[data-flat-pack-dropdown-keep-open]"))
  }

  isFormField(node) {
    if (!node || !node.tagName) return false

    return /^(INPUT|SELECT|TEXTAREA)$/.test(node.tagName) || node.isContentEditable === true
  }

  closeAfterAction() {
    if (!this.isOpen) return

    requestAnimationFrame(() => {
      if (this.isOpen) this.close({ returnFocus: false })
    })
  }

  addListeners() {
    this.outsideClick.add()
    document.addEventListener("keydown", this.handleEscape, true)
    document.addEventListener("turbo:submit-start", this.handleSubmitStart)
    this.menuElement.addEventListener("focusout", this.handleFocusOut)
    this.viewportWatch.add()
    this.menuElement.addEventListener("click", this.handleMenuItemClick)
  }

  removeListeners() {
    this.outsideClick?.remove()
    document.removeEventListener("keydown", this.handleEscape, true)
    document.removeEventListener("turbo:submit-start", this.handleSubmitStart)
    this.menuElement.removeEventListener("focusout", this.handleFocusOut)
    this.viewportWatch?.remove()
    this.menuElement.removeEventListener("click", this.handleMenuItemClick)
  }

  // Focus management methods
  getFocusableItems() {
    return Array.from(this.menuElement.querySelectorAll("a[href], button:not([disabled])")).filter((item) => {
      if (item.closest("[hidden]")) return false
      if (item.getAttribute("tabindex") === "-1") return false
      if (item.getAttribute("aria-disabled") === "true") return false

      return true
    })
  }

  focusFirstItem() {
    if (!this.isActionMenu()) {
      const field = this.getTabStops().find((item) => this.isFormField(item))
      if (field) {
        field.focus()
        return
      }
    }

    const items = this.getFocusableItems()
    if (items.length > 0) {
      items[0].focus()
    }
  }

  focusLastItem() {
    const items = this.getFocusableItems()
    if (items.length > 0) {
      items[items.length - 1].focus()
    }
  }

  focusNextItem() {
    const items = this.getFocusableItems()
    const currentIndex = items.indexOf(document.activeElement)
    
    if (currentIndex === -1) {
      this.focusFirstItem()
    } else {
      const nextIndex = (currentIndex + 1) % items.length
      items[nextIndex].focus()
    }
  }

  focusPreviousItem() {
    const items = this.getFocusableItems()
    const currentIndex = items.indexOf(document.activeElement)
    
    if (currentIndex === -1) {
      this.focusLastItem()
    } else {
      const previousIndex = currentIndex === 0 ? items.length - 1 : currentIndex - 1
      items[previousIndex].focus()
    }
  }

  clearCloseTimeout() {
    if (!this.closeTimeout) return

    window.clearTimeout(this.closeTimeout)
    this.closeTimeout = null
  }

  ensureMenuInBody() {
    if (this.menuElement.parentElement === document.body) return

    document.body.appendChild(this.menuElement)
  }

  restoreMenu() {
    if (!this.originalMenuParent || this.menuElement.parentElement === this.originalMenuParent) return

    if (this.originalMenuNextSibling?.parentNode === this.originalMenuParent) {
      this.originalMenuParent.insertBefore(this.menuElement, this.originalMenuNextSibling)
    } else {
      this.originalMenuParent.appendChild(this.menuElement)
    }
  }

  positionMenu() {
    const menu = this.menuElement
    const placement = this.menuPlacement()
    if (!this.hasMaxHeightValue) {
      menu.style.maxHeight = `${this.spaceToward(placement)}px`
    }

    const edge = readEdgeOffset(menu)
    const frame = mobileMenuFrame(window.innerWidth, edge, this.mobileFullWidthValue === true)
    const placed = place(
      this.triggerTarget.getBoundingClientRect(),
      { width: frame ? frame.width : menu.offsetWidth, height: menu.offsetHeight },
      { width: window.innerWidth, height: window.innerHeight },
      {
        placement,
        gap: MENU_GAP,
        edge,
        flip: false,
        stickToEdge: true
      }
    )

    menu.style.top = `${placed.top}px`
    menu.style.left = `${frame ? frame.left : placed.left}px`
    menu.style.width = frame ? `${frame.width}px` : ""
    menu.style.minWidth = frame ? "0" : ""
    menu.style.maxWidth = frame ? "none" : ""
    menu.style.transformOrigin = this.originFor(placed.placement)
  }

  spaceToward(placement) {
    const trigger = this.triggerTarget.getBoundingClientRect()
    const edge = readEdgeOffset(this.menuElement)
    const opensUp = placement === "top_left" || placement === "top_right"
    const space = opensUp
      ? trigger.top - MENU_GAP - edge
      : window.innerHeight - trigger.bottom - MENU_GAP - edge

    return Math.max(0, space)
  }

  menuPlacement() {
    switch (this.placementValue) {
      case "bottom_left":
      case "top_right":
      case "top_left":
      case "bottom_right":
        return this.placementValue
      default:
        return "bottom_right"
    }
  }

  originFor(placement) {
    switch (placement) {
      case "bottom_left":
        return "top left"
      case "top_right":
        return "bottom right"
      case "top_left":
        return "bottom left"
      default:
        return "top right"
    }
  }

  collectContextControllerElements() {
    const elements = []
    let current = this.element

    while (current) {
      const identifiers = (current.getAttribute("data-controller") || "")
        .split(/\s+/)
        .filter(Boolean)

      if (identifiers.length > 0) {
        elements.push({ element: current, identifiers })
      }

      current = current.parentElement
    }

    return elements
  }

  dispatchDetachedActions(menuItem, originalEvent) {
    const descriptors = (menuItem.dataset.action || "").split(/\s+/).filter(Boolean)

    descriptors.forEach((descriptor) => {
      const action = this.parseActionDescriptor(descriptor)
      if (!action || (action.eventName && action.eventName !== "click")) return

      if (action.identifier === "flat-pack--button-dropdown") {
        this.invokeControllerMethod(this, action.methodName, menuItem, originalEvent)
        return
      }

      const controllerElement = this.findContextControllerElement(action.identifier)
      if (!controllerElement) return

      const controller = this.application.getControllerForElementAndIdentifier(controllerElement, action.identifier)
      if (!controller) return

      this.invokeControllerMethod(controller, action.methodName, menuItem, originalEvent)
    })
  }

  parseActionDescriptor(descriptor) {
    const match = descriptor.match(/^(?:(.+?)->)?([^#]+)#(.+)$/)
    if (!match) return null

    const [, eventName, identifier, methodName] = match
    return { eventName, identifier, methodName }
  }

  findContextControllerElement(identifier) {
    const entry = this.contextControllerElements.find(({ identifiers }) => identifiers.includes(identifier))
    return entry?.element || null
  }

  invokeControllerMethod(controller, methodName, menuItem, originalEvent) {
    const method = controller?.[methodName]
    if (typeof method !== "function") return

    method.call(controller, {
      currentTarget: menuItem,
      target: originalEvent.target,
      detail: originalEvent.detail,
      preventDefault: () => originalEvent.preventDefault(),
      stopPropagation: () => originalEvent.stopPropagation()
    })
  }
}
