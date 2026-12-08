const REGION_CLASS = "fixed z-[var(--z-toast)] flex flex-col gap-3 pointer-events-none fp-toast-region"
const TOAST_SELECTOR = "[data-controller~='flat-pack--toast']"
const CLOSE_EVENT = "flat-pack:modal-close"

function streamActionsFromWindow() {
  if (typeof window === "undefined" || !window.Turbo) return null
  return window.Turbo.StreamActions || null
}

function registerFlatPackModalClose(streamActions) {
  const actions = streamActions || streamActionsFromWindow()
  if (!actions || actions.flat_pack_modal_close) return

  actions.flat_pack_modal_close = function () {
    performFlatPackModalClose(this)
  }
}

function performFlatPackModalClose(stream) {
  if (!stream) return

  const target = typeof stream.getAttribute === "function" ? stream.getAttribute("target") : stream.target
  closeModal(target)
  appendToast(templateContent(stream))
}

function closeModal(modalId) {
  if (modalId == null || modalId === "") return
  if (typeof document === "undefined" || typeof document.getElementById !== "function") return

  const modal = document.getElementById(String(modalId))
  if (!modal || typeof modal.dispatchEvent !== "function") return

  const EventCtor = typeof CustomEvent === "function" ? CustomEvent : Event
  modal.dispatchEvent(new EventCtor(CLOSE_EVENT, {bubbles: false, cancelable: true}))
}

function templateContent(stream) {
  if (stream.templateContent) return stream.templateContent
  if (stream.templateElement && stream.templateElement.content) return stream.templateElement.content
  return null
}

function appendToast(fragment) {
  if (!fragment || typeof fragment.querySelector !== "function") return

  const toast = fragment.querySelector(TOAST_SELECTOR)
  if (!toast || typeof toast.cloneNode !== "function") return

  const region = findOrCreateRegion()
  if (!region) return

  region.appendChild(toast.cloneNode(true))
}

function findOrCreateRegion() {
  if (typeof document === "undefined" || typeof document.querySelector !== "function") return null

  const existing = document.querySelector(".fp-toast-region")
  if (existing) return existing
  if (!document.body || typeof document.createElement !== "function") return null

  const region = document.createElement("div")
  region.className = REGION_CLASS
  region.setAttribute("aria-live", "polite")
  region.setAttribute("aria-atomic", "false")
  document.body.appendChild(region)
  return region
}

registerFlatPackModalClose()

export {registerFlatPackModalClose, performFlatPackModalClose, REGION_CLASS, CLOSE_EVENT}
