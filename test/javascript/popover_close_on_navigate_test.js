const test = require("node:test")
const assert = require("node:assert/strict")
const fs = require("node:fs")
const path = require("node:path")
const vm = require("node:vm")

function loadPopoverController(globals) {
  const root = path.join(__dirname, "..", "..", "app", "javascript", "flat_pack")
  const helper = (name) => fs.readFileSync(path.join(root, name), "utf8").replaceAll("export function ", "function ")
  const source = fs.readFileSync(path.join(root, "controllers", "popover_controller.js"), "utf8")
    .replace('import { Controller } from "@hotwired/stimulus"', "class Controller {}")
    .replace(
      /import \{[\s\S]*?\} from "controllers\/flat_pack\/reduced_motion"/,
      `function prefersReducedMotion() { return false }
       function motionDuration() { return 200 }
       function motionTransition() { return "opacity 200ms" }
       function overlayOrigin(placement) { return placement }
       function overlayEnterOffset() { return "translateY(4px)" }`
    )
    .replace('import { onClickOutside } from "flat_pack/click_outside"\n', "")
    .replace('import { applyFixedPosition, place, readEdgeOffset, watchViewport } from "flat_pack/positioning"\n', "")
    .replace("export default class extends Controller", "class PopoverController extends Controller")

  const context = {
    module: { exports: {} },
    exports: {},
    window: globals.window,
    document: globals.document,
    getComputedStyle: globals.getComputedStyle,
    ResizeObserver: globals.ResizeObserver,
    URL,
    requestAnimationFrame: (fn) => fn(),
    setTimeout: globals.setTimeout,
    clearTimeout: globals.clearTimeout
  }
  vm.runInNewContext(
    `${helper("click_outside.js")}\n${helper("positioning.js")}\n${source}\nmodule.exports = PopoverController\n`,
    context,
    { filename: "popover_controller.js" }
  )
  return context.module.exports
}

function events() {
  const entries = []
  return {
    entries,
    addEventListener(type, listener, capture) {
      entries.push({ type, listener, capture: capture === true })
    },
    removeEventListener(type, listener, capture) {
      const flag = capture === true
      const index = entries.findIndex((entry) => {
        return entry.type === type && entry.listener === listener && entry.capture === flag
      })
      if (index >= 0) entries.splice(index, 1)
    },
    dispatch(type, event) {
      entries.filter((entry) => entry.type === type).forEach((entry) => entry.listener(event))
    }
  }
}

function classList(initial = []) {
  const names = new Set(initial)
  return {
    add(...added) { added.forEach((name) => names.add(name)) },
    remove(...removed) { removed.forEach((name) => names.delete(name)) },
    contains(name) { return names.has(name) }
  }
}

function node({ tag = "div", attrs = {}, parent = null } = {}) {
  const attributes = { ...attrs }
  const listeners = events()
  const children = []
  const element = {
    tagName: tag.toUpperCase(),
    parentElement: parent,
    children,
    style: {},
    classList: classList(tag === "div" && attrs.popover ? ["hidden"] : []),
    href: attrs.href,
    id: attrs.id || "",
    getAttribute(name) {
      if (name === "href") return attributes.href ?? null
      return Object.prototype.hasOwnProperty.call(attributes, name) ? attributes[name] : null
    },
    setAttribute(name, value) { attributes[name] = String(value) },
    hasAttribute(name) { return Object.prototype.hasOwnProperty.call(attributes, name) },
    addEventListener: listeners.addEventListener.bind(listeners),
    removeEventListener: listeners.removeEventListener.bind(listeners),
    dispatch: listeners.dispatch.bind(listeners),
    contains(other) {
      if (other === element) return true
      return children.some((child) => child === other || child.contains(other))
    },
    closest(selector) {
      let current = element
      while (current) {
        if (matches(current, selector)) return current
        current = current.parentElement
      }
      return null
    },
    querySelectorAll(selector) {
      const found = []
      const walk = (current) => {
        current.children.forEach((child) => {
          if (matches(child, selector)) found.push(child)
          walk(child)
        })
      }
      walk(element)
      return found
    },
    append(child) {
      child.parentElement = element
      children.push(child)
      return child
    },
    getBoundingClientRect() {
      return { top: 0, right: 100, bottom: 80, left: 0, width: 100, height: 80 }
    },
    offsetHeight: 80
  }
  if (parent) parent.append(element)
  return element
}

function matches(element, selector) {
  if (selector === "a[href]") return element.tagName === "A" && element.hasAttribute("href")
  if (selector === "button") return element.tagName === "BUTTON"
  if (selector === "turbo-frame") return element.tagName === "TURBO-FRAME"
  return false
}

function clickEvent(target, extras = {}) {
  return {
    target,
    button: 0,
    metaKey: false,
    ctrlKey: false,
    shiftKey: false,
    altKey: false,
    defaultPrevented: false,
    preventDefault() { this.defaultPrevented = true },
    ...extras
  }
}

function mount({ closeOnNavigate = true } = {}) {
  const timers = []
  let nextTimer = 1
  const windowEvents = events()
  const documentEvents = events()
  const location = {
    href: "https://example.test/inbox#section",
    origin: "https://example.test",
    pathname: "/inbox",
    search: "",
    hash: "#section"
  }
  const windowStub = {
    innerWidth: 400,
    innerHeight: 400,
    location,
    addEventListener: windowEvents.addEventListener.bind(windowEvents),
    removeEventListener: windowEvents.removeEventListener.bind(windowEvents),
    dispatch: windowEvents.dispatch.bind(windowEvents)
  }
  const trigger = node({ tag: "button", attrs: { id: "account-trigger" } })
  trigger.getBoundingClientRect = () => ({ top: 100, right: 220, bottom: 140, left: 180, width: 40, height: 40 })
  const body = node({ tag: "body" })
  const host = node({ tag: "div", parent: body })
  const element = node({
    tag: "div",
    parent: host,
    attrs: { popover: "true", "aria-hidden": "true" }
  })
  const link = node({
    tag: "a",
    parent: element,
    attrs: { href: "/notifications/1" }
  })
  link.href = "https://example.test/notifications/1"
  const label = node({ tag: "span", parent: link })
  const button = node({ tag: "button", parent: element, attrs: { type: "button" } })
  const blank = node({
    tag: "a",
    parent: element,
    attrs: { href: "/elsewhere", target: "_blank" }
  })
  blank.href = "https://example.test/elsewhere"
  const download = node({
    tag: "a",
    parent: element,
    attrs: { href: "/file.csv", download: "file.csv" }
  })
  download.href = "https://example.test/file.csv"
  const hash = node({
    tag: "a",
    parent: element,
    attrs: { href: "#details" }
  })
  hash.href = "https://example.test/inbox#details"
  const samePage = node({
    tag: "a",
    parent: element,
    attrs: { href: "/inbox#details" }
  })
  samePage.href = "https://example.test/inbox#details"
  const samePageNoHash = node({
    tag: "a",
    parent: element,
    attrs: { href: "/inbox" }
  })
  samePageNoHash.href = "https://example.test/inbox"
  const frame = node({ tag: "turbo-frame", parent: element, attrs: { id: "inbox-frame" } })
  frame.id = "inbox-frame"
  const framed = node({
    tag: "a",
    parent: element,
    attrs: { href: "/framed", "data-turbo-frame": "inbox-frame" }
  })
  framed.href = "https://example.test/framed"

  function ResizeObserver() {}
  ResizeObserver.prototype.observe = function() {}
  ResizeObserver.prototype.disconnect = function() {}

  const PopoverController = loadPopoverController({
    window: windowStub,
    document: {
      body,
      getElementById(id) { return id === trigger.id ? trigger : null },
      addEventListener: documentEvents.addEventListener.bind(documentEvents),
      removeEventListener: documentEvents.removeEventListener.bind(documentEvents),
      dispatch: documentEvents.dispatch.bind(documentEvents)
    },
    getComputedStyle() {
      return { getPropertyValue() { return "8px" } }
    },
    ResizeObserver,
    setTimeout(fn) {
      const id = nextTimer++
      timers.push({ id, fn })
      return id
    },
    clearTimeout(id) {
      const index = timers.findIndex((timer) => timer.id === id)
      if (index >= 0) timers.splice(index, 1)
    }
  })

  const controller = new PopoverController()
  controller.element = element
  controller.placementValue = "bottom"
  controller.triggerIdValue = trigger.id
  controller.closeOnNavigateValue = closeOnNavigate
  controller.connect()
  controller.open()
  return {
    controller,
    element,
    trigger,
    host,
    body,
    link,
    label,
    button,
    blank,
    download,
    hash,
    samePage,
    samePageNoHash,
    framed,
    timers,
    windowEvents,
    documentEvents
  }
}

function assertClosed(mounted) {
  assert.equal(mounted.controller.isOpen, false)
  assert.equal(mounted.element.classList.contains("hidden"), true)
  assert.equal(mounted.element.getAttribute("aria-hidden"), "true")
  assert.equal(mounted.trigger.getAttribute("aria-expanded"), "false")
}

function assertOpen(mounted) {
  assert.equal(mounted.controller.isOpen, true)
  assert.equal(mounted.element.classList.contains("hidden"), false)
  assert.equal(mounted.element.getAttribute("aria-hidden"), "false")
  assert.equal(mounted.trigger.getAttribute("aria-expanded"), "true")
}

test("plain link click hides a close-on-navigate popover immediately", () => {
  const mounted = mount()
  mounted.element.dispatch("click", clickEvent(mounted.label))

  assertClosed(mounted)
  assert.equal(mounted.timers.length, 0)
  assert.equal(mounted.element.style.opacity, "")
  assert.equal(mounted.element.style.transform, "")
})

test("ignored clicks leave a close-on-navigate popover open", () => {
  const mounted = mount()

  mounted.element.dispatch("click", clickEvent(mounted.button))
  assertOpen(mounted)

  mounted.element.dispatch("click", clickEvent(mounted.link, { metaKey: true }))
  mounted.element.dispatch("click", clickEvent(mounted.link, { ctrlKey: true }))
  mounted.element.dispatch("click", clickEvent(mounted.link, { shiftKey: true }))
  mounted.element.dispatch("click", clickEvent(mounted.link, { altKey: true }))
  mounted.element.dispatch("click", clickEvent(mounted.link, { button: 1 }))
  assertOpen(mounted)

  mounted.element.dispatch("click", clickEvent(mounted.blank))
  mounted.element.dispatch("click", clickEvent(mounted.download))
  mounted.element.dispatch("click", clickEvent(mounted.hash))
  mounted.element.dispatch("click", clickEvent(mounted.samePage))
  mounted.element.dispatch("click", clickEvent(mounted.framed))
  assertOpen(mounted)

  const prevented = clickEvent(mounted.link)
  prevented.preventDefault()
  mounted.element.dispatch("click", prevented)
  assertOpen(mounted)
})

test("closeOnNavigate false leaves the popover open after a link click", () => {
  const mounted = mount({ closeOnNavigate: false })
  mounted.element.dispatch("click", clickEvent(mounted.link))
  assertOpen(mounted)
})

test("same-path link with no hash still closes when the current URL has a hash", () => {
  const mounted = mount()
  mounted.element.dispatch("click", clickEvent(mounted.samePageNoHash))
  assertClosed(mounted)
})

test("close on navigate still works after the panel moves to document.body", () => {
  const mounted = mount()
  mounted.body.append(mounted.element)
  mounted.controller.disconnect()
  mounted.controller.connect()
  assertOpen(mounted)
  mounted.element.dispatch("click", clickEvent(mounted.link))
  assertClosed(mounted)
})

test("turbo:before-cache and pagehide reset an open panel and a pending close", () => {
  const mounted = mount()
  mounted.documentEvents.dispatch("turbo:before-cache")
  assertClosed(mounted)

  mounted.controller.open()
  assertOpen(mounted)
  mounted.controller.close()
  assert.equal(mounted.controller.isOpen, false)
  assert.equal(mounted.element.classList.contains("hidden"), false)
  assert.equal(mounted.timers.length, 1)

  mounted.windowEvents.dispatch("pagehide")
  assertClosed(mounted)
  assert.equal(mounted.timers.length, 0)
  assert.equal(mounted.controller.hideTimeout, null)

  mounted.controller.open()
  assertOpen(mounted)
  assert.equal(mounted.element.style.opacity, "1")
})

test("disconnect removes navigate and cache listeners", () => {
  const mounted = mount()
  mounted.controller.disconnect()
  mounted.element.dispatch("click", clickEvent(mounted.link))
  assert.equal(mounted.element.classList.contains("hidden"), false)

  const cacheListeners = mounted.documentEvents.entries.filter((entry) => entry.type === "turbo:before-cache")
  const pagehideListeners = mounted.windowEvents.entries.filter((entry) => entry.type === "pagehide")
  assert.equal(cacheListeners.length, 0)
  assert.equal(pagehideListeners.length, 0)
})
