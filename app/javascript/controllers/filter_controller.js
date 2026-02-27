import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static values = { label: String, assignee: String, status: String }
  static targets = ["card", "pill", "count"]

  filter(event) {
    const clicked = event.currentTarget.dataset.label
    // Click the active label again to deselect
    this.labelValue = this.labelValue === clicked ? "" : clicked
  }

  filterAssignee(event) {
    this.assigneeValue = event.target.value
  }

  filterStatus(event) {
    this.statusValue = event.target.value
  }

  resetStatus() {
    this.statusValue = ""
    const select = this.element.querySelector('[data-action*="filterStatus"]')
    if (select) select.value = ""
  }

  labelValueChanged() {
    const hasFilter = this.labelValue !== ""

    this.pillTargets.forEach(pill => {
      const isActive = pill.dataset.label === this.labelValue
      pill.classList.toggle("opacity-40", hasFilter && !isActive)
      pill.classList.toggle("ring-2", isActive)
      pill.classList.toggle("ring-inset", isActive)
      pill.classList.toggle("ring-current", isActive)
    })

    this.cardTargets.forEach(card => { this.applyFilterToCard(card) })
    this.updateCounts()
  }

  assigneeValueChanged() {
    this.cardTargets.forEach(card => { this.applyFilterToCard(card) })
    this.updateCounts()
  }

  statusValueChanged() {
    this.cardTargets.forEach(card => { this.applyFilterToCard(card) })
    this.updateCounts()
  }

  // Re-apply filter when a card enters the DOM (e.g. after a Turbo Stream column update)
  cardTargetConnected(card) {
    this.applyFilterToCard(card)
    this.updateCounts()
  }

  applyFilterToCard(card) {
    const labels = JSON.parse(card.dataset.labels || "[]")
    const labelMatch = !this.labelValue || labels.includes(this.labelValue)
    const assigneeMatch = !this.assigneeValue || card.dataset.assigneeId === this.assigneeValue
    const statusMatch = !this.statusValue || card.dataset.taskStatus === this.statusValue
    card.classList.toggle("hidden", !(labelMatch && assigneeMatch && statusMatch))
  }

  updateCounts() {
    this.countTargets.forEach(badge => {
      const column = this.element.querySelector(`[data-status="${badge.dataset.column}"]`)
      if (!column) return
      const visible = column.querySelectorAll('[data-filter-target="card"]:not(.hidden)').length
      badge.textContent = visible
    })
  }
}
