import { Controller } from "@hotwired/stimulus"

const FIELD_SELECTOR = "input[name], select[name], textarea[name]"

export default class extends Controller {
  static targets = ["trigger"]
  static values = { modalId: String }

  connect() {
    this.onOpened = this.onOpened.bind(this)
    this.onClosed = this.onClosed.bind(this)
    this.bindModal()
    this.bindForm()
  }

  disconnect() {
    this.unbindModal()
  }

  bindModal() {
    this.unbindModal()
    this.modal = document.getElementById(this.modalIdValue)
    if (!this.modal) return

    this.modal.addEventListener("flat-pack:modal-opened", this.onOpened)
    this.modal.addEventListener("flat-pack:modal-closed", this.onClosed)
  }

  unbindModal() {
    if (!this.modal) return

    this.modal.removeEventListener("flat-pack:modal-opened", this.onOpened)
    this.modal.removeEventListener("flat-pack:modal-closed", this.onClosed)
  }

  onOpened() {
    this.bindForm()
    this.setExpanded(true)
    this.focusInput()
  }

  onClosed() {
    this.setExpanded(false)
    this.closeDropdown()
  }

  bindForm() {
    const form = this.hostForm()
    const modal = this.modalElement()
    if (!form || !modal) return

    if (!form.id) {
      form.id = `fp-search-form-${this.modalIdValue}`
    }

    modal.querySelectorAll(FIELD_SELECTOR).forEach((field) => {
      field.setAttribute("form", form.id)
    })
  }

  hostForm() {
    return this.element.closest("form")
  }

  modalElement() {
    return this.modal || document.getElementById(this.modalIdValue)
  }

  focusInput() {
    const input = this.searchInput()
    if (input && typeof input.focus === "function") input.focus()
  }

  searchInput() {
    return this.modalElement()?.querySelector("[data-flat-pack--search-input-target='input']")
  }

  closeDropdown() {
    const modal = this.modalElement()
    if (!modal) return

    const dropdown = modal.querySelector("[data-flat-pack--search-target='dropdown']")
    const input = modal.querySelector("[data-flat-pack--search-target='input']")
    dropdown?.classList.add("hidden")
    input?.setAttribute("aria-expanded", "false")
  }

  setExpanded(open) {
    if (!this.hasTriggerTarget) return

    this.triggerTarget.setAttribute("aria-expanded", open ? "true" : "false")
  }
}
