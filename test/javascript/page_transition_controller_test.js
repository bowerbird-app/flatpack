const test = require("node:test")
const assert = require("node:assert/strict")
const fs = require("node:fs")
const path = require("node:path")
const vm = require("node:vm")

function loadController({ loaders = [] } = {}) {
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
    querySelectorAll(selector) {
      return selector === ".fp-page-transition-loader" ? loaders : []
    },
    addEventListener(type, fn) {
      listeners.set(type, [...(listeners.get(type) || []), fn])
    },
    removeEventListener(type, fn) {
      listeners.set(type, (listeners.get(type) || []).filter((item) => item !== fn))
    }
  }
  let now = 0
  let nextTimer = 1
  const timers = new Map()
  const context = {
    module: { exports: {} },
    exports: {},
    document,
    URL,
    setTimeout(fn, delay) {
      const id = nextTimer++
      timers.set(id, { fn, at: now + delay })
      return id
    },
    clearTimeout(id) {
      timers.delete(id)
    },
    window: {
      location: new URL("http://127.0.0.1:3000/demo/page_transition?shell=page")
    }
  }
  vm.runInNewContext(source, context, { filename: filePath })

  return {
    Controller: context.module.exports,
    html,
    loaders,
    advance(ms) {
      now += ms
      for (const [id, timer] of [...timers.entries()].sort((a, b) => a[1].at - b[1].at)) {
        if (timer.at <= now) {
          timers.delete(id)
          timer.fn()
        }
      }
    },
    pendingTimers() {
      return timers.size
    },
    dispatch(type, detail, target) {
      const event = {
        detail,
        target,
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

function fakeLoader() {
  return { hidden: true }
}

function fakeElement(attributes = {}) {
  return {
    getAttribute(name) {
      return Object.prototype.hasOwnProperty.call(attributes, name) ? attributes[name] : null
    }
  }
}

function submitStart(dispatch, { form, submitter } = {}) {
  return dispatch("turbo:submit-start", { formSubmission: { submitter } }, form)
}

function submitEnd(dispatch, detail, form) {
  return dispatch("turbo:submit-end", detail, form)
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
  assert.equal(listenerCount("turbo:submit-start"), 1)
  assert.equal(listenerCount("turbo:submit-end"), 1)
  assert.equal(html.getAttribute("data-fp-page-transition"), "clearing")

  second.disconnect()
  assert.equal(listenerCount("turbo:visit"), 0)
  assert.equal(listenerCount("turbo:submit-start"), 0)
  assert.equal(listenerCount("turbo:submit-end"), 0)
  assert.equal(listenerCount("turbo:render"), 0)
  assert.equal(listenerCount("turbo:load"), 0)
  assert.equal(listenerCount("turbo:fetch-request-error"), 0)
  assert.equal(listenerCount("turbo:before-cache"), 0)
  assert.equal(html.getAttribute("data-fp-page-transition"), null)
})

test("the loader stays hidden until the visit is still pending after 400ms", () => {
  const loader = fakeLoader()
  const { Controller, html, dispatch, advance } = loadController({ loaders: [loader] })
  const controller = new Controller()
  controller.connect()

  dispatch("turbo:visit", { action: "advance" })
  assert.equal(html.getAttribute("data-fp-page-transition"), "clearing")
  assert.equal(html.getAttribute("data-fp-page-transition-loader"), null)
  assert.equal(loader.hidden, true)

  advance(399)
  assert.equal(loader.hidden, true)

  advance(1)
  assert.equal(html.getAttribute("data-fp-page-transition-loader"), "visible")
  assert.equal(loader.hidden, false)

  controller.disconnect()
})

test("a fast load cancels the loader timer", () => {
  const loader = fakeLoader()
  const { Controller, html, dispatch, advance, pendingTimers } = loadController({ loaders: [loader] })
  const controller = new Controller()
  controller.connect()

  dispatch("turbo:visit", { action: "advance" })
  dispatch("turbo:load", {})
  assert.equal(pendingTimers(), 0)
  advance(400)
  assert.equal(html.getAttribute("data-fp-page-transition"), null)
  assert.equal(html.getAttribute("data-fp-page-transition-loader"), null)
  assert.equal(loader.hidden, true)

  controller.disconnect()
})

test("restore, cache, a failed fetch, and a fresh render hide the loader", () => {
  const loader = fakeLoader()
  const { Controller, html, dispatch, advance } = loadController({ loaders: [loader] })
  const controller = new Controller()
  controller.connect()

  for (const finish of [
    () => dispatch("turbo:visit", { action: "restore" }),
    () => dispatch("turbo:before-cache", {}),
    () => dispatch("turbo:fetch-request-error", { error: new Error("offline") }),
    () => dispatch("turbo:render", {})
  ]) {
    dispatch("turbo:visit", { action: "advance" })
    advance(400)
    assert.equal(loader.hidden, false)
    finish()
    assert.equal(html.getAttribute("data-fp-page-transition-loader"), null)
    assert.equal(loader.hidden, true)
  }

  controller.disconnect()
})

test("a preview render leaves a showing loader until the fresh response", () => {
  const loader = fakeLoader()
  const { Controller, html, dispatch, advance } = loadController({ loaders: [loader] })
  const controller = new Controller()
  controller.connect()
  dispatch("turbo:visit", { action: "advance" })
  advance(400)
  html.setAttribute("data-turbo-preview", "")

  dispatch("turbo:render", {})
  assert.equal(html.getAttribute("data-fp-page-transition"), "clearing")
  assert.equal(html.getAttribute("data-fp-page-transition-loader"), "visible")
  assert.equal(loader.hidden, false)

  html.removeAttribute("data-turbo-preview")
  dispatch("turbo:render", {})
  assert.equal(html.getAttribute("data-fp-page-transition-loader"), null)
  assert.equal(loader.hidden, true)

  controller.disconnect()
})

test("an overlapping visit keeps a showing loader and drops a stale timer", () => {
  const loader = fakeLoader()
  const { Controller, html, dispatch, advance } = loadController({ loaders: [loader] })
  const controller = new Controller()
  controller.connect()

  dispatch("turbo:visit", { action: "advance" })
  advance(200)
  dispatch("turbo:visit", { action: "advance" })
  advance(200)
  assert.equal(loader.hidden, true)

  advance(200)
  assert.equal(html.getAttribute("data-fp-page-transition-loader"), "visible")
  assert.equal(loader.hidden, false)

  dispatch("turbo:visit", { action: "advance" })
  assert.equal(loader.hidden, false)

  controller.disconnect()
})

test("clear without a loader never schedules a wait", () => {
  const { Controller, dispatch, pendingTimers } = loadController()
  const controller = new Controller()
  controller.connect()
  dispatch("turbo:visit", { action: "advance" })
  assert.equal(pendingTimers(), 0)
  controller.disconnect()
})

test("an opted-in form clears the page on submit start", () => {
  const { Controller, html, dispatch } = loadController()
  const controller = new Controller()
  controller.connect()
  const form = fakeElement({ "data-fp-page-transition": "clear" })

  submitStart(dispatch, { form })
  assert.equal(html.getAttribute("data-fp-page-transition"), "clearing")

  controller.disconnect()
})

test("an opted-in submitter clears the page on submit start", () => {
  const { Controller, html, dispatch } = loadController()
  const controller = new Controller()
  controller.connect()
  const form = fakeElement()
  const submitter = fakeElement({ "data-fp-page-transition": "clear" })

  submitStart(dispatch, { form, submitter })
  assert.equal(html.getAttribute("data-fp-page-transition"), "clearing")

  controller.disconnect()
})

test("an ordinary Turbo form does not clear the page", () => {
  const { Controller, html, dispatch } = loadController()
  const controller = new Controller()
  controller.connect()
  const form = fakeElement()
  const submitter = fakeElement()

  submitStart(dispatch, { form, submitter })
  assert.equal(html.getAttribute("data-fp-page-transition"), null)

  submitEnd(dispatch, { success: false }, form)
  assert.equal(html.getAttribute("data-fp-page-transition"), null)

  controller.disconnect()
})

test("a non-element submit target does not clear the page", () => {
  const { Controller, html, dispatch } = loadController()
  const controller = new Controller()
  controller.connect()

  dispatch("turbo:submit-start", { formSubmission: { submitter: null } }, {})
  dispatch("turbo:submit-start", { formSubmission: {} }, null)
  assert.equal(html.getAttribute("data-fp-page-transition"), null)

  controller.disconnect()
})

test("an opted-in form visit to the same URL keeps the clearing state and loader timer", () => {
  const loader = fakeLoader()
  const { Controller, html, dispatch, advance, pendingTimers } = loadController({ loaders: [loader] })
  const controller = new Controller()
  controller.connect()
  const form = fakeElement({ "data-fp-page-transition": "clear" })

  submitStart(dispatch, { form })
  advance(200)
  assert.equal(pendingTimers(), 1)

  dispatch("turbo:visit", {
    action: "replace",
    url: "http://127.0.0.1:3000/demo/page_transition?shell=page"
  })
  assert.equal(html.getAttribute("data-fp-page-transition"), "clearing")
  assert.equal(pendingTimers(), 1)
  assert.equal(loader.hidden, true)

  advance(200)
  assert.equal(html.getAttribute("data-fp-page-transition-loader"), "visible")
  assert.equal(loader.hidden, false)

  controller.disconnect()
})

test("restore still clears an opted-in form transition", () => {
  const { Controller, html, dispatch } = loadController()
  const controller = new Controller()
  controller.connect()
  const form = fakeElement({ "data-fp-page-transition": "clear" })

  submitStart(dispatch, { form })
  dispatch("turbo:visit", { action: "restore" })
  assert.equal(html.getAttribute("data-fp-page-transition"), null)

  controller.disconnect()
})

test("submit end clears a failed or non-redirecting opted-in form", () => {
  const { Controller, html, dispatch } = loadController()
  const controller = new Controller()
  controller.connect()
  const form = fakeElement({ "data-fp-page-transition": "clear" })

  for (const detail of [
    { success: false },
    { success: false, fetchResponse: { redirected: false } },
    { success: true, fetchResponse: { redirected: false } },
    { success: true }
  ]) {
    submitStart(dispatch, { form })
    assert.equal(html.getAttribute("data-fp-page-transition"), "clearing")
    submitEnd(dispatch, detail, form)
    assert.equal(html.getAttribute("data-fp-page-transition"), null)
  }

  controller.disconnect()
})

test("submit end keeps clearing after a redirect until render or load", () => {
  const { Controller, html, dispatch } = loadController()
  const controller = new Controller()
  controller.connect()
  const form = fakeElement()
  const submitter = fakeElement({ "data-fp-page-transition": "clear" })

  submitStart(dispatch, { form, submitter })
  submitEnd(dispatch, { success: true, fetchResponse: { redirected: true } }, form)
  assert.equal(html.getAttribute("data-fp-page-transition"), "clearing")

  dispatch("turbo:visit", {
    action: "replace",
    url: "http://127.0.0.1:3000/demo/page_transition?shell=page"
  })
  assert.equal(html.getAttribute("data-fp-page-transition"), "clearing")

  dispatch("turbo:render", {})
  assert.equal(html.getAttribute("data-fp-page-transition"), null)

  submitStart(dispatch, { form, submitter })
  submitEnd(dispatch, { success: true, fetchResponse: { redirected: true } }, form)
  dispatch("turbo:load", {})
  assert.equal(html.getAttribute("data-fp-page-transition"), null)

  controller.disconnect()
})

test("submit end does not clear a visit that no form opted into", () => {
  const { Controller, html, dispatch } = loadController()
  const controller = new Controller()
  controller.connect()

  dispatch("turbo:visit", { action: "advance" })
  submitEnd(dispatch, { success: false }, fakeElement())
  assert.equal(html.getAttribute("data-fp-page-transition"), "clearing")

  controller.disconnect()
})

test("disconnect clears an opted-in form transition and drops the new listeners", () => {
  const { Controller, html, dispatch, listenerCount } = loadController()
  const controller = new Controller()
  controller.connect()
  submitStart(dispatch, { form: fakeElement({ "data-fp-page-transition": "clear" }) })

  controller.disconnect()
  assert.equal(listenerCount("turbo:submit-start"), 0)
  assert.equal(listenerCount("turbo:submit-end"), 0)
  assert.equal(html.getAttribute("data-fp-page-transition"), null)
})
