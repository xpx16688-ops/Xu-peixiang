import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  connect() {
    this.element.noValidate = true
    this.onInput = this.onInput.bind(this)
    this.element.addEventListener("input", this.onInput, true)
    this.element.addEventListener("change", this.onInput, true)
  }

  disconnect() {
    this.element.removeEventListener("input", this.onInput, true)
    this.element.removeEventListener("change", this.onInput, true)
  }

  validate(event) {
    this.clearClientErrors()
    const invalidFields = Array.from(this.element.elements).filter(
      (field) => field.willValidate && !field.checkValidity()
    )
    if (invalidFields.length === 0) return

    invalidFields.forEach((field) => this.showClientError(field))
    event.preventDefault()
    invalidFields[0].focus()
  }

  onInput(event) {
    const field = event.target
    if (!(field instanceof HTMLElement) || !field.dataset.clientInvalid) return

    if (field.checkValidity()) this.clearClientError(field)
    else this.showClientError(field)
  }

  showClientError(field) {
    const wrapper = field.closest(".field") || field.parentElement
    const fieldKey = field.id || field.name
    if (!wrapper || !fieldKey) return

    let error = wrapper.querySelector(`[data-client-error-for="${CSS.escape(fieldKey)}"]`)
    if (!error) {
      error = document.createElement("p")
      error.className = "field__error"
      error.dataset.clientErrorFor = fieldKey
      error.id = `client_${fieldKey}_error`
      wrapper.appendChild(error)
    }

    error.textContent = field.validationMessage
    field.dataset.clientInvalid = "true"
    field.setAttribute("aria-invalid", "true")

    const ids = new Set((field.getAttribute("aria-describedby") || "").split(/\s+/).filter(Boolean))
    ids.add(error.id)
    field.setAttribute("aria-describedby", [...ids].join(" "))
  }

  clearClientErrors() {
    this.element.querySelectorAll("[data-client-error-for]").forEach((error) => {
      const field = this.element.querySelector(`#${CSS.escape(error.dataset.clientErrorFor)}`)
      if (field) this.removeClientError(field, error)
      else error.remove()
    })
  }

  clearClientError(field) {
    const wrapper = field.closest(".field") || field.parentElement
    const error = wrapper?.querySelector(`[data-client-error-for="${CSS.escape(field.id || field.name)}"]`)
    this.removeClientError(field, error)
  }

  removeClientError(field, error) {
    const errorId = error?.id
    error?.remove()
    field.removeAttribute("data-client-invalid")

    if (errorId) {
      const ids = (field.getAttribute("aria-describedby") || "")
        .split(/\s+/)
        .filter((id) => id && id !== errorId)
      if (ids.length > 0) field.setAttribute("aria-describedby", ids.join(" "))
      else field.removeAttribute("aria-describedby")
    }

    const wrapper = field.closest(".field") || field.parentElement
    if (!wrapper?.querySelector("[data-field-error-for]")) field.removeAttribute("aria-invalid")
  }
}
