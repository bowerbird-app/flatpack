const test = require("node:test")
const assert = require("node:assert/strict")
const fs = require("node:fs")
const path = require("node:path")
const vm = require("node:vm")

function loadController() {
  const filePath = path.join(__dirname, "..", "..", "app", "javascript", "flat_pack", "controllers", "file_input_controller.js")
  const source = fs.readFileSync(filePath, "utf8")
    .replace('import { Controller } from "@hotwired/stimulus"\n', "class Controller {}\n")
    .replace(
      'import { flatPackCopy } from "flat_pack/copy"\n',
      "function flatPackCopy(key, vars = {}) { return key + \":\" + JSON.stringify(vars || {}) }\n"
    )
    .replace("export default class extends Controller", "class FileInputController extends Controller") +
    "\nmodule.exports = FileInputController\n"

  function makeNode(tag = "div") {
    const names = new Set()
    const attrs = {}
    return {
      tagName: tag,
      className: "",
      textContent: "",
      innerHTML: "",
      alt: "",
      src: "",
      type: "",
      disabled: false,
      files: [],
      children: [],
      focused: false,
      classList: {
        add(name) { names.add(name) },
        remove(name) { names.delete(name) },
        contains(name) { return names.has(name) }
      },
      appendChild(child) { this.children.push(child); return child },
      setAttribute(name, value) {
        attrs[name] = value
        if (name === "class") this.className = value
      },
      getAttribute(name) { return attrs[name] },
      addEventListener(type, handler) { this.handler = handler; this.eventType = type },
      focus() { this.focused = true },
      click() { this.clicked = true }
    }
  }

  const urls = {created: [], revoked: []}
  const context = {
    module: {exports: {}},
    exports: {},
    console,
    setTimeout() {},
    Map,
    document: {
      createElement(tag) { return makeNode(tag) },
      createElementNS(_namespace, tag) { return makeNode(tag) }
    },
    URL: {
      createObjectURL(file) {
        const url = `blob:${urls.created.length + 1}:${file.name}`
        urls.created.push(url)
        return url
      },
      revokeObjectURL(url) {
        urls.revoked.push(url)
      }
    },
    CustomEvent: class {
      constructor(type, options = {}) {
        this.type = type
        this.bubbles = options.bubbles || false
        this.detail = options.detail
      }
    }
  }
  context.globalThis = context

  vm.runInNewContext(source, context, {filename: filePath})
  return {Controller: context.module.exports, urls}
}

function build(overrides = {}) {
  const {Controller: ControllerClass, urls} = loadController()
  const controller = new ControllerClass()
  const events = []
  const element = {
    classList: classList(),
    dispatchEvent(event) {
      events.push(event)
      return true
    }
  }
  const input = {
    files: [],
    disabled: false,
    clicked: false,
    click() { this.clicked = true }
  }
  const fileList = listTarget()
  const limitMessage = {textContent: "", classList: classList(["hidden"])}
  const button = {focused: false, focus() { this.focused = true }}

  controller.element = element
  controller.inputTarget = input
  controller.fileListTarget = fileList
  controller.limitMessageTarget = limitMessage
  controller.validationErrorTarget = {textContent: "", classList: classList(["hidden"])}
  controller.buttonTarget = button
  controller.hasFileListTarget = true
  controller.hasLimitMessageTarget = true
  controller.hasValidationErrorTarget = true
  controller.hasButtonTarget = false
  controller.hasMaxSizeValue = false
  controller.hasMaxFilesValue = false
  controller.hasLimitMessageValue = false
  controller.previewValue = false
  controller.showListValue = true
  controller.multipleValue = true
  Object.assign(controller, overrides)
  controller.connect()

  return {controller, events, input, fileList, limitMessage, button, urls}
}

function listTarget() {
  const children = []
  const names = new Set(["hidden"])
  const el = {
    children,
    classList: {
      add(name) { names.add(name) },
      remove(name) { names.delete(name) },
      contains(name) { return names.has(name) }
    },
    appendChild(child) { children.push(child); return child }
  }
  let html = ""
  Object.defineProperty(el, "innerHTML", {
    get() { return html },
    set(value) {
      html = String(value)
      if (html === "") children.splice(0, children.length)
    }
  })
  return el
}

function walk(node, found = []) {
  if (!node) return found
  found.push(node)
  for (const child of node.children || []) walk(child, found)
  return found
}

function classList(initial = []) {
  const names = new Set(initial)
  return {
    add(name) { names.add(name) },
    remove(name) { names.delete(name) },
    contains(name) { return names.has(name) }
  }
}

function file(name) {
  return {name, size: 12, type: "text/plain"}
}

test("change dispatches flat-pack:file-input:change with the selected files", () => {
  const {controller, events, input} = build()
  const files = [file("a.txt"), file("b.txt")]
  input.files = files

  controller.handleFiles({target: input})

  assert.equal(events.length, 1)
  assert.equal(events[0].type, "flat-pack:file-input:change")
  assert.equal(events[0].bubbles, true)
  assert.equal(events[0].detail.files.length, 2)
  assert.equal(events[0].detail.files[0].name, "a.txt")
  assert.equal(events[0].detail.files[1].name, "b.txt")
  assert.equal(events[0].detail.files[0], files[0])
  assert.equal(input.files, files)
})

test("drop dispatches the same event and does not assign input.files", () => {
  const {controller, events, input} = build()
  const original = []
  input.files = original
  const dropped = [file("stem.wav")]

  controller.drop({
    preventDefault() {},
    dataTransfer: {files: dropped}
  })

  assert.equal(input.files, original)
  assert.equal(events.length, 1)
  assert.equal(events[0].type, "flat-pack:file-input:change")
  assert.equal(events[0].detail.files[0], dropped[0])
})

test("button variant dispatches the event and skips the file list", () => {
  const {controller, events, input, fileList, button} = build({
    showListValue: false,
    hasButtonTarget: true
  })
  const files = [file("mix.wav")]
  input.files = files

  controller.handleFiles({target: input})

  assert.equal(events[0].detail.files[0], files[0])
  assert.equal(fileList.innerHTML, "")
  assert.equal(button.focused, true)
  assert.equal(input.files, files)
})

test("max_files keeps the first files, announces the rest, and does not mutate input.files", () => {
  const {controller, events, input, limitMessage} = build({
    hasMaxFilesValue: true,
    maxFilesValue: 2,
    hasLimitMessageValue: true,
    limitMessageValue: "Only the first 2 files were kept."
  })
  const files = [file("one.txt"), file("two.txt"), file("three.txt"), file("four.txt")]
  input.files = files

  controller.handleFiles({target: input})

  assert.equal(input.files, files)
  assert.equal(input.files.length, 4)
  assert.equal(events[0].detail.files.length, 2)
  assert.equal(events[0].detail.files[0].name, "one.txt")
  assert.equal(events[0].detail.files[1].name, "two.txt")
  assert.equal(limitMessage.textContent, "Only the first 2 files were kept.")
  assert.equal(limitMessage.classList.contains("hidden"), false)
})

test("a selection inside the cap clears the limit message", () => {
  const {controller, events, input, limitMessage} = build({
    hasMaxFilesValue: true,
    maxFilesValue: 2,
    hasLimitMessageValue: true,
    limitMessageValue: "Only the first 2 files were kept."
  })
  limitMessage.classList.remove("hidden")
  limitMessage.textContent = "Only the first 2 files were kept."
  const files = [file("one.txt")]
  input.files = files

  controller.handleFiles({target: input})

  assert.equal(events[0].detail.files.length, 1)
  assert.equal(limitMessage.textContent, "")
  assert.equal(limitMessage.classList.contains("hidden"), true)
  assert.equal(input.files, files)
})

test("remove updates the event and leaves input.files alone", () => {
  const {controller, events, input} = build()
  const files = [file("one.txt"), file("two.txt")]
  input.files = files
  controller.handleFiles({target: input})

  controller.removeFile(0)

  assert.equal(input.files, files)
  assert.equal(events.length, 2)
  assert.equal(events[1].detail.files.length, 1)
  assert.equal(events[1].detail.files[0].name, "two.txt")
})

test("show_file_list false dispatches { files } on every selection and skips the list", () => {
  let listed = false
  const {controller, events, input} = build({
    showListValue: false,
    hasFileListTarget: false,
    fileListTarget: {
      set innerHTML(_value) { listed = true },
      classList: classList(),
      appendChild() { listed = true }
    }
  })

  input.files = [file("one.txt"), file("two.txt")]
  controller.handleFiles({target: input})

  input.files = [file("three.txt")]
  controller.handleFiles({target: input})

  assert.equal(listed, false)
  assert.equal(events.length, 2)
  assert.equal(events[0].type, "flat-pack:file-input:change")
  assert.equal(events[0].bubbles, true)
  assert.deepEqual(Object.keys(events[0].detail), ["files"])
  assert.equal(events[0].detail.files.length, 2)
  assert.equal(events[0].detail.files[0].name, "one.txt")
  assert.equal(events[1].detail.files.length, 1)
  assert.equal(events[1].detail.files[0].name, "three.txt")
})

test("an empty selection dispatches an empty file list", () => {
  const {controller, events, input} = build()
  input.files = []

  controller.handleFiles({target: input})

  assert.equal(events.length, 1)
  assert.equal(events[0].detail.files.length, 0)
})

test("a file row can shrink so a long name truncates and the remove button stays full size", () => {
  const {controller, input, fileList} = build()
  const longName = "Screenshot_2018-10-03_clare_cousins_(_clarecousins)_•_Instagram_photos_and_videos_438_548.png"
  input.files = [{name: longName, size: 72, type: "image/png"}]

  controller.handleFiles({target: input})

  const row = fileList.children[0]
  assert.match(row.className, /\bw-full\b/)
  assert.match(row.className, /\bmin-w-0\b/)
  assert.match(row.className, /\bmax-w-full\b/)

  const nodes = walk(row)
  const filename = nodes.find((node) => node.textContent === longName)
  assert.match(filename.className, /\btruncate\b/)

  const remove = nodes.find((node) => node.tagName === "button")
  assert.match(remove.className, /\bshrink-0\b/)
})

test("preview puts an image thumbnail in the row and leaves a pdf on the file icon", () => {
  const {controller, events, input, fileList, urls} = build({previewValue: true})
  const image = {name: "cover.png", size: 2048, type: "image/png"}
  const pdf = {name: "notes.pdf", size: 4096, type: "application/pdf"}
  input.files = [image, pdf]

  controller.handleFiles({target: input})

  assert.equal(events.length, 1)
  assert.equal(events[0].type, "flat-pack:file-input:change")
  assert.deepEqual(Object.keys(events[0].detail), ["files"])
  assert.equal(events[0].detail.files.length, 2)
  assert.equal(fileList.children.length, 2)

  const imageNodes = walk(fileList.children[0])
  const pdfNodes = walk(fileList.children[1])
  const thumbnail = imageNodes.find((node) => node.tagName === "img")
  assert.equal(thumbnail.alt, "")
  assert.equal(thumbnail.src, "blob:1:cover.png")
  assert.match(thumbnail.className, /\bh-10\b/)
  assert.match(thumbnail.className, /\bw-10\b/)
  assert.match(thumbnail.className, /\bobject-cover\b/)
  assert.match(thumbnail.className, /rounded-\[var\(--radius-md\)\]/)
  assert.equal(imageNodes.some((node) => node.textContent === "cover.png"), true)
  assert.equal(pdfNodes.some((node) => node.tagName === "img"), false)
  const icon = pdfNodes.find((node) => node.tagName === "svg")
  assert.match(icon.className, /\bh-10\b/)
  assert.match(icon.className, /\bw-10\b/)
  assert.equal(urls.created.length, 1)
  assert.equal(urls.revoked.length, 0)
})

test("preview false keeps the file icon for an image and creates no object URL", () => {
  const {controller, input, fileList, urls} = build({previewValue: false})
  input.files = [{name: "cover.png", size: 10, type: "image/png"}]

  controller.handleFiles({target: input})

  const nodes = walk(fileList.children[0])
  assert.equal(nodes.some((node) => node.tagName === "img"), false)
  assert.equal(nodes.some((node) => node.tagName === "svg"), true)
  assert.equal(urls.created.length, 0)
})

test("replacing a selection revokes the previous thumbnail URL", () => {
  const {controller, input, urls} = build({previewValue: true})
  input.files = [{name: "a.png", size: 10, type: "image/png"}]
  controller.handleFiles({target: input})
  const first = urls.created[0]

  input.files = [{name: "b.png", size: 12, type: "image/png"}]
  controller.handleFiles({target: input})

  assert.deepEqual(urls.revoked, [first])
  assert.equal(urls.created.length, 2)
  assert.notEqual(urls.created[1], first)
})

test("removing an image revokes its URL and keeps the other thumbnail", () => {
  const {controller, events, input, fileList, urls} = build({previewValue: true})
  const firstImage = {name: "a.png", size: 10, type: "image/png"}
  const secondImage = {name: "b.png", size: 12, type: "image/png"}
  const files = [firstImage, secondImage]
  input.files = files
  controller.handleFiles({target: input})
  const first = urls.created[0]
  const second = urls.created[1]

  controller.removeFile(0)

  assert.equal(input.files, files)
  assert.equal(events.length, 2)
  assert.deepEqual(Object.keys(events[1].detail), ["files"])
  assert.equal(events[1].detail.files.length, 1)
  assert.equal(events[1].detail.files[0], secondImage)
  assert.deepEqual(urls.revoked, [first])
  assert.equal(urls.created.length, 2)
  assert.equal(fileList.children.length, 1)
  const thumbnail = walk(fileList.children[0]).find((node) => node.tagName === "img")
  assert.equal(thumbnail.src, second)
})
