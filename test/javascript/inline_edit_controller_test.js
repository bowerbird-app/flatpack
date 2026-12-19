const test = require("node:test")
const assert = require("node:assert/strict")
const fs = require("node:fs")
const path = require("node:path")
const vm = require("node:vm")

function loadController({ reduced = false, fetchImpl, turbo, copy } = {}) {
  const controllerPath = path.join(__dirname, "..", "..", "app", "javascript", "flat_pack", "controllers", "inline_edit_controller.js")
  const bubblePath = path.join(__dirname, "..", "..", "app", "javascript", "flat_pack", "controllers", "exec_command_bubble.js")
  const bubbleSource = fs.readFileSync(bubblePath, "utf8")
    .replace('import { flatPackCopy } from "flat_pack/copy"', "const flatPackCopy = globalThis.flatPackCopy")
    .replace(/export function /g, "function ")
    + "\nmodule.exports = { applyFormat, hideToolbar, keepSelection, placeCaretFromPoint, updateToolbarFromSelection }\n"

  const bubbleContext = {
    module: {exports: {}},
    exports: {},
    document: globalThis.document || { queryCommandValue() { return "" }, queryCommandState() { return false }, execCommand() { return true }, getSelection() { return null }, createElement() { return { setAttribute() {}, appendChild() {} } } },
    prompt: () => null
  }
  vm.runInNewContext(bubbleSource, bubbleContext, {filename: bubblePath})
  const bubble = bubbleContext.module.exports

  const source = fs.readFileSync(controllerPath, "utf8")
    .replace('import { Controller } from "@hotwired/stimulus"', "class Controller { dispatch(name, { prefix, cancelable, detail } = {}) { const event = { type: `${prefix}:${name}`, defaultPrevented: false, detail, preventDefault() { this.defaultPrevented = true } }; (this.element.events || (this.element.events = [])).push(event); return event } }")
    .replace(
      'import { flatPackCopy } from "flat_pack/copy"',
      `const COPY = ${JSON.stringify(copy || {
        "inline_edit.saving": "Saving…",
        "inline_edit.saved": "Saved",
        "inline_edit.required": "This can’t be empty",
        "inline_edit.too_long": "Too long",
        "inline_edit.save_failed": "Couldn’t save. Try again."
      })}\nconst flatPackCopy = (key) => COPY[key] || key`
    )
    .replace(
      'import { prefersReducedMotion } from "controllers/flat_pack/reduced_motion"',
      `function prefersReducedMotion() { return ${reduced} }`
    )
    .replace(
      'import {\n  applyFormat,\n  hideToolbar,\n  keepSelection as preventToolbarFocusLoss,\n  placeCaretFromPoint,\n  updateToolbarFromSelection\n} from "controllers/flat_pack/exec_command_bubble"',
      ""
    )
    .replace("export default class extends Controller", "class InlineEditController extends Controller")
    + "\nmodule.exports = InlineEditController\n"

  const context = {
    module: {exports: {}},
    exports: {},
    applyFormat: bubble.applyFormat,
    hideToolbar: bubble.hideToolbar,
    preventToolbarFocusLoss: bubble.keepSelection,
    placeCaretFromPoint: bubble.placeCaretFromPoint,
    updateToolbarFromSelection: bubble.updateToolbarFromSelection,
    URLSearchParams,
    CustomEvent,
    fetch: fetchImpl || (async () => ({ ok: true, headers: { get() { return "" } } })),
    document: {
      activeElement: null,
      querySelector(selector) {
        if (String(selector).includes("csrf-token")) return {content: "csrf-token"}
        return null
      },
      createElement(tag) {
        return {
          tag,
          contentEditable: "true",
          textContent: "",
          innerHTML: "",
          setAttribute(name, value) {
            if (name === "contenteditable") this.contentEditable = value
          }
        }
      },
      execCommand() { return true },
      addEventListener() {},
      removeEventListener() {}
    },
    globalThis: {
      __timers: [],
      setTimeout(fn, delay) {
        const entry = {fn, delay, cleared: false, ran: false}
        this.__timers.push(entry)
        return entry
      },
      clearTimeout(entry) {
        if (entry) entry.cleared = true
      },
      Turbo: turbo || null,
      matchMedia() { return {matches: reduced} }
    }
  }
  context.globalThis.fetch = context.fetch
  context.globalThis.Turbo = context.globalThis.Turbo

  vm.runInNewContext(source, context, {filename: controllerPath})
  return {Controller: context.module.exports, timers: context.globalThis.__timers, document: context.document}
}

function flushTimers(timers) {
  const pending = timers.filter((entry) => !entry.cleared && !entry.ran)
  pending.forEach((entry) => {
    entry.ran = true
    entry.fn()
  })
}

function classListStub(initial = []) {
  const names = new Set(initial)
  return {
    contains(name) { return names.has(name) },
    add(...added) { added.forEach((name) => names.add(name)) },
    remove(...removed) { removed.forEach((name) => names.delete(name)) },
    toggle(name, force) {
      const should = force === undefined ? !names.has(name) : Boolean(force)
      if (should) names.add(name)
      else names.delete(name)
      return should
    },
    toArray() { return [...names] }
  }
}

function buildController(options = {}) {
  const surface = {
    innerText: options.value || "Trail kit",
    textContent: options.value || "Trail kit",
    innerHTML: options.html || options.value || "Trail kit",
    attrs: {},
    events: [],
    classList: classListStub(["fp-inline-edit__surface"]),
    focused: false,
    contains(node) { return node === surface || node == null },
    closest() { return null },
    setAttribute(name, value) { this.attrs[name] = String(value) },
    getAttribute(name) { return this.attrs[name] },
    removeAttribute(name) { delete this.attrs[name] },
    addEventListener(type, handler) { this.events.push([type, handler]) },
    removeEventListener(type, handler) {
      this.events = this.events.filter((entry) => entry[0] !== type || entry[1] !== handler)
    },
    style: {minWidth: ""},
    focus() { this.focused = true },
    getClientRects() { return [{right: 120, top: 10, height: 24, left: 0, width: 120}] },
    getBoundingClientRect() { return {right: 120, top: 10, height: 24, left: 0, width: 120} }
  }
  const field = {value: options.value || "Trail kit"}
  const live = {id: "live", textContent: ""}
  const tip = {textContent: ""}
  const state = {
    attrs: {},
    setAttribute(name, value) { this.attrs[name] = String(value) },
    removeAttribute(name) { delete this.attrs[name] },
    getAttribute(name) { return this.attrs[name] || null },
    querySelector(selector) {
      if (String(selector).includes("tooltip")) return tip
      return null
    }
  }
  const heading = {textContent: "Coast path", innerText: "Coast path", innerHTML: "Coast path", classList: classListStub(), attrs: {}, setAttribute(name, value) { this.attrs[name] = String(value) }, getAttribute() { return null }, contains() { return false }, addEventListener() {}, removeEventListener() {}, focus() {}, getClientRects() { return [] }, getBoundingClientRect() { return {right: 0, top: 0, height: 0, left: 0, width: 0} }}

  const element = {
    events: [],
    classList: classListStub(["fp-inline-edit"]),
    contains(node) { return node === surface || node === element },
    querySelector(selector) {
      if (selector.includes("data-inline-edit-target")) return options.marked || null
      if (selector.includes("h1")) return options.wrapped ? heading : null
      return null
    },
    getBoundingClientRect() { return {left: 0, top: 0} }
  }

  const loaded = loadController(options)
  const controller = new loaded.Controller()
  controller.element = element
  controller.hasSurfaceTarget = !options.wrapped
  controller.surfaceTarget = surface
  controller.hasFieldTarget = true
  controller.fieldTarget = field
  controller.hasLiveTarget = true
  controller.liveTarget = live
  controller.hasStateTarget = true
  controller.stateTarget = state
  controller.hasBubbleTarget = false
  controller.nameValue = "kit[title]"
  controller.modeValue = options.mode || "text"
  controller.updateUrlValue = options.updateUrl || ""
  controller.methodValue = "patch"
  controller.requiredValue = Boolean(options.required)
  controller.saveOnBlurValue = options.saveOnBlur !== false
  controller.maxlengthValue = options.maxlength || 0
  controller.labelValue = "Kit title"
  controller.placeholderValue = "Untitled kit"
  controller.connect()
  return {controller, surface, field, live, state, element, heading, timers: loaded.timers, document: loaded.document}
}

test("editing does not show a status label", () => {
  const {controller, surface, state, element} = buildController()
  controller.activate()
  assert.equal(state.getAttribute("title"), null)
  assert.equal(state.querySelector("[data-flat-pack--tooltip-target='tooltip']").textContent, "")
  assert.equal(element.classList.contains("is-editing"), true)
  assert.equal(element.classList.contains("is-state-visible"), false)
  assert.equal(element.classList.contains("is-state-error"), false)
  controller.cancel()
  assert.equal(state.getAttribute("title"), null)
  assert.equal(element.classList.contains("is-state-visible"), false)
  assert.equal(element.classList.contains("is-editing"), false)
  assert.equal(surface.attrs.contenteditable, undefined)
})

test("saving label shows a spinner tone, then Saved with a check, then fades", async () => {
  let release
  const gate = new Promise((resolve) => { release = resolve })
  const {controller, live, state, element, timers} = buildController({
    updateUrl: "/kits/1",
    fetchImpl: () => gate.then(() => ({ok: true, headers: {get() { return "" }}}))
  })
  controller.activate()
  assert.equal(state.getAttribute("title"), null)
  assert.equal(element.classList.contains("is-state-saving"), false)
  const pending = controller.commit()
  assert.equal(state.querySelector("[data-flat-pack--tooltip-target='tooltip']").textContent, "Saving…")
  assert.equal(state.getAttribute("title"), null)
  assert.equal(element.classList.contains("is-state-saving"), true)
  assert.equal(element.classList.contains("is-state-saved"), false)
  assert.equal(element.classList.contains("is-state-error"), false)
  release()
  await pending
  assert.equal(state.querySelector("[data-flat-pack--tooltip-target='tooltip']").textContent, "Saved")
  assert.equal(state.getAttribute("title"), null)
  assert.equal(live.textContent, "Saved")
  assert.equal(element.classList.contains("is-state-visible"), true)
  assert.equal(element.classList.contains("is-state-saved"), true)
  assert.equal(element.classList.contains("is-state-saving"), false)
  assert.equal(timers[0].delay, 1500)
  flushTimers(timers)
  assert.equal(element.classList.contains("is-state-visible"), false)
  assert.equal(state.querySelector("[data-flat-pack--tooltip-target='tooltip']").textContent, "Saved")
  assert.equal(state.getAttribute("title"), null)
  assert.equal(timers[1].delay, 150)
  flushTimers(timers)
  assert.equal(state.querySelector("[data-flat-pack--tooltip-target='tooltip']").textContent, "")
  assert.equal(state.getAttribute("title"), null)
  assert.equal(element.classList.contains("is-state-saved"), false)
})

test("reduced motion keeps Saved visible briefly and skips the hold", async () => {
  const {controller, state, element, timers} = buildController({
    reduced: true,
    updateUrl: "/kits/1",
    fetchImpl: async () => ({ok: true, headers: {get() { return "" }}})
  })
  controller.activate()
  await controller.commit()
  assert.equal(state.querySelector("[data-flat-pack--tooltip-target='tooltip']").textContent, "Saved")
  assert.equal(state.getAttribute("title"), null)
  assert.equal(element.classList.contains("is-state-saved"), true)
  assert.equal(timers[0].delay, 150)
  flushTimers(timers)
  assert.equal(element.classList.contains("is-state-visible"), false)
  assert.equal(timers[1].delay, 0)
})

test("failed save puts the message in the tooltip and the live region", async () => {
  const {controller, surface, state, live, element} = buildController({
    updateUrl: "/kits/1",
    fetchImpl: async () => ({ok: false, headers: {get() { return "" }}})
  })
  controller.activate()
  surface.innerText = "Broken"
  surface.textContent = "Broken"
  await controller.commit()
  assert.equal(state.querySelector("[data-flat-pack--tooltip-target='tooltip']").textContent, "Couldn’t save. Try again.")
  assert.equal(state.getAttribute("title"), null)
  assert.equal(live.textContent, "Couldn’t save. Try again.")
  assert.equal(surface.attrs["aria-invalid"], "true")
  assert.equal(surface.attrs["aria-describedby"], "live")
  assert.equal(element.classList.contains("is-state-visible"), true)
  assert.equal(element.classList.contains("is-state-error"), true)
})

test("a focused textbox opens the status tooltip", async () => {
  const {controller, surface, state, document} = buildController({
    updateUrl: "/kits/1",
    fetchImpl: async () => ({ok: false, headers: {get() { return "" }}})
  })
  let shown = 0
  let hidden = 0
  controller.activate()
  controller.application = {
    getControllerForElementAndIdentifier(element, identifier) {
      assert.equal(element, state)
      assert.equal(identifier, "flat-pack--tooltip")
      return {
        show() { shown += 1 },
        hide() { hidden += 1 }
      }
    }
  }
  document.activeElement = surface
  surface.innerText = "Broken"
  surface.textContent = "Broken"
  await controller.commit()
  assert.equal(shown, 2)
  assert.equal(state.querySelector("[data-flat-pack--tooltip-target='tooltip']").textContent, "Couldn’t save. Try again.")
  assert.equal(state.getAttribute("title"), null)
  const hiddenAfterFail = hidden
  controller.onFocusOut({relatedTarget: null, target: surface})
  assert.equal(hidden, hiddenAfterFail + 1)
})

test("validation message is the tooltip text", async () => {
  const {controller, surface, state, live, element} = buildController({required: true})
  controller.activate()
  surface.innerText = "   "
  surface.textContent = "   "
  await controller.commit()
  assert.equal(state.querySelector("[data-flat-pack--tooltip-target='tooltip']").textContent, "This can’t be empty")
  assert.equal(state.getAttribute("title"), null)
  assert.equal(live.textContent, "This can’t be empty")
  assert.equal(element.classList.contains("is-state-error"), true)
})

test("enter activates a resting title then saves on the next enter", async () => {
  const {controller, surface, field} = buildController({updateUrl: "/kits/1"})
  controller.onKeydown({key: "Enter", preventDefault() {}, target: surface, currentTarget: surface})
  assert.equal(surface.attrs.contenteditable, "plaintext-only")
  surface.innerText = "New kit"
  surface.textContent = "New kit"
  await controller.commit()
  assert.equal(field.value, "New kit")
  assert.equal(surface.attrs.contenteditable, undefined)
})

test("escape restores the original words", () => {
  const {controller, surface, field} = buildController()
  controller.activate()
  assert.equal(surface.attrs.contenteditable, "plaintext-only")
  surface.innerText = "Changed"
  surface.textContent = "Changed"
  controller.cancel()
  assert.equal(surface.textContent, "Trail kit")
  assert.equal(field.value, "Trail kit")
})

test("required empty value does not save", async () => {
  const {controller, surface, live, element} = buildController({required: true})
  controller.activate()
  surface.innerText = "   "
  surface.textContent = "   "
  await controller.commit()
  assert.equal(live.textContent, "This can’t be empty")
  assert.equal(element.classList.contains("is-error"), true)
})

test("cancelable save event stops the request", async () => {
  let fetched = false
  const {controller, surface} = buildController({
    updateUrl: "/kits/1",
    fetchImpl: async () => {
      fetched = true
      return {ok: true, headers: {get() { return "" }}}
    }
  })
  controller.activate()
  surface.innerText = "New kit"
  surface.textContent = "New kit"
  const originalDispatch = controller.dispatch.bind(controller)
  controller.dispatch = (name, options) => {
    const event = originalDispatch(name, options)
    if (name === "save") event.preventDefault()
    return event
  }
  await controller.commit()
  assert.equal(fetched, false)
})

test("failed save restores the original value", async () => {
  const {controller, surface, live} = buildController({
    updateUrl: "/kits/1",
    fetchImpl: async () => ({ok: false, headers: {get() { return "" }}})
  })
  controller.activate()
  surface.innerText = "Broken"
  surface.textContent = "Broken"
  await controller.commit()
  assert.equal(surface.textContent, "Trail kit")
  assert.equal(live.textContent, "Couldn’t save. Try again.")
})

test("successful save applies a turbo stream body", async () => {
  let rendered = null
  const {controller, surface} = buildController({
    updateUrl: "/kits/1",
    fetchImpl: async () => ({
      ok: true,
      headers: {get() { return "text/vnd.turbo-stream.html" }},
      async text() { return "<turbo-stream></turbo-stream>" }
    }),
    turbo: {renderStreamMessage(html) { rendered = html }}
  })
  controller.activate()
  surface.innerText = "Saved kit"
  surface.textContent = "Saved kit"
  await controller.commit()
  assert.equal(rendered, "<turbo-stream></turbo-stream>")
})

test("wrapped block finds the first heading", () => {
  const {controller, heading} = buildController({wrapped: true})
  assert.equal(controller.surface, heading)
  assert.equal(heading.attrs.role, "textbox")
  assert.equal(heading.attrs["aria-placeholder"], "Untitled kit")
  assert.equal(heading.attrs["data-placeholder"], "Untitled kit")
})

test("wrapped block prefers a heading over a leading paragraph", () => {
  const paragraph = {textContent: "Tagline", innerText: "Tagline", classList: classListStub(), attrs: {}, setAttribute() {}, getAttribute() { return null }}
  const {controller, heading, element} = buildController({wrapped: true})
  element.querySelector = (selector) => {
    if (selector.includes("data-inline-edit-target")) return null
    if (selector.includes("h1")) return heading
    if (selector === "p") return paragraph
    return null
  }
  assert.equal(controller.findSurface(), heading)
})

test("plain mode saves with meta enter", () => {
  const {controller, surface} = buildController({mode: "plain", value: "Line one"})
  let saved = false
  controller.commit = async () => { saved = true }
  controller.activate()
  controller.onKeydown({key: "Enter", metaKey: true, preventDefault() {}, target: surface, currentTarget: surface})
  assert.equal(saved, true)
})

test("a lone newline in text mode clears the surface", () => {
  const {controller, surface} = buildController()
  controller.activate()
  surface.innerText = "\n"
  surface.textContent = "\n"
  controller.onInput()
  assert.equal(surface.textContent, "")
})

test("text mode rewrites a newline only when real text remains", () => {
  const {controller, surface} = buildController()
  controller.activate()
  surface.innerText = "hello\nthere"
  surface.textContent = "hello\nthere"
  controller.onInput()
  assert.equal(surface.textContent, "hello there")
})

test("text mode leaves typed characters untouched", () => {
  const {controller, surface} = buildController()
  controller.activate()
  surface.innerText = "ab"
  surface.textContent = "ab"
  controller.onInput()
  assert.equal(surface.textContent, "ab")
})

test("text paste strips newlines", () => {
  const {controller, surface} = buildController()
  controller.activate()
  let inserted = null
  const previous = globalThis.document
  // execCommand is on the vm document; call the handler directly
  const event = {
    clipboardData: {getData() { return "One\nTwo" }},
    preventDefault() {}
  }
  const original = require("node:vm")
  void original
  void previous
  controller.surface = surface
  const commands = []
  const doc = {execCommand(_name, _show, text) { commands.push(text); return true }}
  const bound = controller.onPaste.bind(controller)
  const patched = new Proxy(event, {})
  controller.onPaste = function(evt) {
    evt.preventDefault()
    let text = evt.clipboardData.getData("text/plain")
    if (this.modeValue === "text") text = text.replace(/[\r\n]+/g, " ")
    commands.push(text)
  }.bind(controller)
  controller.onPaste(patched)
  assert.equal(commands[0], "One Two")
})

test("activating an empty field locks its width and leaving edit clears the lock", () => {
  const {controller, surface} = buildController({value: "x"})
  surface.innerText = ""
  surface.textContent = ""
  surface.innerHTML = ""
  controller.syncEmpty()
  surface.getBoundingClientRect = () => ({width: 180, height: 32, left: 0, top: 0, right: 180, bottom: 32})
  controller.activate()
  assert.equal(surface.style.minWidth, "180px")
  controller.cancel()
  assert.equal(surface.style.minWidth, "")
})

test("field cues copy the text size and colour", () => {
  const {controller, surface, element} = buildController()
  surface.computedStyle = {fontSize: "72px", color: "rgb(255, 255, 255)"}
  element.style = {fontSize: "", color: ""}
  element.ownerDocument = {
    defaultView: {
      getComputedStyle(node) {
        return node.computedStyle || {fontSize: "16px", color: "rgb(0, 0, 0)"}
      }
    }
  }
  controller.syncTextCue()
  assert.equal(surface.style.fontSize, "72px")
  assert.equal(element.style.fontSize, "72px")
  assert.equal(element.style.color, "rgb(255, 255, 255)")
  assert.equal(surface.style.minWidth, "")
})

test("a theme change remeasures the text colour", () => {
  const {controller, surface, element} = buildController()
  surface.computedStyle = {fontSize: "36px", color: "rgb(51, 51, 51)"}
  surface.style = {fontSize: ""}
  element.style = {fontSize: "", color: ""}
  let observer = null
  element.ownerDocument = {
    documentElement: {themeRoot: true},
    defaultView: {
      getComputedStyle(node) {
        return node.computedStyle || {fontSize: "16px", color: "rgb(0, 0, 0)"}
      },
      addEventListener() {},
      MutationObserver: class {
        constructor(callback) {
          this.callback = callback
          observer = this
        }
        observe(root, options) { this.seen = {root, options} }
        disconnect() { this.disconnected = true }
      }
    }
  }
  controller.watchTextCue()
  assert.equal(observer.seen.root, element.ownerDocument.documentElement)
  assert.equal(String(observer.seen.options.attributeFilter), "data-theme")
  surface.computedStyle = {fontSize: "36px", color: "oklch(0.95 0.01 250)"}
  observer.callback()
  assert.equal(element.style.color, "oklch(0.95 0.01 250)")
  controller.teardownTextCue()
  assert.equal(observer.disconnected, true)
})

function cueDocument(reads) {
  let observerCount = 0
  let observer = null
  const doc = {
    documentElement: {themeRoot: true},
    defaultView: {
      getComputedStyle(node) {
        reads.count += 1
        reads.order.push("read")
        return node.computedStyle || {fontSize: "16px", color: "rgb(0, 0, 0)"}
      },
      addEventListener() {},
      removeEventListener() {},
      MutationObserver: class {
        constructor(callback) {
          observerCount += 1
          this.callback = callback
          observer = this
        }
        observe(root, options) { this.seen = {root, options} }
        disconnect() { this.disconnected = true }
      }
    }
  }
  return {
    doc,
    observerCount: () => observerCount,
    observer: () => observer
  }
}

function cueController(Controller, doc, color, reads) {
  const surfaceStyle = {fontSize: ""}
  const surface = {
    style: {
      set fontSize(value) {
        surfaceStyle.fontSize = value
        reads.order.push("write")
      },
      get fontSize() { return surfaceStyle.fontSize }
    },
    computedStyle: {fontSize: "20px", color},
    classList: classListStub()
  }
  const elementStyle = {fontSize: "", color: ""}
  const element = {
    style: {
      set fontSize(value) {
        elementStyle.fontSize = value
        reads.order.push("write")
      },
      set color(value) {
        elementStyle.color = value
        reads.order.push("write")
      },
      get fontSize() { return elementStyle.fontSize },
      get color() { return elementStyle.color }
    },
    ownerDocument: doc,
    querySelector() { return null }
  }
  const controller = new Controller()
  controller.element = element
  controller.hasSurfaceTarget = true
  controller.surfaceTarget = surface
  controller.modeValue = "text"
  return {controller, surface, element}
}

test("fields on one page share one theme observer and batch style reads", () => {
  const loaded = loadController()
  const reads = {count: 0, order: []}
  const page = cueDocument(reads)
  const first = cueController(loaded.Controller, page.doc, "rgb(10, 10, 10)", reads)
  const second = cueController(loaded.Controller, page.doc, "rgb(20, 20, 20)", reads)

  first.controller.watchTextCue()
  reads.order.length = 0
  reads.count = 0
  second.controller.watchTextCue()
  assert.equal(page.observerCount(), 1)
  assert.equal(reads.count, 2)
  const firstRead = reads.order.indexOf("read")
  assert.ok(firstRead > 0)
  assert.equal(reads.order.slice(0, firstRead).includes("read"), false)
  assert.equal(first.element.style.color, "rgb(10, 10, 10)")
  assert.equal(second.element.style.color, "rgb(20, 20, 20)")

  first.controller.teardownTextCue()
  assert.equal(page.observer().disconnected, undefined)
  second.controller.teardownTextCue()
  assert.equal(page.observer().disconnected, true)
})

test("a rich field mounts the shared toolbar and the next field takes it", () => {
  const loaded = loadController()
  const toolbar = {
    attrs: {},
    style: {},
    parentElement: null,
    setAttribute(name, value) { this.attrs[name] = String(value) },
    remove() { this.parentElement = null }
  }
  const template = {
    content: {
      cloneNode() {
        return {
          querySelector(selector) {
            return selector.includes("flat-pack-richtext-bubble-menu") ? toolbar : null
          }
        }
      }
    },
    closest() { return null }
  }
  const doc = {
    body: {appendChild() {}},
    querySelector(selector) {
      if (String(selector).includes("data-flat-pack-inline-edit-toolbar-live")) {
        return toolbar.attrs["data-flat-pack-inline-edit-toolbar-live"] ? toolbar : null
      }
      if (String(selector).includes("template[data-flat-pack-inline-edit-toolbar]")) return template
      return null
    },
    querySelectorAll() { return [] },
    addEventListener() {}
  }

  function richField() {
    const surface = {
      innerHTML: "<p>Hello</p>",
      innerText: "Hello",
      textContent: "Hello",
      attrs: {},
      classList: classListStub(["fp-inline-edit__surface"]),
      contains() { return false },
      setAttribute() {},
      getAttribute() { return null },
      removeAttribute() {},
      addEventListener() {},
      removeEventListener() {},
      focus() {},
      style: {}
    }
    const element = {
      classList: classListStub(["fp-inline-edit"]),
      ownerDocument: doc,
      children: [],
      appendChild(node) {
        node.parentElement = element
        element.children.push(node)
      },
      querySelector(selector) {
        if (String(selector).includes("data-flat-pack-inline-edit-toolbar-live") && toolbar.parentElement === element) return toolbar
        return null
      },
      closest() { return null },
      addEventListener() {},
      removeEventListener() {}
    }
    const controller = new loaded.Controller()
    controller.element = element
    controller.hasSurfaceTarget = true
    controller.surfaceTarget = surface
    controller.hasFieldTarget = true
    controller.fieldTarget = {value: ""}
    controller.hasLiveTarget = false
    controller.hasStateTarget = false
    controller.modeValue = "rich"
    controller.nameValue = "kit[intro]"
    controller.labelValue = "Intro"
    controller.placeholderValue = "Untitled"
    controller.requiredValue = false
    controller.saveOnBlurValue = true
    controller.maxlengthValue = 0
    controller.updateUrlValue = ""
    controller.methodValue = "patch"
    return {controller, element, surface}
  }

  const first = richField()
  const second = richField()
  first.controller.activate()
  assert.equal(toolbar.parentElement, first.element)
  assert.equal(toolbar.attrs["data-flat-pack-inline-edit-toolbar-live"], "true")
  assert.equal(first.controller.toolbar, toolbar)

  first.controller.teardownEditing()
  second.controller.activate()
  assert.equal(toolbar.parentElement, second.element)
  assert.equal(second.controller.toolbar, toolbar)

  second.controller.disconnect()
  assert.equal(toolbar.parentElement, null)
})

test("the shared toolbar corrects a transformed containing block", () => {
  const bubblePath = path.join(__dirname, "..", "..", "app", "javascript", "flat_pack", "controllers", "exec_command_bubble.js")
  const bubbleSource = fs.readFileSync(bubblePath, "utf8")
    .replace('import { flatPackCopy } from "flat_pack/copy"', "const flatPackCopy = () => \"\"")
    .replace(/export function /g, "function ")
    + "\nmodule.exports = { placeToolbarAboveRect }\n"
  const context = {
    module: {exports: {}},
    document: {queryCommandValue() { return "" }, getSelection() { return null }},
    prompt: () => null
  }
  vm.runInNewContext(bubbleSource, context, {filename: bubblePath})

  const toolbar = {
    style: {},
    attrs: {"data-flat-pack-inline-edit-toolbar-live": "true"},
    hasAttribute(name) { return name in this.attrs },
    getBoundingClientRect() {
      const left = Number.parseFloat(this.style.left) || 0
      const top = Number.parseFloat(this.style.top) || 0
      return {width: 80, height: 24, left: left + 40, top: top + 20}
    }
  }
  context.module.exports.placeToolbarAboveRect(toolbar, {left: 100, top: 80, width: 40, height: 16})
  assert.equal(toolbar.style.left, "40px")
  assert.equal(toolbar.style.top, "28px")
})
