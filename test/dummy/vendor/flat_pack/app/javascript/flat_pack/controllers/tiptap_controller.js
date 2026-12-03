/**
 * FlatPack TipTap Rich Text Editor — Stimulus Controller
 *
 * Identifier: flat-pack--tiptap
 *
 * This controller manages the full lifecycle of a TipTap rich text editor
 * instance mounted inside a FlatPack::TextArea component rendered with
 * `rich_text: true`.
 *
 * Responsibilities:
 *   - Initialize the TipTap Editor with extensions from the registry
 *   - Populate the toolbar, bubble menu, and floating menu DOM regions
 *   - Synchronize editor content to the hidden submission field
 *   - Handle Turbo navigation (connect/disconnect lifecycle is clean)
 *   - Apply aria attributes to the ProseMirror contenteditable element
 *   - Surface disabled, readonly, required, and error states
 *
 * Data values passed from Ruby (see TextArea::Component#rich_text_wrapper_attributes):
 *   options        — JSON-encoded RichTextOptions hash
 *   editorId       — ID to assign to the ProseMirror element (for label association)
 *   placeholder    — Placeholder text (may also be set in options)
 *   disabled       — Boolean; prevents editing
 *   required       — Boolean; surfaced via aria-required
 *   hasError       — Boolean; triggers aria-invalid
 *   errorId        — ID of the error message element for aria-describedby
 *   helpTextId     — ID of the help text element for aria-describedby
 *   value          — Initial content (JSON string or HTML string)
 */

import { Controller }            from "@hotwired/stimulus"
import { buildExtensions }       from "flat_pack/tiptap/extension_registry"
import { resolveTiptapAddons }   from "flat_pack/tiptap/addon_registry"
import { buildToolbar,
         updateToolbarState }    from "flat_pack/tiptap/toolbar"
import { buildBubbleMenu,
         refreshBubbleMenuState } from "flat_pack/tiptap/bubble_menu"
import { flatPackCopy } from "flat_pack/copy"

export default class extends Controller {
  #destroyed = false
  #initGeneration = 0

  static targets = [
    "editorContainer",  // ProseMirror mounts here
    "hiddenField",      // synchronized submission field
    "toolbar",          // toolbar button container
    "bubbleMenu",       // bubble menu container (positioned by TipTap)
    "floatingMenu",     // floating menu container (positioned by TipTap)
    "characterCount",   // character count display
  ]

  static values = {
    options:      { type: Object,  default: {} },
    editorId:     { type: String,  default: "" },
    placeholder:  { type: String,  default: "" },
    disabled:     { type: Boolean, default: false },
    required:     { type: Boolean, default: false },
    hasError:     { type: Boolean, default: false },
    errorId:      { type: String,  default: "" },
    helpTextId:   { type: String,  default: "" },
    value:        { type: String,  default: "" },
  }

  // ── Lifecycle ───────────────────────────────────────────────────────────────

  connect() {
    // Guard: prevent duplicate initialization on Turbo page-restore or
    // reconnect without a preceding disconnect (rare but possible).
    if (this._editor) return
    this.#destroyed = false
    this.#initGeneration += 1
    this.#initEditor(this.#initGeneration)
  }

  disconnect() {
    this.#destroyed = true
    this.#destroyEditor()
  }

  // Reactive callback: when data-flat-pack--tiptap-disabled-value changes after
  // connect, toggle editability on the live editor without a full reinit.
  disabledValueChanged() {
    if (!this._editor) return

    const disabled = this.disabledValue
    this._editor.setEditable(!disabled)
    this.element.classList.toggle("flat-pack-richtext--disabled", disabled)

    const hiddenField = this.hasHiddenFieldTarget ? this.hiddenFieldTarget : null
    if (hiddenField) {
      hiddenField.disabled = disabled
      // Eagerly sync content when enabling so a no-change save still has the value
      if (!disabled) {
        const opts   = this.optionsValue
        const format = opts.format || "html"
        hiddenField.value = format === "html"
          ? this._editor.getHTML()
          : JSON.stringify(this._editor.getJSON())
      }
    }

    const pm = this.element.querySelector(".ProseMirror")
    if (pm) pm.setAttribute("aria-readonly", disabled ? "true" : "false")
  }

  // ── Private ─────────────────────────────────────────────────────────────────

  async #initEditor(generation) {
    const opts = this.optionsValue

    // Resolve effective placeholder: component-level prop takes precedence
    const placeholder = this.placeholderValue || opts.placeholder || flatPackCopy("rich_text.placeholder")

    // Snapshot DOM element references NOW — before TipTap's BubbleMenu/FloatingMenu
    // extensions run their onCreate hooks, which use Tippy.js to teleport those
    // elements to <body>. After teleportation Stimulus no longer considers them
    // descendants of this.element, so has*Target returns false.
    const toolbarEl      = this.hasToolbarTarget          ? this.toolbarTarget          : null
    const bubbleMenuEl   = this.hasBubbleMenuTarget       ? this.bubbleMenuTarget       : null
    const floatingMenuEl = this.hasFloatingMenuTarget     ? this.floatingMenuTarget     : null
    const charCountEl    = this.hasCharacterCountTarget   ? this.characterCountTarget   : null
    const hiddenFieldEl  = this.hasHiddenFieldTarget      ? this.hiddenFieldTarget      : null
    const containerEl    = this.editorContainerTarget

    const extConfig = {
      opts,
      placeholder,
      bubbleMenuElement:   bubbleMenuEl,
      floatingMenuElement: floatingMenuEl,
    }

    let Editor
    try {
      ;({ Editor } = await import("@tiptap/core"))
    } catch (err) {
      console.error("[FlatPack TipTap] Failed to load the editor:", err)
      return
    }

    if (this.#staleInit(generation)) return

    let extensions
    let addonState
    try {
      const [baseExtensions, resolvedAddons] = await Promise.all([
        buildExtensions(extConfig),
        resolveTiptapAddons(extConfig),
      ])

      if (this.#staleInit(generation)) return

      addonState = resolvedAddons
      extensions = [...baseExtensions, ...resolvedAddons.extensions]
    } catch (err) {
      console.error("[FlatPack TipTap] Failed to build extensions:", err)
      return
    }

    if (this.#staleInit(generation)) return

    const editable = !this.disabledValue && !opts.readonly
    const describedBy = [this.helpTextIdValue, this.hasErrorValue ? this.errorIdValue : null]
      .filter(Boolean)
      .join(" ")

    const editor = new Editor({
      element:    containerEl,
      extensions,
      content:    this.#parseInitialContent(opts),
      editable,
      autofocus:  opts.autofocus || false,

      editorProps: {
        attributes: {
          id:               this.editorIdValue || undefined,
          role:             "textbox",
          "aria-multiline": "true",
          "aria-required":  this.requiredValue ? "true" : "false",
          "aria-invalid":   this.hasErrorValue ? "true" : "false",
          ...(describedBy
            ? { "aria-describedby": describedBy }
            : {}),
          ...(opts.readonly || this.disabledValue
            ? { "aria-readonly": "true" }
            : {}),
        },
      },

      onCreate: ({ editor }) => {
        this.#syncContentEl(editor, opts, hiddenFieldEl)
        this.#updateCharacterCountEl(editor, opts, charCountEl)
        this.#buildMenusEl(editor, opts, bubbleMenuEl, floatingMenuEl, addonState?.bubbleMenuTools || [])
        updateToolbarState(toolbarEl, editor)
      },

      onUpdate: ({ editor }) => {
        this.#syncContentEl(editor, opts, hiddenFieldEl)
        this.#updateCharacterCountEl(editor, opts, charCountEl)
        updateToolbarState(toolbarEl, editor)
      },

      onSelectionUpdate: ({ editor }) => {
        updateToolbarState(toolbarEl, editor)
        refreshBubbleMenuState(bubbleMenuEl, editor)
      },

      onFocus: () => {
        this.element.classList.add("flat-pack-richtext--focused")
      },

      onBlur: () => {
        this.element.classList.remove("flat-pack-richtext--focused")
      },
    })

    if (this.#staleInit(generation)) {
      editor.destroy()
      return
    }

    this._editor = editor

    // Build toolbar after editor is created
    if (toolbarEl && opts.toolbar !== "none") {
      buildToolbar(toolbarEl, this._editor, opts, addonState?.toolbarTools || [])
    }
  }

  #staleInit(generation) {
    return this.#destroyed || generation !== this.#initGeneration
  }

  #destroyEditor() {
    this.#destroyed = true
    this.#initGeneration += 1
    if (this._editor) {
      this._editor.destroy()
      this._editor = null
    }
    // Clear toolbar DOM so a subsequent connect() rebuilds it cleanly.
    // Use querySelectorAll instead of Stimulus targets because Tippy may have
    // teleported bubble/floating menu elements outside this.element.
    this.element.querySelectorAll('[data-flat-pack--tiptap-target="toolbar"]').forEach(el => { el.innerHTML = "" })
    this.element.querySelectorAll('[data-flat-pack--tiptap-target="bubbleMenu"]').forEach(el => { el.innerHTML = "" })
    this.element.querySelectorAll('[data-flat-pack--tiptap-target="floatingMenu"]').forEach(el => { el.innerHTML = "" })
    // Also clean up any teleported elements still in <body> from Tippy
    document.querySelectorAll('.tippy-box [data-flat-pack--tiptap-target]').forEach(el => { el.innerHTML = "" })
  }

  // ── Content management ───────────────────────────────────────────────────────

  #parseInitialContent(opts) {
    const raw    = this.valueValue
    const format = opts.format || "html"

    if (!raw || raw === "") return ""

    if (format === "json") {
      try {
        return JSON.parse(raw)
      } catch {
        // Not valid JSON — fall back to treating as plain text paragraph
        console.warn("[FlatPack TipTap] Initial value is not valid JSON; treating as plain text.")
        return `<p>${raw}</p>`
      }
    }

    // HTML format — pass directly; TipTap will parse it
    return raw
  }

  #syncContent(editor, opts) {
    this.#syncContentEl(editor, opts, this.hasHiddenFieldTarget ? this.hiddenFieldTarget : null)
  }

  #syncContentEl(editor, opts, hiddenFieldEl) {
    if (!hiddenFieldEl) return
    if (opts.readonly || this.disabledValue) return

    const format = opts.format || "html"
    const next = format === "html"
      ? editor.getHTML()
      : JSON.stringify(editor.getJSON())
    const changed = hiddenFieldEl.value !== next
    hiddenFieldEl.value = next

    if (this._hiddenFieldReady && changed) {
      hiddenFieldEl.dispatchEvent(new Event("input", { bubbles: true }))
    }

    this._hiddenFieldReady = true
  }

  #updateCharacterCount(editor, opts) {
    this.#updateCharacterCountEl(editor, opts, this.hasCharacterCountTarget ? this.characterCountTarget : null)
  }

  #updateCharacterCountEl(editor, opts, charCountEl) {
    if (!charCountEl) return

    const storage = editor.storage.characterCount
    if (!storage) return

    const count = storage.characters()
    const limit = opts.max_characters || null

    charCountEl.textContent = limit
      ? flatPackCopy("text.characters_with_limit", {count, limit})
      : flatPackCopy("text.characters", {count})

    const belowMin = opts.min_characters && count < opts.min_characters
    const aboveMax = limit && count > limit

    charCountEl.classList.toggle(
      "text-[var(--color-warning-border)]",
      !!(belowMin || aboveMax)
    )
    charCountEl.classList.toggle(
      "text-[var(--surface-muted-content-color)]",
      !(belowMin || aboveMax)
    )
  }

  // ── Menu builders ─────────────────────────────────────────────────────────

  #buildMenus(editor, opts, bubbleMenuTools = []) {
    this.#buildMenusEl(
      editor, opts,
      this.hasBubbleMenuTarget   ? this.bubbleMenuTarget   : null,
      this.hasFloatingMenuTarget ? this.floatingMenuTarget : null,
      bubbleMenuTools
    )
  }

  #buildMenusEl(editor, opts, bubbleMenuEl, floatingMenuEl, bubbleMenuTools = []) {
    // Bubble menu: element was passed to BubbleMenu extension and may have been
    // teleported by Tippy. Use the stored ref, not a fresh Stimulus target lookup.
    if (bubbleMenuEl && opts.bubble_menu) {
      buildBubbleMenu(bubbleMenuEl, editor, opts, bubbleMenuTools)
    }
    if (floatingMenuEl && opts.floating_menu) {
      this.#buildFloatingMenuEl(editor, floatingMenuEl)
    }
  }

  #buildFloatingMenu(editor, opts) {
    const el = this.hasFloatingMenuTarget ? this.floatingMenuTarget : null
    if (!el) return
    this.#buildFloatingMenuEl(editor, el)
  }

  #buildFloatingMenuEl(editor, el) {
    if (!el || el.childElementCount > 0) return

    el.setAttribute("role", "menu")
    el.setAttribute("aria-label", flatPackCopy("rich_text.insert_content"))

    const actions = [
      { label: flatPackCopy("rich_text.heading_1"),    fn: () => editor.chain().focus().setHeading({ level: 1 }).run() },
      { label: flatPackCopy("rich_text.heading_2"),    fn: () => editor.chain().focus().setHeading({ level: 2 }).run() },
      { label: flatPackCopy("rich_text.bullet_list"),  fn: () => editor.chain().focus().toggleBulletList().run() },
      { label: flatPackCopy("rich_text.numbered_list"), fn: () => editor.chain().focus().toggleOrderedList().run() },
      { label: flatPackCopy("rich_text.blockquote"),   fn: () => editor.chain().focus().toggleBlockquote().run() },
    ]

    actions.forEach(({ label, fn }) => {
      const btn = document.createElement("button")
      btn.type = "button"
      btn.className = "flat-pack-richtext-floating-btn"
      btn.setAttribute("role", "menuitem")
      btn.textContent = label
      btn.addEventListener("mousedown", (e) => {
        e.preventDefault()
        fn()
      })
      el.appendChild(btn)
    })
  }
}
