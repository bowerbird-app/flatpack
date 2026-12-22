const test = require('node:test')
const assert = require('node:assert/strict')
const fs = require('node:fs')
const path = require('node:path')
const vm = require('node:vm')

function loadController() {
  const filePath = path.join(__dirname, '..', '..', 'app', 'javascript', 'flat_pack', 'controllers', 'search_input_controller.js')
  const source = fs.readFileSync(filePath, 'utf8')
  const transformedSource = source
    .replace('import { Controller } from "@hotwired/stimulus"', 'class Controller {}')
    .replace('export default class extends Controller', 'class SearchInputController extends Controller') + '\nmodule.exports = SearchInputController\n'

  const context = {
    module: { exports: {} },
    exports: {},
    Event
  }
  context.globalThis = context

  vm.runInNewContext(transformedSource, context, { filename: filePath })

  return context.module.exports
}

function fakeClassList() {
  const classes = new Set()
  return {
    classes,
    add(name) { classes.add(name) },
    remove(name) { classes.delete(name) },
    contains(name) { return classes.has(name) }
  }
}

function buildController({
  value = 'lamps',
  submitOnClear = false,
  form = null,
  collapsible = false
} = {}) {
  const ControllerClass = loadController()
  const controller = new ControllerClass()
  const events = []
  const dispatched = []
  const attributes = { 'aria-label': collapsible && value.trim() === '' ? 'Close search' : 'Clear search' }
  const input = {
    value,
    focused: false,
    form,
    focus() { this.focused = true },
    dispatchEvent(event) {
      events.push(event)
      return true
    }
  }
  const clearButton = {
    classList: fakeClassList(),
    setAttribute(name, next) { attributes[name] = String(next) },
    getAttribute(name) { return attributes[name] ?? null }
  }

  controller.inputTarget = input
  controller.clearButtonTarget = clearButton
  controller.hasClearButtonTarget = true
  controller.submitOnClearValue = submitOnClear
  controller.collapsibleValue = collapsible
  controller.clearLabelValue = 'Clear search'
  controller.closeLabelValue = 'Close search'
  controller.dispatch = (name) => { dispatched.push(name) }

  return { controller, input, clearButton, events, dispatched }
}

test('clear empties the field, keeps focus, and dispatches input', () => {
  const { controller, input, clearButton, events } = buildController()

  controller.clear({ preventDefault() {} })

  assert.equal(input.value, '')
  assert.equal(input.focused, true)
  assert.equal(clearButton.classList.contains('hidden'), true)
  assert.equal(events.length, 1)
  assert.equal(events[0].type, 'input')
  assert.equal(events[0].bubbles, true)
})

test('clear does not submit when the flag is off', () => {
  let submitted = 0
  const form = { requestSubmit() { submitted += 1 } }
  const { controller } = buildController({ submitOnClear: false, form })

  controller.clear({ preventDefault() {} })

  assert.equal(submitted, 0)
})

test('clear submits the enclosing form when the flag is on', () => {
  let submitted = 0
  const form = { requestSubmit() { submitted += 1 } }
  const { controller, input } = buildController({ submitOnClear: true, form })

  controller.clear({ preventDefault() {} })

  assert.equal(input.value, '')
  assert.equal(submitted, 1)
})

test('clear skips submit when the input has no form', () => {
  const { controller } = buildController({ submitOnClear: true, form: null })

  assert.doesNotThrow(() => controller.clear({ preventDefault() {} }))
})

test('emptying the field by hand does not submit', () => {
  let submitted = 0
  const form = { requestSubmit() { submitted += 1 } }
  const { controller, input } = buildController({ submitOnClear: true, form, value: 'lamps' })

  input.value = ''
  controller.toggleClearButton()

  assert.equal(submitted, 0)
})

test('plain search still hides the clear button when the field is empty', () => {
  const { controller, clearButton } = buildController({ value: '' })

  controller.toggleClearButton()

  assert.equal(clearButton.classList.contains('hidden'), true)
})

test('collapsible empty field keeps the close button visible', () => {
  const { controller, clearButton } = buildController({ value: '', collapsible: true })

  controller.toggleClearButton()

  assert.equal(clearButton.classList.contains('hidden'), false)
  assert.equal(clearButton.getAttribute('aria-label'), 'Close search')
})

test('collapsible close click asks the collapse controller to close', () => {
  const { controller, input, events, dispatched } = buildController({ value: '', collapsible: true })

  controller.clear({ preventDefault() {} })

  assert.deepEqual(dispatched, ['close'])
  assert.equal(input.value, '')
  assert.equal(input.focused, false)
  assert.equal(events.length, 0)
})

test('collapsible clear empties text, keeps the button, and switches the label', () => {
  const { controller, input, clearButton, events, dispatched } = buildController({
    value: 'lamps',
    collapsible: true
  })

  controller.clear({ preventDefault() {} })

  assert.deepEqual(dispatched, [])
  assert.equal(input.value, '')
  assert.equal(input.focused, true)
  assert.equal(clearButton.classList.contains('hidden'), false)
  assert.equal(clearButton.getAttribute('aria-label'), 'Close search')
  assert.equal(events.length, 1)
})

test('collapsible whitespace counts as empty for close', () => {
  const { controller, clearButton, dispatched } = buildController({
    value: '   ',
    collapsible: true
  })

  controller.toggleClearButton()
  assert.equal(clearButton.classList.contains('hidden'), false)
  assert.equal(clearButton.getAttribute('aria-label'), 'Close search')

  controller.clear({ preventDefault() {} })
  assert.deepEqual(dispatched, ['close'])
})

test('typing on a collapsible field switches the label to clear', () => {
  const { controller, input, clearButton } = buildController({ value: '', collapsible: true })

  input.value = 'lamps'
  controller.toggleClearButton()

  assert.equal(clearButton.getAttribute('aria-label'), 'Clear search')
})
