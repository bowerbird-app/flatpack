const test = require("node:test")
const assert = require("node:assert/strict")
const fs = require("node:fs")
const path = require("node:path")
const vm = require("node:vm")

function loadController() {
  const filePath = path.join(__dirname, "..", "..", "app", "javascript", "flat_pack", "controllers", "text_area_controller.js")
  const source = fs.readFileSync(filePath, "utf8")
  const transformed = source
    .replace('import { Controller } from "@hotwired/stimulus"\n', "class Controller {}\n")
    .replace('import { flatPackCopy } from "flat_pack/copy"\n', "function flatPackCopy() { return \"\" }\n")
    .replace("export default class extends Controller", "class TextAreaController extends Controller") +
    "\nmodule.exports = TextAreaController\n"

  const context = {
    module: { exports: {} },
    exports: {},
    getComputedStyle(element) {
      return element.computedStyle
    }
  }
  context.globalThis = context
  vm.runInNewContext(transformed, context, { filename: filePath })
  return context.module.exports
}

function styleFor({ padding = 12, border = 1, lineHeight = 20 } = {}) {
  return {
    paddingTop: `${padding}px`,
    paddingBottom: `${padding}px`,
    borderTopWidth: `${border}px`,
    borderBottomWidth: `${border}px`,
    lineHeight: `${lineHeight}px`,
    fontSize: "14px"
  }
}

// scrollHeight includes the current padding and border. Content stays put
// when the multi-line padding changes, which is the case the height math has
// to survive.
function buildTextarea({ content = 20, padding = 12 } = {}) {
  const textarea = {
    value: "",
    offsetParent: {},
    getClientRects() {
      return [{}]
    },
    style: { height: "" },
    content,
    padding
  }

  Object.defineProperty(textarea, "computedStyle", {
    get() {
      return styleFor({ padding: textarea.padding })
    }
  })

  Object.defineProperty(textarea, "scrollHeight", {
    get() {
      const style = textarea.computedStyle
      const padding = parseFloat(style.paddingTop) + parseFloat(style.paddingBottom)
      return textarea.content + padding
    }
  })

  return textarea
}

function buildShell(textarea) {
  const attributes = new Set()
  const shell = {
    toggleAttribute(name, force) {
      if (force) attributes.add(name)
      else attributes.delete(name)
      textarea.padding = attributes.has("data-flat-pack-chat-multiline") ? 16 : 12
      return force
    },
    hasAttribute(name) {
      return attributes.has(name)
    }
  }
  return shell
}

function buildController({ chat = false, content = 20, autogrow = true, composer = true, multiline = false, row = null } = {}) {
  const ControllerClass = loadController()
  const textarea = buildTextarea({ content })
  const shell = buildShell(textarea)
  shell.querySelector = (selector) => {
    if (selector === "[data-flat-pack-composer-controls]") return row
    return null
  }
  const element = {
    closest(selector) {
      if (selector === "[data-flat-pack-chat-composer]" && composer) return shell
      return null
    },
    toggleAttribute(name, force) {
      return shell.toggleAttribute(name, force)
    },
    hasAttribute(name) {
      return shell.hasAttribute(name)
    }
  }

  if (multiline) shell.toggleAttribute("data-flat-pack-chat-multiline", true)

  const controller = new ControllerClass()
  controller.element = element
  controller.textareaTarget = textarea
  controller.autogrowValue = autogrow
  controller.chatValue = chat
  return { controller, textarea, shell, element }
}

test("a plain textarea still sizes itself from scrollHeight", () => {
  const { controller, textarea, shell } = buildController({ chat: false, content: 40 })

  controller.autoExpand()

  assert.equal(textarea.style.height, `${textarea.scrollHeight}px`)
  assert.equal(shell.hasAttribute("data-flat-pack-chat-multiline"), false)
})

test("a one-line chat field stays a pill at the single-line height", () => {
  const { controller, textarea, shell } = buildController({ chat: true, content: 20 })

  controller.autoExpand()

  assert.equal(shell.hasAttribute("data-flat-pack-chat-multiline"), false)
  // Content plus the single-line padding. The border is not part of scrollHeight.
  assert.equal(textarea.style.height, "44px")
})

test("a chat field taller than one line softens on the composer shell", () => {
  const { controller, textarea, shell } = buildController({ chat: true, content: 80 })

  controller.autoExpand()

  assert.equal(shell.hasAttribute("data-flat-pack-chat-multiline"), true)
  assert.equal(textarea.padding, 16)
  // 4 lines of 20px, plus 1rem padding on each side, plus the 1px borders.
  assert.equal(textarea.style.height, "114px")
})

test("deleting back to one line drops the extra padding instead of keeping it", () => {
  const { controller, textarea, shell } = buildController({ chat: true, content: 20, multiline: true })

  controller.autoExpand()

  assert.equal(shell.hasAttribute("data-flat-pack-chat-multiline"), false)
  assert.equal(textarea.padding, 12)
  assert.equal(textarea.style.height, "44px")
  assert.notEqual(textarea.style.height, "52px")
})

test("side controls sit on the last line and stay centered on one line", () => {
  const classes = new Set(["items-center"])
  const row = {
    classList: {
      toggle(name, force) {
        if (force) classes.add(name)
        else classes.delete(name)
      }
    }
  }
  const { controller } = buildController({
    chat: true,
    content: 80,
    composer: true,
    row
  })

  controller.autoExpand()

  assert.equal(classes.has("items-end"), true)
  assert.equal(classes.has("items-center"), false)

  controller.textareaTarget.content = 20
  controller.autoExpand()

  assert.equal(classes.has("items-end"), false)
  assert.equal(classes.has("items-center"), true)
})

test("a chat field outside a composer marks its own wrapper", () => {
  const { controller, element } = buildController({ chat: true, content: 40, composer: false })

  controller.autoExpand()

  assert.equal(element.hasAttribute("data-flat-pack-chat-multiline"), true)
})

test("rounded multi-line chat softens the shared radius token", () => {
  const css = fs.readFileSync(
    path.join(__dirname, "..", "..", "app", "assets", "stylesheets", "flat_pack", "application.css"),
    "utf8"
  )

  assert.match(
    css,
    /\[data-theme~="rounded"\] \[data-flat-pack-chat-multiline\] \{\s*--chat-composer-radius: var\(--radius-xl\);/
  )
  assert.match(
    css,
    /\[data-theme~="rounded"\] \[data-flat-pack-chat-multiline\] textarea \{\s*--chat-composer-control-padding-y: 1rem;\s*padding-block: 1rem;/
  )
})
