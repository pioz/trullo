import { Controller } from "@hotwired/stimulus"
import Sortable from "sortablejs"

export default class extends Controller {
  static values = { projectId: Number }
  static targets = ["column"]

  initialize() {
    this.sortables = new Map()
  }

  disconnect() {
    this.sortables.forEach(s => s.destroy())
    this.sortables.clear()
  }

  // Called by Stimulus whenever a column target is added to the DOM
  // (initial load AND after every Turbo Stream replace).
  columnTargetConnected(column) {
    this.initSortable(column)
  }

  // Called by Stimulus whenever a column target is removed from the DOM.
  columnTargetDisconnected(column) {
    const sortable = this.sortables.get(column)
    if (sortable) {
      sortable.destroy()
      this.sortables.delete(column)
    }
  }

  initSortable(column) {
    const statusOrder = { todo: 0, in_progress: 1, done: 2 }

    // Replace browser ghost with a clean clone (no hover ring).
    // Must be registered before Sortable.create so it fires first.
    column.addEventListener('dragstart', (e) => {
      const card = e.target.closest('[data-task-id]')
      if (!card) return

      const rect = card.getBoundingClientRect()
      const clone = card.cloneNode(true)

      // Strip Tailwind hover-ring classes so the snapshot is clean
      clone.classList.remove(
        'hover:ring-2',
        'hover:ring-latte-mauve',
        'dark:hover:ring-macchiato-mauve',
        'transition-all'
      )
      clone.classList.add('task-dragging')
      clone.style.cssText = `position:fixed;top:-9999px;left:-9999px;width:${rect.width}px;pointer-events:none;`

      document.body.appendChild(clone)
      e.dataTransfer.setDragImage(clone, e.clientX - rect.left, e.clientY - rect.top)
      requestAnimationFrame(() => clone.remove())
    })

    const sortable = Sortable.create(column, {
      group: {
        name: "tasks",
        put: (to, _from, dragEl) => {
          const targetStatus = to.el.dataset.status
          const sourceStatus = dragEl.dataset.taskStatus
          // Only allow forward movement
          return statusOrder[targetStatus] > statusOrder[sourceStatus]
        }
      },
      animation: 150,
      ghostClass: "task-ghost",
      onStart: () => document.body.classList.add("is-dragging"),
      onEnd: (event) => {
        document.body.classList.remove("is-dragging")
        this.handleDrop(event)
      }
    })

    this.sortables.set(column, sortable)
  }

  handleDrop(event) {
    const taskId = event.item.dataset.taskId
    const newStatus = event.to.dataset.status
    const newPosition = event.newIndex

    // Update visual status attribute so future drag checks work
    event.item.dataset.taskStatus = newStatus

    const url = `/projects/${this.projectIdValue}/tasks/${taskId}/move`
    const token = document.querySelector("meta[name='csrf-token']").content

    fetch(url, {
      method: "PATCH",
      headers: {
        "Content-Type": "application/json",
        "X-CSRF-Token": token,
        "Accept": "text/vnd.turbo-stream.html"
      },
      body: JSON.stringify({ status: newStatus, position: newPosition })
    })
      .then(response => {
        if (response.ok && response.headers.get("content-type")?.includes("turbo-stream")) {
          return response.text().then(html => {
            window.Turbo.session.receivedMessageFromStream(html)
          })
        }
      })
      .catch(error => console.error("Move failed:", error))
  }
}
