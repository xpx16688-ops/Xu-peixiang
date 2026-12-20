import { Controller } from "@hotwired/stimulus"

const FRAME_FALLBACK = "__frame_feedback_fallback__"

export default class extends Controller {
  static targets = ["errorPanel", "errorMessage"]

  connect() {
    this.focusId = null
    this.retryTarget = null
    this.retryUrl = null
    this.lastNavigation = null

    this.beforeSubmit = this.beforeSubmit.bind(this)
    this.afterSubmit = this.afterSubmit.bind(this)
    this.handleFetchResponse = this.handleFetchResponse.bind(this)
    this.handleFetchError = this.handleFetchError.bind(this)
    this.handleFrameMissing = this.handleFrameMissing.bind(this)
    this.saveFocus = this.saveFocus.bind(this)
    this.handleFrameLoad = this.handleFrameLoad.bind(this)
    this.handleStreamRender = this.handleStreamRender.bind(this)
    this.rememberClick = this.rememberClick.bind(this)

    document.addEventListener("turbo:submit-start", this.beforeSubmit)
    document.addEventListener("turbo:submit-end", this.afterSubmit)
    document.addEventListener("turbo:before-fetch-response", this.handleFetchResponse)
    document.addEventListener("turbo:fetch-request-error", this.handleFetchError)
    document.addEventListener("turbo:frame-missing", this.handleFrameMissing)
    document.addEventListener("turbo:before-frame-render", this.saveFocus)
    document.addEventListener("turbo:frame-load", this.handleFrameLoad)
    document.addEventListener("turbo:before-stream-render", this.handleStreamRender)
    document.addEventListener("turbo:click", this.rememberClick)
  }

  disconnect() {
    document.removeEventListener("turbo:submit-start", this.beforeSubmit)
    document.removeEventListener("turbo:submit-end", this.afterSubmit)
    document.removeEventListener("turbo:before-fetch-response", this.handleFetchResponse)
    document.removeEventListener("turbo:fetch-request-error", this.handleFetchError)
    document.removeEventListener("turbo:frame-missing", this.handleFrameMissing)
    document.removeEventListener("turbo:before-frame-render", this.saveFocus)
    document.removeEventListener("turbo:frame-load", this.handleFrameLoad)
    document.removeEventListener("turbo:before-stream-render", this.handleStreamRender)
    document.removeEventListener("turbo:click", this.rememberClick)
  }

  beforeSubmit(event) {
    const form = event.target
    if (!(form instanceof HTMLFormElement)) return

    this.hideError()
    this.lastNavigation = null
    form.querySelectorAll("button[type='submit'], button:not([type]), input[type='submit']").forEach((button) => {
      if (button.disabled) return
      button.disabled = true
      button.dataset.feedbackDisabled = "true"
    })
  }

  afterSubmit(event) {
    const form = event.target
    if (!(form instanceof HTMLFormElement)) return

    form.querySelectorAll("button[data-feedback-disabled]").forEach((button) => {
      button.disabled = false
      delete button.dataset.feedbackDisabled
    })

    const detail = event.detail || {}
    if (!detail.success && detail.error && this.errorPanelTarget.hidden) {
      this.showError("We could not reach the server. Check your connection and try again.", form)
    }
  }

  handleFetchResponse(event) {
    const response = event.detail?.fetchResponse
    if (!response || response.statusCode < 500) return

    event.preventDefault()
    const target = this.requestTarget(event.target)
    if (!target) this.retryUrl = this.lastNavigation?.url || null
    this.showError(
      "The server could not complete that request. Please try again.",
      target
    )
  }

  handleFetchError(event) {
    event.preventDefault()
    this.retryUrl = event.detail?.request?.url || null
    this.showError(
      "We could not reach the server. Check your connection and try again.",
      this.requestTarget(event.target)
    )
  }

  handleFrameMissing(event) {
    const frame = event.target
    if (!(frame instanceof HTMLElement) || frame.localName !== "turbo-frame") return

    event.preventDefault()
    this.showError("This section could not be loaded. Please try again.", frame)
  }

  saveFocus(event) {
    const frame = event.target
    if (!(frame instanceof HTMLElement) || frame.localName !== "turbo-frame") return

    const active = document.activeElement
    if (active instanceof HTMLElement && frame.contains(active)) {
      this.focusId = active.id || FRAME_FALLBACK
    } else if (this.focusId !== FRAME_FALLBACK) {
      this.focusId = null
    }
  }

  handleFrameLoad(event) {
    const frame = event.target
    if (!(frame instanceof HTMLElement) || frame.localName !== "turbo-frame") return

    this.hideError()
    if (!this.focusId) return

    const wanted = this.focusId
    this.focusId = null
    const target = wanted === FRAME_FALLBACK ? null : frame.querySelector(`#${CSS.escape(wanted)}`)
    const focusTarget = target instanceof HTMLElement
      ? target
      : frame.querySelector("[data-frame-focus-fallback]")
    if (focusTarget instanceof HTMLElement) focusTarget.focus({ preventScroll: true })
  }

  handleStreamRender(event) {
    const stream = event.target
    if (!(stream instanceof HTMLElement) || stream.localName !== "turbo-stream") return
    if (stream.getAttribute("action") !== "replace") return

    const targetId = stream.getAttribute("target")
    if (!targetId || !targetId.startsWith("claim_")) return

    const originalRender = event.detail.render
    event.detail.render = async (streamElement) => {
      await originalRender(streamElement)
      const row = document.getElementById(targetId)
      const fallback = row?.querySelector("[data-stream-focus-fallback]")
      if (fallback instanceof HTMLElement) fallback.focus({ preventScroll: false })
    }
  }

  rememberClick(event) {
    const link = event.target instanceof HTMLAnchorElement
      ? event.target
      : event.target?.closest?.("a")
    if (!link || !link.isConnected) return

    this.lastNavigation = { target: link, url: event.detail?.url || link.href }
  }

  requestTarget(element) {
    if (!(element instanceof Element)) return null
    const target = element.matches("form, a, turbo-frame")
      ? element
      : element.closest("form") || element.closest("turbo-frame") || element
    if ((target.localName === "html" || target.localName === "body") &&
        this.lastNavigation?.target?.isConnected) {
      return this.lastNavigation.target
    }
    return target
  }

  showError(message, target) {
    if (!this.hasErrorPanelTarget || !this.hasErrorMessageTarget) return

    this.retryTarget = target
    this.errorMessageTarget.textContent = message
    this.errorPanelTarget.hidden = false
    this.errorPanelTarget.focus()
  }

  hideError() {
    if (this.hasErrorPanelTarget) this.errorPanelTarget.hidden = true
    this.retryTarget = null
    this.retryUrl = null
  }

  retry() {
    const target = this.retryTarget
    if (!target || !target.isConnected) {
      this.hideError()
      return
    }

    const frame = target instanceof HTMLFormElement
      ? target.closest("turbo-frame")
      : target instanceof HTMLAnchorElement
        ? target.closest("turbo-frame")
        : target.localName === "turbo-frame" ? target : null
    if (frame) this.focusId = FRAME_FALLBACK

    if (target instanceof HTMLFormElement) {
      target.requestSubmit()
    } else if (target instanceof HTMLAnchorElement) {
      target.click()
    } else if (target.localName === "turbo-frame") {
      const form = target.querySelector("form")
      if (form && !target.src) form.requestSubmit()
      else if (typeof target.reload === "function") target.reload()
    } else if (this.retryUrl) {
      window.location.assign(this.retryUrl)
    }
  }
}
