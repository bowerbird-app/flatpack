const test = require("node:test")
const assert = require("node:assert/strict")
const fs = require("node:fs")
const path = require("node:path")
const vm = require("node:vm")

function loadController(context) {
  const filePath = path.join(__dirname, "..", "..", "app", "javascript", "flat_pack", "controllers", "search_modal_controller.js")
  const source = fs.readFileSync(filePath, "utf8")
  const transformedSource = source
    .replace('import { Controller } from "@hotwired/stimulus"', "class Controller {}")
    .replace("export default class extends Controller", "class SearchModalController extends Controller") + "\nmodule.exports = SearchModalController\n"

  vm.runInNewContext(transformedSource, context, {filename: filePath})
  return context.module.exports
}

function buildController({formId = ""} = {}) {
  const fields = [
    {name: "q", attrs: {}, setAttribute(name, value) { this.attrs[name] = value }}
  ]
  const form = {id: formId}
  const input = {focused: false, focus() { this.focused = true }}
  const dropdown = {classList: {hidden: false, add(name) { if (name === "hidden") this.hidden = true }}}
  const liveInput = {attrs: {"aria-expanded": "true"}, setAttribute(name, value) { this.attrs[name] = value }}
  const trigger = {attrs: {"aria-expanded": "false"}, setAttribute(name, value) { this.attrs[name] = value }}
  const listeners = {}
  const modal = {
    addEventListener(type, handler) { listeners[type] = handler },
    removeEventListener(type) { delete listeners[type] },
    querySelectorAll() { return fields },
    querySelector(selector) {
      if (selector.includes("search-input-target")) return input
      if (selector.includes("search-target='dropdown'")) return dropdown
      if (selector.includes("search-target='input'")) return liveInput
      return null
    }
  }

  const context = {
    module: {exports: {}},
    document: {
      getElementById(id) { return id === "phone-search-dialog" ? modal : null }
    }
  }
  context.globalThis = context

  const ControllerClass = loadController(context)
  const controller = new ControllerClass()
  controller.modalIdValue = "phone-search-dialog"
  controller.element = {closest() { return form }}
  controller.hasTriggerTarget = true
  controller.triggerTarget = trigger
  controller.connect()

  return {controller, form, fields, input, dropdown, liveInput, trigger, listeners, modal}
}

test("opening binds dialog fields to the host form and focuses the input", () => {
  const {form, fields, input, trigger, listeners} = buildController()

  listeners["flat-pack:modal-opened"]()

  assert.equal(form.id, "fp-search-form-phone-search-dialog")
  assert.equal(fields[0].attrs.form, form.id)
  assert.equal(input.focused, true)
  assert.equal(trigger.attrs["aria-expanded"], "true")
})

test("opening keeps an existing host form id", () => {
  const {form, fields, listeners} = buildController({formId: "catalog-search"})

  listeners["flat-pack:modal-opened"]()

  assert.equal(form.id, "catalog-search")
  assert.equal(fields[0].attrs.form, "catalog-search")
})

test("closing hides the result list and returns the trigger state", () => {
  const {dropdown, liveInput, trigger, listeners} = buildController()

  listeners["flat-pack:modal-opened"]()
  listeners["flat-pack:modal-closed"]()

  assert.equal(dropdown.classList.hidden, true)
  assert.equal(liveInput.attrs["aria-expanded"], "false")
  assert.equal(trigger.attrs["aria-expanded"], "false")
})
