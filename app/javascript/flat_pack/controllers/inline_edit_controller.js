import { Controller } from "@hotwired/stimulus"
import { flatPackCopy } from "flat_pack/copy"
import { prefersReducedMotion } from "controllers/flat_pack/reduced_motion"
import {
  applyFormat,
  hideToolbar,
  keepSelection as preventToolbarFocusLoss,
  placeCaretFromPoint,
  updateToolbarFromSelection
} from "controllers/flat_pack/exec_command_bubble"

const SAVED_HOLD_MS = 1500
const SAVED_BRIEF_MS = 150
const SAVED_FADE_MS = 150
const TOOLBAR_TEMPLATE = "template[data-flat-pack-inline-edit-toolbar]"
const LIVE_TOOLBAR = "data-flat-pack-inline-edit-toolbar-live"
const HOISTED_TEMPLATE = "data-flat-pack-inline-edit-toolbar-hoisted"

const cueGroups = new WeakMap()
const hookedDocuments = new WeakSet()

function cueGroup(doc) {
  let group = cueGroups.get(doc)
  if (!group) {
    group = { fields: new Set(), observer: null, onResize: null, scheduled: false, view: null }
    cueGroups.set(doc, group)
  }
  return group
}

function scheduleCueSync(group) {
  if (group.scheduled) return
  group.scheduled = true
  const view = group.view
  const run = () => {
    group.scheduled = false
    flushCueSync(group)
  }
  if (view && typeof view.requestAnimationFrame === "function") view.requestAnimationFrame(run)
  else run()
}

function flushCueSync(group) {
  const view = group.view
  if (!view || typeof view.getComputedStyle !== "function") return

  const entries = []
  for (const controller of group.fields) {
    const surface = controller.surface
    if (!surface || surface === controller.element || !surface.style || !controller.element?.style) continue
    surface.style.fontSize = ""
    controller.element.style.fontSize = ""
    controller.element.style.color = ""
    entries.push({ controller, surface })
  }

  const measured = entries.map(({ surface }) => view.getComputedStyle(surface))
  entries.forEach(({ controller, surface }, index) => {
    const fontSize = measured[index]?.fontSize
    const color = measured[index]?.color
    if (fontSize) {
      surface.style.fontSize = fontSize
      controller.element.style.fontSize = fontSize
    }
    if (color) controller.element.style.color = color
  })
}

function ensureCueObservers(group, doc, view) {
  if (group.observer) return
  group.view = view
  if (typeof view.addEventListener === "function") {
    group.onResize = () => scheduleCueSync(group)
    view.addEventListener("resize", group.onResize)
  }
  const root = doc.documentElement
  const Observer = view.MutationObserver
  if (!root || typeof Observer !== "function") return
  group.observer = new Observer(() => scheduleCueSync(group))
  group.observer.observe(root, { attributes: true, subtree: true, attributeFilter: ["data-theme"] })
}

function releaseCueGroup(group, doc, view) {
  if (group.fields.size > 0) return
  if (group.onResize && view?.removeEventListener) view.removeEventListener("resize", group.onResize)
  group.onResize = null
  if (group.observer) group.observer.disconnect()
  group.observer = null
  cueGroups.delete(doc)
}

function toolbarTemplateFor(element) {
  const frame = element.closest?.("turbo-frame")
  const local = frame?.querySelector?.(TOOLBAR_TEMPLATE)
  if (local) return local
  return element.ownerDocument?.querySelector?.(TOOLBAR_TEMPLATE) || null
}

function hoistToolbarTemplate(element) {
  const doc = element.ownerDocument
  if (!doc?.body || typeof doc.querySelectorAll !== "function") return
  const templates = [...doc.querySelectorAll(TOOLBAR_TEMPLATE)]
  if (templates.some((node) => !node.closest?.("turbo-frame"))) return
  const source = toolbarTemplateFor(element)
  if (!source?.cloneNode) return
  const copy = source.cloneNode(true)
  copy.setAttribute(HOISTED_TEMPLATE, "true")
  doc.body.appendChild(copy)
}

function clearLiveToolbars(doc) {
  if (!doc?.querySelectorAll) return
  doc.querySelectorAll(`[${LIVE_TOOLBAR}]`).forEach((node) => node.remove())
  doc.querySelectorAll(`[${HOISTED_TEMPLATE}]`).forEach((node) => node.remove())
}

function installToolbarPageHooks(doc) {
  if (!doc || hookedDocuments.has(doc) || typeof doc.addEventListener !== "function") return
  hookedDocuments.add(doc)
  doc.addEventListener("turbo:before-cache", () => clearLiveToolbars(doc))
}

export default class extends Controller {
  static targets = ["surface", "field", "live", "state", "bubble"]
  static values = {
    name: String,
    mode: { type: String, default: "text" },
    updateUrl: { type: String, default: "" },
    method: { type: String, default: "patch" },
    required: { type: Boolean, default: false },
    saveOnBlur: { type: Boolean, default: true },
    maxlength: { type: Number, default: 0 },
    label: { type: String, default: "" },
    placeholder: { type: String, default: "" }
  }

  #editing = false
  #saving = false
  #savedSnapshot = null
  #selectionHandler = null
  #savedHoldTimer = null
  #pointerActivated = false
  #emptyWidth = 0
  #widthLocked = false
  #syncingTextCue = false

  connect() {
    this.decorateSurface()
    this.syncEmpty()
    this.syncField()
    this.bindStatusTooltip()
    this.watchTextCue()
    this.captureRestWidth()
    if (this.modeValue === "rich") this.prepareSharedToolbar()
    if (this.#emptyWidth === 0 && typeof globalThis.requestAnimationFrame === "function") {
      globalThis.requestAnimationFrame(() => this.captureRestWidth())
    }
    if (this.element.addEventListener) {
      this.boundPointerEnter = () => {
        if (this.#editing || this.#widthLocked || this.surfaceIsFocused()) return
        this.captureRestWidth()
      }
      this.element.addEventListener("pointerenter", this.boundPointerEnter)
    }
  }

  disconnect() {
    this.releaseSharedToolbar()
    if (this.boundMorph && this.element.removeEventListener) {
      this.element.removeEventListener("turbo:before-morph-element", this.boundMorph)
    }
    this.teardownTextCue()
    if (this.boundPointerEnter && this.element.removeEventListener) {
      this.element.removeEventListener("pointerenter", this.boundPointerEnter)
    }
    if (this.boundStatusLeave && this.hasStateTarget && this.stateTarget.removeEventListener) {
      this.stateTarget.removeEventListener("mouseleave", this.boundStatusLeave)
    }
    this.teardownEditing({ restore: false })
    this.clearSavedHold()
  }

  get surface() {
    if (this.hasSurfaceTarget) return this.surfaceTarget
    return this.findSurface()
  }

  findSurface() {
    return this.element.querySelector("[data-inline-edit-target]")
      || this.element.querySelector("h1, h2, h3, h4, h5, h6")
      || this.element.querySelector("p")
      || this.element
  }

  syncTextCue() {
    if (this.#syncingTextCue) return
    const surface = this.surface
    const view = this.element?.ownerDocument?.defaultView
    if (!surface || !view || surface === this.element || typeof view.getComputedStyle !== "function") return
    if (!surface.style || !this.element.style) return

    this.#syncingTextCue = true
    try {
      surface.style.fontSize = ""
      this.element.style.fontSize = ""
      this.element.style.color = ""
      const measured = view.getComputedStyle(surface)
      const fontSize = measured.fontSize
      const color = measured.color
      if (fontSize) {
        surface.style.fontSize = fontSize
        this.element.style.fontSize = fontSize
      }
      if (color) this.element.style.color = color
    } finally {
      this.#syncingTextCue = false
    }
  }

  watchTextCue() {
    const doc = this.element?.ownerDocument
    const view = doc?.defaultView
    if (!doc || !view || typeof view.getComputedStyle !== "function") return

    const group = cueGroup(doc)
    group.fields.add(this)
    this.cueGroup = group
    this.cueDocument = doc
    ensureCueObservers(group, doc, view)
    scheduleCueSync(group)
  }

  teardownTextCue() {
    const group = this.cueGroup
    const doc = this.cueDocument
    if (!group) return
    group.fields.delete(this)
    releaseCueGroup(group, doc, group.view)
    this.cueGroup = null
    this.cueDocument = null
  }

  prepareSharedToolbar() {
    const doc = this.element?.ownerDocument
    if (!doc) return
    installToolbarPageHooks(doc)
    hoistToolbarTemplate(this.element)
    if (!this.element.addEventListener) return
    this.boundMorph = (event) => {
      if (event.target !== this.element) return
      this.releaseSharedToolbar()
    }
    this.element.addEventListener("turbo:before-morph-element", this.boundMorph)
  }

  mountSharedToolbar() {
    const template = toolbarTemplateFor(this.element)
    if (!template?.content?.cloneNode) return
    const doc = this.element.ownerDocument
    let live = doc.querySelector?.(`[${LIVE_TOOLBAR}]`)
    if (!live) {
      const clone = template.content.cloneNode(true)
      live = clone.querySelector?.(".flat-pack-richtext-bubble-menu")
      if (!live) return
      live.setAttribute(LIVE_TOOLBAR, "true")
    }
    if (live.parentElement !== this.element) this.element.appendChild(live)
    this.toolbar = live
  }

  releaseSharedToolbar() {
    const live = this.element?.querySelector?.(`[${LIVE_TOOLBAR}]`)
    if (live) {
      hideToolbar(live)
      live.remove()
    }
    this.toolbar = null
  }

  decorateSurface() {
    const surface = this.surface
    if (!surface) return

    surface.classList.add("fp-inline-edit__surface")
    surface.setAttribute("data-flat-pack--inline-edit-target", "surface")
    surface.setAttribute("role", "textbox")
    surface.setAttribute("tabindex", surface.getAttribute("tabindex") || "0")
    surface.setAttribute("aria-label", this.labelValue)
    surface.setAttribute("aria-placeholder", this.placeholderValue)
    surface.setAttribute("data-placeholder", this.placeholderValue)
    if (this.modeValue !== "text") surface.setAttribute("aria-multiline", "true")
    if (this.requiredValue) surface.setAttribute("aria-required", "true")
    if (this.hasLiveTarget) surface.setAttribute("aria-describedby", this.liveTarget.id)
    if (this.modeValue !== "rich") surface.setAttribute("spellcheck", "false")
  }

  onPointerDown(event) {
    if (event.target?.closest?.(".flat-pack-richtext-bubble-menu")) return
    const surface = this.surface
    if (!surface || (!surface.contains(event.target) && event.target !== surface)) return
    if (this.#editing || !surface.classList.contains("is-empty")) return
    // Focus hides the placeholder. Measure while it is still in the line.
    this.lockEmptyWidth()
  }

  onClick(event) {
    if (event.target?.closest?.(".flat-pack-richtext-bubble-menu")) return
    if (!this.surface?.contains(event.target) && event.target !== this.surface) return

    this.#pointerActivated = true
    this.activate({ clientX: event.clientX, clientY: event.clientY })
  }

  onFocusIn(event) {
    if (!this.surface || !this.surface.contains(event.target) && event.target !== this.surface) return
    this.element.classList.add("is-focused")
    if (this.surface.classList.contains("is-empty")) this.lockEmptyWidth()
    this.revealStatusTooltip()
  }

  onFocusOut(event) {
    if (this.element.contains(event.relatedTarget)) return
    this.element.classList.remove("is-focused")
    this.hideStatusTooltip()
    if (this.#editing && this.saveOnBlurValue) {
      this.commit()
    }
    if (!this.#editing) this.clearEmptyWidthLock()
  }

  onKeydown(event) {
    if (event.target?.closest?.(".flat-pack-richtext-bubble-menu")) return
    if (!this.surface || (!this.surface.contains(event.target) && event.target !== this.surface)) return

    if (!this.#editing) {
      if (event.key === "Enter") {
        event.preventDefault()
        this.activate()
      }
      return
    }

    if (event.key === "Escape") {
      event.preventDefault()
      this.cancel()
      return
    }

    if (this.modeValue === "text") {
      if (event.key === "Enter") {
        event.preventDefault()
        this.commit()
      } else if (event.key === "Tab") {
        this.commit()
      }
      return
    }

    if ((event.metaKey || event.ctrlKey) && event.key === "Enter") {
      event.preventDefault()
      this.commit()
    }
  }

  keepSelection(event) {
    preventToolbarFocusLoss(event)
  }

  format(event) {
    applyFormat(event.currentTarget.dataset.command, { editorEl: this.surface })
    this.syncEmpty()
    this.syncField()
  }

  activate({ clientX, clientY } = {}) {
    if (this.#editing || this.#saving) return
    const surface = this.surface
    if (!surface) return

    this.#savedSnapshot = this.readValue()
    this.#editing = true
    this.clearSavedHold()
    if (surface.classList.contains("is-empty")) this.lockEmptyWidth()
    this.element.classList.add("is-editing")
    this.element.classList.remove("is-error")
    this.clearState()
    surface.setAttribute("contenteditable", this.contentEditableValue())
    surface.setAttribute("aria-invalid", "false")
    this.clearLive()
    surface.focus()

    if (this.#pointerActivated && clientX != null && clientY != null) {
      placeCaretFromPoint(surface, clientX, clientY)
    } else if (surface.classList.contains("is-empty")) {
      this.placeCaretAt(0)
    }

    this.#pointerActivated = false
    this.bindPaste()
    this.bindInput()

    if (this.modeValue === "rich") {
      this.mountSharedToolbar()
      if (this.toolbar) {
        this.#selectionHandler = () => {
          updateToolbarFromSelection(this.toolbar, surface)
        }
        document.addEventListener("selectionchange", this.#selectionHandler)
      }
    }
  }

  cancel() {
    const snapshot = this.#savedSnapshot
    this.writeValue(snapshot)
    this.teardownEditing({ restore: false })
    this.syncField(snapshot ?? "")
    this.syncEmpty()
    this.surface?.focus()
  }

  async commit() {
    if (!this.#editing || this.#saving) return

    const value = this.readValue()
    const validationError = this.validate(value)
    if (validationError) {
      this.fail(validationError, { revert: false })
      return
    }

    const detail = { name: this.nameValue, value, url: this.updateUrlValue || null }
    const saveEvent = this.dispatch("save", { prefix: "flat-pack:inline-edit", cancelable: true, detail })
    if (saveEvent.defaultPrevented) return

    this.syncField(value)

    if (!this.updateUrlValue) {
      this.#savedSnapshot = value
      this.succeed()
      return
    }

    this.#saving = true
    this.showState(flatPackCopy("inline_edit.saving"), { tone: "saving" })
    this.announce(flatPackCopy("inline_edit.saving"))

    try {
      const response = await this.saveRemote(value)
      if (!response.ok) {
        throw new Error(flatPackCopy("inline_edit.save_failed"))
      }
      await this.applyTurboStream(response)
      this.#savedSnapshot = value
      this.succeed()
      this.dispatch("saved", { prefix: "flat-pack:inline-edit", detail })
    } catch (error) {
      this.fail(error.message || flatPackCopy("inline_edit.save_failed"), { revert: true })
      this.dispatch("error", {
        prefix: "flat-pack:inline-edit",
        detail: { ...detail, message: error.message }
      })
    }
  }

  validate(value) {
    const empty = this.modeValue === "rich" ? this.plainText(value).trim() === "" : value.trim() === ""
    if (this.requiredValue && empty) return flatPackCopy("inline_edit.required")
    if (this.maxlengthValue > 0 && this.plainText(value).length > this.maxlengthValue) {
      return flatPackCopy("inline_edit.too_long")
    }
    return null
  }

  async saveRemote(value) {
    const csrfToken = document.querySelector("meta[name=csrf-token], meta[name='csrf-token']")?.content
    const body = new URLSearchParams()
    body.set(this.nameValue, value)
    const method = (this.methodValue || "patch").toLowerCase()
    if (method !== "post") body.set("_method", method)

    return fetch(this.updateUrlValue, {
      method: "POST",
      headers: {
        "X-CSRF-Token": csrfToken || "",
        Accept: "text/vnd.turbo-stream.html, text/html, application/json",
        "Content-Type": "application/x-www-form-urlencoded;charset=UTF-8"
      },
      body,
      credentials: "same-origin"
    })
  }

  async applyTurboStream(response) {
    const contentType = response.headers.get("content-type") || ""
    if (!contentType.includes("turbo-stream")) return
    const html = await response.text()
    if (html && globalThis.Turbo?.renderStreamMessage) {
      globalThis.Turbo.renderStreamMessage(html)
    }
  }

  succeed() {
    this.#saving = false
    this.teardownEditing({ restore: false })
    this.showState(flatPackCopy("inline_edit.saved"), { tone: "saved" })
    this.announce(flatPackCopy("inline_edit.saved"))
    this.clearSavedHold()
    const hold = prefersReducedMotion() ? SAVED_BRIEF_MS : SAVED_HOLD_MS
    this.#savedHoldTimer = globalThis.setTimeout(() => this.dismissSavedLabel(), hold)
  }

  fail(message, { revert }) {
    this.#saving = false
    this.clearSavedHold()
    if (revert) this.writeValue(this.#savedSnapshot)
    this.teardownEditing({ restore: false })
    this.element.classList.add("is-error")
    this.showState(message, { error: true })
    this.announce(message)
    this.surface?.setAttribute("aria-invalid", "true")
    this.syncField()
    this.syncEmpty()
  }

  teardownEditing() {
    const surface = this.surface
    this.#editing = false
    this.element.classList.remove("is-editing")
    this.clearState()
    if (surface) {
      surface.removeAttribute("contenteditable")
      surface.removeEventListener("paste", this.boundPaste)
      surface.removeEventListener("input", this.boundInput)
    }
    if (this.#selectionHandler) {
      document.removeEventListener("selectionchange", this.#selectionHandler)
      this.#selectionHandler = null
    }
    if (this.toolbar) hideToolbar(this.toolbar)
    this.releaseSharedToolbar()
    this.clearEmptyWidthLock()
  }

  bindPaste() {
    this.boundPaste = this.onPaste.bind(this)
    this.surface.addEventListener("paste", this.boundPaste)
  }

  bindInput() {
    this.boundInput = this.onInput.bind(this)
    this.surface.addEventListener("input", this.boundInput)
  }

  onPaste(event) {
    if (this.modeValue === "rich") return
    event.preventDefault()
    let text = event.clipboardData?.getData("text/plain") || ""
    if (this.modeValue === "text") text = text.replace(/[\r\n]+/g, " ")
    document.execCommand("insertText", false, text)
  }

  onInput() {
    if (this.modeValue === "text") this.normalizeSingleLine()
    if (this.maxlengthValue > 0) {
      const text = this.plainText(this.readValue())
      if (text.length > this.maxlengthValue) {
        this.writeValue(this.truncate(this.readValue(), this.maxlengthValue))
      }
    }
    this.syncEmpty()
    this.syncField()
  }

  normalizeSingleLine() {
    const surface = this.surface
    if (!surface) return

    const raw = surface.innerText || ""
    const stripped = raw.replace(/[\r\n]+/g, " ")
    // Chrome leaves a lone break, whose innerText is "\n", after the last character.
    // That is not text. Clear it so the next character is not typed beside a space.
    if (stripped.trim() === "") {
      surface.textContent = ""
      this.placeCaretAt(0)
      return
    }
    if (stripped === raw) return

    surface.textContent = stripped
    this.placeCaretAt(stripped.length)
  }

  placeCaretAt(offset) {
    const surface = this.surface
    if (!surface || typeof document.getSelection !== "function" || typeof document.createRange !== "function") return

    const selection = document.getSelection()
    if (!selection) return

    const range = document.createRange()
    const textNode = Array.from(surface.childNodes || []).find((node) => node.nodeType === 3)
    if (textNode) {
      const next = Math.max(0, Math.min(offset, (textNode.textContent || "").length))
      range.setStart(textNode, next)
    } else {
      range.setStart(surface, 0)
    }
    range.collapse(true)
    selection.removeAllRanges()
    selection.addRange(range)
  }

  captureRestWidth() {
    const surface = this.surface
    if (!surface?.classList?.contains("is-empty") || !surface.getBoundingClientRect) return
    if (this.#editing || this.#widthLocked || this.surfaceIsFocused()) return

    const width = surface.getBoundingClientRect().width
    if (width > 0) this.#emptyWidth = width
  }

  lockEmptyWidth() {
    const surface = this.surface
    if (!surface?.style || !surface.classList?.contains("is-empty")) return

    // Once focused, the placeholder is gone and the live width is the floor.
    // Keep the width measured while the placeholder was still visible.
    let width = this.#emptyWidth
    if (!this.surfaceIsFocused() && surface.getBoundingClientRect) {
      const live = surface.getBoundingClientRect().width
      if (live > 0) width = live
    }
    if (!(width > 0)) return

    this.#emptyWidth = width
    surface.style.minWidth = `${width}px`
    this.#widthLocked = true
  }

  clearEmptyWidthLock() {
    if (!this.#widthLocked) return
    const surface = this.surface
    this.#widthLocked = false
    if (surface?.style?.minWidth) surface.style.minWidth = ""
    this.captureRestWidth()
  }

  readValue() {
    const surface = this.surface
    if (!surface) return ""
    if (this.modeValue === "rich") return surface.innerHTML
    if (this.modeValue === "plain") return this.plainFromSurface(surface)
    return (surface.innerText || surface.textContent || "").replace(/[\r\n]+/g, " ")
  }

  writeValue(value) {
    const surface = this.surface
    if (!surface) return
    if (this.modeValue === "rich") {
      surface.innerHTML = value || ""
      return
    }
    const text = value || ""
    surface.textContent = text
    surface.innerText = text
  }

  plainFromSurface(surface) {
    return (surface.innerText || surface.textContent || "").replace(/\r\n/g, "\n")
  }

  plainText(value) {
    if (this.modeValue !== "rich") return value || ""
    const scratch = document.createElement("div")
    scratch.innerHTML = value || ""
    return scratch.textContent || ""
  }

  truncate(value, limit) {
    if (this.modeValue === "rich") return this.plainText(value).slice(0, limit)
    return (value || "").slice(0, limit)
  }

  syncField(value = this.readValue()) {
    if (this.hasFieldTarget) this.fieldTarget.value = value
  }

  syncEmpty() {
    const surface = this.surface
    if (!surface) return
    const empty = this.plainText(this.readValue()).trim() === ""
    surface.classList.toggle("is-empty", empty)
  }

  contentEditableValue() {
    if (this.modeValue === "rich") return "true"
    const probe = document.createElement("div")
    probe.setAttribute("contenteditable", "plaintext-only")
    return probe.contentEditable === "plaintext-only" ? "plaintext-only" : "true"
  }

  dismissSavedLabel() {
    this.#savedHoldTimer = null
    if (!this.element.classList.contains("is-state-saved")) return
    this.element.classList.remove("is-state-visible")
    const fade = prefersReducedMotion() ? 0 : SAVED_FADE_MS
    this.#savedHoldTimer = globalThis.setTimeout(() => {
      this.#savedHoldTimer = null
      if (this.element.classList.contains("is-state-visible")) return
      this.clearState()
    }, fade)
  }

  showState(text, { error = false, tone = null } = {}) {
    if (!this.hasStateTarget) return
    const words = text || ""
    const tip = this.statusTip()
    if (tip) tip.textContent = words
    this.stateTarget.removeAttribute("title")
    this.element.classList.add("is-state-visible")
    this.element.classList.toggle("is-state-error", error)
    this.element.classList.toggle("is-state-saving", tone === "saving")
    this.element.classList.toggle("is-state-saved", tone === "saved")
    if (this.surfaceIsFocused()) this.revealStatusTooltip()
  }

  clearState() {
    if (!this.hasStateTarget) return
    const tip = this.statusTip()
    if (tip) tip.textContent = ""
    this.stateTarget.removeAttribute("title")
    this.hideStatusTooltip()
    this.element.classList.remove("is-state-visible", "is-state-error", "is-state-saving", "is-state-saved")
  }

  bindStatusTooltip() {
    if (!this.hasStateTarget || !this.stateTarget.addEventListener) return
    this.boundStatusLeave = () => {
      if (!this.statusWords() || !this.surfaceIsFocused()) return
      const schedule = globalThis.queueMicrotask || ((fn) => fn())
      schedule(() => this.revealStatusTooltip())
    }
    this.stateTarget.addEventListener("mouseleave", this.boundStatusLeave)
  }

  statusTip() {
    if (!this.hasStateTarget || !this.stateTarget.querySelector) return null
    return this.stateTarget.querySelector("[data-flat-pack--tooltip-target='tooltip']")
  }

  statusWords() {
    return this.statusTip()?.textContent || ""
  }

  surfaceIsFocused() {
    const surface = this.surface
    const active = document.activeElement
    if (!surface || !active) return false
    return active === surface || Boolean(surface.contains?.(active))
  }

  statusTooltipController() {
    return this.application?.getControllerForElementAndIdentifier?.(
      this.stateTarget,
      "flat-pack--tooltip"
    )
  }

  revealStatusTooltip() {
    if (!this.statusWords()) return
    this.statusTooltipController()?.show()
  }

  hideStatusTooltip() {
    this.statusTooltipController()?.hide()
  }

  announce(message) {
    if (this.hasLiveTarget) this.liveTarget.textContent = message
  }

  clearLive() {
    if (this.hasLiveTarget) this.liveTarget.textContent = ""
  }

  clearSavedHold() {
    if (this.#savedHoldTimer) {
      globalThis.clearTimeout(this.#savedHoldTimer)
      this.#savedHoldTimer = null
    }
  }
}
