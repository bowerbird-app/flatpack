import { Controller } from "@hotwired/stimulus"
import { flatPackCopy } from "flat_pack/copy"
import { onClickOutside } from "flat_pack/click_outside"
import { createRemoteQuery } from "flat_pack/remote_query"

export default class extends Controller {
  static targets = ["input", "dropdown", "results", "noResults", "loading", "trailing"]
  static values = {
    url: String,
    param: { type: String, default: "q" },
    minCharacters: { type: Number, default: 2 },
    debounce: { type: Number, default: 250 },
    items: { type: Array, default: [] }
  }

  connect() {
    this.remote = createRemoteQuery()
    this.outsideClick = onClickOutside(document, () => this.close(), {
      roots: () => this.element
    })
    this.outsideClick.add()
  }

  disconnect() {
    this.outsideClick?.remove()
    this.remote?.stop()
  }

  search() {
    const query = this.inputTarget.value.trim()

    if (query.length < this.minCharactersValue) {
      this.resetResults()
      this.close()
      return
    }

    if (this.itemsValue.length > 0) {
      this.renderResults(this.filterLocalItems(query))
      return
    }

    this.remote.debounce(this.debounceValue, () => {
      this.showLoading()
      this.fetchResults(query)
    })
  }

  filterLocalItems(query) {
    const normalizedQuery = query.toLowerCase()
    const extras = this.trailingParams()

    return this.itemsValue
      .map((item) => ({item, score: this.scoreItem(item, normalizedQuery)}))
      .filter(({item, score}) => score > 0 && this.matchesTrailing(item, extras))
      .sort((left, right) => {
        if (right.score !== left.score) return right.score - left.score
        const leftTitle = String(left.item.title || left.item.label || "")
        const rightTitle = String(right.item.title || right.item.label || "")
        return leftTitle.localeCompare(rightTitle)
      })
      .slice(0, 10)
      .map(({item}) => item)
  }

  scoreItem(item, query) {
    const title = String(item.title || item.label || "").toLowerCase()
    const description = String(item.description || "").toLowerCase()
    const titleWords = this.searchWords(title)
    const descriptionWords = this.searchWords(description)

    if (title === query) return 100
    if (title.startsWith(query)) return 90
    if (title.includes(query)) return 80
    if (titleWords.some((word) => word.startsWith(query))) return 70
    if (description === query || description.startsWith(query)) return 40
    if (query.includes(" ") && description.includes(query)) return 30
    if (descriptionWords.some((word) => word === query || word === `${query}s`)) return 20

    return 0
  }

  searchWords(text) {
    return text.split(/[^a-z0-9]+/).filter(Boolean)
  }

  open() {
    this.dropdownTarget.classList.remove("hidden")
    this.inputTarget.setAttribute("aria-expanded", "true")
  }

  close() {
    this.dropdownTarget.classList.add("hidden")
    this.inputTarget.setAttribute("aria-expanded", "false")
  }

  handleKeydown(event) {
    if (event.key !== "Escape") return

    const dropdownOpen = !this.dropdownTarget.classList.contains("hidden")
    const inDialog = Boolean(this.element.closest?.("[role='dialog']"))

    if (inDialog && dropdownOpen) {
      event.stopPropagation()
      this.close()
      return
    }

    this.close()
    if (!inDialog) this.inputTarget.blur()
  }

  async fetchResults(query) {
    try {
      const response = await this.remote.fetch(this.urlValue, {
        query,
        param: this.paramValue,
        params: this.trailingParams()
      })

      if (!response.ok) {
        throw new Error(`Search request failed: ${response.status}`)
      }

      const payload = await response.json()
      const results = Array.isArray(payload) ? payload : (payload.results || [])
      this.renderResults(results)
    } catch (error) {
      if (error.name !== "AbortError") {
        this.renderResults([])
      }
    }
  }

  renderResults(results) {
    this.hideLoading()
    this.resultsTarget.replaceChildren()

    if (results.length === 0) {
      this.noResultsTarget.classList.remove("hidden")
      this.open()
      return
    }

    this.noResultsTarget.classList.add("hidden")

    results.forEach((result) => {
      this.resultsTarget.append(this.buildResultItem(result))
    })

    this.open()
  }

  buildResultItem(result) {
    const listItem = document.createElement("li")
    listItem.className = "border-b border-[var(--search-result-divider-color)] last:border-b-0"

    const link = document.createElement("a")
    link.className = "block rounded-[var(--dropdown-item-radius)] px-[var(--search-result-padding-x)] py-[var(--search-result-padding-y)] hover:bg-[var(--search-result-hover-background-color)] focus:outline-none focus:bg-[var(--search-result-hover-background-color)]"
    link.href = result.url || "#"

    const title = document.createElement("div")
    title.className = "text-sm font-medium text-[var(--search-result-title-color)]"
    title.textContent = result.title || result.label || flatPackCopy("search.result_fallback")
    link.append(title)

    if (result.description) {
      const description = document.createElement("div")
      description.className = "mt-0.5 text-xs text-[var(--search-result-description-color)]"
      description.textContent = result.description
      link.append(description)
    }

    listItem.append(link)
    return listItem
  }

  trailingParams() {
    if (!this.hasTrailingTarget) return {}

    const params = {}
    this.trailingTarget.querySelectorAll("input[name], select[name], textarea[name]").forEach((field) => {
      const value = this.trailingValue(field)
      if (value == null) return
      params[field.name] = value
    })
    return params
  }

  trailingValue(field) {
    if (field.disabled || field.name === this.paramValue) return null

    const type = String(field.type || "").toLowerCase()
    if (type === "submit" || type === "button" || type === "file" || type === "reset" || type === "image") return null
    if ((type === "checkbox" || type === "radio") && !field.checked) return null

    if (type === "select-multiple") {
      const selected = [...field.selectedOptions].map((option) => option.value.trim()).filter(Boolean)
      return selected.length ? selected.join(",") : null
    }

    const value = String(field.value ?? "").trim()
    return value === "" ? null : value
  }

  matchesTrailing(item, extras) {
    return Object.entries(extras).every(([key, value]) => {
      if (!Object.prototype.hasOwnProperty.call(item, key)) return true
      if (item[key] == null || item[key] === "") return true
      return String(item[key]) === String(value)
    })
  }

  resetResults() {
    this.resultsTarget.replaceChildren()
    this.noResultsTarget.classList.add("hidden")
    this.hideLoading()
  }

  showLoading() {
    this.loadingTarget.classList.remove("hidden")
    this.noResultsTarget.classList.add("hidden")
    this.resultsTarget.replaceChildren()
  }

  hideLoading() {
    this.loadingTarget.classList.add("hidden")
  }
}
