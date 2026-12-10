import { Controller } from "@hotwired/stimulus"
import { prefersReducedMotion } from "controllers/flat_pack/reduced_motion"

// A touch swipe often emits no click. Hold the slide-click suppression only
// long enough to swallow the click a swipe may still emit, then drop it so
// the next expand activation is not a second tap.
const SWIPE_CLICK_SUPPRESS_MS = 400

export default class extends Controller {
  static targets = ["viewport", "frame", "slide", "indicator", "thumb", "thumbStrip", "caption", "counter", "lightboxToggle"]

  static values = {
    initialIndex: { type: Number, default: 0 },
    loop: { type: Boolean, default: false },
    autoplay: { type: Boolean, default: false },
    autoplayInterval: { type: Number, default: 5000 },
    pauseOnHover: { type: Boolean, default: true },
    pauseOnFocus: { type: Boolean, default: true },
    touchSwipe: { type: Boolean, default: true },
    transition: { type: String, default: "slide" },
    variant: { type: String, default: "default" },
    itemsPerViewMobile: { type: Number, default: 1 },
    itemsPerViewTablet: { type: Number, default: 1 },
    itemsPerViewDesktop: { type: Number, default: 1 },
    sidePreview: { type: Boolean, default: false },
    logoItemsPerViewMobile: { type: Number, default: 3 },
    logoItemsPerViewTablet: { type: Number, default: 3 },
    logoItemsPerViewDesktop: { type: Number, default: 5 },
    logicalSlideCount: { type: Number, default: 0 }
  }

  connect() {
    this.currentIndex = this.#clampIndex(this.initialIndexValue)
    this.autoplayTimer = null
    this.resizeDispatchFrame = null
    this.pauseReasons = new Set()
    this.activePointerId = null
    this.pointerStartX = null
    this.pointerStartY = null
    this.pointerLastX = null
    this.pointerStartedOnLink = false
    this.pointerDragCommitted = false
    this.isLightboxOpen = false
    this.suppressLightboxClick = false
    this.swipeClickSuppressTimer = null
    this.onLightboxClose = (event) => this.#onLightboxClose(event)
    this.onRootClick = (event) => this.#onRootClick(event)
    document.addEventListener("flat-pack:lightbox:close", this.onLightboxClose)
    this.element.addEventListener("click", this.onRootClick)

    this.#bindInteropEvents()
    this.#bindViewportInteractions()
    this.#bindResizeListener()
    this.#exposeApi()

    this.render({ emit: false })
    this.#scheduleWindowResizeDispatch()

    if (this.autoplayValue && !this.#prefersReducedMotion()) {
      this.play({ emit: false })
    }
  }

  disconnect() {
    document.removeEventListener("flat-pack:lightbox:close", this.onLightboxClose)
    this.element.removeEventListener("click", this.onRootClick)
    if (this.isLightboxOpen) {
      document.dispatchEvent(new CustomEvent("flat-pack:lightbox:close-request", {
        detail: { group: this.element.dataset.flatPackLightboxGroup }
      }))
      this.isLightboxOpen = false
    }
    this.#clearAutoplayTimer()
    this.#clearSwipeClickSuppress()
    this.#resetPointerDragState()
    this.#unbindInteropEvents()
    this.#unbindViewportInteractions()
    this.#unbindResizeListener()
    this.#cancelWindowResizeDispatch()
    this.#cancelThumbReveal()

    if (this.element.flatPackCarousel) {
      delete this.element.flatPackCarousel
    }
  }

  prev() {
    if (this.#hasLogoLoopClones() && this.currentIndex === 0) {
      this.goToIndex(this.#loopBoundaryIndex() - 1, { trigger: "prev" })
      return
    }

    this.goToIndex(this.currentIndex - 1, { trigger: "prev" })
  }

  next() {
    if (this.#hasLogoLoopClones() && this.currentIndex >= this.#loopBoundaryIndex()) {
      this.currentIndex = 0
      this.render({ emit: false, skipAnimation: true })
    }

    this.goToIndex(this.currentIndex + 1, { trigger: "next" })
  }

  goTo(event) {
    const index = Number.parseInt(event?.currentTarget?.dataset?.index || "", 10)
    this.goToIndex(index, { trigger: "goTo" })
  }

  to(index) {
    this.goToIndex(index, { trigger: "to" })
  }

  goToIndex(index, options = {}) {
    if (!Number.isInteger(index) || this.slideTargets.length === 0) {
      return
    }

    const normalized = this.#normalizeIndex(index)
    if (normalized === null) {
      return
    }

    this.currentIndex = normalized
    this.render({ emit: options.emit !== false, trigger: options.trigger || "goToIndex" })
    this.#scheduleWindowResizeDispatch()
  }

  play(options = {}) {
    this.pauseReasons.delete("manual")
    this.#toggleAutoplay(options.emit !== false)
  }

  pause(options = {}) {
    this.pauseReasons.add("manual")
    this.#clearAutoplayTimer()

    if (options.emit !== false) {
      this.#dispatch("carousel:pause", { reason: "manual" })
    }
  }

  stop(options = {}) {
    this.pause(options)
  }

  refresh() {
    this.currentIndex = this.#clampIndex(this.currentIndex, this.#currentPerView())
    this.render({ emit: false })
  }

  openLightbox(event) {
    if (event && this.#clickIsCarouselControl(event)) return

    const activeSlide = this.slideTargets[this.currentIndex]
    const source = activeSlide?.dataset?.lightboxSrc
    const enabled = activeSlide?.dataset?.lightboxEnabled === "true"
    const group = this.element.dataset.flatPackLightboxGroup

    if (!enabled || !source || !group) return
    if (!document.querySelector(`dialog[data-flat-pack--lightbox-group-value="${CSS.escape(group)}"]`)) return

    event?.preventDefault?.()
    event?.stopPropagation?.()

    const index = Number.parseInt(activeSlide.dataset.lightboxIndex || "0", 10)
    const trigger = this.hasLightboxToggleTarget ? this.lightboxToggleTarget : document.activeElement
    this.isLightboxOpen = true
    document.dispatchEvent(new CustomEvent("flat-pack:lightbox:open", {
      bubbles: true,
      detail: {
        group,
        index: Number.isNaN(index) ? 0 : index,
        trigger
      }
    }))

    this.pauseReasons.add("lightbox")
    this.#toggleAutoplay(false)
    this.#dispatch("carousel:lightbox-open", { index: this.currentIndex })
  }

  closeLightbox() {
    const group = this.element.dataset.flatPackLightboxGroup
    if (!group) return

    document.dispatchEvent(new CustomEvent("flat-pack:lightbox:close-request", {
      detail: { group }
    }))
  }

  handleKeydown(event) {
    const isRtl = this.#isRtl()
    const perView = this.#currentPerView()

    switch (event.key) {
      case "ArrowLeft":
        event.preventDefault()
        isRtl ? this.next() : this.prev()
        break
      case "ArrowRight":
        event.preventDefault()
        isRtl ? this.prev() : this.next()
        break
      case "Home":
        event.preventDefault()
        this.goToIndex(0, { trigger: "home" })
        break
      case "End":
        event.preventDefault()
        this.goToIndex(this.#maxStartIndex(perView), { trigger: "end" })
        break
      case " ":
      case "Spacebar":
        event.preventDefault()
        if (this.autoplayTimer) {
          this.pause()
        } else {
          this.play()
        }
        break
      default:
        break
    }
  }

  render(options = {}) {
    const useFade = this.transitionValue === "fade"
    const perView = this.#currentPerView()
    const skipAnimation = options.skipAnimation === true
    this.currentIndex = this.#clampIndex(this.currentIndex, perView)

    this.slideTargets.forEach((slide, index) => {
      const isActive = index === this.currentIndex
      const effectivePerView = this.#effectivePerView(perView)
      const isVisibleRange = this.#isLogoSliderVariant()
        ? index >= this.currentIndex && index < this.currentIndex + perView
        : this.#isDefaultSlideVariant()
          ? index >= this.currentIndex && index < this.currentIndex + effectivePerView
          : isActive

      slide.hidden = false
      slide.style.flexBasis = ""
      slide.style.maxWidth = ""

      if (useFade) {
        slide.classList.toggle("opacity-0", !isActive)
        slide.classList.toggle("opacity-100", isActive)
        slide.classList.toggle("pointer-events-none", !isActive)
      }

      slide.setAttribute("aria-hidden", (!isVisibleRange).toString())
    })

    if (!useFade && this.hasFrameTarget) {
      if (this.#isDefaultSlideVariant()) {
        this.#placeSlideFrame(skipAnimation)
      } else {
        const effectivePerView = this.#effectivePerView(perView)
        const shiftPercent = this.#isLogoSliderVariant()
          ? this.currentIndex * (100 / effectivePerView)
          : this.currentIndex * 100

        if (skipAnimation) {
          const previousTransition = this.frameTarget.style.transition
          this.frameTarget.style.transition = "none"
          this.frameTarget.style.transform = `translate3d(-${shiftPercent}%, 0, 0)`
          this.frameTarget.offsetHeight // force style flush for transition reset
          this.frameTarget.style.transition = previousTransition
        } else {
          this.frameTarget.style.transform = `translate3d(-${shiftPercent}%, 0, 0)`
        }
      }
    }

    this.indicatorTargets.forEach((indicator, index) => {
      const isActive = index === this.currentIndex
      indicator.classList.toggle("bg-[var(--carousel-indicator-active-background-color)]", isActive)
      indicator.classList.toggle("bg-[var(--carousel-indicator-background-color)]", !isActive)
      indicator.setAttribute("aria-current", isActive ? "true" : "false")
    })

    this.thumbTargets.forEach((thumb, index) => {
      const isActive = index === this.currentIndex
      thumb.classList.toggle("ring-2", isActive)
      thumb.classList.toggle("ring-inset", isActive)
      thumb.classList.toggle("ring-primary", isActive)
      thumb.classList.toggle("opacity-60", !isActive)
      thumb.classList.toggle("opacity-100", isActive)
      thumb.setAttribute("aria-current", isActive ? "true" : "false")
    })

    this.#scheduleThumbReveal()

    if (this.hasCounterTarget) {
      if (this.#isLogoSliderVariant()) {
        const endIndex = Math.min(this.currentIndex + perView, this.slideTargets.length)
        this.counterTarget.textContent = `${this.currentIndex + 1}-${endIndex} / ${this.slideTargets.length}`
      } else {
        this.counterTarget.textContent = `${this.currentIndex + 1} / ${this.slideTargets.length}`
      }
    }

    this.#updateLightboxToggle()

    if (this.hasCaptionTarget) {
      const activeSlide = this.slideTargets[this.currentIndex]
      this.captionTarget.textContent = activeSlide?.dataset?.caption || ""
    }

    if (options.emit !== false) {
      this.#dispatch("carousel:change", {
        index: this.currentIndex,
        slideCount: this.slideTargets.length,
        trigger: options.trigger || "render"
      })
    }
  }

  #bindInteropEvents() {
    this.interopHandlers = {
      "next.owl.carousel": () => this.next(),
      "prev.owl.carousel": () => this.prev(),
      "to.owl.carousel": (event) => {
        const detailIndex = event?.detail?.index
        const eventIndex = Number.isInteger(detailIndex) ? detailIndex : Number.parseInt(event?.target?.dataset?.index || "", 10)
        this.to(eventIndex)
      },
      "play.owl.autoplay": () => this.play(),
      "stop.owl.autoplay": () => this.stop()
    }

    Object.entries(this.interopHandlers).forEach(([eventName, handler]) => {
      this.element.addEventListener(eventName, handler)
    })
  }

  #unbindInteropEvents() {
    if (!this.interopHandlers) {
      return
    }

    Object.entries(this.interopHandlers).forEach(([eventName, handler]) => {
      this.element.removeEventListener(eventName, handler)
    })
  }

  #bindViewportInteractions() {
    if (!this.hasViewportTarget) {
      return
    }

    this.pointerDownHandler = (event) => {
      this.#clearSwipeClickSuppress()

      if (!this.touchSwipeValue || !this.#isPrimarySwipePointer(event) || this.#isInteractiveElement(event.target)) {
        return
      }

      const startedOnLink = this.#startedOnPlainLink(event.target)
      this.activePointerId = event.pointerId
      this.pointerStartX = event.clientX
      this.pointerStartY = event.clientY
      this.pointerLastX = event.clientX
      this.pointerStartedOnLink = startedOnLink
      this.pointerDragCommitted = !startedOnLink

      if (startedOnLink) return

      this.#captureSwipePointer(event.pointerId)
      if (event.pointerType === "mouse") {
        this.viewportTarget.classList.add("cursor-grabbing")
      }
    }

    this.pointerMoveHandler = (event) => {
      if (!this.touchSwipeValue || !this.#isActivePointer(event) || this.pointerStartX === null || this.pointerStartY === null) {
        return
      }

      this.pointerLastX = event.clientX
      const deltaX = event.clientX - this.pointerStartX
      const deltaY = event.clientY - this.pointerStartY
      if (Math.abs(deltaX) <= Math.abs(deltaY)) return

      if (this.pointerStartedOnLink && !this.pointerDragCommitted) {
        if (Math.abs(deltaX) < this.#swipeThresholdPx()) return
        this.#commitPointerDrag(event)
      }

      event.preventDefault()
    }

    this.pointerUpHandler = (event) => {
      if (!this.touchSwipeValue || !this.#isActivePointer(event) || this.pointerStartX === null) {
        return
      }

      const endX = Number.isFinite(event.clientX) ? event.clientX : this.pointerLastX
      const deltaX = endX - this.pointerStartX

      this.#resetPointerDragState()

      if (Math.abs(deltaX) < this.#swipeThresholdPx()) {
        return
      }

      const isRtl = this.#isRtl()
      this.#armSwipeClickSuppress()
      if (deltaX < 0) {
        isRtl ? this.prev() : this.next()
      } else {
        isRtl ? this.next() : this.prev()
      }
    }

    this.pointerCancelHandler = (event) => {
      // lostpointercapture bubbles from the element that held the browser's implicit capture.
      if (event?.type === "lostpointercapture" && this.viewportTarget.hasPointerCapture?.(event.pointerId)) {
        return
      }

      this.#resetPointerDragState()
    }

    this.mouseDownHandler = (event) => {
      this.#clearSwipeClickSuppress()

      if (!this.touchSwipeValue || this.activePointerId !== null || event.button !== 0 || this.#isInteractiveElement(event.target)) {
        return
      }

      const startedOnLink = this.#startedOnPlainLink(event.target)
      this.pointerStartX = event.clientX
      this.pointerStartY = event.clientY
      this.pointerLastX = event.clientX
      this.pointerStartedOnLink = startedOnLink
      this.pointerDragCommitted = !startedOnLink
      if (!startedOnLink) {
        this.viewportTarget.classList.add("cursor-grabbing")
      }
    }

    this.mouseMoveHandler = (event) => {
      if (!this.touchSwipeValue || this.pointerStartX === null || this.activePointerId !== null) {
        return
      }

      this.pointerLastX = event.clientX
      const deltaX = event.clientX - this.pointerStartX
      const deltaY = event.clientY - this.pointerStartY
      if (Math.abs(deltaX) <= Math.abs(deltaY)) return

      if (this.pointerStartedOnLink && !this.pointerDragCommitted) {
        if (Math.abs(deltaX) < this.#swipeThresholdPx()) return
        this.pointerDragCommitted = true
        this.viewportTarget.classList.add("cursor-grabbing")
      }

      event.preventDefault()
    }

    this.mouseUpHandler = (event) => {
      if (!this.touchSwipeValue || this.pointerStartX === null || this.activePointerId !== null) {
        return
      }

      const deltaX = event.clientX - this.pointerStartX
      this.#resetPointerDragState()

      if (Math.abs(deltaX) < this.#swipeThresholdPx()) {
        return
      }

      const isRtl = this.#isRtl()
      this.#armSwipeClickSuppress()
      if (deltaX < 0) {
        isRtl ? this.prev() : this.next()
      } else {
        isRtl ? this.next() : this.prev()
      }
    }

    this.dragStartHandler = (event) => {
      if (!this.touchSwipeValue) {
        return
      }

      event.preventDefault()
    }

    this.viewportTarget.addEventListener("pointerdown", this.pointerDownHandler)
    this.viewportTarget.addEventListener("pointermove", this.pointerMoveHandler)
    this.viewportTarget.addEventListener("pointerup", this.pointerUpHandler)
    this.viewportTarget.addEventListener("pointercancel", this.pointerCancelHandler)
    this.viewportTarget.addEventListener("lostpointercapture", this.pointerCancelHandler)
    this.viewportTarget.addEventListener("mousedown", this.mouseDownHandler)
    this.viewportTarget.addEventListener("mousemove", this.mouseMoveHandler)
    this.viewportTarget.addEventListener("mouseup", this.mouseUpHandler)
    this.viewportTarget.addEventListener("dragstart", this.dragStartHandler)

    this.controlsHoverOutHandler = () => {
      this.#blurFocusedControlButton()
    }

    this.viewportTarget.addEventListener("mouseleave", this.controlsHoverOutHandler)

    if (this.pauseOnHoverValue) {
      this.hoverInHandler = () => {
        this.pauseReasons.add("hover")
        this.#toggleAutoplay(false)
      }

      this.hoverOutHandler = () => {
        this.pauseReasons.delete("hover")
        this.#toggleAutoplay(false)
      }

      this.viewportTarget.addEventListener("mouseenter", this.hoverInHandler)
      this.viewportTarget.addEventListener("mouseleave", this.hoverOutHandler)
    }

    if (this.pauseOnFocusValue) {
      this.focusInHandler = () => {
        this.pauseReasons.add("focus")
        this.#toggleAutoplay(false)
      }

      this.focusOutHandler = (event) => {
        if (this.element.contains(event.relatedTarget)) {
          return
        }

        this.pauseReasons.delete("focus")
        this.#toggleAutoplay(false)
      }

      this.viewportTarget.addEventListener("focusin", this.focusInHandler)
      this.viewportTarget.addEventListener("focusout", this.focusOutHandler)
    }
  }

  #unbindViewportInteractions() {
    if (!this.hasViewportTarget) {
      return
    }

    if (this.pointerDownHandler) {
      this.viewportTarget.removeEventListener("pointerdown", this.pointerDownHandler)
    }

    if (this.pointerUpHandler) {
      this.viewportTarget.removeEventListener("pointerup", this.pointerUpHandler)
    }

    if (this.pointerMoveHandler) {
      this.viewportTarget.removeEventListener("pointermove", this.pointerMoveHandler)
    }

    if (this.pointerCancelHandler) {
      this.viewportTarget.removeEventListener("pointercancel", this.pointerCancelHandler)
      this.viewportTarget.removeEventListener("lostpointercapture", this.pointerCancelHandler)
    }

    if (this.mouseDownHandler) {
      this.viewportTarget.removeEventListener("mousedown", this.mouseDownHandler)
    }

    if (this.mouseMoveHandler) {
      this.viewportTarget.removeEventListener("mousemove", this.mouseMoveHandler)
    }

    if (this.mouseUpHandler) {
      this.viewportTarget.removeEventListener("mouseup", this.mouseUpHandler)
    }

    if (this.dragStartHandler) {
      this.viewportTarget.removeEventListener("dragstart", this.dragStartHandler)
    }

    if (this.controlsHoverOutHandler) {
      this.viewportTarget.removeEventListener("mouseleave", this.controlsHoverOutHandler)
      this.controlsHoverOutHandler = null
    }

    if (this.hoverInHandler) {
      this.viewportTarget.removeEventListener("mouseenter", this.hoverInHandler)
    }

    if (this.hoverOutHandler) {
      this.viewportTarget.removeEventListener("mouseleave", this.hoverOutHandler)
    }

    if (this.focusInHandler) {
      this.viewportTarget.removeEventListener("focusin", this.focusInHandler)
    }

    if (this.focusOutHandler) {
      this.viewportTarget.removeEventListener("focusout", this.focusOutHandler)
    }
  }

  #toggleAutoplay(emitEvent) {
    this.#clearAutoplayTimer()
    const perView = this.#currentPerView()

    if (!this.autoplayValue || this.pauseReasons.size > 0 || this.#logicalSlideCount() <= perView) {
      if (emitEvent) {
        this.#dispatch("carousel:pause", { reason: "state" })
      }
      return
    }

    this.autoplayTimer = window.setInterval(() => {
      this.next()
    }, this.autoplayIntervalValue)

    if (emitEvent) {
      this.#dispatch("carousel:play", { interval: this.autoplayIntervalValue })
    }
  }

  #clearAutoplayTimer() {
    if (this.autoplayTimer) {
      window.clearInterval(this.autoplayTimer)
      this.autoplayTimer = null
    }
  }

  #normalizeIndex(index) {
    const perView = this.#currentPerView()
    if (this.slideTargets.length === 0) {
      return null
    }

    const maxStartIndex = this.#maxStartIndex(perView)

    if (this.loopValue) {
      const length = maxStartIndex + 1
      return ((index % length) + length) % length
    }

    if (index < 0 || index > maxStartIndex) {
      return null
    }

    return index
  }

  #clampIndex(index, perView = this.#currentPerView()) {
    if (this.slideTargets.length === 0) {
      return 0
    }

    if (!Number.isInteger(index)) {
      return 0
    }

    return Math.max(0, Math.min(index, this.#maxStartIndex(perView)))
  }

  #maxStartIndex(perView = this.#currentPerView()) {
    if (this.#hasLogoLoopClones()) {
      return this.#loopBoundaryIndex()
    }

    return Math.max(0, this.#logicalSlideCount() - perView)
  }

  #logicalSlideCount() {
    if (this.#isLogoSliderVariant() && this.logicalSlideCountValue > 0) {
      return this.logicalSlideCountValue
    }

    return this.slideTargets.length
  }

  #hasLogoLoopClones() {
    return this.#isLogoSliderVariant() && this.loopValue && this.logicalSlideCountValue > 0 && this.slideTargets.length > this.logicalSlideCountValue
  }

  #loopBoundaryIndex() {
    return this.#logicalSlideCount()
  }

  #isLogoSliderVariant() {
    return this.variantValue === "logo_slider"
  }

  #isDefaultVariant() {
    return this.variantValue === "default"
  }

  #isDefaultSlideVariant() {
    return this.#isDefaultVariant() && this.transitionValue === "slide"
  }

  #currentPerView() {
    if (this.#isLogoSliderVariant()) {
      if (window.innerWidth >= 1024) {
        return Math.max(1, this.logoItemsPerViewDesktopValue)
      }

      if (window.innerWidth >= 768) {
        return Math.max(1, this.logoItemsPerViewTabletValue)
      }

      return Math.max(1, this.logoItemsPerViewMobileValue)
    }

    if (window.innerWidth >= 1024) {
      return Math.max(1, this.itemsPerViewDesktopValue)
    }

    if (window.innerWidth >= 768) {
      return Math.max(1, this.itemsPerViewTabletValue)
    }

    return Math.max(1, this.itemsPerViewMobileValue)
  }

  #placeSlideFrame(skipAnimation) {
    const perView = this.#currentPerView()
    const peekSlots = this.#effectivePerView(perView) - perView
    const transform = `translate3d(calc(${this.currentIndex} * -100% / (${perView} + ${peekSlots})), 0, 0)`

    if (!skipAnimation) {
      this.frameTarget.style.transform = transform
      return
    }

    const previousTransition = this.frameTarget.style.transition
    this.frameTarget.style.transition = "none"
    this.frameTarget.style.transform = transform
    this.frameTarget.offsetHeight // force style flush for transition reset
    this.frameTarget.style.transition = previousTransition
  }

  #effectivePerView(perView = this.#currentPerView()) {
    if (!this.#isDefaultSlideVariant() || !this.sidePreviewValue) {
      return perView
    }

    return perView + this.#peekFraction()
  }

  #peekFraction() {
    const raw = getComputedStyle(this.element).getPropertyValue("--carousel-peek").trim()
    const parsed = Number.parseFloat(raw)
    if (!Number.isFinite(parsed) || parsed < 0) return 0.25

    return parsed
  }

  #bindResizeListener() {
    this.resizeHandler = () => {
      this.refresh()
    }

    window.addEventListener("resize", this.resizeHandler)
  }

  #unbindResizeListener() {
    if (!this.resizeHandler) {
      return
    }

    window.removeEventListener("resize", this.resizeHandler)
    this.resizeHandler = null
  }

  #prefersReducedMotion() {
    return prefersReducedMotion()
  }

  #isRtl() {
    const direction = window.getComputedStyle(this.element).direction
    return direction === "rtl"
  }

  #dispatch(name, detail = {}) {
    this.element.dispatchEvent(new CustomEvent(name, {
      bubbles: true,
      detail
    }))
  }

  #scheduleWindowResizeDispatch() {
    if (this.resizeDispatchFrame) {
      return
    }

    this.resizeDispatchFrame = window.requestAnimationFrame(() => {
      this.resizeDispatchFrame = null
      window.dispatchEvent(new Event("resize"))
    })
  }

  #scheduleThumbReveal() {
    if (!this.hasThumbStripTarget) return

    this.#cancelThumbReveal()
    this.thumbRevealFrame = window.requestAnimationFrame(() => {
      this.thumbRevealFrame = null
      this.#revealActiveThumb()
    })
  }

  #cancelThumbReveal() {
    if (!this.thumbRevealFrame) return

    window.cancelAnimationFrame(this.thumbRevealFrame)
    this.thumbRevealFrame = null
  }

  #revealActiveThumb() {
    if (!this.hasThumbStripTarget) return

    const strip = this.thumbStripTarget
    const thumb = this.thumbTargets[this.currentIndex]
    if (!thumb || strip.scrollWidth <= strip.clientWidth + 1) return

    const centered = thumb.offsetLeft - ((strip.clientWidth - thumb.clientWidth) / 2)
    const max = strip.scrollWidth - strip.clientWidth
    strip.scrollTo({
      left: Math.max(0, Math.min(centered, max)),
      behavior: this.#prefersReducedMotion() ? "auto" : "smooth"
    })
  }

  #cancelWindowResizeDispatch() {
    if (!this.resizeDispatchFrame) {
      return
    }

    window.cancelAnimationFrame(this.resizeDispatchFrame)
    this.resizeDispatchFrame = null
  }

  #armSwipeClickSuppress() {
    this.#clearSwipeClickTimer()
    this.suppressLightboxClick = true
    this.swipeClickSuppressTimer = window.setTimeout(() => {
      this.swipeClickSuppressTimer = null
      this.suppressLightboxClick = false
    }, SWIPE_CLICK_SUPPRESS_MS)
  }

  #clearSwipeClickSuppress() {
    this.suppressLightboxClick = false
    this.#clearSwipeClickTimer()
  }

  #clearSwipeClickTimer() {
    if (this.swipeClickSuppressTimer == null) return

    window.clearTimeout(this.swipeClickSuppressTimer)
    this.swipeClickSuppressTimer = null
  }

  #clickIsInsideViewport(event) {
    const target = event.target
    if (!target || !this.hasViewportTarget) return false
    if (this.viewportTarget.contains?.(target)) return true

    const slide = target.closest?.("[data-flat-pack--carousel-target='slide']")
    return Boolean(slide && this.element.contains(slide))
  }

  #isPrimarySwipePointer(event) {
    if (event.isPrimary === false) {
      return false
    }

    if (event.pointerType === "mouse" && event.button !== 0) {
      return false
    }

    return true
  }

  #onRootClick(event) {
    if (this.suppressLightboxClick && this.#clickIsInsideViewport(event)) {
      this.#clearSwipeClickSuppress()
      event.preventDefault()
      event.stopPropagation()
      return
    }

    if (event.metaKey || event.ctrlKey || event.shiftKey || event.altKey || event.button) return
    if (this.#clickIsCarouselControl(event)) return

    const slide = event.target?.closest?.("[data-flat-pack--carousel-target='slide']")
    if (!slide || !this.element.contains(slide)) return
    if (slide.dataset.lightboxEnabled !== "true") return

    this.openLightbox(event)
  }

  #clickIsCarouselControl(event) {
    const control = event.target?.closest?.("button, a, input, select, textarea, summary, video, [role='button']")
    if (!control) return false
    if (this.#isLightboxToggle(control)) return false

    return true
  }

  #isLightboxToggle(node) {
    if (!this.hasLightboxToggleTarget) return false

    return node === this.lightboxToggleTarget || Boolean(this.lightboxToggleTarget.contains?.(node))
  }

  #swipeControl(target) {
    return target?.closest?.("button, a, input, select, textarea, summary, video, [role='button']") || null
  }

  #isPlainLink(node) {
    if (!node || node.tagName !== "A") return false
    if (String(node.getAttribute?.("role") || "").toLowerCase() === "button") return false

    const href = node.getAttribute?.("href")
    return typeof href === "string" && href.length > 0
  }

  #startedOnPlainLink(target) {
    return this.#isPlainLink(this.#swipeControl(target))
  }

  #isInteractiveElement(target) {
    // Ignore only true interactive controls so the viewport's own data-action doesn't block swipe start.
    const match = this.#swipeControl(target)
    if (!match) return false

    return !this.#isPlainLink(match)
  }

  #blurFocusedControlButton() {
    const active = document.activeElement

    if (!(active instanceof HTMLElement)) {
      return
    }

    if (!this.viewportTarget.contains(active)) {
      return
    }

    const action = active.getAttribute("data-action") || ""
    if (!action.includes("flat-pack--carousel#prev") && !action.includes("flat-pack--carousel#next")) {
      return
    }

    active.blur()
  }

  #isActivePointer(event) {
    return this.activePointerId !== null && event.pointerId === this.activePointerId
  }

  #swipeThresholdPx() {
    if (!this.hasViewportTarget) {
      return 35
    }

    return Math.max(35, Math.round(this.viewportTarget.clientWidth * 0.1))
  }

  #resetPointerDragState() {
    if (this.hasViewportTarget && this.activePointerId !== null && this.viewportTarget.hasPointerCapture?.(this.activePointerId)) {
      this.viewportTarget.releasePointerCapture(this.activePointerId)
    }

    this.activePointerId = null
    this.pointerStartX = null
    this.pointerStartY = null
    this.pointerLastX = null
    this.pointerStartedOnLink = false
    this.pointerDragCommitted = false

    if (this.hasViewportTarget) {
      this.viewportTarget.classList.remove("cursor-grabbing")
    }
  }

  #captureSwipePointer(pointerId) {
    if (pointerId == null) return
    if (typeof this.viewportTarget.setPointerCapture !== "function") return

    this.viewportTarget.setPointerCapture(pointerId)
  }

  #commitPointerDrag(event) {
    this.pointerDragCommitted = true
    this.#captureSwipePointer(event.pointerId)
    if (event.pointerType === "mouse") {
      this.viewportTarget.classList.add("cursor-grabbing")
    }
  }

  #exposeApi() {
    this.element.flatPackCarousel = {
      next: () => this.next(),
      prev: () => this.prev(),
      goTo: (index) => this.to(index),
      to: (index) => this.to(index),
      play: () => this.play(),
      pause: () => this.pause(),
      stop: () => this.stop(),
      refresh: () => this.refresh()
    }
  }

  #updateLightboxToggle() {
    if (!this.hasLightboxToggleTarget) {
      return
    }

    const activeSlide = this.slideTargets[this.currentIndex]
    const canOpenLightbox = activeSlide?.dataset?.lightboxEnabled === "true" && Boolean(activeSlide?.dataset?.lightboxSrc)

    this.lightboxToggleTarget.hidden = !canOpenLightbox

    if (!canOpenLightbox && this.isLightboxOpen) {
      this.closeLightbox()
      this.isLightboxOpen = false
      this.pauseReasons.delete("lightbox")
      this.#toggleAutoplay(false)
    }
  }

  #onLightboxClose(event) {
    if (event.detail?.group !== this.element.dataset.flatPackLightboxGroup) return

    this.isLightboxOpen = false
    this.pauseReasons.delete("lightbox")
    this.#toggleAutoplay(false)
    this.#dispatch("carousel:lightbox-close", { index: this.currentIndex })
  }
}
