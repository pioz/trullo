import { Controller } from "@hotwired/stimulus"

const STORAGE_KEY = "trullo-project-view"

export default class extends Controller {
  static targets = ["board", "list", "listOnly", "boardBtn", "listBtn"]
  static values = { current: { type: String, default: "board" } }

  connect() {
    this.currentValue = localStorage.getItem(STORAGE_KEY) || "board"
  }

  showBoard() {
    this.currentValue = "board"
    localStorage.setItem(STORAGE_KEY, "board")
  }

  showList() {
    this.currentValue = "list"
    localStorage.setItem(STORAGE_KEY, "list")
  }

  currentValueChanged() {
    const isList = this.currentValue === "list"
    this.boardTarget.classList.toggle("hidden", isList)
    this.listTarget.classList.toggle("hidden", !isList)
    this.listOnlyTargets.forEach(el => el.classList.toggle("hidden", !isList))
    this.boardBtnTarget.classList.toggle("opacity-40", isList)
    this.listBtnTarget.classList.toggle("opacity-40", !isList)
  }
}
