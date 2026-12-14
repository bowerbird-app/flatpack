import { Controller } from "@hotwired/stimulus"
import { playOverlayEnter, playOverlayExit, cancelOverlayHide } from "controllers/flat_pack/reduced_motion"
import { flatPackCopy } from "flat_pack/copy"
import { onClickOutside } from "flat_pack/click_outside"
import { createRemoteQuery } from "flat_pack/remote_query"
import { allowlistedIconSvg } from "flat_pack/svg_markup"
import { applyFixedPosition, place, readEdgeOffset, watchViewport } from "flat_pack/positioning"

const MENU_GAP = 4

export default class extends Controller {
  static targets = ["trigger", "dropdown", "hiddenInput", "hiddenInputs", "searchInput", "optionsList", "chevron", "chip", "placeholder", "chipsContainer", "searchStatus", "searchHint", "loadingState", "emptyState", "nestedCheckbox", "valueLabel", "valueIcon"]
  static values = {
    searchable: Boolean,
    searchMode: { type: String, default: "local" },
    searchEndpoint: String,
    searchParam: { type: String, default: "q" },
    minSearchLength: { type: Number, default: 2 },
    multiple: Boolean,
    nested: Boolean,
    options: Array,
    inputName: String
  }

  connect() {
    this.selectedValues = new Set(this.initialSelectedValues())
    this.optionIcons = new Map()
    this.optionLabels = this.collectOptionLabels()
    this.nestedOptions = this.normalizedNestedOptions()
    this.normalizeNestedSelectedValues()
    const label = this.hasValueLabelTarget ? this.valueLabelTarget : this.triggerTarget.querySelector("span")
    this.defaultTriggerText = label?.textContent || ""
    this.remote = createRemoteQuery()
    this.syncSelectedState()
    this.setSearchState(this.searchModeValue === "remote" ? "hint" : "idle")
    this.isOpen = false
    this.menuPlacement = "bottom"
    this.viewportWatch = watchViewport(() => {
      if (this.isOpen) this.positionMenu()
    })

    this.outsideClick = onClickOutside(document, () => this.close(), {
      roots: () => [this.element, this.dropdownTarget]
    })
    this.outsideClick.add()
  }

  disconnect() {
    cancelOverlayHide(this.dropdownTarget)
    this.viewportWatch?.remove()
    this.hideMenu()
    this.outsideClick?.remove()
    this.remote?.stop()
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

  open() {
    this.isOpen = true
    this.triggerTarget.setAttribute("aria-expanded", "true")
    this.chevronTarget.style.transform = "rotate(180deg)"
    this.showMenu()
    playOverlayEnter(this.dropdownTarget, {
      beforeAnimate: () => this.positionMenu()
    })
    this.viewportWatch?.add()

    if (this.searchableValue && this.hasSearchInputTarget) {
      this.searchInputTarget.focus()
    }

    if (this.searchModeValue === "remote" && this.hasSearchInputTarget && this.searchInputTarget.value.trim().length < this.minSearchLengthValue) {
      this.setSearchState("hint")
    }
  }

  close() {
    if (!this.isOpen) {
      return
    }

    this.isOpen = false
    this.triggerTarget.setAttribute("aria-expanded", "false")
    this.chevronTarget.style.transform = "rotate(0deg)"
    this.viewportWatch?.remove()
    playOverlayExit(this.dropdownTarget, {
      placement: this.menuPlacement || "bottom",
      onHidden: () => this.hideMenu()
    })

    if (this.hasSearchInputTarget) {
      this.searchInputTarget.value = ""
      this.showAllOptions()
    }

    if (this.searchModeValue === "remote") {
      this.setSearchState("hint")
    }
  }

  showMenu() {
    const menu = this.dropdownTarget
    if (!menu || typeof menu.showPopover !== "function") return
    if (typeof menu.matches === "function" && menu.matches(":popover-open")) return

    menu.showPopover()
  }

  hideMenu() {
    const menu = this.dropdownTarget
    if (!menu || typeof menu.hidePopover !== "function") return
    if (typeof menu.matches === "function" && !menu.matches(":popover-open")) return

    menu.hidePopover()
  }

  positionMenu() {
    const menu = this.dropdownTarget
    const trigger = this.triggerTarget
    if (!menu || !trigger || typeof trigger.getBoundingClientRect !== "function") return "bottom"
    if (typeof menu.getBoundingClientRect !== "function" || typeof window === "undefined") return "bottom"

    const triggerBox = trigger.getBoundingClientRect()
    menu.style.width = `${triggerBox.width}px`
    menu.style.right = "auto"
    menu.style.bottom = "auto"

    const edge = readEdgeOffset(menu)
    const menuBox = menu.getBoundingClientRect()
    const placed = place(
      triggerBox,
      { width: triggerBox.width, height: menuBox.height },
      { width: window.innerWidth, height: window.innerHeight },
      { placement: "bottom", gap: MENU_GAP, edge, flip: true, stickToEdge: true }
    )

    applyFixedPosition(menu, placed)
    this.menuPlacement = placed.placement === "top" ? "top" : "bottom"
    return this.menuPlacement
  }

  selectOption(event) {
    const option = event.currentTarget
    const value = option.dataset.value
    const label = option.dataset.label
    const disabled = option.dataset.disabled === "true"
    
    if (disabled) {
      return
    }

    if (value && label) {
      this.optionLabels.set(value, label)
    }

    if (value && option.dataset.icon) {
      this.optionIcons.set(value, option.dataset.icon)
    }

    if (this.multipleValue) {
      if (this.selectedValues.has(value)) {
        this.selectedValues.delete(value)
      } else {
        this.selectedValues.add(value)
      }
      this.syncSelectedState()
      this.dispatchChange()
      return
    }

    this.selectedValues.clear()
    this.selectedValues.add(value)
    this.syncSelectedState()
    this.close()
    this.dispatchChange()
  }

  selectNestedOption(event) {
    const option = event.currentTarget
    const disabled = option.dataset.disabled === "true"

    if (disabled) {
      return
    }

    const value = option.dataset.value
    const parentValue = option.dataset.parentValue
    const optionType = option.dataset.optionType

    if (optionType === "parent") {
      this.selectParent(parentValue, !this.isParentChecked(this.findParent(parentValue)))
    } else {
      this.selectChild(parentValue, value, !this.selectedValues.has(value))
    }

    this.syncSelectedState()
    this.dispatchChange()
  }

  selectParent(parentValue, checked) {
    const parent = this.findParent(parentValue)

    if (!parent || parent.disabled) {
      return
    }

    if (checked) {
      this.selectedValues.add(parent.value)
      parent.children.forEach((child) => {
        if (!child.disabled) {
          this.selectedValues.add(child.value)
        }
      })
      return
    }

    this.selectedValues.delete(parent.value)
    parent.children.forEach((child) => this.selectedValues.delete(child.value))
  }

  selectChild(parentValue, childValue, checked) {
    const parent = this.findParent(parentValue)
    const child = parent?.children.find((candidate) => candidate.value === childValue)

    if (!parent || !child || child.disabled) {
      return
    }

    if (checked) {
      this.selectedValues.add(child.value)
    } else {
      this.selectedValues.delete(child.value)
    }

    this.syncParentSelection(parent)
  }

  syncParentSelection(parent) {
    if (!parent || parent.disabled) {
      return
    }

    const enabledChildren = parent.children.filter((child) => !child.disabled)

    if (enabledChildren.length === 0) {
      return
    }

    if (enabledChildren.every((child) => this.selectedValues.has(child.value))) {
      this.selectedValues.add(parent.value)
    } else {
      this.selectedValues.delete(parent.value)
    }
  }

  isParentChecked(parent) {
    if (!parent) {
      return false
    }

    const enabledChildren = parent.children.filter((child) => !child.disabled)

    if (enabledChildren.length === 0) {
      return this.selectedValues.has(parent.value)
    }

    return this.selectedValues.has(parent.value) && enabledChildren.every((child) => this.selectedValues.has(child.value))
  }

  isParentIndeterminate(parent) {
    if (!parent) {
      return false
    }

    const enabledChildren = parent.children.filter((child) => !child.disabled)

    if (enabledChildren.length === 0) {
      return false
    }

    const selectedChildren = enabledChildren.filter((child) => this.selectedValues.has(child.value))
    return selectedChildren.length > 0 && selectedChildren.length < enabledChildren.length
  }

  removeChip(event) {
    event.preventDefault()
    event.stopPropagation()

    const value = String(event.currentTarget?.dataset?.value || "")
    if (!value) {
      return
    }

    if (this.nestedValue) {
      const parent = this.findParent(value)
      if (parent) {
        this.selectParent(value, false)
      } else {
        const childParent = this.nestedOptions.find((candidate) => candidate.children.some((child) => child.value === value))
        this.selectedValues.delete(value)
        this.syncParentSelection(childParent)
      }
    } else {
      this.selectedValues.delete(value)
    }

    this.syncSelectedState()
    this.dispatchChange()
  }

  removeChipKeydown(event) {
    if (event.key !== "Enter" && event.key !== " ") {
      return
    }

    this.removeChip(event)
  }

  collectOptionLabels() {
    const labels = new Map()
    this.optionIcons = new Map()

    if (this.hasOptionsListTarget) {
      this.optionsListTarget.querySelectorAll("[role='option']").forEach((option) => {
        const value = option.dataset.value
        const label = option.dataset.label

        if (value && label) {
          labels.set(value, label)
        }

        if (value && option.dataset.icon) {
          this.optionIcons.set(value, option.dataset.icon)
        }
      })
    }

    return labels
  }

  initialSelectedValues() {
    if (this.multipleValue) {
      if (!this.hasHiddenInputsTarget) {
        return []
      }

      return Array.from(this.hiddenInputsTarget.querySelectorAll("input[type='hidden']"))
        .map((input) => input.value)
        .filter((value) => value !== "")
    }

    if (!this.hasHiddenInputTarget || this.hiddenInputTarget.value === "") {
      return []
    }

    return [this.hiddenInputTarget.value]
  }

  syncSelectedState() {
    this.updateSelectedState()
    this.updateHiddenInputs()
    this.updateTriggerDisplay()
  }

  dispatchChange() {
    const changeEvent = new Event("change", { bubbles: true })

    if (this.multipleValue && this.hasHiddenInputsTarget) {
      const firstInput = this.hiddenInputsTarget.querySelector("input[type='hidden']")
      if (firstInput) {
        firstInput.dispatchEvent(changeEvent)
      } else {
        this.hiddenInputsTarget.dispatchEvent(changeEvent)
      }
      return
    }

    if (this.hasHiddenInputTarget) {
      this.hiddenInputTarget.dispatchEvent(changeEvent)
    }
  }

  updateSelectedState() {
    if (this.nestedValue) {
      this.updateNestedSelectedState()
      return
    }

    const allOptions = this.optionsListTarget.querySelectorAll("[role='option']")
    
    allOptions.forEach(option => {
      const isSelected = this.selectedValues.has(option.dataset.value)
      option.setAttribute("aria-selected", isSelected.toString())

      if (isSelected) {
        if (this.multipleValue) {
          option.classList.remove("bg-[var(--surface-active-background-color)]", "text-[var(--surface-active-text-color)]")
          option.classList.add("hover:bg-[var(--surface-hover-background-color)]", "text-[var(--surface-content-color)]")
        } else {
          option.classList.add("bg-[var(--surface-active-background-color)]", "text-[var(--surface-active-text-color)]")
          option.classList.remove("hover:bg-[var(--surface-hover-background-color)]", "text-[var(--surface-content-color)]")
        }
      } else {
        option.classList.remove("bg-[var(--surface-active-background-color)]", "text-[var(--surface-active-text-color)]")
        option.classList.add("hover:bg-[var(--surface-hover-background-color)]", "text-[var(--surface-content-color)]")
      }
    })
  }

  updateNestedSelectedState() {
    const allOptions = this.optionsListTarget.querySelectorAll("[role='option']")

    allOptions.forEach(option => {
      const parent = this.findParent(option.dataset.parentValue)
      const isParent = option.dataset.optionType === "parent"
      const checked = isParent ? this.isParentChecked(parent) : this.selectedValues.has(option.dataset.value)
      const indeterminate = isParent ? this.isParentIndeterminate(parent) : false

      option.setAttribute("aria-selected", checked.toString())
      option.dataset.indeterminate = indeterminate.toString()

      const checkbox = option.querySelector("input[type='checkbox']")
      if (checkbox) {
        checkbox.checked = checked
        checkbox.indeterminate = indeterminate
      }

      if (checked) {
        if (this.multipleValue) {
          option.classList.remove("bg-[var(--surface-active-background-color)]", "text-[var(--surface-active-text-color)]", "bg-[var(--surface-hover-background-color)]")
          option.classList.add("hover:bg-[var(--surface-hover-background-color)]", "text-[var(--surface-content-color)]")
        } else {
          option.classList.add("bg-[var(--surface-active-background-color)]", "text-[var(--surface-active-text-color)]")
          option.classList.remove("hover:bg-[var(--surface-hover-background-color)]", "text-[var(--surface-content-color)]", "bg-[var(--surface-hover-background-color)]")
        }
      } else if (indeterminate) {
        option.classList.add("bg-[var(--surface-hover-background-color)]", "text-[var(--surface-content-color)]")
        option.classList.remove("bg-[var(--surface-active-background-color)]", "text-[var(--surface-active-text-color)]")
      } else {
        option.classList.remove("bg-[var(--surface-active-background-color)]", "text-[var(--surface-active-text-color)]", "bg-[var(--surface-hover-background-color)]")
        option.classList.add("hover:bg-[var(--surface-hover-background-color)]", "text-[var(--surface-content-color)]")
      }
    })
  }

  updateHiddenInputs() {
    if (this.multipleValue) {
      if (!this.hasHiddenInputsTarget) {
        return
      }

      this.hiddenInputsTarget.innerHTML = ""
      const values = this.selectedOrderedValues()

      if (values.length === 0) {
        const input = this.buildHiddenInput("")
        this.hiddenInputsTarget.appendChild(input)
        return
      }

      values.forEach((value) => {
        const input = this.buildHiddenInput(value)
        this.hiddenInputsTarget.appendChild(input)
      })
      return
    }

    if (this.hasHiddenInputTarget) {
      const [firstValue] = Array.from(this.selectedValues)
      this.hiddenInputTarget.value = firstValue || ""
    }
  }

  buildHiddenInput(value) {
    const input = document.createElement("input")
    input.type = "hidden"
    input.name = this.inputNameValue
    input.value = value
    return input
  }

  updateTriggerDisplay() {
    if (this.multipleValue) {
      this.updateChipVisibility()
      return
    }

    const [firstValue] = Array.from(this.selectedValues)
    const labelTarget = this.hasValueLabelTarget ? this.valueLabelTarget : this.triggerTarget.querySelector("span")

    if (!labelTarget) {
      return
    }

    if (!firstValue) {
      labelTarget.textContent = this.defaultTriggerText
      this.renderTriggerIcon(null)
      return
    }

    const selectedOption = this.hasOptionsListTarget
      ? this.optionsListTarget.querySelector(`[data-value='${CSS.escape(firstValue)}']`)
      : null
    const label = selectedOption?.dataset?.label || this.optionLabels.get(firstValue) || this.defaultTriggerText

    labelTarget.textContent = label
    this.renderTriggerIcon(selectedOption)
  }

  renderTriggerIcon(optionElement) {
    if (!this.hasValueIconTarget) {
      return
    }

    const svg = optionElement?.querySelector?.("svg")
    if (!svg) {
      this.valueIconTarget.classList.remove("inline-flex")
      this.valueIconTarget.classList.add("hidden")
      this.valueIconTarget.replaceChildren()
      return
    }

    this.valueIconTarget.classList.add("inline-flex")
    this.valueIconTarget.classList.remove("hidden")
    this.valueIconTarget.replaceChildren(svg.cloneNode(true))
  }

  normalizeIcon(name) {
    const icon = String(name || "").trim().toLowerCase()
    return /^[a-z0-9]+(?:-[a-z0-9]+)*$/.test(icon) ? icon : ""
  }

  updateChipVisibility() {
    Array.from(this.selectedValues).forEach((value) => this.ensureChip(value))

    const chips = this.element.querySelectorAll("[data-flat-pack--select-target='chip']")
    chips.forEach((chip) => {
      const isSelected = this.selectedValues.has(chip.dataset.value)
      chip.classList.toggle("hidden", !isSelected)
    })

    if (this.hasPlaceholderTarget) {
      this.placeholderTarget.classList.toggle("hidden", this.selectedValues.size > 0)
    }
  }

  ensureChip(value) {
    if (!this.multipleValue || !value || !this.hasChipsContainerTarget) {
      return
    }

    const existing = this.chipsContainerTarget.querySelector(`[data-value='${CSS.escape(value)}']`)
    if (existing) {
      return
    }

    const label = this.optionLabels.get(value)
    if (!label) {
      return
    }

    const sourceIcon = this.optionElement(value)?.querySelector("svg")
    const chip = document.createElement("span")
    chip.setAttribute("data-flat-pack--select-target", "chip")
    chip.dataset.value = value
    chip.innerHTML = `
      <span class="inline-flex items-center gap-1.5 rounded-(--chip-border-radius) font-medium border transition-colors duration-base bg-(--surface-muted-background-color) text-(--surface-content-color) border-(--surface-border-color) text-xs px-(--chip-padding-x-sm) py-(--button-padding-y-sm)">
        <span>${this.escapeHtml(label)}</span>
        <span class="inline-flex items-center justify-center cursor-pointer rounded-(--chip-border-radius)" role="button" tabindex="0" aria-label="${this.escapeHtml(flatPackCopy("select.remove", {label}))}" data-action="click->flat-pack--select#removeChip keydown->flat-pack--select#removeChipKeydown" data-value="${this.escapeHtml(value)}">
          <svg xmlns="http://www.w3.org/2000/svg" fill="none" viewBox="0 0 24 24" stroke-width="1.5" stroke="currentColor" class="h-4 w-4">
            <path stroke-linecap="round" stroke-linejoin="round" d="M6 18 18 6M6 6l12 12" />
          </svg>
        </span>
      </span>
    `

    if (sourceIcon) {
      const row = chip.querySelector("span")
      row?.insertBefore(sourceIcon.cloneNode(true), row.firstChild)
    }

    this.chipsContainerTarget.appendChild(chip)
  }

  search(event) {
    const query = String(event.target.value || "").trim()

    if (this.searchModeValue === "remote") {
      this.searchRemote(query)
      return
    }

    const normalizedQuery = query.toLowerCase()

    if (this.nestedValue) {
      this.searchNestedOptions(normalizedQuery)
      return
    }

    const options = this.optionsListTarget.querySelectorAll("[role='option']")
    
    options.forEach(option => {
      const label = option.dataset.label.toLowerCase()
      
      if (label.includes(normalizedQuery)) {
        option.style.display = "flex"
      } else {
        option.style.display = "none"
      }
    })
  }

  searchNestedOptions(normalizedQuery) {
    this.nestedOptions.forEach((parent) => {
      const parentOption = this.optionElement(parent.value)
      const parentMatches = parent.label.toLowerCase().includes(normalizedQuery)
      const matchingChildren = parent.children.filter((child) => child.label.toLowerCase().includes(normalizedQuery))
      const showParent = normalizedQuery === "" || parentMatches || matchingChildren.length > 0

      if (parentOption) {
        parentOption.style.display = showParent ? "flex" : "none"
      }

      parent.children.forEach((child) => {
        const childOption = this.optionElement(child.value)
        if (!childOption) {
          return
        }

        const childMatches = child.label.toLowerCase().includes(normalizedQuery)
        childOption.style.display = normalizedQuery === "" || parentMatches || childMatches ? "flex" : "none"
      })
    })
  }

  searchRemote(query) {
    if (!this.hasSearchEndpointValue) {
      return
    }

    this.remote.clearDebounce()

    if (query.length < this.minSearchLengthValue) {
      this.showAllOptions()
      this.setSearchState("hint")
      return
    }

    this.setSearchState("loading")

    this.remote.debounce(250, async () => {
      try {
        const response = await this.remote.fetch(this.searchEndpointValue, {
          query,
          param: this.searchParamValue
        })

        if (!response.ok) {
          this.renderRemoteOptions([])
          this.setSearchState("empty")
          return
        }

        const payload = await response.json()
        const items = this.normalizeRemoteItems(payload)

        this.renderRemoteOptions(items)
        this.setSearchState(items.length > 0 ? "results" : "empty")
      } catch (error) {
        if (error?.name !== "AbortError") {
          this.renderRemoteOptions([])
          this.setSearchState("empty")
        }
      }
    })
  }

  normalizeRemoteItems(payload) {
    const items = Array.isArray(payload) ? payload : payload?.items
    if (!Array.isArray(items)) {
      return []
    }

    return items
      .map((item) => {
        const value = String(item?.value || "").trim()
        const label = String(item?.label || "").trim()

        if (!value || !label) {
          return null
        }

        return {
          value,
          label,
          disabled: item?.disabled === true,
          icon: this.normalizeIcon(item?.icon),
          icon_svg: typeof item?.icon_svg === "string" ? item.icon_svg : ""
        }
      })
      .filter(Boolean)
  }

  renderRemoteOptions(items) {
    if (!this.hasOptionsListTarget) {
      return
    }

    this.optionsListTarget.innerHTML = items.map((item) => this.optionMarkup(item)).join("")
    this.optionsListTarget.dataset.resultsCount = String(items.length)
    items.forEach((item) => {
      this.optionLabels.set(item.value, item.label)
      if (item.icon) {
        this.optionIcons.set(item.value, item.icon)
      }
    })
    this.updateSelectedState()
    this.updateTriggerDisplay()
  }

  optionMarkup(item) {
    const value = this.escapeHtml(item.value)
    const label = this.escapeHtml(item.label)
    const icon = this.normalizeIcon(item.icon)
    const iconSvg = allowlistedIconSvg(item.icon_svg)
    const selected = this.selectedValues.has(item.value)
    const disabled = item.disabled === true
    const optionClasses = disabled
      ? "flex items-center gap-[var(--dropdown-item-gap)] px-[var(--select-option-padding-x)] py-[var(--select-option-padding-y)] text-sm rounded-[var(--dropdown-item-radius)] transition-colors duration-base opacity-50 cursor-not-allowed text-[var(--surface-muted-content-color)]"
      : selected
      ? (this.multipleValue
        ? "flex items-center gap-[var(--dropdown-item-gap)] px-[var(--select-option-padding-x)] py-[var(--select-option-padding-y)] text-sm rounded-[var(--dropdown-item-radius)] transition-colors duration-base hover:bg-[var(--surface-hover-background-color)] cursor-pointer text-[var(--surface-content-color)]"
        : "flex items-center gap-[var(--dropdown-item-gap)] px-[var(--select-option-padding-x)] py-[var(--select-option-padding-y)] text-sm rounded-[var(--dropdown-item-radius)] transition-colors duration-base bg-[var(--surface-active-background-color)] text-[var(--surface-active-text-color)] cursor-pointer")
      : "flex items-center gap-[var(--dropdown-item-gap)] px-[var(--select-option-padding-x)] py-[var(--select-option-padding-y)] text-sm rounded-[var(--dropdown-item-radius)] transition-colors duration-base hover:bg-[var(--surface-hover-background-color)] cursor-pointer text-[var(--surface-content-color)]"
    const iconAttr = icon ? ` data-icon="${this.escapeHtml(icon)}"` : ""

    return `<div role="option" class="${optionClasses}" data-action="click->flat-pack--select#selectOption" data-value="${value}" data-label="${label}"${iconAttr} data-disabled="${disabled}" aria-selected="${selected}">${iconSvg}<span class="min-w-0 truncate">${label}</span></div>`
  }

  setSearchState(state) {
    if (this.searchModeValue !== "remote") {
      return
    }

    const showSearchStatus = state === "hint" || state === "loading" || state === "empty"

    if (this.hasSearchStatusTarget) {
      this.searchStatusTarget.classList.toggle("hidden", !showSearchStatus)
    }

    if (this.hasSearchHintTarget) {
      this.searchHintTarget.classList.toggle("hidden", state !== "hint")
    }

    if (this.hasLoadingStateTarget) {
      this.loadingStateTarget.classList.toggle("hidden", state !== "loading")
    }

    if (this.hasEmptyStateTarget) {
      this.emptyStateTarget.classList.toggle("hidden", state !== "empty")
    }
  }

  showAllOptions() {
    const options = this.optionsListTarget.querySelectorAll("[role='option']")
    options.forEach(option => {
      option.style.display = "flex"
    })
  }

  selectedOrderedValues() {
    if (!this.nestedValue) {
      return Array.from(this.selectedValues)
    }

    const orderedValues = []

    this.nestedOptions.forEach((parent) => {
      if (this.selectedValues.has(parent.value)) {
        orderedValues.push(parent.value)
      }

      parent.children.forEach((child) => {
        if (this.selectedValues.has(child.value)) {
          orderedValues.push(child.value)
        }
      })
    })

    this.selectedValues.forEach((value) => {
      if (!orderedValues.includes(value)) {
        orderedValues.push(value)
      }
    })

    return orderedValues
  }

  normalizeNestedSelectedValues() {
    if (!this.nestedValue) {
      return
    }

    this.nestedOptions.forEach((parent) => {
      if (this.selectedValues.has(parent.value)) {
        parent.children.forEach((child) => {
          if (!child.disabled) {
            this.selectedValues.add(child.value)
          }
        })
      }

      this.syncParentSelection(parent)
    })
  }

  normalizedNestedOptions() {
    if (!this.nestedValue || !this.hasOptionsValue || !Array.isArray(this.optionsValue)) {
      return []
    }

    return this.optionsValue.map((parent) => {
      const value = String(parent?.value || parent?.id || "")
      const children = Array.isArray(parent?.children) ? parent.children : []

      return {
        value,
        label: String(parent?.label || value),
        disabled: parent?.disabled === true,
        children: children.map((child) => {
          const childValue = String(child?.value || child?.id || "")

          return {
            value: childValue,
            label: String(child?.label || childValue),
            disabled: child?.disabled === true
          }
        }).filter((child) => child.value !== "")
      }
    }).filter((parent) => parent.value !== "")
  }

  findParent(parentValue) {
    return this.nestedOptions.find((parent) => parent.value === parentValue)
  }

  optionElement(value) {
    return this.optionsListTarget.querySelector(`[data-value='${CSS.escape(value || "")}']`)
  }

  escapeHtml(value) {
    return String(value)
      .replaceAll("&", "&amp;")
      .replaceAll("<", "&lt;")
      .replaceAll(">", "&gt;")
      .replaceAll('"', "&quot;")
      .replaceAll("'", "&#39;")
  }
}
