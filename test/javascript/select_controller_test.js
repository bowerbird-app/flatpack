let activeDocument
let activeWindow

const test = require('node:test')
const assert = require('node:assert/strict')
const fs = require('node:fs')
const path = require('node:path')
const vm = require('node:vm')

class FakeClassList {
  constructor(classes = []) {
    this.classes = new Set(classes)
  }

  add(...classes) {
    classes.forEach((klass) => this.classes.add(klass))
  }

  remove(...classes) {
    classes.forEach((klass) => this.classes.delete(klass))
  }

  toggle(klass, force) {
    if (force === true) {
      this.classes.add(klass)
      return true
    }

    if (force === false) {
      this.classes.delete(klass)
      return false
    }

    if (this.classes.has(klass)) {
      this.classes.delete(klass)
      return false
    }

    this.classes.add(klass)
    return true
  }

  contains(klass) {
    return this.classes.has(klass)
  }
}

class FakeElement {
  constructor(tagName) {
    this.tagName = tagName
    this.children = []
    this.dataset = {}
    this.attributes = {}
    this.style = {}
    this.classList = new FakeClassList()
    this.listeners = {}
    this.checked = false
    this.indeterminate = false
    this.value = ''
    this.textContent = ''
  }

  set innerHTML(_value) {
    this.children = []
  }

  replaceChildren(...nodes) {
    this.children = []
    nodes.forEach((node) => this.appendChild(node))
  }

  cloneNode() {
    const copy = new FakeElement(this.tagName)
    copy.attributes = { ...this.attributes }
    copy.dataset = { ...this.dataset }
    copy.innerMarkup = this.innerMarkup
    copy.classList = new FakeClassList([...this.classList.classes])
    this.children.forEach((child) => copy.appendChild(child.cloneNode()))
    return copy
  }

  get firstChild() {
    return this.children[0] || null
  }

  insertBefore(node, reference) {
    const index = this.children.indexOf(reference)
    if (index === -1) this.children.push(node)
    else this.children.splice(index, 0, node)
    node.parentNode = this
    return node
  }

  remove() {
    if (!this.parentNode) return
    this.parentNode.children = this.parentNode.children.filter((child) => child !== this)
  }

  appendChild(child) {
    this.children.push(child)
    child.parentNode = this
    return child
  }

  setAttribute(name, value) {
    this.attributes[name] = String(value)
  }

  addEventListener(type, listener) {
    this.listeners[type] = listener
  }

  dispatchEvent(event) {
    if (this.listeners[event.type]) {
      this.listeners[event.type]({
        ...event,
        currentTarget: this,
        target: this
      })
    }
  }

  querySelector(selector) {
    return this.querySelectorAll(selector)[0] || null
  }

  querySelectorAll(selector) {
    return flatten(this).filter((element) => matchesSelector(element, selector))
  }

  contains(node) {
    if (node === this) return true
    return this.children.some((child) => child === node || child.contains?.(node))
  }

  getBoundingClientRect() {
    return this.box || { top: 0, left: 0, right: 0, bottom: 0, width: 0, height: 0 }
  }

  showPopover() {
    this.popoverOpen = true
  }

  hidePopover() {
    this.popoverOpen = false
  }

  matches(selector) {
    return selector === ':popover-open' && this.popoverOpen === true
  }
}

function flatten(element) {
  return [element, ...element.children.flatMap((child) => flatten(child))]
}

function matchesSelector(element, selector) {
  if (selector === 'span') {
    return element.tagName === 'span'
  }

  if (selector === 'svg') {
    return element.tagName === 'svg'
  }

  if (selector === "[role='option']") {
    return element.attributes.role === 'option'
  }

  if (selector === "input[type='hidden']") {
    return element.tagName === 'input' && element.type === 'hidden'
  }

  if (selector === "input[type='checkbox']") {
    return element.tagName === 'input' && element.type === 'checkbox'
  }

  const valueMatch = selector.match(/\[data-value='([^']*)'\]/)
  if (valueMatch) {
    return element.dataset.value === valueMatch[1]
  }

  const targetMatch = selector.match(/\[data-flat-pack--select-target='([^']+)'\]/)
  if (targetMatch) {
    return element.dataset.flatPackSelectTarget === targetMatch[1]
  }

  return false
}

function parseMarkup(markup) {
  const root = { tagName: 'root', children: [], attributes: [], parentNode: null }
  const pattern = /<\/?([a-zA-Z0-9:-]+)([^>]*)\/?>/g
  const stack = [root]
  let match
  while ((match = pattern.exec(markup))) {
    const token = match[0]
    if (token.startsWith('</')) {
      stack.pop()
      continue
    }
    const attrs = []
    const attrPattern = /([:@a-zA-Z0-9-]+)="([^"]*)"/g
    let attr
    while ((attr = attrPattern.exec(match[2] || ''))) attrs.push({ name: attr[1], value: attr[2] })
    const node = {
      tagName: match[1],
      attributes: attrs,
      children: [],
      parentNode: stack[stack.length - 1],
      remove() {
        this.parentNode.children = this.parentNode.children.filter((child) => child !== this)
      },
      removeAttribute(name) {
        this.attributes = this.attributes.filter((item) => item.name !== name)
      },
      querySelector(selector) {
        if (selector === 'parsererror') return null
        if (String(this.tagName).toLowerCase() === selector) return this
        for (const child of this.children) {
          const found = child.querySelector(selector)
          if (found) return found
        }
        return null
      },
      get outerHTML() {
        const rendered = this.attributes.map((item) => ` ${item.name}="${item.value}"`).join('')
        const inner = this.children.map((child) => child.outerHTML).join('')
        return `<${this.tagName}${rendered}>${inner}</${this.tagName}>`
      }
    }
    stack[stack.length - 1].children.push(node)
    if (!token.endsWith('/>')) stack.push(node)
  }
  root.querySelector = (selector) => {
    for (const child of root.children) {
      const found = child.querySelector(selector)
      if (found) return found
    }
    return null
  }
  return root
}

function loadController() {
  const filePath = path.join(__dirname, '..', '..', 'app', 'javascript', 'flat_pack', 'controllers', 'select_controller.js')
  const source = fs.readFileSync(filePath, 'utf8')
  const svgMarkupPath = path.join(__dirname, '..', '..', 'app', 'javascript', 'flat_pack', 'svg_markup.js')
  const svgMarkupSource = fs.readFileSync(svgMarkupPath, 'utf8').replace('export function ', 'function ')
  const transformedSource = source
    .replace('import { allowlistedIconSvg } from "flat_pack/svg_markup"\n', '')
    .replace('import { Controller } from "@hotwired/stimulus"', 'class Controller {}')
    .replace('import { flatPackCopy } from "flat_pack/copy"', 'function flatPackCopy(key, vars = {}) { const t = ({ "select.remove": "Remove %{label}" })[key] || key; return String(t).replace(/%\\{(\\w+)\\}/g, (_, n) => vars[n] == null ? "" : String(vars[n])) }')
    .replace(
      'import { playOverlayEnter, playOverlayExit, cancelOverlayHide } from "controllers/flat_pack/reduced_motion"',
      `function playOverlayEnter(element, options = {}) { element.classList.remove("hidden"); options.beforeAnimate?.() }
function playOverlayExit(element, options = {}) { element.classList.add("hidden"); options.onHidden?.(); return 0 }
function cancelOverlayHide() {}`
    )
    .replace(/import \{[^}]+\} from "flat_pack\/click_outside"\n/, "")
    .replace(/import \{[^}]+\} from "flat_pack\/remote_query"\n/, "")
    .replace(/import \{[^}]+\} from "flat_pack\/positioning"\n/, "")
    .replace('export default class extends Controller', 'class SelectController extends Controller') + '\nmodule.exports = SelectController\n'
  const clickOutsidePath = path.join(__dirname, '..', '..', 'app', 'javascript', 'flat_pack', 'click_outside.js')
  const clickOutsideSource = fs.readFileSync(clickOutsidePath, 'utf8').replaceAll('export function ', 'function ')
  const remoteQueryPath = path.join(__dirname, '..', '..', 'app', 'javascript', 'flat_pack', 'remote_query.js')
  const remoteQuerySource = fs.readFileSync(remoteQueryPath, 'utf8').replaceAll('export function ', 'function ')
  const positioningPath = path.join(__dirname, '..', '..', 'app', 'javascript', 'flat_pack', 'positioning.js')
  const positioningSource = fs.readFileSync(positioningPath, 'utf8').replaceAll('export function ', 'function ')

  activeDocument = {
    listeners: [],
    addEventListener(type, listener, capture) {
      this.listeners.push({ type, listener, capture })
    },
    removeEventListener(type, listener, capture) {
      this.listeners = this.listeners.filter((entry) => {
        return entry.type !== type || entry.listener !== listener || entry.capture !== capture
      })
    },
    createElement(tagName) {
      return new FakeElement(tagName)
    }
  }

  const context = {
    module: { exports: {} },
    exports: {},
    document: activeDocument,
    CSS: {
      escape(value) {
        return String(value)
      }
    },
    clearTimeout() {},
    Event: class {
      constructor(type, options = {}) {
        this.type = type
        this.bubbles = options.bubbles
      }
    }
  }

  context.DOMParser = class DOMParser {
    parseFromString(markup) {
      return { querySelector: (selector) => parseMarkup(markup).querySelector(selector) }
    }
  }
  activeWindow = {
    innerWidth: 800,
    innerHeight: 600,
    addEventListener() {},
    removeEventListener() {}
  }
  context.window = activeWindow

  vm.runInNewContext(clickOutsideSource + '\n' + remoteQuerySource + '\n' + positioningSource + '\n' + svgMarkupSource + '\n' + transformedSource, context, { filename: filePath })

  return context.module.exports
}

function buildOption({ value, label, parentValue = value, optionType = 'parent', disabled = false }) {
  const option = new FakeElement('div')
  option.dataset.value = value
  option.dataset.label = label
  option.dataset.parentValue = parentValue
  option.dataset.optionType = optionType
  option.dataset.disabled = String(disabled)
  option.attributes.role = 'option'

  const checkbox = new FakeElement('input')
  checkbox.type = 'checkbox'
  option.appendChild(checkbox)

  return option
}

function buildController({ selected = [], nested = true } = {}) {
  const ControllerClass = loadController()
  const controller = new ControllerClass()
  const trigger = new FakeElement('button')
  const triggerLabel = new FakeElement('span')
  const dropdown = new FakeElement('div')
  const chevron = new FakeElement('span')
  const hiddenInputs = new FakeElement('div')
  const optionsList = new FakeElement('div')
  const element = new FakeElement('div')

  triggerLabel.textContent = 'Select locations...'
  trigger.appendChild(triggerLabel)

  const options = [
    {
      value: 'australia',
      label: 'Australia',
      children: [
        { value: 'vic', label: 'VIC' },
        { value: 'nsw', label: 'NSW' }
      ]
    },
    {
      value: 'malaysia',
      label: 'Malaysia',
      children: [
        { value: 'penang', label: 'Penang' },
        { value: 'selangor', label: 'Selangor' }
      ]
    }
  ]

  if (nested) {
    options.forEach((parent) => {
      optionsList.appendChild(buildOption({ value: parent.value, label: parent.label }))
      parent.children.forEach((child) => {
        optionsList.appendChild(buildOption({ value: child.value, label: child.label, parentValue: parent.value, optionType: 'child' }))
      })
    })
  } else {
    optionsList.appendChild(buildOption({ value: 'rails', label: 'Rails' }))
    optionsList.appendChild(buildOption({ value: 'hotwire', label: 'Hotwire' }))
  }

  selected.forEach((value) => {
    const input = new FakeElement('input')
    input.type = 'hidden'
    input.value = value
    hiddenInputs.appendChild(input)
  })

  element.appendChild(trigger)
  element.appendChild(dropdown)
  element.appendChild(hiddenInputs)
  element.appendChild(optionsList)

  controller.element = element
  controller.triggerTarget = trigger
  controller.dropdownTarget = dropdown
  controller.chevronTarget = chevron
  controller.hiddenInputsTarget = hiddenInputs
  controller.optionsListTarget = optionsList
  controller.hasHiddenInputsTarget = true
  controller.hasOptionsListTarget = true
  controller.hasHiddenInputTarget = false
  controller.hasSearchInputTarget = false
  controller.hasSearchStatusTarget = false
  controller.hasSearchHintTarget = false
  controller.hasLoadingStateTarget = false
  controller.hasEmptyStateTarget = false
  controller.hasPlaceholderTarget = false
  controller.hasChipsContainerTarget = false
  controller.multipleValue = true
  controller.nestedValue = nested
  controller.optionsValue = options
  controller.hasOptionsValue = nested
  controller.searchModeValue = 'local'
  controller.inputNameValue = 'locations[]'
  controller.connect()

  return controller
}

function option(controller, value) {
  return controller.optionsListTarget.querySelector(`[data-value='${value}']`)
}

function hiddenValues(controller) {
  return controller.hiddenInputsTarget.children.map((input) => input.value)
}

test('nested select parent selection selects parent and children', () => {
  const controller = buildController()

  controller.selectNestedOption({ currentTarget: option(controller, 'australia') })

  assert.deepEqual(hiddenValues(controller), ['australia', 'vic', 'nsw'])
  assert.equal(option(controller, 'australia').querySelector("input[type='checkbox']").checked, true)
  assert.equal(option(controller, 'vic').querySelector("input[type='checkbox']").checked, true)
})

test('nested select parent deselection clears children', () => {
  const controller = buildController({ selected: ['australia'] })

  controller.selectNestedOption({ currentTarget: option(controller, 'australia') })

  assert.deepEqual(hiddenValues(controller), [''])
})

test('nested select marks parent indeterminate when one child is selected', () => {
  const controller = buildController()

  controller.selectNestedOption({ currentTarget: option(controller, 'vic') })

  const checkbox = option(controller, 'australia').querySelector("input[type='checkbox']")
  assert.equal(checkbox.checked, false)
  assert.equal(checkbox.indeterminate, true)
  assert.deepEqual(hiddenValues(controller), ['vic'])
})

test('nested multiselect selected rows do not use highlighted selected classes', () => {
  const controller = buildController()

  controller.selectNestedOption({ currentTarget: option(controller, 'australia') })

  const parentOption = option(controller, 'australia')
  assert.equal(parentOption.classList.contains('bg-[var(--color-primary)]'), false)
  assert.equal(parentOption.classList.contains('text-white'), false)
  assert.equal(parentOption.classList.contains('text-[var(--surface-content-color)]'), true)
})

test('nested select selects parent when all children are selected', () => {
  const controller = buildController()

  controller.selectNestedOption({ currentTarget: option(controller, 'vic') })
  controller.selectNestedOption({ currentTarget: option(controller, 'nsw') })

  assert.deepEqual(hiddenValues(controller), ['australia', 'vic', 'nsw'])
  assert.equal(option(controller, 'australia').querySelector("input[type='checkbox']").checked, true)
})

test('nested select expands initial parent selection and orders hidden inputs', () => {
  const controller = buildController({ selected: ['malaysia', 'vic'] })

  assert.deepEqual(hiddenValues(controller), ['vic', 'malaysia', 'penang', 'selangor'])
})

test('nested select search keeps parent visible when child matches', () => {
  const controller = buildController()

  controller.search({ target: { value: 'penang' } })

  assert.equal(option(controller, 'malaysia').style.display, 'flex')
  assert.equal(option(controller, 'penang').style.display, 'flex')
  assert.equal(option(controller, 'selangor').style.display, 'none')
  assert.equal(option(controller, 'australia').style.display, 'none')
})

test('flat multiselect toggles one selected value unchanged', () => {
  const controller = buildController({ nested: false })

  controller.selectOption({ currentTarget: option(controller, 'rails') })
  controller.selectOption({ currentTarget: option(controller, 'hotwire') })
  controller.selectOption({ currentTarget: option(controller, 'rails') })

  assert.deepEqual(hiddenValues(controller), ['hotwire'])
}
)

test('flat multiselect selected rows do not use highlighted selected classes', () => {
  const controller = buildController({ nested: false })

  controller.selectOption({ currentTarget: option(controller, 'rails') })

  const selectedOption = option(controller, 'rails')
  assert.equal(selectedOption.classList.contains('bg-[var(--color-primary)]'), false)
  assert.equal(selectedOption.classList.contains('text-white'), false)
  assert.equal(selectedOption.classList.contains('text-[var(--surface-content-color)]'), true)
})

test('open unhides the dropdown and close hides it after overlay exit', () => {
  const controller = buildController()
  controller.dropdownTarget.classList.add('hidden')

  controller.open()

  assert.equal(controller.dropdownTarget.classList.contains('hidden'), false)
  assert.equal(controller.triggerTarget.attributes['aria-expanded'], 'true')
  assert.equal(controller.isOpen, true)

  controller.close()

  assert.equal(controller.dropdownTarget.classList.contains('hidden'), true)
  assert.equal(controller.triggerTarget.attributes['aria-expanded'], 'false')
  assert.equal(controller.isOpen, false)
})

test('remote results keep an optional icon and the menu markup', () => {
  const controller = buildController({ nested: false })
  const items = controller.normalizeRemoteItems({
    items: [
      { label: 'Alice Johnson', value: 'alice-johnson', icon: 'user' },
      { label: 'Broken', value: 'broken', icon: '<script>' }
    ]
  })

  assert.equal(items[0].icon, 'user')
  assert.equal(items[1].icon, '')

  items[0].icon_svg = '<svg xmlns="http://www.w3.org/2000/svg" aria-hidden="true"><path d="M1 1"/><script>alert(1)</script></svg>'
  const markup = controller.optionMarkup(items[0])
  assert.match(markup, /data-icon="user"/)
  assert.match(markup, /<path/)
  assert.match(markup, /aria-hidden="true"/)
  assert.doesNotMatch(markup, /script/)
  assert.match(markup, />Alice Johnson</)
  assert.match(markup, /class="[^"]*flex items-center gap-\[var\(--dropdown-item-gap\)\]/)
})

test('a selected value icon renders in the closed control', () => {
  const controller = buildController({ nested: false })
  const label = new FakeElement('span')
  label.textContent = 'Choose'
  const iconSlot = new FakeElement('span')
  iconSlot.classList.add('hidden')
  let markup = ''
  Object.defineProperty(iconSlot, 'innerHTML', {
    configurable: true,
    get() {
      return markup
    },
    set(value) {
      markup = String(value)
      this.children = []
    }
  })
  controller.multipleValue = false
  controller.valueLabelTarget = label
  controller.valueIconTarget = iconSlot
  controller.hasValueLabelTarget = true
  controller.hasValueIconTarget = true
  controller.defaultTriggerText = 'Choose'

  const rails = option(controller, 'rails')
  const glyph = new FakeElement('svg')
  glyph.innerMarkup = '<path d="M4 4"/>'
  glyph.setAttribute('aria-hidden', 'true')
  rails.appendChild(glyph)
  controller.selectOption({ currentTarget: rails })

  assert.equal(label.textContent, 'Rails')
  assert.equal(iconSlot.classList.contains('hidden'), false)
  assert.equal(iconSlot.classList.contains('inline-flex'), true)
  assert.equal(iconSlot.children.length, 1)
  assert.notEqual(iconSlot.children[0], glyph)
  assert.equal(iconSlot.children[0].innerMarkup, '<path d="M4 4"/>')
  assert.equal(iconSlot.children[0].attributes['aria-hidden'], 'true')
})

test('close is a no-op when the dropdown is already closed', () => {
  const controller = buildController()
  controller.dropdownTarget.classList.add('hidden')

  controller.close()

  assert.equal(controller.dropdownTarget.classList.contains('hidden'), true)
  assert.equal(controller.isOpen, false)
})

test('outside click closes, a click inside the trigger does not, and disconnect removes the listener', () => {
  const controller = buildController({ nested: false })
  controller.open()
  const click = (target) => {
    activeDocument.listeners
      .filter((entry) => entry.type === 'click')
      .forEach((entry) => entry.listener({ target }))
  }

  assert.equal(activeDocument.listeners.some((entry) => entry.type === 'click' && entry.capture === false), true)

  click(controller.triggerTarget)
  assert.equal(controller.isOpen, true)

  click(controller.dropdownTarget)
  assert.equal(controller.isOpen, true)

  click(new FakeElement('div'))
  assert.equal(controller.isOpen, false)

  controller.open()
  controller.disconnect()
  click(new FakeElement('div'))
  assert.equal(controller.isOpen, true)
  assert.equal(activeDocument.listeners.some((entry) => entry.type === 'click'), false)
})

test('the menu opens in the top layer, matches the field width, and flips above a low field', () => {
  const controller = buildController({ nested: false })
  controller.triggerTarget.box = { top: 100, left: 16, right: 216, bottom: 140, width: 200, height: 40 }
  controller.dropdownTarget.box = { top: 0, left: 0, right: 200, bottom: 180, width: 200, height: 180 }

  controller.open()

  assert.equal(controller.dropdownTarget.popoverOpen, true)
  assert.equal(controller.dropdownTarget.style.position, 'fixed')
  assert.equal(controller.dropdownTarget.style.width, '200px')
  assert.equal(controller.dropdownTarget.style.top, '144px')
  assert.equal(controller.dropdownTarget.style.left, '16px')
  assert.equal(controller.menuPlacement, 'bottom')

  controller.close()
  assert.equal(controller.dropdownTarget.popoverOpen, false)

  controller.triggerTarget.box = { top: 520, left: 16, right: 216, bottom: 560, width: 200, height: 40 }
  activeWindow.innerHeight = 600
  controller.open()

  assert.equal(controller.menuPlacement, 'top')
  assert.equal(controller.dropdownTarget.style.top, '336px')
})
