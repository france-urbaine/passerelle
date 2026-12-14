import { Controller } from "@hotwired/stimulus"

// Turbo parses the pages it fetches with scripting disabled: the content of
// a <noscript> becomes live markup (e.g. required form fields) once inserted.
//
// A Stimulus controller removes it however it reaches the page (full load,
// Turbo visit, frame, stream or morph), without an inline script that the
// Content Security Policy would have to allow.
//
export default class NoscriptController extends Controller {
  connect () {
    this.element.remove()
  }
}
