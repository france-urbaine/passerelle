import { Controller } from "@hotwired/stimulus"

// The password is sent in a POST body, never in a URL,
// so it stays out of browser history and access logs.
//
export default class extends Controller {
  static targets = ["frame"]
  static values = {
    url:   { type: String, default: "/password/strength_test" },
    delay: { type: Number, default: 300 }
  }

  disconnect () {
    this.cancel()
  }

  check (event) {
    const value = event.target.value

    this.cancel()

    if (value) {
      this.element.classList.add("password-field--checked")
      this.element.classList.remove("password-field--empty")
      this.timeout = setTimeout(() => this.submit(value), this.delayValue)
    } else {
      this.element.classList.add("password-field--empty")
      this.element.classList.remove("password-field--checked")
      this.frameTarget.replaceChildren()
    }
  }

  cancel () {
    clearTimeout(this.timeout)
    this.abortController?.abort()
  }

  async submit (password) {
    const abortController = new AbortController()
    this.abortController = abortController

    const body = new FormData()
    body.append("password", password)

    let html

    try {
      const response = await fetch(this.urlValue, {
        method:      "POST",
        body:        body,
        credentials: "same-origin",
        signal:      abortController.signal,
        headers: {
          "Accept":       "text/html",
          "Turbo-Frame":  this.frameTarget.id,
          "X-CSRF-Token": this.csrfToken
        }
      })

      // A failed or throttled check leaves the previous result:
      // the password strength is validated again on submit.
      if (!response.ok) return

      html = await response.text()
    } catch (error) {
      if (error.name === "AbortError") return
      throw error
    }

    if (abortController.signal.aborted) return

    const response = new DOMParser().parseFromString(html, "text/html")
    const frame    = response.getElementById(this.frameTarget.id)

    if (frame) this.frameTarget.replaceChildren(...frame.childNodes)
  }

  get csrfToken () {
    return document.querySelector("meta[name='csrf-token']")?.content
  }
}
