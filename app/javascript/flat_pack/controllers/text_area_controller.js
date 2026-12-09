// FlatPack Text Area Stimulus Controller
import { Controller } from "@hotwired/stimulus"
import { flatPackCopy } from "flat_pack/copy"

export default class extends Controller {
  static targets = ["textarea", "count"]
  static values = {
    autogrow: { type: Boolean, default: true },
    submitOnEnter: { type: Boolean, default: false },
    characterCountEnabled: Boolean,
    minCharacters: Number,
    maxCharacters: Number,
    chat: { type: Boolean, default: false }
  }

  connect() {
    // Auto-expand on initial load only when visible.
    // Hidden containers (e.g. closed modal) report incorrect scrollHeight,
    // which can set a clipped inline height.
    if (!this.#isVisible(this.textareaTarget)) {
      this.textareaTarget.style.height = ""
      this.updateCharacterCount()
      return
    }

    if (this.autogrowValue) {
      this.autoExpand()
    } else {
      this.textareaTarget.style.height = ""
    }

    this.updateCharacterCount()
  }

  autoExpand() {
    if (!this.autogrowValue) {
      this.textareaTarget.style.height = ""
      this.#setChatMultiLine(false)
      this.#alignComposer(false)
      return
    }

    const textarea = this.textareaTarget

    if (!this.#isVisible(textarea)) {
      textarea.style.height = ""
      return
    }

    // Reset height to auto to get the correct scrollHeight
    textarea.style.height = "auto"

    if (this.chatValue) {
      this.#expandChat(textarea)
      return
    }

    this.#alignComposer(this.#contentHeight(textarea) > this.#lineHeight(textarea) + 1)

    // Set the height to match the content
    textarea.style.height = `${textarea.scrollHeight}px`
  }

  handleKeydown(event) {
    if (!this.submitOnEnterValue) {
      return
    }

    if (event.key === "Enter" && !event.shiftKey) {
      event.preventDefault()
      this.submitForm()
    }
  }

  submitForm() {
    const form = this.textareaTarget.closest("form")
    if (form) {
      form.requestSubmit()
    }
  }

  updateCharacterCount() {
    if (!this.characterCountEnabledValue || !this.hasCountTarget) return

    const count = this.textareaTarget.value.length
    const hasMax = this.hasMaxCharactersValue
    const belowMin = this.hasMinCharactersValue && count < this.minCharactersValue
    const aboveMax = hasMax && count > this.maxCharactersValue

    this.countTarget.textContent = hasMax
      ? flatPackCopy("text.characters_with_limit", {count, limit: this.maxCharactersValue})
      : flatPackCopy("text.characters", {count})

    this.countTarget.classList.toggle("text-[var(--color-warning-border)]", belowMin || aboveMax)
    this.countTarget.classList.toggle("text-[var(--surface-muted-content-color)]", !(belowMin || aboveMax))
  }

  // Chat fields measure the text, not the padded scrollHeight. The rounded
  // theme adds 1rem of block padding once the text wraps. Subtracting the
  // padding and border keeps that extra space from sticking after a delete.
  #expandChat(textarea) {
    const lineHeight = this.#lineHeight(textarea)
    const multiLine = this.#contentHeight(textarea) > lineHeight + 1

    this.#setChatMultiLine(multiLine)
    this.#alignComposer(multiLine)

    if (!multiLine) {
      // Equals the current scrollHeight, so a one-line field keeps the
      // theme control height instead of the taller multi-line padding.
      const fitted = this.#contentHeight(textarea) + this.#verticalChrome(textarea)
      textarea.style.height = `${Math.round(fitted)}px`
      return
    }

    // scrollHeight includes padding and not the border. The border-box
    // height has to add the border or the last line sits 2px under the edge.
    const border = this.#border(textarea)
    textarea.style.height = `${Math.round(textarea.scrollHeight + border)}px`
  }

  #border(textarea) {
    const style = getComputedStyle(textarea)
    return this.#px(style.borderTopWidth) + this.#px(style.borderBottomWidth)
  }

  #contentHeight(textarea) {
    return textarea.scrollHeight - this.#verticalChrome(textarea)
  }

  #verticalChrome(textarea) {
    const style = getComputedStyle(textarea)
    return this.#px(style.paddingTop) + this.#px(style.paddingBottom) +
      this.#px(style.borderTopWidth) + this.#px(style.borderBottomWidth)
  }

  #lineHeight(textarea) {
    const style = getComputedStyle(textarea)
    const lineHeight = parseFloat(style.lineHeight)
    if (Number.isFinite(lineHeight)) return lineHeight

    return this.#px(style.fontSize) * 1.25
  }

  #px(value) {
    const parsed = parseFloat(value)
    return Number.isFinite(parsed) ? parsed : 0
  }

  #setChatMultiLine(multiLine) {
    if (!this.chatValue) return

    const shell = this.element.closest("[data-flat-pack-chat-composer]") || this.element
    shell.toggleAttribute("data-flat-pack-chat-multiline", multiLine)
  }

  // Side controls stay centered on one line and sit on the last line after that.
  #alignComposer(multiLine) {
    const composer = this.element.closest?.("[data-flat-pack-chat-composer]")
    const row = composer?.querySelector?.("[data-flat-pack-composer-controls]")
    if (!row) return

    row.classList.toggle("items-end", multiLine)
    row.classList.toggle("items-center", !multiLine)
  }

  #isVisible(element) {
    return !!(element.offsetParent || element.getClientRects().length)
  }
}
