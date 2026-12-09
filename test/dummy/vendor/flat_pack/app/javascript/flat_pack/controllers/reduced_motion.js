const QUERY = "(prefers-reduced-motion: reduce)"
const DURATION_MS = {
  fast: 150,
  base: 200,
  slow: 300
}
const OVERLAY_OFFSET_PX = 4
const overlayHideTimeouts = new WeakMap()

export function prefersReducedMotion() {
  return Boolean(globalThis.matchMedia?.(QUERY).matches)
}

export function motionDuration(token = "slow") {
  if (prefersReducedMotion()) return 0

  return readDurationToken(token)
}

export function motionTokenMs(token = "slow") {
  if (prefersReducedMotion()) return 0

  const fallback = DURATION_MS[token] ?? DURATION_MS.slow
  return readDurationProperty(`--motion-duration-${token}`, fallback)
}

// One in-view trigger for reveals and numbers. The callback runs once,
// after two frames, so the first paint can stay blank.
export function observeOnce(element, onEnter) {
  let armed = false
  let waiting = false
  let stopped = false
  const observer = new IntersectionObserver((entries) => {
    if (stopped) return
    if (!entries.some((entry) => entry.isIntersecting)) return

    if (armed) finish()
    else waiting = true
  })
  observer.observe(element)

  requestAnimationFrame(() => {
    requestAnimationFrame(() => {
      if (stopped) return

      armed = true
      if (waiting) finish()
    })
  })

  function finish() {
    if (stopped) return

    stopped = true
    observer.disconnect()
    onEnter()
  }

  return () => {
    stopped = true
    observer.disconnect()
  }
}

export function motionTransition(properties, { duration = "base", easing = "standard" } = {}) {
  const list = Array.isArray(properties)
    ? properties
    : String(properties).split(",").map((property) => property.trim()).filter(Boolean)

  return list
    .map((property) => `${property} var(--duration-${duration}) var(--easing-${easing})`)
    .join(", ")
}

export function overlayOrigin(placement) {
  switch (placement) {
    case "top":
      return "bottom center"
    case "bottom":
      return "top center"
    case "left":
      return "right center"
    case "right":
      return "left center"
    default:
      return "top center"
  }
}

export function overlayEnterOffset(placement) {
  switch (placement) {
    case "top":
      return `translateY(${OVERLAY_OFFSET_PX}px)`
    case "bottom":
      return `translateY(-${OVERLAY_OFFSET_PX}px)`
    case "left":
      return `translateX(${OVERLAY_OFFSET_PX}px)`
    case "right":
      return `translateX(-${OVERLAY_OFFSET_PX}px)`
    default:
      return `translateY(-${OVERLAY_OFFSET_PX}px)`
  }
}

export function cancelOverlayHide(element) {
  if (!element) return false

  const timeoutId = overlayHideTimeouts.get(element)
  if (timeoutId == null) return false

  globalThis.clearTimeout(timeoutId)
  overlayHideTimeouts.delete(element)
  return true
}

export function playOverlayEnter(element, { placement = "bottom", interrupt = false, beforeAnimate } = {}) {
  const resume = interrupt || cancelOverlayHide(element)
  element.classList.remove("hidden")

  const resolvePlacement = () => {
    const returned = beforeAnimate?.()
    return typeof returned === "string" ? returned : placement
  }

  if (!resume) {
    element.style.transition = "none"
    element.style.opacity = "0"
    element.style.transform = "none"
    const motionPlacement = resolvePlacement()
    element.style.transformOrigin = overlayOrigin(motionPlacement)
    void element.offsetHeight

    if (!prefersReducedMotion()) {
      element.style.transform = overlayEnterOffset(motionPlacement)
      void element.offsetHeight
    }
  } else {
    resolvePlacement()
  }

  element.style.transition = motionTransition(
    ["opacity", "transform"],
    { duration: "base", easing: "enter" }
  )

  requestAnimationFrame(() => {
    element.style.opacity = "1"
    element.style.transform = "none"
  })
}

export function playOverlayExit(element, { placement = "bottom", onHidden } = {}) {
  cancelOverlayHide(element)
  element.style.transition = motionTransition(
    ["opacity", "transform"],
    { duration: "base", easing: "exit" }
  )
  element.style.opacity = "0"
  element.style.transform = prefersReducedMotion() ? "none" : overlayEnterOffset(placement)

  const timeoutId = globalThis.setTimeout(() => {
    overlayHideTimeouts.delete(element)
    element.classList.add("hidden")
    onHidden?.()
  }, motionDuration("base"))
  overlayHideTimeouts.set(element, timeoutId)
  return timeoutId
}

export function playCollapseExit(element, { axis = "both", onHidden } = {}) {
  cancelOverlayHide(element)

  if (prefersReducedMotion()) {
    const timeoutId = globalThis.setTimeout(() => {
      overlayHideTimeouts.delete(element)
      onHidden?.()
    }, 0)
    overlayHideTimeouts.set(element, timeoutId)
    return timeoutId
  }

  const collapseInline = axis !== "block"
  element.style.overflow = "hidden"
  element.style.boxSizing = "border-box"
  element.style.height = `${element.offsetHeight}px`
  if (collapseInline) {
    element.style.width = `${element.offsetWidth}px`
  }
  void element.offsetHeight

  const properties = ["opacity", "height", "margin-top", "margin-bottom", "padding-top", "padding-bottom"]
  if (collapseInline) {
    properties.push("width", "margin-left", "margin-right", "padding-left", "padding-right")
  }

  element.style.transition = motionTransition(properties, { duration: "slow", easing: "exit" })
  element.style.opacity = "0"
  element.style.height = "0px"
  element.style.marginTop = "0"
  element.style.marginBottom = "0"
  element.style.paddingTop = "0"
  element.style.paddingBottom = "0"
  if (collapseInline) {
    element.style.width = "0px"
    element.style.marginLeft = "0"
    element.style.marginRight = "0"
    element.style.paddingLeft = "0"
    element.style.paddingRight = "0"
  }

  const timeoutId = globalThis.setTimeout(() => {
    overlayHideTimeouts.delete(element)
    onHidden?.()
  }, motionDuration("slow"))
  overlayHideTimeouts.set(element, timeoutId)
  return timeoutId
}

function readDurationToken(token) {
  const fallback = DURATION_MS[token] ?? DURATION_MS.slow
  return readDurationProperty(`--duration-${token}`, fallback)
}

function readDurationProperty(property, fallback) {
  if (typeof document === "undefined" || !document.documentElement) {
    return fallback
  }

  const raw = getComputedStyle(document.documentElement).getPropertyValue(property).trim()
  if (!raw) return fallback

  const value = Number.parseFloat(raw)
  if (Number.isNaN(value)) return fallback
  if (raw.endsWith("ms")) return value
  if (raw.endsWith("s")) return value * 1000

  return value
}
