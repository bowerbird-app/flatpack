const test = require('node:test')
const assert = require('node:assert/strict')
const fs = require('node:fs')
const path = require('node:path')
const vm = require('node:vm')

function loadModalController(documentStub, { reduceMotion = false } = {}) {
  const filePath = path.join(__dirname, '..', '..', 'app', 'javascript', 'flat_pack', 'controllers', 'modal_controller.js')
  const source = fs.readFileSync(filePath, 'utf8')
  const focusTrapPath = path.join(__dirname, "..", "..", "app", "javascript", "flat_pack", "focus_trap.js")
  const focusTrapSource = fs.readFileSync(focusTrapPath, "utf8")
    .replaceAll("export function ", "function ")
    .replaceAll("export const ", "const ")
  const clickOutsidePath = path.join(__dirname, "..", "..", "app", "javascript", "flat_pack", "click_outside.js")
  const clickOutsideSource = fs.readFileSync(clickOutsidePath, "utf8")
    .replaceAll("export function ", "function ")
  const transformedSource = clickOutsideSource + "\n" + focusTrapSource + "\n" + source
    .replace('import { Controller } from "@hotwired/stimulus"', 'class Controller {}')
    .replace(
      'import { registerFlatPackModalClose } from "controllers/flat_pack/modal_stream"',
      'function registerFlatPackModalClose() {}'
    )
    .replace(
      'import { prefersReducedMotion, motionDuration, motionTransition } from "controllers/flat_pack/reduced_motion"',
      'function prefersReducedMotion() { return Boolean(globalThis.flatPackReduceMotion) }\nfunction motionDuration() { return globalThis.flatPackReduceMotion ? 0 : 300 }\nfunction motionTransition() { return "" }'
    )
    .replace(
      'import { focusableElements as sharedFocusableElements, trapTab as trapTabWithin } from "flat_pack/focus_trap"',
      "const sharedFocusableElements = focusableElements\nconst trapTabWithin = trapTab"
    )
    .replace(/import \{[^}]+\} from "flat_pack\/click_outside"\n/, "")
    .replace(
      /import \{\n  applyTriggerOriginStart,\n  canUseTriggerOrigin,\n  clearTriggerOriginStyles,\n  isTriggerOrigin,\n  playTriggerOriginEnter,\n  playTriggerOriginExit,\n  resolveTrigger\n\} from "controllers\/flat_pack\/trigger_origin"/,
      `
        function isTriggerOrigin(origin) { return origin === "trigger" }
        function resolveTrigger(stored, active) { return stored || active || null }
        function canUseTriggerOrigin(trigger) { return Boolean(trigger && trigger.useTriggerOrigin) }
        function applyTriggerOriginStart(panel) {
          panel.style.scale = "none"
          panel.style.opacity = "0"
          panel.style.transform = "translate(12px, 24px) scale(0.2)"
        }
        function playTriggerOriginEnter(panel) {
          panel.style.opacity = "1"
          panel.style.transform = "none"
        }
        function playTriggerOriginExit(panel, trigger) {
          if (!trigger || !trigger.useTriggerOrigin) return false
          panel.style.opacity = "0"
          panel.style.transform = "translate(12px, 24px) scale(0.2)"
          return true
        }
        function clearTriggerOriginStyles(panel) {
          delete panel.style.transform
          delete panel.style.transformOrigin
          delete panel.style.scale
        }
      `
    )
    .replace('export default class extends Controller', 'class ModalController extends Controller') + '\nmodule.exports = ModalController\n'

  documentStub.scheduled = []
  const context = {
    module: { exports: {} },
    exports: {},
    document: documentStub,
    window: { innerWidth: 1024 },
    flatPackReduceMotion: reduceMotion,
    CustomEvent: class CustomEvent {
      constructor(type, init = {}) {
        this.type = type
        this.bubbles = Boolean(init.bubbles)
      }
    },
    requestAnimationFrame: (fn) => fn(),
    setTimeout: (fn) => {
      documentStub.scheduled.push(fn)
      return documentStub.scheduled.length
    },
    clearTimeout: (id) => {
      if (!id) return
      documentStub.scheduled[id - 1] = null
    }
  }

  vm.runInNewContext(transformedSource, context, { filename: filePath })

  return context.module.exports
}

function button(id) {
  return {
    id,
    disabled: false,
    tabIndex: 0,
    getAttribute(name) { return name === "aria-hidden" ? null : null },
    matches(selector) {
      return String(selector).split(",").some((part) => part.trim().startsWith("button"))
    },
    focus() { this.focused = true }
  }
}

function classListStub(initial = []) {
  const names = new Set(initial)
  return {
    names,
    contains(name) { return names.has(name) },
    add(...added) { added.forEach((name) => names.add(name)) },
    remove(...removed) { removed.forEach((name) => names.delete(name)) }
  }
}

function buildDocumentStub() {
  const listeners = {}
  return {
    activeElement: null,
    listeners,
    body: {
      style: {
        overflow: "",
        paddingRight: "",
        overscrollBehavior: "",
        removeProperty(name) { this[name.replace(/-([a-z])/g, (_, c) => c.toUpperCase())] = "" }
      },
      dataset: {},
      addEventListener() {},
      removeEventListener() {}
    },
    documentElement: { clientWidth: 1024 },
    addEventListener(name, handler) {
      listeners[name] = listeners[name] || []
      listeners[name].push(handler)
    },
    removeEventListener(name, handler) {
      listeners[name] = (listeners[name] || []).filter((item) => item !== handler)
    }
  }
}

function buildController({ buttons, hidden = false, documentStub, reduceMotion = false } = {}) {
  const doc = documentStub || buildDocumentStub()
  const ModalController = loadModalController(doc, { reduceMotion })
  const focusable = buttons || [button('first'), button('middle'), button('last')]
  const listeners = {}
  const frost = { style: {} }
  const dialog = {
    style: {
      removeProperty(name) {
        const key = name.replace(/-([a-z])/g, (_, letter) => letter.toUpperCase())
        this[key] = ""
      }
    },
    classList: classListStub(["scale-95", "motion-reduce:scale-100"]),
    listeners,
    contains(node) { return focusable.includes(node) },
    focus() { this.focused = true },
    querySelectorAll() { return focusable },
    querySelector(selector) {
      if (selector === "[data-fp-modal-initial-focus]") return this.initialFocus || null
      return null
    },
    addEventListener(type, handler) {
      listeners[type] = listeners[type] || []
      listeners[type].push(handler)
    },
    removeEventListener(type, handler) {
      listeners[type] = (listeners[type] || []).filter((item) => item !== handler)
    },
    dispatch(type, event) {
      ;(listeners[type] || []).slice().forEach((handler) => handler(event))
    },
    dispatchEvent(event) { this.dispatched = event }
  }
  const classList = classListStub(hidden ? ['hidden'] : [])

  const controller = Object.assign(new ModalController(), {
    hasDialogTarget: true,
    dialogTarget: dialog,
    hasFrostTarget: true,
    frostTarget: frost,
    originValue: 'center',
    element: {
      classList,
      style: {},
      scrollTop: 40,
      listeners: {},
      attributes: { 'aria-hidden': hidden ? 'true' : 'false' },
      setAttribute(name, value) { this.attributes[name] = value },
      offsetHeight: 1,
      addEventListener(type, handler) {
        this.listeners[type] = this.listeners[type] || []
        this.listeners[type].push(handler)
      },
      removeEventListener(type, handler) {
        this.listeners[type] = (this.listeners[type] || []).filter((item) => item !== handler)
      },
      dispatchEvent(event) {
        ;(this.listeners[event.type] || []).slice().forEach((handler) => handler(event))
      }
    }
  })

  return { controller, focusable, dialog, frost, documentStub: doc }
}

function tabEvent({ shiftKey = false } = {}) {
  return {
    key: 'Tab',
    shiftKey,
    prevented: false,
    preventDefault() { this.prevented = true }
  }
}

test('tab on the last focusable wraps to the first', () => {
  const { controller, focusable, documentStub } = buildController()
  documentStub.activeElement = focusable[2]
  const event = tabEvent()

  controller.handleKeydown(event)

  assert.equal(event.prevented, true)
  assert.equal(focusable[0].focused, true)
})

test('shift-tab on the first focusable wraps to the last', () => {
  const { controller, focusable, documentStub } = buildController()
  documentStub.activeElement = focusable[0]
  const event = tabEvent({ shiftKey: true })

  controller.handleKeydown(event)

  assert.equal(event.prevented, true)
  assert.equal(focusable[2].focused, true)
})

test('tab between first and last does not wrap', () => {
  const { controller, focusable, documentStub } = buildController()
  documentStub.activeElement = focusable[1]
  const event = tabEvent()

  controller.handleKeydown(event)

  assert.equal(event.prevented, false)
  assert.equal(focusable[0].focused, undefined)
  assert.equal(focusable[2].focused, undefined)
})

test('open writes the Tailwind v4 scale property and resets overlay scroll', () => {
  const { controller, dialog, frost } = buildController({ hidden: true })

  controller.open()

  assert.equal(controller.element.scrollTop, 0)
  assert.equal(controller.element.style.opacity, '1')
  assert.equal(frost.style.opacity, '1')
  assert.equal(dialog.style.opacity, '1')
  assert.equal(dialog.style.scale, '1')
  assert.equal(dialog.style.transform, undefined)
})

test('close writes the Tailwind v4 scale property', () => {
  const { controller, dialog, frost } = buildController({ hidden: false })

  controller.close()

  assert.equal(controller.element.style.opacity, '1')
  assert.equal(frost.style.opacity, '0')
  assert.equal(dialog.style.opacity, '0')
  assert.equal(dialog.style.scale, '0.95')
  assert.equal(dialog.style.transform, undefined)
})

test('close does not fade the overlay wrapper', () => {
  const { controller, frost } = buildController({ hidden: false })
  controller.element.style.opacity = '1'
  frost.style.opacity = '1'

  controller.close()

  assert.equal(controller.element.style.opacity, '1')
  assert.equal(frost.style.opacity, '0')
})

test('reopening during close keeps the wrapper opaque and fades frost back in', () => {
  const { controller, frost, dialog } = buildController({ hidden: false })
  frost.style.opacity = '1'
  controller.element.style.opacity = '1'

  controller.close()
  assert.equal(controller.closing, true)
  assert.equal(controller.element.style.opacity, '1')
  assert.equal(frost.style.opacity, '0')
  assert.equal(dialog.style.opacity, '0')

  controller.open()

  assert.equal(controller.closing, false)
  assert.equal(controller.element.style.opacity, '1')
  assert.equal(frost.style.opacity, '1')
  assert.equal(dialog.style.opacity, '1')
})

test('trigger origin open writes transform instead of scale', () => {
  const { controller, dialog } = buildController({ hidden: true })
  controller.originValue = 'trigger'
  controller.triggerElement = { useTriggerOrigin: true, nodeType: 1 }

  controller.open()

  assert.equal(dialog.style.opacity, '1')
  assert.equal(dialog.style.transform, 'none')
  assert.equal(dialog.style.scale, 'none')
})

test('trigger origin close reverses into the trigger', () => {
  const { controller, dialog } = buildController({ hidden: false })
  controller.originValue = 'trigger'
  controller.usedTriggerOrigin = true
  controller.triggerElement = { useTriggerOrigin: true, nodeType: 1 }

  controller.close()

  assert.equal(dialog.style.opacity, '0')
  assert.equal(dialog.style.transform, 'translate(12px, 24px) scale(0.2)')
  assert.equal(dialog.style.scale, undefined)
})

test('tab with no focusable controls focuses the dialog', () => {
  const { controller, dialog, documentStub } = buildController({ buttons: [] })
  documentStub.activeElement = null
  const event = tabEvent()

  controller.handleKeydown(event)

  assert.equal(event.prevented, true)
  assert.equal(dialog.focused, true)
})

test('tab from outside the dialog wraps to the first focusable', () => {
  const { controller, focusable, documentStub } = buildController()
  const outside = button('outside')
  documentStub.activeElement = outside
  const event = tabEvent()

  controller.handleKeydown(event)

  assert.equal(event.prevented, true)
  assert.equal(focusable[0].focused, true)
})

test('trigger origin close falls back to scale when the trigger is gone', () => {
  const { controller, dialog } = buildController({ hidden: false })
  controller.originValue = 'trigger'
  controller.usedTriggerOrigin = true
  controller.triggerElement = { useTriggerOrigin: false }

  controller.close()

  assert.equal(dialog.style.opacity, '0')
  assert.equal(dialog.style.scale, '0.95')
  assert.equal(dialog.style.transform, undefined)
})

test('turbo:before-cache hides an open modal and releases its scroll lock', () => {
  const { controller, dialog, frost, documentStub } = buildController({ hidden: true })
  controller.open()
  assert.equal(documentStub.body.dataset.flatPackModalLockCount, '1')
  assert.equal(documentStub.body.style.overflow, 'hidden')
  assert.equal(controller.element.classList.contains('flex'), true)

  controller.handleTurboBeforeCache()

  assert.equal(controller.element.classList.contains('hidden'), true)
  assert.equal(controller.element.classList.contains('flex'), false)
  assert.equal(controller.element.attributes['aria-hidden'], 'true')
  assert.equal(controller.element.style.opacity, '')
  assert.equal(frost.style.opacity, '')
  assert.equal(dialog.style.opacity, '')
  assert.equal(dialog.style.scale, '')
  assert.equal(documentStub.body.dataset.flatPackModalLockCount, undefined)
  assert.equal(documentStub.body.style.overflow, '')
})

test('turbo:before-cache keeps the lock count correct across two open modals', () => {
  const documentStub = buildDocumentStub()
  const first = buildController({ hidden: true, documentStub })
  const second = buildController({ hidden: true, documentStub })

  first.controller.open()
  second.controller.open()
  assert.equal(documentStub.body.dataset.flatPackModalLockCount, '2')
  assert.equal(documentStub.body.style.overflow, 'hidden')

  first.controller.handleTurboBeforeCache()
  assert.equal(documentStub.body.dataset.flatPackModalLockCount, '1')
  assert.equal(documentStub.body.style.overflow, 'hidden')
  assert.equal(first.controller.element.classList.contains('hidden'), true)
  assert.equal(second.controller.element.classList.contains('flex'), true)

  second.controller.handleTurboBeforeCache()
  assert.equal(documentStub.body.dataset.flatPackModalLockCount, undefined)
  assert.equal(documentStub.body.style.overflow, '')
  assert.equal(second.controller.element.classList.contains('hidden'), true)
})

test('turbo:before-cache does not decrement again when close already released the lock', () => {
  const documentStub = buildDocumentStub()
  const first = buildController({ hidden: true, documentStub })
  const second = buildController({ hidden: true, documentStub })

  first.controller.open()
  second.controller.open()
  first.controller.close()
  assert.equal(documentStub.body.dataset.flatPackModalLockCount, '1')
  assert.equal(first.controller.closing, true)

  first.controller.handleTurboBeforeCache()
  assert.equal(documentStub.body.dataset.flatPackModalLockCount, '1')
  assert.equal(documentStub.body.style.overflow, 'hidden')
  assert.equal(first.controller.element.classList.contains('hidden'), true)
  assert.equal(first.controller.closing, false)
})

test('turbo:before-cache leaves a closed modal and its lock count alone', () => {
  const { controller, documentStub } = buildController({ hidden: true })
  documentStub.body.dataset.flatPackModalLockCount = '1'
  documentStub.body.style.overflow = 'hidden'

  controller.handleTurboBeforeCache()

  assert.equal(controller.element.classList.contains('hidden'), true)
  assert.equal(documentStub.body.dataset.flatPackModalLockCount, '1')
  assert.equal(documentStub.body.style.overflow, 'hidden')
})

test('connect listens for turbo:before-cache and disconnect removes it', () => {
  const { controller, documentStub } = buildController({ hidden: true })

  controller.connect()
  assert.equal((documentStub.listeners['turbo:before-cache'] || []).length, 1)

  controller.disconnect()
  assert.equal((documentStub.listeners['turbo:before-cache'] || []).length, 0)
})

test('a backdrop click closes and a click inside the dialog does not', () => {
  const { controller } = buildController()
  controller.closeOnBackdropValue = true
  let closed = 0
  controller.close = () => { closed += 1 }

  const backdrop = { id: 'backdrop' }
  controller.clickBackdrop({ target: backdrop, currentTarget: backdrop })
  assert.equal(closed, 1)

  controller.clickBackdrop({ target: { id: 'dialog' }, currentTarget: backdrop })
  assert.equal(closed, 1)

  controller.closeOnBackdropValue = false
  controller.clickBackdrop({ target: backdrop, currentTarget: backdrop })
  assert.equal(closed, 1)
})

test('enter transition clears scale so the dialog is not a fixed containing block', () => {
  const { controller, dialog } = buildController({ hidden: true })

  controller.open()

  assert.equal(dialog.style.scale, '1')
  assert.equal(dialog.classList.contains('scale-95'), true)
  assert.equal(dialog.style.opacity, '1')

  dialog.dispatch('transitionend', { target: dialog, propertyName: 'scale' })

  assert.equal(dialog.style.scale, '')
  assert.equal(dialog.style.transition, '')
  assert.equal(dialog.classList.contains('scale-95'), false)
  assert.equal(dialog.classList.contains('motion-reduce:scale-100'), false)
  assert.equal(dialog.style.opacity, '1')
  assert.equal(dialog.dispatched.type, 'flat-pack:overlay-settled')
  assert.equal(dialog.dispatched.bubbles, true)
  assert.equal(dialog.listeners.transitionend.length, 0)
})

test('a child transition does not clear the dialog scale', () => {
  const { controller, dialog } = buildController({ hidden: true })

  controller.open()
  dialog.dispatch('transitionend', { target: { id: 'menu' }, propertyName: 'opacity' })

  assert.equal(dialog.style.scale, '1')
  assert.equal(dialog.classList.contains('scale-95'), true)
})

test('settle falls back to the slow duration when transitionend never fires', () => {
  const { controller, dialog, documentStub } = buildController({ hidden: true })

  controller.open()
  assert.equal(dialog.style.scale, '1')

  documentStub.scheduled.filter(Boolean).forEach((fn) => fn())

  assert.equal(dialog.style.scale, '')
  assert.equal(dialog.classList.contains('scale-95'), false)
})

test('reduced motion clears scale immediately', () => {
  const { controller, dialog, frost } = buildController({ hidden: true, reduceMotion: true })

  controller.open()

  assert.equal(dialog.style.scale, '')
  assert.equal(dialog.style.opacity, '1')
  assert.equal(frost.style.opacity, '1')
  assert.equal(controller.element.style.opacity, '1')
  assert.equal(dialog.classList.contains('scale-95'), false)
  assert.equal(dialog.classList.contains('motion-reduce:scale-100'), false)
})

test('close cancels settle so the exit scale stays', () => {
  const { controller, dialog, documentStub } = buildController({ hidden: true })

  controller.open()
  controller.close()

  assert.equal(dialog.style.scale, '0.95')
  documentStub.scheduled.filter(Boolean).forEach((fn) => fn())

  assert.equal(dialog.classList.contains('scale-95'), true)
  assert.equal(dialog.style.opacity, '0')
})

test('trigger origin settle clears transform and keeps opacity', () => {
  const { controller, dialog } = buildController({ hidden: true })
  controller.originValue = 'trigger'
  controller.triggerElement = { useTriggerOrigin: true, nodeType: 1 }

  controller.open()
  assert.equal(dialog.style.transform, 'none')
  assert.equal(dialog.style.scale, 'none')

  dialog.dispatch('transitionend', { target: dialog, propertyName: 'transform' })

  assert.equal(dialog.style.transform, '')
  assert.equal(dialog.style.scale, '')
  assert.equal(dialog.style.opacity, '1')
  assert.equal(dialog.classList.contains('scale-95'), false)
})

test('a later open restores the scale start classes', () => {
  const { controller, dialog } = buildController({ hidden: true })

  controller.open()
  dialog.dispatch('transitionend', { target: dialog, propertyName: 'scale' })
  assert.equal(dialog.classList.contains('scale-95'), false)

  controller.element.classList.add('hidden')
  controller.element.classList.remove('flex')
  controller.open()

  assert.equal(dialog.classList.contains('scale-95'), true)
  assert.equal(dialog.classList.contains('motion-reduce:scale-100'), true)
  assert.equal(dialog.style.scale, '1')
})

function portalDocument() {
  const doc = buildDocumentStub()
  const slots = []
  doc.createElement = () => ({
    hidden: false,
    attributes: {},
    setAttribute(name, value) { this.attributes[name] = value },
    remove() {
      this.removed = true
      this.parentNode = null
    }
  })
  doc.body.appendChild = (node) => {
    node.parentNode = doc.body
    node.parentElement = doc.body
  }
  doc.querySelector = (selector) => {
    const match = String(selector).match(/data-fp-modal-slot="([^"]+)"/)
    if (!match) return null
    return slots.find((slot) => slot.attributes['data-fp-modal-slot'] === match[1] && !slot.removed) || null
  }
  doc.slots = slots
  return doc
}

function placeModal(controller, doc) {
  const home = {
    insertBefore(node) {
      node.parentNode = home
      node.parentElement = home
      if (node.setAttribute) doc.slots.push(node)
    }
  }
  const element = controller.element
  element.id = 'basic-modal'
  element.parentNode = home
  element.parentElement = home
  element.getAttribute = function (name) { return this.attributes[name] }
  element.removeAttribute = function (name) { delete this.attributes[name] }
  return home
}

test('open moves the overlay onto document.body and close puts it back', () => {
  const doc = portalDocument()
  const { controller } = buildController({ hidden: true, documentStub: doc })
  const home = placeModal(controller, doc)

  controller.open()

  assert.equal(controller.element.parentElement, doc.body)
  assert.equal(doc.slots.length, 1)
  assert.equal(doc.slots[0].attributes['data-fp-modal-slot'], 'basic-modal')
  assert.equal(controller.element.fpModalSession.originalOverflow, '')

  doc.scheduled.filter(Boolean).forEach((fn) => fn())
  controller.close()
  doc.scheduled.filter(Boolean).forEach((fn) => fn())

  assert.equal(controller.element.parentElement, home)
  assert.equal(controller.element.classList.contains('hidden'), true)
  assert.equal(doc.slots[0].removed, true)
})

test('a modal-close event closes a modal that is not navigable', () => {
  const { controller } = buildController({ hidden: false })
  controller.application = { getControllerForElementAndIdentifier() { return null } }
  let closed = 0
  controller.close = () => { closed += 1 }
  controller.connect()

  controller.element.dispatchEvent({ type: 'flat-pack:modal-close' })

  assert.equal(closed, 1)
})

test('a modal-close event leaves close to the navigable controller', () => {
  const { controller } = buildController({ hidden: false })
  controller.application = { getControllerForElementAndIdentifier() { return {} } }
  let closed = 0
  controller.close = () => { closed += 1 }
  controller.connect()

  controller.element.dispatchEvent({ type: 'flat-pack:modal-close' })

  assert.equal(closed, 0)
})

function listen(controller, type) {
  const events = []
  controller.element.addEventListener(type, (event) => events.push(event))
  return events
}

test('open dispatches flat-pack:modal-opened once', () => {
  const { controller } = buildController({ hidden: true })
  const opened = listen(controller, 'flat-pack:modal-opened')

  controller.open()

  assert.equal(opened.length, 1)
  assert.equal(opened[0].type, 'flat-pack:modal-opened')
  assert.equal(opened[0].bubbles, true)
  assert.equal(controller.element.classList.contains('hidden'), false)
  assert.equal(controller.element.attributes['aria-hidden'], 'false')

  controller.open()
  assert.equal(opened.length, 1)
})

test('open while a close is in flight dispatches flat-pack:modal-opened again', () => {
  const { controller } = buildController({ hidden: true })
  const opened = listen(controller, 'flat-pack:modal-opened')

  controller.open()
  controller.close()
  controller.open()

  assert.equal(opened.length, 2)
})

test('header close and Escape dispatch flat-pack:modal-closed before the hide timeout', () => {
  const { controller, documentStub } = buildController({ hidden: false })
  const closed = listen(controller, 'flat-pack:modal-closed')

  controller.close()

  assert.equal(closed.length, 1)
  assert.equal(closed[0].type, 'flat-pack:modal-closed')
  assert.equal(closed[0].bubbles, true)
  assert.equal(controller.closing, true)
  assert.equal(controller.element.classList.contains('hidden'), false)
  assert.equal(documentStub.scheduled.filter(Boolean).length > 0, true)

  controller.close()
  assert.equal(closed.length, 1)
})

test('flat-pack:modal-closed does not re-enter close', () => {
  const { controller } = buildController({ hidden: false })
  let calls = 0
  controller.element.addEventListener('flat-pack:modal-closed', () => {
    calls += 1
    controller.close()
  })

  controller.close()

  assert.equal(calls, 1)
  assert.equal(controller.closing, true)
})

test('a backdrop click dispatches flat-pack:modal-closed and a click inside does not', () => {
  const { controller } = buildController({ hidden: false })
  controller.closeOnBackdropValue = true
  const closed = listen(controller, 'flat-pack:modal-closed')
  const backdrop = { id: 'backdrop' }

  controller.clickBackdrop({ target: backdrop, currentTarget: backdrop })
  assert.equal(closed.length, 1)

  controller.clickBackdrop({ target: { id: 'dialog' }, currentTarget: backdrop })
  assert.equal(closed.length, 1)
})

test('flat-pack:modal-close dispatches flat-pack:modal-closed once and the lifecycle event does not close', () => {
  const { controller } = buildController({ hidden: false })
  controller.application = { getControllerForElementAndIdentifier() { return null } }
  const closed = listen(controller, 'flat-pack:modal-closed')
  controller.connect()

  controller.element.dispatchEvent({ type: 'flat-pack:modal-closed', bubbles: true })
  assert.equal(closed.length, 1)
  assert.equal(controller.closing, false)
  assert.equal(controller.element.classList.contains('hidden'), false)

  controller.element.dispatchEvent({ type: 'flat-pack:modal-close' })
  assert.equal(closed.length, 2)
  assert.equal(controller.closing, true)

  controller.element.dispatchEvent({ type: 'flat-pack:modal-close' })
  assert.equal(closed.length, 2)
})

test('turbo:before-cache dispatches flat-pack:modal-closed once for an open modal', () => {
  const { controller } = buildController({ hidden: true })
  const closed = listen(controller, 'flat-pack:modal-closed')

  controller.open()
  controller.handleTurboBeforeCache()

  assert.equal(closed.length, 1)
  assert.equal(closed[0].bubbles, true)
  assert.equal(controller.element.classList.contains('hidden'), true)
  assert.equal(controller.closing, false)

  controller.handleTurboBeforeCache()
  assert.equal(closed.length, 1)
})

test('turbo:before-cache skips flat-pack:modal-closed when a close is already in flight', () => {
  const { controller } = buildController({ hidden: false })
  const closed = listen(controller, 'flat-pack:modal-closed')

  controller.close()
  assert.equal(closed.length, 1)

  controller.handleTurboBeforeCache()

  assert.equal(closed.length, 1)
  assert.equal(controller.element.classList.contains('hidden'), true)
  assert.equal(controller.closing, false)
})

test('trapFocus prefers the marked initial focus control', () => {
  const preferred = button('search-field')
  const { controller, dialog, focusable } = buildController({ buttons: [button('close'), preferred] })
  dialog.initialFocus = preferred

  controller.trapFocus()

  assert.equal(preferred.focused, true)
  assert.equal(focusable[0].focused, undefined)
})

test('turbo:before-cache puts the open overlay back in its slot', () => {
  const doc = portalDocument()
  const { controller } = buildController({ hidden: true, documentStub: doc })
  const home = placeModal(controller, doc)

  controller.open()
  assert.equal(controller.element.parentElement, doc.body)

  controller.handleTurboBeforeCache()

  assert.equal(controller.element.parentElement, home)
  assert.equal(controller.element.classList.contains('hidden'), true)
  assert.equal(doc.body.style.overflow, '')
})
