const test = require("node:test")
const assert = require("node:assert/strict")
const fs = require("node:fs")
const path = require("node:path")
const vm = require("node:vm")

function loadController() {
  const filePath = path.join(
    __dirname,
    "..",
    "..",
    "app",
    "javascript",
    "flat_pack",
    "controllers",
    "page_transition_controller.js"
  )
  let source = fs.readFileSync(filePath, "utf8")
  source = source
    .replace(
      'import { Controller } from "@hotwired/stimulus"\n',
      "class Controller {}\n"
    )
    .replace(
      "export default class extends Controller",
      "class PageTransitionController extends Controller"
    )
  source += "\nmodule.exports = PageTransitionController\n"

  const listeners = new Map()
  const html = {
    attributes: new Map(),
    setAttribute(name, value) {
      this.attributes.set(name, value)
    },
    removeAttribute(name) {
      this.attributes.delete(name)
    },
    hasAttribute(name) {
      return this.attributes.has(name)
    },
    getAttribute(name) {
      return this.attributes.has(name) ? this.attributes.get(name) : null
    }
  }
  const document = {
    documentElement: html,
    addEventListener(type, fn) {
      listeners.set(type, [...(listeners.get(type) || []), fn])
    },
    removeEventListener(type, fn) {
      listeners.set(type, (listeners.get(type) || []).filter((item) => item !== fn))
    }
  }
  const context = {
    module: { exports: {} },
    exports: {},
    document,
    URL,
    window: {
      location: new URL("http://127.0.0.1:3000/demo/page_transition?shell=page")
    }
  }
  vm.runInNewContext(source, context, { filename: filePath })

  return {
    Controller: context.module.exports,
    html,
    dispatch(type, detail) {
      const event = {
        detail,
        defaultPrevented: false,
        preventDefault() {
          this.defaultPrevented = true
        }
      }
      for (const fn of listeners.get(type) || []) fn(event)
      return event
    },
    listenerCount(type) {
      return (listeners.get(type) || []).length
    }
  }
}

test("a same-page hash does not clear the column", () => {
  const { Controller, html, dispatch } = loadController()
  const controller = new Controller()
  controller.connect()

  dispatch("turbo:visit", {
    action: "advance",
    url: "http://127.0.0.1:3000/demo/page_transition?shell=page#story"
  })
  assert.equal(html.getAttribute("data-fp-page-transition"), null)

  dispatch("turbo:visit", {
    action: "advance",
    url: "http://127.0.0.1:3000/demo/page_transition?shell=page&story=Dock"
  })
  assert.equal(html.getAttribute("data-fp-page-transition"), "clearing")

  controller.disconnect()
})

test("advance and replace clear the page, restore does not", () => {
  const { Controller, html, dispatch } = loadController()
  const controller = new Controller()
  controller.connect()

  dispatch("turbo:visit", { action: "advance" })
  assert.equal(html.getAttribute("data-fp-page-transition"), "clearing")

  dispatch("turbo:visit", { action: "replace" })
  assert.equal(html.getAttribute("data-fp-page-transition"), "clearing")

  dispatch("turbo:visit", { action: "restore" })
  assert.equal(html.getAttribute("data-fp-page-transition"), null)

  controller.disconnect()
})

test("a preview render keeps the clearing state", () => {
  const { Controller, html, dispatch } = loadController()
  const controller = new Controller()
  controller.connect()
  dispatch("turbo:visit", { action: "advance" })
  html.setAttribute("data-turbo-preview", "")

  dispatch("turbo:render", {})
  assert.equal(html.getAttribute("data-fp-page-transition"), "clearing")

  html.removeAttribute("data-turbo-preview")
  dispatch("turbo:render", {})
  assert.equal(html.getAttribute("data-fp-page-transition"), null)

  controller.disconnect()
})

test("load, cache, and a failed fetch clear the state", () => {
  const { Controller, html, dispatch } = loadController()
  const controller = new Controller()
  controller.connect()

  for (const type of ["turbo:load", "turbo:before-cache"]) {
    dispatch("turbo:visit", { action: "advance" })
    dispatch(type, {})
    assert.equal(html.getAttribute("data-fp-page-transition"), null, type)
  }

  dispatch("turbo:visit", { action: "advance" })
  const event = dispatch("turbo:fetch-request-error", { error: new Error("offline") })
  assert.equal(event.defaultPrevented, true)
  assert.equal(html.getAttribute("data-fp-page-transition"), null)

  controller.disconnect()
})

test("disconnect drops listeners and the attribute when the last shell leaves", () => {
  const { Controller, html, dispatch, listenerCount } = loadController()
  const first = new Controller()
  const second = new Controller()
  first.connect()
  second.connect()
  dispatch("turbo:visit", { action: "advance" })

  first.disconnect()
  assert.equal(listenerCount("turbo:visit"), 1)
  assert.equal(html.getAttribute("data-fp-page-transition"), "clearing")

  second.disconnect()
  assert.equal(listenerCount("turbo:visit"), 0)
  assert.equal(listenerCount("turbo:render"), 0)
  assert.equal(listenerCount("turbo:load"), 0)
  assert.equal(listenerCount("turbo:fetch-request-error"), 0)
  assert.equal(listenerCount("turbo:before-cache"), 0)
  assert.equal(html.getAttribute("data-fp-page-transition"), null)
})
