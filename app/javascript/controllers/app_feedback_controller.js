import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["errorPanel", "errorMessage"]

  connect() {
    this.focusId = null
    this.retryTarget = null

    this.beforeSubmit = this.beforeSubmit.bind(this)
    this.afterSubmit = this.afterSubmit.bind(this)
    this.handleFetchError = this.handleFetchError.bind(this)
    this.handleFrameMissing = this.handleFrameMissing.bind(this)
    this.saveFocus = this.saveFocus.bind(this)
    this.handleFrameLoad = this.handleFrameLoad.bind(this)

    document.addEventListener("turbo:submit-start", this.beforeSubmit)
    document.addEventListener("turbo:submit-end", this.afterSubmit)
    document.addEventListener("turbo:fetch-request-error", this.handleFetchError)
    document.addEventListener("turbo:frame-missing", this.handleFrameMissing)
    document.addEventListener("turbo:before-frame-render", this.saveFocus)
    document.addEventListener("turbo:frame-load", this.handleFrameLoad)
  }

  disconnect() {
    document.removeEventListener("turbo:submit-start", this.beforeSubmit)
    document.removeEventListener("turbo:submit-end", this.afterSubmit)
    document.removeEventListener("turbo:fetch-request-error", this.handleFetchError)
    document.removeEventListener("turbo:frame-missing", this.handleFrameMissing)
    document.removeEventListener("turbo:before-frame-render", this.saveFocus)
    document.removeEventListener("turbo:frame-load", this.handleFrameLoad)
  }

  beforeSubmit(event) {
    const form = event.target
    if (!(form instanceof HTMLFormElement)) return

    this.hideError()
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
    if (!detail.success) {
      const status = detail.fetchResponse?.statusCode
      if (status && status >= 500) {
        this.showError("The server could not complete that request. Please try again.", form)
      } else if (detail.error && this.errorPanelTarget.hidden) {
        this.showError("We could not reach the server. Check your connection and try again.", form)
      }
    }
  }

  handleFetchError(event) {
    event.preventDefault()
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
    this.focusId = active instanceof HTMLElement && active.id && frame.contains(active) ? active.id : null
  }

  handleFrameLoad(event) {
    const frame = event.target
    if (!(frame instanceof HTMLElement) || frame.localName !== "turbo-frame") return

    this.hideError()
    if (!this.focusId) return

    const wanted = this.focusId
    this.focusId = null
    const target = frame.querySelector(`#${CSS.escape(wanted)}`) ||
      frame.querySelector("[data-frame-focus-fallback]")
    if (target instanceof HTMLElement) target.focus({ preventScroll: true })
  }

  requestTarget(element) {
    if (!(element instanceof Element)) return null
    return element.closest("form") || element.closest("turbo-frame") || element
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
  }

  retry() {
    const target = this.retryTarget
    this.hideError()
    if (!target || !target.isConnected) return

    if (target instanceof HTMLFormElement) {
      target.requestSubmit()
    } else if (target.localName === "turbo-frame") {
      const form = target.querySelector("form")
      if (form && !target.src) form.requestSubmit()
      else if (typeof target.reload === "function") target.reload()
    }
  }
}
