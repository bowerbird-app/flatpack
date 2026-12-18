import { Controller } from "@hotwired/stimulus"
import { playOverlayEnter, playOverlayExit, cancelOverlayHide } from "controllers/flat_pack/reduced_motion"
import { onClickOutside } from "flat_pack/click_outside"
import { applyFixedPosition, place, readEdgeOffset, watchViewport } from "flat_pack/positioning"
import { rewriteInternational } from "flat_pack/phone_number"

const MENU_GAP = 4
const ACTIVE_CLASS = "bg-[var(--list-item-hover-background-color)]"
const SELECTED_CLASS = "bg-[var(--surface-active-background-color)]"
const SELECTED_TEXT_CLASS = "text-[var(--surface-active-text-color)]"

export default class extends Controller {
  static targets = ["trigger", "label", "chevron", "number", "country", "menu", "search", "option", "empty", "divider"]
  static values = {
    preferredCountries: { type: Array, default: [] },
    labelTemplate: { type: String, default: "Country code: {{name}} +{{dial}}" },
    emptyLabel: { type: String, default: "Country code" }
  }

  connect() {
    this.isOpen = false
    this.activeIndex = -1
    this.menuPlacement = "bottom"
    this.viewportWatch = watchViewport(() => {
      if (this.isOpen) this.positionMenu()
    })
    this.outsideClick = onClickOutside(document, () => this.close(), {
      event: "mousedown",
      roots: () => [this.element, this.menuTarget]
    })
    this.outsideClick.add()
  }

  disconnect() {
    cancelOverlayHide(this.menuTarget)
    this.viewportWatch?.remove()
    this.hideMenu()
    this.outsideClick?.remove()
  }

  toggle(event) {
    event.preventDefault()
    if (this.triggerTarget.disabled) return
    if (this.isOpen) this.close()
    else this.open()
  }

  triggerKeydown(event) {
    if (this.triggerTarget.disabled) return

    if (event.key === "ArrowDown" || event.key === "ArrowUp") {
      event.preventDefault()
      if (!this.isOpen) this.open()
      else this.move(event.key === "ArrowUp" ? -1 : 1)
    } else if (event.key === "Enter" || event.key === " ") {
      event.preventDefault()
      if (!this.isOpen) {
        this.open()
      } else {
        const option = this.visibleOptions()[this.activeIndex]
        if (option) this.select(option)
      }
    } else if (event.key === "Escape") {
      event.preventDefault()
      this.close({ focusTrigger: true })
    }
  }

  searchKeydown(event) {
    if (event.key === "ArrowDown") {
      event.preventDefault()
      this.move(1)
    } else if (event.key === "ArrowUp") {
      event.preventDefault()
      this.move(-1)
    } else if (event.key === "Enter") {
      event.preventDefault()
      const option = this.visibleOptions()[this.activeIndex]
      if (option) this.select(option)
    } else if (event.key === "Escape") {
      event.preventDefault()
      this.close({ focusTrigger: true })
    }
  }

  filter() {
    const needle = this.fold(this.searchTarget.value.trim()).replace(/^\+/, "")
    let preferred = 0
    let rest = 0

    this.optionTargets.forEach((option) => {
      const match = this.optionMatches(option, needle)
      option.classList.toggle("hidden", !match)
      if (!match) return
      if (option.dataset.preferred === "true") preferred += 1
      else rest += 1
    })

    if (this.hasDividerTarget) {
      this.dividerTarget.classList.toggle("hidden", needle !== "" || preferred === 0 || rest === 0)
    }
    if (this.hasEmptyTarget) this.emptyTarget.classList.toggle("hidden", preferred + rest !== 0)

    const options = this.visibleOptions()
    const selected = options.findIndex((option) => option.getAttribute("aria-selected") === "true")
    if (options.length === 0) this.activeIndex = -1
    else if (needle === "" && selected >= 0) this.activeIndex = selected
    else this.activeIndex = 0
    this.syncActive()
  }

  choose(event) {
    event.preventDefault()
    this.select(event.currentTarget)
  }

  numberChanged(event) {
    if (this.numberTarget.disabled) return
    const pasted = event.inputType === "insertFromPaste"
    this.applyInternational(this.numberTarget.value, pasted)
  }

  open() {
    if (this.isOpen || this.triggerTarget.disabled) return

    this.isOpen = true
    this.triggerTarget.setAttribute("aria-expanded", "true")
    if (this.hasChevronTarget) this.chevronTarget.style.transform = "rotate(180deg)"
    this.showMenu()
    playOverlayEnter(this.menuTarget, {
      beforeAnimate: () => this.positionMenu()
    })
    this.viewportWatch?.add()
    this.searchTarget.value = ""
    this.filter()
    this.searchTarget.focus()
  }

  close({ focusTrigger = false } = {}) {
    if (!this.isOpen) {
      if (focusTrigger) this.triggerTarget.focus()
      return
    }

    this.isOpen = false
    this.triggerTarget.setAttribute("aria-expanded", "false")
    if (this.hasChevronTarget) this.chevronTarget.style.transform = ""
    this.viewportWatch?.remove()
    this.activeIndex = -1
    this.clearActive()
    playOverlayExit(this.menuTarget, {
      placement: this.menuPlacement || "bottom",
      onHidden: () => this.hideMenu()
    })
    if (focusTrigger) this.triggerTarget.focus()
  }

  select(option) {
    this.writeCountry(option, { notify: true, force: true })
    this.close({ focusTrigger: true })
  }

  applyInternational(raw, pasted) {
    const result = rewriteInternational(raw, this.countryRows(), {
      current: this.countryTarget.value,
      preferred: this.preferredCountriesValue,
      pasted
    })
    if (!result) return

    const option = this.optionTargets.find((item) => item.dataset.code === result.code)
    if (!option) return

    if (this.numberTarget.value !== result.national) this.numberTarget.value = result.national
    this.writeCountry(option, { notify: true })
  }

  writeCountry(option, { notify, force = false }) {
    const code = option.dataset.code
    const changed = this.countryTarget.value !== code
    this.countryTarget.value = code
    this.labelTarget.textContent = `${code} +${option.dataset.dial}`
    this.triggerTarget.setAttribute("aria-label", this.countryLabel(option))
    this.optionTargets.forEach((item) => {
      const selected = item === option
      item.setAttribute("aria-selected", selected ? "true" : "false")
      item.classList.toggle(SELECTED_CLASS, selected)
      item.classList.toggle(SELECTED_TEXT_CLASS, selected)
    })
    if (notify && (changed || force)) {
      this.countryTarget.dispatchEvent(new Event("change", { bubbles: true }))
    }
  }

  countryRows() {
    return this.optionTargets.map((option) => ({
      code: option.dataset.code,
      dial: option.dataset.dial
    }))
  }

  countryLabel(option) {
    if (!option) return this.emptyLabelValue
    return this.labelTemplateValue
      .replaceAll("{{name}}", option.dataset.name)
      .replaceAll("{{dial}}", option.dataset.dial)
  }

  visibleOptions() {
    return this.optionTargets.filter((option) => !option.classList.contains("hidden"))
  }

  move(delta) {
    const options = this.visibleOptions()
    if (options.length === 0) return
    const next = this.activeIndex < 0 ? 0 : this.activeIndex + delta
    this.activeIndex = (next + options.length) % options.length
    this.syncActive()
    options[this.activeIndex].scrollIntoView({ block: "nearest" })
  }

  syncActive() {
    const options = this.visibleOptions()
    this.optionTargets.forEach((option) => option.classList.remove(ACTIVE_CLASS))
    const active = options[this.activeIndex]
    if (!active) {
      this.searchTarget.removeAttribute("aria-activedescendant")
      return
    }
    active.classList.add(ACTIVE_CLASS)
    if (active.id) this.searchTarget.setAttribute("aria-activedescendant", active.id)
    else this.searchTarget.removeAttribute("aria-activedescendant")
  }

  clearActive() {
    this.optionTargets.forEach((option) => option.classList.remove(ACTIVE_CLASS))
    if (this.hasSearchTarget) this.searchTarget.removeAttribute("aria-activedescendant")
  }

  optionMatches(option, needle) {
    if (needle === "") return true
    const name = this.fold(option.dataset.name)
    const code = this.fold(option.dataset.code)
    const dial = option.dataset.dial || ""
    if (name.includes(needle) || code.includes(needle)) return true
    if (!/^\d+$/.test(needle)) return false
    return dial === needle || dial.startsWith(needle)
  }

  fold(value) {
    return String(value || "").normalize("NFD").replace(/\p{M}/gu, "").toLowerCase()
  }

  positionMenu() {
    const menu = this.menuTarget
    const anchor = this.element
    if (!menu || !anchor || typeof anchor.getBoundingClientRect !== "function") return "bottom"
    if (typeof window === "undefined") return "bottom"

    const anchorBox = anchor.getBoundingClientRect()
    const edge = readEdgeOffset(menu)
    const rootSize = Number.parseFloat(getComputedStyle(document.documentElement).fontSize) || 16
    const minWidth = 18 * rootSize
    const maxWidth = Math.max(0, window.innerWidth - edge * 2)
    const width = Math.min(Math.max(anchorBox.width, minWidth), maxWidth)

    menu.style.width = `${width}px`
    menu.style.maxWidth = `${maxWidth}px`
    menu.style.right = "auto"
    menu.style.bottom = "auto"

    const menuBox = menu.getBoundingClientRect()
    const placed = place(
      anchorBox,
      { width, height: menuBox.height },
      { width: window.innerWidth, height: window.innerHeight },
      { placement: "bottom_left", gap: MENU_GAP, edge, flip: true, stickToEdge: true }
    )

    applyFixedPosition(menu, placed)
    this.menuPlacement = placed.placement.startsWith("top") ? "top" : "bottom"
    return this.menuPlacement
  }

  showMenu() {
    const menu = this.menuTarget
    if (!menu || typeof menu.showPopover !== "function") return
    if (typeof menu.matches === "function" && menu.matches(":popover-open")) return
    menu.showPopover()
  }

  hideMenu() {
    const menu = this.menuTarget
    if (!menu || typeof menu.hidePopover !== "function") return
    if (typeof menu.matches === "function" && !menu.matches(":popover-open")) return
    menu.hidePopover()
  }
}
