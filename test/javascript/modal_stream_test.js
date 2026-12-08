const test = require("node:test")
const assert = require("node:assert/strict")
const fs = require("node:fs")
const path = require("node:path")
const vm = require("node:vm")

class Node {
  constructor(tagName) {
    this.tagName = tagName
    this.attributes = {}
    this.children = []
    this.className = ""
    this.textContent = ""
    this.parentNode = null
  }

  setAttribute(name, value) {
    this.attributes[name] = String(value)
  }

  getAttribute(name) {
    return Object.prototype.hasOwnProperty.call(this.attributes, name) ? this.attributes[name] : null
  }

  appendChild(node) {
    node.parentNode = this
    this.children.push(node)
    return node
  }

  cloneNode() {
    const copy = new Node(this.tagName)
    copy.attributes = {...this.attributes}
    copy.className = this.className
    copy.textContent = this.textContent
    return copy
  }
}

function loadModule(documentStub) {
  const filePath = path.join(__dirname, "..", "..", "app", "javascript", "flat_pack", "controllers", "modal_stream.js")
  const source = fs.readFileSync(filePath, "utf8")
    .replace(
      "export {registerFlatPackModalClose, performFlatPackModalClose, REGION_CLASS, CLOSE_EVENT}",
      "module.exports = {registerFlatPackModalClose, performFlatPackModalClose, REGION_CLASS, CLOSE_EVENT}"
    )
  const context = {
    module: {exports: {}},
    exports: {},
    window: {},
    document: documentStub,
    CustomEvent
  }
  vm.runInNewContext(source, context, {filename: filePath})
  return context.module.exports
}

function buildDocument() {
  const body = new Node("body")
  const nodes = {}
  return {
    body,
    nodes,
    getElementById(id) {
      return nodes[id] || null
    },
    querySelector(selector) {
      if (selector !== ".fp-toast-region") return null
      return body.children.find((child) => child.className.includes("fp-toast-region")) || null
    },
    createElement(tagName) {
      return new Node(tagName)
    }
  }
}

function toastNode(text) {
  const toast = new Node("div")
  toast.setAttribute("data-controller", "flat-pack--toast")
  toast.textContent = text
  return toast
}

function stream(target, toast) {
  return {
    getAttribute(name) {
      return name === "target" ? target : null
    },
    templateContent: {
      querySelector(selector) {
        if (!toast) return null
        return selector.includes("flat-pack--toast") ? toast : null
      }
    }
  }
}

test("a missing modal is a no-op and a toast still renders into a new region", () => {
  const documentStub = buildDocument()
  const {performFlatPackModalClose, REGION_CLASS} = loadModule(documentStub)
  const toast = toastNode("Note saved")

  assert.doesNotThrow(() => {
    performFlatPackModalClose(stream("missing-modal", toast))
    performFlatPackModalClose(stream("", toast))
    performFlatPackModalClose(stream(null, null))
  })

  const region = documentStub.querySelector(".fp-toast-region")
  assert.ok(region)
  assert.equal(region.className, REGION_CLASS)
  assert.equal(region.getAttribute("aria-live"), "polite")
  assert.equal(region.getAttribute("aria-atomic"), "false")
  assert.equal(region.children.length, 2)
  assert.equal(region.children[0].textContent, "Note saved")
  assert.equal(documentStub.body.children.length, 1)
})

test("a close event fires and a later toast reuses the region", () => {
  const documentStub = buildDocument()
  const modal = new Node("div")
  modal.events = []
  modal.dispatchEvent = function (event) { this.events.push(event.type) }
  documentStub.nodes["note-modal"] = modal
  const {performFlatPackModalClose, CLOSE_EVENT} = loadModule(documentStub)

  performFlatPackModalClose(stream("note-modal", toastNode("Saved")))
  performFlatPackModalClose(stream("note-modal", toastNode("Saved again")))

  assert.deepEqual(modal.events, [CLOSE_EVENT, CLOSE_EVENT])
  const region = documentStub.querySelector(".fp-toast-region")
  assert.equal(documentStub.body.children.length, 1)
  assert.equal(region.children.length, 2)
  assert.equal(region.children[1].textContent, "Saved again")
})

test("an existing region receives the toast and an omitted toast creates nothing", () => {
  const documentStub = buildDocument()
  const existing = new Node("div")
  existing.className = "fixed z-[var(--z-toast)] flex flex-col gap-3 pointer-events-none fp-toast-region"
  documentStub.body.appendChild(existing)
  const {performFlatPackModalClose} = loadModule(documentStub)

  performFlatPackModalClose(stream("note-modal", null))
  assert.equal(existing.children.length, 0)
  assert.equal(documentStub.body.children.length, 1)

  performFlatPackModalClose(stream("note-modal", toastNode("Hello")))
  assert.equal(documentStub.body.children.length, 1)
  assert.equal(existing.children.length, 1)
  assert.equal(existing.children[0].textContent, "Hello")
  assert.equal(existing.children[0].getAttribute("data-controller"), "flat-pack--toast")
})

test("registration is idempotent", () => {
  const {registerFlatPackModalClose} = loadModule(buildDocument())
  const actions = {}
  registerFlatPackModalClose(actions)
  const first = actions.flat_pack_modal_close
  registerFlatPackModalClose(actions)
  assert.equal(actions.flat_pack_modal_close, first)
  assert.equal(typeof first, "function")
})
