const test = require("node:test")
const assert = require("node:assert/strict")
const fs = require("node:fs")
const path = require("node:path")
const vm = require("node:vm")

function loadController(sandbox) {
  const filePath = path.join(__dirname, "..", "..", "app", "javascript", "flat_pack", "controllers", "return_to_controller.js")
  const source = fs.readFileSync(filePath, "utf8")
  const transformedSource = source
    .replace('import { Controller } from "@hotwired/stimulus"', "class Controller {}")
    .replace("export default class extends Controller", "class ReturnToController extends Controller") +
    "\nmodule.exports = ReturnToController\n"

  vm.runInNewContext(transformedSource, sandbox, { filename: filePath })
  return sandbox.module.exports
}

function build({ href = "http://www.example.com/start", anchor = "/demo/page_nav/carry" } = {}) {
  const current = new URL(href)
  const sandbox = {
    module: { exports: {} },
    URL,
    window: {
      location: {
        href: current.href,
        origin: current.origin,
        pathname: current.pathname,
        search: current.search,
        hash: current.hash
      },
      Turbo: { visits: [] }
    },
    document: {
      listeners: {},
      addEventListener(type, fn, capture) {
        const key = `${type}:${capture ? "capture" : "bubble"}`
        this.listeners[key] = this.listeners[key] || []
        this.listeners[key].push(fn)
      },
      removeEventListener(type, fn, capture) {
        const key = `${type}:${capture ? "capture" : "bubble"}`
        this.listeners[key] = (this.listeners[key] || []).filter((entry) => entry !== fn)
      },
      dispatch(type, event) {
        const key = `${type}:bubble`
        for (const fn of this.listeners[key] || []) fn(event)
      },
      createElement() {
        return { type: "", name: "", value: "" }
      }
    }
  }
  sandbox.window.Turbo.visit = (url) => {
    sandbox.window.Turbo.visits.push(url)
  }
  sandbox.globalThis = sandbox

  const ControllerClass = loadController(sandbox)
  const controller = new ControllerClass()
  controller.anchorValue = anchor
  controller.hasAnchorValue = anchor !== ""
  return { controller, sandbox }
}

function link(href, extra = {}) {
  return {
    href,
    nodeName: "A",
    attributes: {},
    getAttribute(name) {
      return extra[name] || null
    },
    hasAttribute(name) {
      return Object.prototype.hasOwnProperty.call(extra, name)
    },
    closest() {
      return null
    }
  }
}

function click(target, extra = {}) {
  return {
    defaultPrevented: false,
    button: 0,
    metaKey: false,
    ctrlKey: false,
    shiftKey: false,
    altKey: false,
    target: { closest: () => target },
    ...extra
  }
}

test("a same-origin link gains the anchor", () => {
  const { controller } = build()
  const anchor = link("/next")
  controller.carryClick(click(anchor))

  assert.equal(anchor.href, "http://www.example.com/next?return_to=%2Fdemo%2Fpage_nav%2Fcarry")
})

test("the anchor path drops the param, ignoring query and fragment", () => {
  const { controller } = build()

  assert.equal(controller.withReturnTo("/demo/page_nav/carry?x=1#panel"), null)
  assert.equal(controller.withReturnTo("http://www.example.com/demo/page_nav/carry/"), null)
})

test("a link that already has return_to is left alone", () => {
  const { controller } = build()
  const anchor = link("/next?return_to=%2Fother")
  controller.carryClick(click(anchor))

  assert.equal(anchor.href, "/next?return_to=%2Fother")
})

test("an external link is left alone", () => {
  const { controller } = build()
  const anchor = link("https://evil.com/next")
  controller.carryClick(click(anchor))

  assert.equal(anchor.href, "https://evil.com/next")
})

test("a new tab, a download, and a modified click are left alone", () => {
  const { controller } = build()
  const blank = link("/next", { target: "_blank" })
  const download = link("/next", { download: "" })
  const modified = link("/next")

  controller.carryClick(click(blank))
  controller.carryClick(click(download))
  controller.carryClick(click(modified, { metaKey: true }))

  assert.equal(blank.href, "/next")
  assert.equal(download.href, "/next")
  assert.equal(modified.href, "/next")
})

test("a turbo frame is left alone and _top is carried", () => {
  const { controller } = build()
  const framed = link("/next", { "data-turbo-frame": "editor" })
  const top = link("/next", { "data-turbo-frame": "_top" })

  controller.carryClick(click(framed))
  controller.carryClick(click(top))

  assert.equal(framed.href, "/next")
  assert.equal(top.href, "http://www.example.com/next?return_to=%2Fdemo%2Fpage_nav%2Fcarry")
})

test("an in-page fragment is left alone", () => {
  const { controller } = build({ href: "http://www.example.com/start" })

  assert.equal(controller.withReturnTo("http://www.example.com/start#section"), null)
})

test("a form submit adds a hidden field, including GET", () => {
  const { controller } = build()
  const fields = []
  const form = {
    nodeName: "FORM",
    action: "http://www.example.com/save",
    getAttribute: () => null,
    closest: () => null,
    querySelector: () => null,
    appendChild(field) {
      fields.push(field)
    }
  }

  controller.carrySubmit({ target: form, submitter: null })

  assert.equal(fields.length, 1)
  assert.equal(fields[0].name, "return_to")
  assert.equal(fields[0].value, "/demo/page_nav/carry")
  assert.equal(fields[0].type, "hidden")
})

test("a form that posts to the anchor or already has return_to is left alone", () => {
  const { controller } = build()
  const posts = []
  const form = {
    nodeName: "FORM",
    action: "http://www.example.com/demo/page_nav/carry?x=1",
    getAttribute: () => null,
    closest: () => null,
    querySelector: () => null,
    appendChild(field) {
      posts.push(field)
    }
  }
  controller.carrySubmit({ target: form })

  const owned = {
    nodeName: "FORM",
    action: "http://www.example.com/save?return_to=%2Fother",
    getAttribute: () => null,
    closest: () => null,
    querySelector: () => ({ name: "return_to" }),
    appendChild(field) {
      posts.push(field)
    }
  }
  controller.carrySubmit({ target: owned })

  assert.equal(posts.length, 0)
})

test("a submit button without formaction still adds the field", () => {
  const { controller } = build({ href: "http://www.example.com/start?return_to=%2Fkeep" })
  const fields = []
  const form = {
    nodeName: "FORM",
    action: "http://www.example.com/save",
    getAttribute: () => null,
    closest: () => null,
    querySelector: () => null,
    appendChild(field) {
      fields.push(field)
    }
  }
  const submitter = {
    formAction: "http://www.example.com/start?return_to=%2Fkeep",
    getAttribute() {
      return null
    }
  }

  controller.carrySubmit({ target: form, submitter })

  assert.equal(fields.length, 1)
  assert.equal(fields[0].name, "return_to")
  assert.equal(fields[0].value, "/demo/page_nav/carry")
})

test("a submit button formaction that already has return_to is left alone", () => {
  const { controller } = build()
  const fields = []
  const form = {
    nodeName: "FORM",
    action: "http://www.example.com/save",
    getAttribute: () => null,
    closest: () => null,
    querySelector: () => null,
    appendChild(field) {
      fields.push(field)
    }
  }
  const submitter = {
    formAction: "http://www.example.com/other?return_to=%2Fkeep",
    getAttribute(name) {
      return name === "formaction" ? "/other?return_to=%2Fkeep" : null
    }
  }

  controller.carrySubmit({ target: form, submitter })

  assert.equal(fields.length, 0)
})

test("a form with target blank is left alone", () => {
  const { controller } = build()
  const posts = []
  const form = {
    nodeName: "FORM",
    action: "http://www.example.com/save",
    getAttribute(name) {
      return name === "target" ? "_blank" : null
    },
    closest: () => null,
    querySelector: () => null,
    appendChild(field) {
      posts.push(field)
    }
  }

  controller.carrySubmit({ target: form })

  assert.equal(posts.length, 0)
})

test("turbo before-visit is not cancelled or replaced", () => {
  const { controller, sandbox } = build()
  controller.connect()

  const event = {
    detail: { url: "http://www.example.com/next" },
    defaultPrevented: false,
    preventDefault() {
      this.defaultPrevented = true
    }
  }

  sandbox.document.dispatch("turbo:before-visit", event)

  assert.equal(event.defaultPrevented, false)
  assert.deepEqual(sandbox.window.Turbo.visits, [])
})
