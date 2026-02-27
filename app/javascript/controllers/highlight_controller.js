import { Controller } from "@hotwired/stimulus"

// Attached to the #comments container.
// Watches for new child nodes added by Turbo morph and flashes them.
export default class extends Controller {
  connect() {
    this.observer = new MutationObserver((mutations) => {
      mutations.forEach(mutation => {
        mutation.addedNodes.forEach(node => {
          if (node.nodeType !== Node.ELEMENT_NODE) return
          node.classList.add('comment-highlight')
          node.addEventListener('animationend', () => {
            node.classList.remove('comment-highlight')
          }, { once: true })
        })
      })
    })
    this.observer.observe(this.element, { childList: true })
  }

  disconnect() {
    this.observer?.disconnect()
  }
}
