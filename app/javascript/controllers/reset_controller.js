import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  submitOnShiftEnter(event) {
    if (event.key !== 'Enter' || !event.shiftKey) return
    event.preventDefault()
    this.element.requestSubmit()
  }

  reset(event) {
    if (!event.detail.success) return

    this.element.reset()

    const editor = this.element.querySelector('trix-editor')
    if (editor) editor.editor.loadHTML('')
  }
}
