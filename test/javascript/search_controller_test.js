const test = require("node:test")
const assert = require("node:assert/strict")
const fs = require("node:fs")
const path = require("node:path")
const vm = require("node:vm")

function loadController(context) {
  const filePath = path.join(__dirname, "..", "..", "app", "javascript", "flat_pack", "controllers", "search_controller.js")
  const source = fs.readFileSync(filePath, "utf8")
  const transformedSource = source
    .replace('import { Controller } from "@hotwired/stimulus"', "class Controller {}")
    .replace('import { flatPackCopy } from "flat_pack/copy"', "const flatPackCopy = (key) => key")
    .replace('import { onClickOutside } from "flat_pack/click_outside"', "const onClickOutside = () => ({ add() {}, remove() {} })")
    .replace('import { createRemoteQuery } from "flat_pack/remote_query"', "const createRemoteQuery = () => globalThis.__remote")
    .replace("export default class extends Controller", "class SearchController extends Controller") + "\nmodule.exports = SearchController\n"

  vm.runInNewContext(transformedSource, context, {filename: filePath})
  return context.module.exports
}

function classList() {
  const classes = new Set()
  return {
    add(name) { classes.add(name) },
    remove(name) { classes.delete(name) },
    contains(name) { return classes.has(name) }
  }
}

function buildController({query = "buttons", items = [], fields = [], minCharacters = 2} = {}) {
  const fetches = []
  const context = {
    module: {exports: {}},
    fetches,
    URL,
    URLSearchParams,
    document: {},
    __remote: {
      debounce(_wait, run) { run() },
      stop() {},
      fetch(endpoint, options) {
        fetches.push({endpoint, options})
        return Promise.resolve({ok: true, json: async () => ({results: []})})
      }
    }
  }
  context.globalThis = context

  const ControllerClass = loadController(context)
  const controller = new ControllerClass()
  controller.remote = context.__remote
  controller.inputTarget = {value: query, setAttribute() {}, blur() {}}
  controller.dropdownTarget = {classList: classList()}
  controller.resultsTarget = {replaceChildren() {}, append() {}}
  controller.noResultsTarget = {classList: classList()}
  controller.loadingTarget = {classList: classList()}
  controller.minCharactersValue = minCharacters
  controller.debounceValue = 0
  controller.paramValue = "q"
  controller.urlValue = "https://example.test/search"
  controller.itemsValue = items
  controller.hasTrailingTarget = fields !== null
  controller.trailingTarget = {
    querySelectorAll() { return fields || [] }
  }
  return {controller, fetches}
}

const catalog = [
  {title: "Buttons", scope: "controls"},
  {title: "Forms", scope: "controls"},
  {title: "Modal", scope: "overlays"},
  {title: "Notes"}
]

test("local items with a scope key narrow, and items without that key stay", () => {
  const {controller} = buildController({
    query: "o",
    items: catalog,
    fields: [{name: "scope", type: "select-one", value: "controls", disabled: false}]
  })

  const titles = controller.filterLocalItems("o").map((item) => item.title)
  assert.deepEqual(titles, ["Buttons", "Forms", "Notes"])
})

test("an empty trailing value does not filter local items", () => {
  const {controller} = buildController({
    query: "o",
    items: catalog,
    fields: [{name: "scope", type: "select-one", value: "  ", disabled: false}]
  })

  const titles = controller.filterLocalItems("o").map((item) => item.title)
  assert.deepEqual(titles, ["Buttons", "Forms", "Modal", "Notes"])
})

test("remote search appends non-empty trailing params beside q", async () => {
  const {controller, fetches} = buildController({
    query: "buttons",
    items: [],
    fields: [
      {name: "scope", type: "select-one", value: "controls", disabled: false},
      {name: "q", type: "hidden", value: "ignore-me", disabled: false},
      {name: "stock", type: "checkbox", value: "1", checked: false, disabled: false},
      {name: "aisle", type: "text", value: "  ", disabled: false},
      {name: "vendor", type: "text", value: "acme", disabled: true}
    ]
  })

  await controller.fetchResults("buttons")

  assert.equal(fetches.length, 1)
  assert.equal(fetches[0].options.query, "buttons")
  assert.equal(fetches[0].options.param, "q")
  assert.equal(fetches[0].options.params.scope, "controls")
  assert.equal(Object.keys(fetches[0].options.params).join(","), "scope")
})

test("search waits for min characters before reading trailing controls", () => {
  const {controller, fetches} = buildController({
    query: "b",
    items: [],
    fields: [{name: "scope", type: "select-one", value: "controls", disabled: false}],
    minCharacters: 2
  })

  controller.search()
  assert.equal(fetches.length, 0)
})

test("escape in a dialog closes an open list and leaves the dialog open", () => {
  const {controller} = buildController()
  controller.dropdownTarget.classList.remove("hidden")
  controller.element = {closest() { return {} }}
  let blurred = false
  let stopped = false
  controller.inputTarget.blur = () => { blurred = true }

  controller.handleKeydown({
    key: "Escape",
    stopPropagation() { stopped = true }
  })

  assert.equal(controller.dropdownTarget.classList.contains("hidden"), true)
  assert.equal(stopped, true)
  assert.equal(blurred, false)
})

test("escape outside a dialog still closes the list and blurs", () => {
  const {controller} = buildController()
  controller.dropdownTarget.classList.remove("hidden")
  controller.element = {closest() { return null }}
  let blurred = false
  controller.inputTarget.blur = () => { blurred = true }

  controller.handleKeydown({key: "Escape", stopPropagation() {}})

  assert.equal(controller.dropdownTarget.classList.contains("hidden"), true)
  assert.equal(blurred, true)
})
