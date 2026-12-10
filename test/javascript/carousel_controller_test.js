const test = require("node:test")
const assert = require("node:assert/strict")
const fs = require("node:fs")
const path = require("node:path")
const vm = require("node:vm")

function loadController() {
  const filePath = path.join(__dirname, "..", "..", "app", "javascript", "flat_pack", "controllers", "carousel_controller.js")
  const source = fs.readFileSync(filePath, "utf8")
    .replace('import { Controller } from "@hotwired/stimulus"', "class Controller {}")
    .replace(
      'import { prefersReducedMotion } from "controllers/flat_pack/reduced_motion"',
      "function prefersReducedMotion() { return globalThis.__reduceMotion === true }"
    )
    .replace("export default class extends Controller", "class CarouselController extends Controller")
    + "\nmodule.exports = CarouselController\n"

  const listeners = new Map()
  const opens = []
  const document = {
    body: {},
    activeElement: null,
    addEventListener(type, handler) {
      const list = listeners.get(type) || []
      list.push(handler)
      listeners.set(type, list)
    },
    removeEventListener(type, handler) {
      listeners.set(type, (listeners.get(type) || []).filter((item) => item !== handler))
    },
    dispatchEvent(event) {
      if (event.type === "flat-pack:lightbox:open") opens.push(event)
      ;(listeners.get(event.type) || []).slice().forEach((handler) => handler(event))
      return true
    },
    querySelector() { return {} }
  }

  const intervals = new Map()
  let intervalId = 0
  const timeouts = []
  let timeoutId = 0
  const windowListeners = new Map()
  const context = {
    module: { exports: {} },
    document,
    window: {
      innerWidth: 1280,
      requestAnimationFrame(fn) { fn(); return 1 },
      cancelAnimationFrame() {},
      setInterval(fn, ms) {
        const id = ++intervalId
        intervals.set(id, { fn, ms })
        return id
      },
      clearInterval(id) { intervals.delete(id) },
      setTimeout(fn, ms) {
        const id = ++timeoutId
        timeouts.push({ id, fn, ms })
        return id
      },
      clearTimeout(id) {
        const index = timeouts.findIndex((entry) => entry.id === id)
        if (index >= 0) timeouts.splice(index, 1)
      },
      addEventListener(type, handler) {
        windowListeners.set(type, handler)
      },
      removeEventListener(type) { windowListeners.delete(type) },
      dispatchEvent(event) {
        windowListeners.get(event.type)?.(event)
        return true
      },
      getComputedStyle() {
        return { direction: "ltr", getPropertyValue() { return "" } }
      }
    },
    CSS: { escape(value) { return value } },
    HTMLElement: function HTMLElement() {},
    Event: class Event {
      constructor(type) { this.type = type }
    },
    CustomEvent: class CustomEvent {
      constructor(type, init = {}) {
        this.type = type
        this.detail = init.detail
        this.bubbles = init.bubbles
      }
    }
  }
  context.getComputedStyle = function () {
    return context.window.getComputedStyle()
  }
  context.globalThis = context
  vm.runInNewContext(source, context, { filename: filePath })
  return { Controller: context.module.exports, document, context, opens, intervals, timeouts }
}

function classList() {
  const names = new Set()
  return {
    add(name) { names.add(name) },
    remove(name) { names.delete(name) },
    toggle(name, force) {
      if (force === false || (force !== true && names.has(name))) names.delete(name)
      else names.add(name)
    },
    contains(name) { return names.has(name) }
  }
}

function bus() {
  const listeners = new Map()
  return {
    addEventListener(type, handler) {
      const list = listeners.get(type) || []
      list.push(handler)
      listeners.set(type, list)
    },
    removeEventListener(type, handler) {
      listeners.set(type, (listeners.get(type) || []).filter((item) => item !== handler))
    },
    dispatchEvent(event) {
      ;(listeners.get(event.type) || []).slice().forEach((handler) => handler(event))
      return true
    }
  }
}

function slide(index, options = {}) {
  const enabled = options.enabled !== false
  return {
    dataset: {
      lightboxEnabled: enabled ? "true" : "false",
      lightboxSrc: enabled ? (options.src || `https://images.example.com/${index}.jpg`) : "",
      lightboxIndex: enabled ? String(options.lightboxIndex ?? index) : "",
      caption: ""
    },
    classList: classList(),
    style: {},
    hidden: false,
    attributes: {},
    setAttribute(name, value) { this.attributes[name] = String(value) },
    getAttribute(name) { return this.attributes[name] }
  }
}

function clickTarget({ slide: slideNode = null, control = null } = {}) {
  return {
    closest(selector) {
      if (String(selector).includes("carousel-target")) return slideNode
      if (String(selector).startsWith("button")) return control
      return null
    }
  }
}

function mount(options = {}) {
  const loaded = options.loaded || loadController()
  const { Controller, document, context, opens, intervals, timeouts } = loaded
  const root = bus()
  root.dataset = { flatPackLightboxGroup: options.group || "wall" }
  const viewport = bus()
  viewport.classList = classList()
  viewport.clientWidth = 400
  viewport.contains = () => false
  viewport.pointerCaptures = []
  viewport.setPointerCapture = (id) => { viewport.pointerCaptures.push(id) }
  viewport.releasePointerCapture = () => {}
  viewport.hasPointerCapture = () => false
  const slides = options.slides || [slide(0), slide(1), slide(2)]
  root.contains = (node) => slides.includes(node)

  const controller = new Controller()
  controller.element = root
  controller.viewportTarget = viewport
  controller.hasViewportTarget = true
  controller.slideTargets = slides
  controller.indicatorTargets = []
  controller.thumbTargets = []
  controller.hasLightboxToggleTarget = false
  controller.initialIndexValue = options.initialIndex || 0
  controller.loopValue = true
  controller.autoplayValue = options.autoplay === true
  controller.autoplayIntervalValue = 5000
  controller.pauseOnHoverValue = false
  controller.pauseOnFocusValue = false
  controller.touchSwipeValue = options.touchSwipe !== false
  controller.transitionValue = "slide"
  controller.variantValue = "default"
  controller.itemsPerViewMobileValue = 1
  controller.itemsPerViewTabletValue = 1
  controller.itemsPerViewDesktopValue = 1
  controller.sidePreviewValue = false
  controller.logicalSlideCountValue = 0
  controller.connect()

  return { controller, root, viewport, slides, document, context, opens, intervals, timeouts, loaded }
}

function swipe(controller, target) {
  controller.pointerDownHandler({
    pointerId: 1,
    pointerType: "touch",
    button: 0,
    isPrimary: true,
    clientX: 300,
    clientY: 20,
    target
  })
  controller.pointerUpHandler({
    pointerId: 1,
    pointerType: "touch",
    clientX: 20,
    clientY: 20
  })
}

function controlNode(tagName, attrs = {}) {
  return {
    tagName,
    getAttribute(name) {
      return Object.prototype.hasOwnProperty.call(attrs, name) ? attrs[name] : null
    }
  }
}

function plainLink(href = "/night-drive") {
  return controlNode("A", { href })
}

function quietSlides() {
  return [0, 1, 2].map((index) => slide(index, { enabled: false }))
}

function pointerDown(controller, target, { x = 300, y = 40, pointerType = "touch", pointerId = 1 } = {}) {
  controller.pointerDownHandler({
    pointerId,
    pointerType,
    button: 0,
    isPrimary: true,
    clientX: x,
    clientY: y,
    target
  })
}

function pointerMove(controller, { x = 20, y = 40, pointerType = "touch", pointerId = 1 } = {}) {
  const event = {
    pointerId,
    pointerType,
    clientX: x,
    clientY: y,
    preventDefault() { this.defaulted = true }
  }
  controller.pointerMoveHandler(event)
  return event
}

function pointerUp(controller, { x = 20, y = 40, pointerType = "touch", pointerId = 1 } = {}) {
  controller.pointerUpHandler({
    pointerId,
    pointerType,
    clientX: x,
    clientY: y
  })
}

function click(root, target, extras = {}) {
  const event = {
    type: "click",
    button: 0,
    target,
    preventDefault() { this.defaulted = true },
    stopPropagation() { this.stopped = true },
    ...extras
  }
  root.dispatchEvent(event)
  return event
}

test("clicking a slide opens the lightbox at the current item for several indexes", () => {
  const { controller, root, slides, opens } = mount({ autoplay: true })

  ;[0, 1, 2].forEach((index) => {
    controller.currentIndex = index
    const event = click(root, clickTarget({ slide: slides[0] }))
    assert.equal(event.defaulted, true)
    assert.equal(opens.at(-1).detail.group, "wall")
    assert.equal(opens.at(-1).detail.index, index)
  })
  assert.equal(opens.length, 3)
})

test("a mixed gallery opens the lightbox index of the current slide", () => {
  const slides = [
    slide(0, { lightboxIndex: 0 }),
    slide(1, { enabled: false }),
    slide(2, { lightboxIndex: 1, src: "https://videos.example.com/two.mp4" })
  ]
  const { controller, root, opens } = mount({ slides })

  controller.currentIndex = 2
  click(root, clickTarget({ slide: slides[0] }))
  assert.equal(opens.length, 1)
  assert.equal(opens[0].detail.index, 1)

  click(root, clickTarget({ slide: slides[1] }))
  assert.equal(opens.length, 1)
})

test("an earlier slide that opts out of the lightbox maps the current slide to its gallery index", () => {
  const slides = [
    slide(0, { enabled: false }),
    slide(1, { lightboxIndex: 0 }),
    slide(2, { lightboxIndex: 1, src: "https://videos.example.com/two.mp4" })
  ]
  const { controller, root, opens } = mount({ slides })

  controller.currentIndex = 1
  click(root, clickTarget({ slide: slides[1] }))
  assert.equal(opens[0].detail.index, 0)

  controller.currentIndex = 2
  click(root, clickTarget({ slide: slides[2] }))
  assert.equal(opens[1].detail.index, 1)
  assert.notEqual(opens[1].detail.index, controller.currentIndex)
})

test("carousel controls do not open the lightbox", () => {
  const { root, slides, opens } = mount()
  const prev = clickTarget({ control: { name: "prev" } })
  const next = clickTarget({ control: { name: "next" } })
  const indicator = clickTarget({ control: { name: "indicator" } })
  const autoplay = clickTarget({ control: { name: "autoplay" } })
  const video = clickTarget({ slide: slides[1], control: { name: "video" } })

  ;[prev, next, indicator, autoplay, video].forEach((target) => {
    click(root, target)
  })

  click(root, clickTarget({ slide: slides[1] }), { metaKey: true })
  assert.equal(opens.length, 0)
})

test("the expand control opens the current item and a following root click does not open a second time", () => {
  const { controller, root, slides, opens } = mount()
  const toggle = clickTarget({ control: { name: "expand" } })
  controller.hasLightboxToggleTarget = true
  controller.lightboxToggleTarget = toggle.closest("button")
  controller.currentIndex = 1

  const event = {
    type: "click",
    button: 0,
    target: toggle,
    preventDefault() { this.defaulted = true },
    stopPropagation() { this.stopped = true }
  }
  controller.openLightbox(event)
  assert.equal(opens.length, 1)
  assert.equal(opens[0].detail.index, 1)
  assert.equal(event.stopped, true)

  root.dispatchEvent(event)
  assert.equal(opens.length, 1)
})

test("autoplay pauses while the lightbox is open and resumes on close", () => {
  const page = mount({ autoplay: true })
  const { controller, root, slides, document, context, opens, intervals, loaded } = page
  assert.equal(intervals.size, 1)

  controller.currentIndex = 2
  click(root, clickTarget({ slide: slides[2] }))
  assert.equal(intervals.size, 0)
  assert.equal(controller.pauseReasons.has("lightbox"), true)
  assert.equal(opens.length, 1)
  assert.equal(opens[0].detail.index, 2)

  controller.handleKeydown({ key: " ", preventDefault() {} })
  assert.equal(intervals.size, 0)
  assert.equal(opens.length, 1)

  const dialog = mount({ loaded, group: "wall" })
  dialog.controller.next()
  assert.equal(dialog.controller.currentIndex, 1)
  assert.equal(opens.length, 1)
  assert.equal(controller.currentIndex, 2)

  document.dispatchEvent(new context.CustomEvent("flat-pack:lightbox:close", {
    detail: { group: "wall" }
  }))
  assert.equal(controller.pauseReasons.has("lightbox"), false)
  assert.equal(intervals.size, 1)
  assert.equal(opens.length, 1)

  document.dispatchEvent(new context.CustomEvent("flat-pack:lightbox:close", {
    detail: { group: "other" }
  }))
  assert.equal(intervals.size, 1)
})

test("a swipe does not open the lightbox and later navigation does not loop", () => {
  const { controller, root, viewport, slides, opens, timeouts } = mount({ autoplay: true })
  const image = clickTarget({ slide: slides[0] })

  swipe(controller, image)

  assert.equal(controller.currentIndex, 1)
  assert.equal(controller.suppressLightboxClick, true)
  assert.equal(timeouts.length, 1)
  click(root, image)
  assert.equal(opens.length, 0)
  assert.equal(controller.suppressLightboxClick, false)
  assert.equal(timeouts.length, 0)
  assert.equal(controller.currentIndex, 1)

  controller.next()
  assert.equal(opens.length, 0)
  assert.equal(viewport.clientWidth, 400)
})

test("a swipe with no click still opens the expand control on the first tap", () => {
  const { controller, root, viewport, slides, opens, timeouts } = mount()
  const toggle = clickTarget({ control: { name: "expand" } })
  controller.hasLightboxToggleTarget = true
  controller.lightboxToggleTarget = toggle.closest("button")
  controller.currentIndex = 2

  swipe(controller, clickTarget({ slide: slides[2] }))
  assert.equal(controller.currentIndex, 0)
  assert.equal(controller.suppressLightboxClick, true)
  assert.equal(opens.length, 0)

  viewport.contains = (node) => node === toggle
  const event = {
    type: "click",
    button: 0,
    target: toggle,
    preventDefault() { this.defaulted = true },
    stopPropagation() { this.stopped = true }
  }
  controller.openLightbox(event)
  assert.equal(opens.length, 1)
  assert.equal(opens[0].detail.index, 0)
  assert.equal(event.stopped, true)

  root.dispatchEvent(event)
  assert.equal(opens.length, 1)
  assert.equal(controller.suppressLightboxClick, false)
  assert.equal(timeouts.length, 0)
})

test("a swipe that never clicks drops the suppression on its timer", () => {
  const { controller, slides, timeouts } = mount()
  const source = fs.readFileSync(path.join(__dirname, "..", "..", "app", "javascript", "flat_pack", "controllers", "carousel_controller.js"), "utf8")
  const declared = source.match(/const SWIPE_CLICK_SUPPRESS_MS = (\d+)/)
  assert.ok(declared)
  const wait = Number(declared[1])
  assert.equal(source.split("SWIPE_CLICK_SUPPRESS_MS").length - 1, 2)
  assert.equal(source.split(String(wait)).length - 1, 1)

  swipe(controller, clickTarget({ slide: slides[0] }))
  assert.equal(timeouts.length, 1)
  assert.equal(timeouts[0].ms, wait)

  timeouts[0].fn()
  assert.equal(controller.suppressLightboxClick, false)
  assert.equal(controller.swipeClickSuppressTimer, null)
})

test("slide mode keeps the CSS basis and writes the same translate the server paints", () => {
  const slides = [0, 1, 2, 3, 4, 5].map((index) => slide(index))
  const { controller } = mount({ slides, initialIndex: 2 })
  const frame = { style: { transform: "", transition: "" }, offsetHeight: 0 }
  controller.frameTarget = frame
  controller.hasFrameTarget = true
  controller.itemsPerViewMobileValue = 1
  controller.itemsPerViewTabletValue = 2
  controller.itemsPerViewDesktopValue = 4
  controller.sidePreviewValue = true
  controller.currentIndex = 2
  controller.render({ emit: false })

  slides.forEach((item) => {
    assert.equal(item.style.flexBasis, "")
    assert.equal(item.style.maxWidth, "")
    assert.equal(item.hidden, false)
  })
  assert.equal(frame.style.transform, "translate3d(calc(2 * -100% / (4 + 0.25)), 0, 0)")
  assert.equal(slides[0].getAttribute("aria-hidden"), "true")
  assert.equal(slides[1].getAttribute("aria-hidden"), "true")
  assert.equal(slides[2].getAttribute("aria-hidden"), "false")
  assert.equal(slides[5].getAttribute("aria-hidden"), "false")
  assert.equal(slides[6], undefined)

  controller.sidePreviewValue = false
  controller.render({ emit: false })
  assert.equal(frame.style.transform, "translate3d(calc(2 * -100% / (4 + 0)), 0, 0)")
  assert.equal(slides[5].getAttribute("aria-hidden"), "false")
})

test("disconnect removes the click and close listeners", () => {
  const { controller, root, document, context, opens, timeouts } = mount()
  swipe(controller, clickTarget({ slide: controller.slideTargets[0] }))
  assert.equal(timeouts.length, 1)
  controller.disconnect()
  assert.equal(timeouts.length, 0)
  assert.equal(controller.suppressLightboxClick, false)
  root.dispatchEvent({
    type: "click",
    button: 0,
    target: clickTarget({ slide: controller.slideTargets[0] }),
    preventDefault() {},
    stopPropagation() {}
  })
  document.dispatchEvent(new context.CustomEvent("flat-pack:lightbox:close", {
    detail: { group: "wall" }
  }))
  assert.equal(opens.length, 0)
})

test("a swipe that starts on a plain link moves the slide and cancels the link click", () => {
  const slides = quietSlides()
  const { controller, root, viewport } = mount({ slides })
  const target = clickTarget({ slide: slides[0], control: plainLink("/night-drive") })

  pointerDown(controller, target)
  assert.equal(controller.pointerStartX, 300)
  assert.equal(viewport.pointerCaptures.length, 0)
  assert.equal(viewport.classList.contains("cursor-grabbing"), false)

  const move = pointerMove(controller, { x: 20, y: 40 })
  assert.equal(viewport.pointerCaptures.length, 1)
  assert.equal(viewport.pointerCaptures[0], 1)
  assert.equal(move.defaulted, true)

  pointerUp(controller, { x: 20, y: 40 })
  assert.equal(controller.currentIndex, 1)

  const event = click(root, target)
  assert.equal(event.defaulted, true)
  assert.equal(event.stopped, true)
  assert.equal(controller.suppressLightboxClick, false)
})

test("a mouse pointer drag that starts on a plain link captures only after the swipe threshold", () => {
  const slides = quietSlides()
  const { controller, root, viewport } = mount({ slides })
  const target = clickTarget({ slide: slides[0], control: plainLink("/studio") })

  pointerDown(controller, target, { pointerType: "mouse" })
  assert.equal(viewport.pointerCaptures.length, 0)
  assert.equal(viewport.classList.contains("cursor-grabbing"), false)

  const move = pointerMove(controller, { x: 20, y: 40, pointerType: "mouse" })
  assert.equal(viewport.pointerCaptures.length, 1)
  assert.equal(viewport.classList.contains("cursor-grabbing"), true)
  assert.equal(move.defaulted, true)

  pointerUp(controller, { x: 20, y: 40, pointerType: "mouse" })
  controller.mouseUpHandler({ clientX: 20, clientY: 40 })
  assert.equal(controller.currentIndex, 1)

  const event = click(root, target)
  assert.equal(event.defaulted, true)
  assert.equal(event.stopped, true)
})

test("a tap on a plain link tracks the pointer, does not move, and leaves the click alone", () => {
  const slides = quietSlides()
  const { controller, root, viewport } = mount({ slides })
  const target = clickTarget({ slide: slides[0], control: plainLink("/night-drive") })

  pointerDown(controller, target, { x: 80, y: 40 })
  assert.equal(controller.pointerStartX, 80)
  const move = pointerMove(controller, { x: 90, y: 44 })
  pointerUp(controller, { x: 90, y: 44 })

  assert.equal(viewport.pointerCaptures.length, 0)
  assert.equal(move.defaulted, undefined)
  assert.equal(controller.currentIndex, 0)
  assert.equal(controller.suppressLightboxClick, false)

  const event = click(root, target)
  assert.equal(event.defaulted, undefined)
  assert.equal(event.stopped, undefined)

  const modified = click(root, target, { metaKey: true })
  assert.equal(modified.defaulted, undefined)
  const ctrl = click(root, target, { ctrlKey: true })
  assert.equal(ctrl.defaulted, undefined)
})

test("a vertical move on a plain link does not capture or move the slide", () => {
  const slides = quietSlides()
  const { controller, viewport } = mount({ slides })
  const target = clickTarget({ slide: slides[0], control: plainLink("/night-drive") })

  pointerDown(controller, target, { x: 40, y: 40 })
  const move = pointerMove(controller, { x: 50, y: 180 })
  pointerUp(controller, { x: 50, y: 180 })

  assert.equal(viewport.pointerCaptures.length, 0)
  assert.equal(move.defaulted, undefined)
  assert.equal(controller.currentIndex, 0)
})

test("a swipe that starts on a button, a role button, or a non-link control does not start", () => {
  const slides = quietSlides()
  const blockers = [
    controlNode("BUTTON"),
    controlNode("A", { href: "/night-drive", role: "button" }),
    controlNode("A", { role: "button" }),
    controlNode("A"),
    controlNode("A", { href: "" }),
    controlNode("INPUT"),
    controlNode("SELECT"),
    controlNode("TEXTAREA"),
    controlNode("SUMMARY"),
    controlNode("VIDEO"),
    controlNode("DIV", { role: "button" })
  ]

  blockers.forEach((control) => {
    const { controller, viewport } = mount({ slides })
    const target = clickTarget({ slide: slides[0], control })
    pointerDown(controller, target)
    pointerMove(controller, { x: 20, y: 40 })
    pointerUp(controller, { x: 20, y: 40 })
    assert.equal(controller.pointerStartX, null)
    assert.equal(controller.currentIndex, 0)
    assert.equal(viewport.pointerCaptures.length, 0)
  })
})

test("a mouse drag without pointer events that starts on a plain link moves once and cancels the click", () => {
  const slides = quietSlides()
  const { controller, root, viewport } = mount({ slides })
  const target = clickTarget({ slide: slides[0], control: plainLink("/studio") })

  controller.mouseDownHandler({ button: 0, clientX: 300, clientY: 40, target })
  assert.equal(controller.pointerStartX, 300)
  assert.equal(viewport.classList.contains("cursor-grabbing"), false)

  const move = {
    clientX: 20,
    clientY: 40,
    preventDefault() { this.defaulted = true }
  }
  controller.mouseMoveHandler(move)
  assert.equal(viewport.classList.contains("cursor-grabbing"), true)
  assert.equal(move.defaulted, true)

  controller.mouseUpHandler({ clientX: 20, clientY: 40 })
  assert.equal(controller.currentIndex, 1)

  const event = click(root, target)
  assert.equal(event.defaulted, true)
})

test("dragstart inside the viewport stays cancelled while swipe is on", () => {
  const { controller } = mount()
  const event = { preventDefault() { this.defaulted = true } }
  controller.dragStartHandler(event)
  assert.equal(event.defaulted, true)

  const off = mount({ touchSwipe: false })
  const skipped = { preventDefault() { this.defaulted = true } }
  off.controller.dragStartHandler(skipped)
  assert.equal(skipped.defaulted, undefined)
})

test("lostpointercapture from the pressed link does not cancel a swipe the viewport still holds", () => {
  const slides = quietSlides()
  const { controller, viewport } = mount({ slides })
  const target = clickTarget({ slide: slides[0], control: plainLink("/night-drive") })

  pointerDown(controller, target)
  pointerMove(controller, { x: 20, y: 40 })
  viewport.hasPointerCapture = () => true
  controller.pointerCancelHandler({ type: "lostpointercapture", pointerId: 1 })
  assert.equal(controller.pointerStartX, 300)

  pointerUp(controller, { x: 20, y: 40 })
  assert.equal(controller.currentIndex, 1)
})

test("lostpointercapture cancels a link swipe after the viewport releases the pointer", () => {
  const slides = quietSlides()
  const { controller, viewport } = mount({ slides })
  const target = clickTarget({ slide: slides[0], control: plainLink("/night-drive") })

  pointerDown(controller, target)
  pointerMove(controller, { x: 20, y: 40 })
  viewport.hasPointerCapture = () => false
  controller.pointerCancelHandler({ type: "lostpointercapture", pointerId: 1 })
  assert.equal(controller.pointerStartX, null)

  pointerUp(controller, { x: 20, y: 40 })
  assert.equal(controller.currentIndex, 0)
})

test("a swipe on the slide background still captures the pointer on pointerdown", () => {
  const { controller, viewport, slides } = mount()
  const target = clickTarget({ slide: slides[0] })

  pointerDown(controller, target, { pointerType: "mouse", pointerId: 7 })
  assert.equal(viewport.pointerCaptures.length, 1)
  assert.equal(viewport.pointerCaptures[0], 7)
  assert.equal(viewport.classList.contains("cursor-grabbing"), true)
})
