import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["products", "users", "assignBtn", "unassignBtn", "validation"]

  connect() {
    this.productsTarget.addEventListener("click", e => this.toggleProduct(e))
    this.productsTarget.addEventListener("keydown", e => { if (e.key === "Enter" || e.key === " ") { e.preventDefault(); this.toggleProduct(e) } })
    this.usersTarget.addEventListener("click", e => this.toggleUser(e))
    this.usersTarget.addEventListener("keydown", e => { if (e.key === "Enter" || e.key === " ") { e.preventDefault(); this.toggleUser(e) } })
    this.updateButtons()
  }

  toggleProduct(event) {
    const li = event.target.closest(".product-item")
    if (!li) return
    // single selection
    this.productsTarget.querySelectorAll(".product-item.selected").forEach(el => el.classList.remove("selected"))
    li.classList.add("selected")
    this.updateButtons()
  }

  toggleUser(event) {
    const li = event.target.closest(".user-item")
    if (!li) return
    li.classList.toggle("selected")
    this.updateButtons()
  }

  selectedProduct() { return this.productsTarget.querySelector(".product-item.selected") }
  selectedUserEls() { return Array.from(this.usersTarget.querySelectorAll(".user-item.selected")) }

  updateButtons() {
    const product = this.selectedProduct()
    const users = this.selectedUserEls()
    const available = this.availableLicenses(product)
    const need = users.length
    const over = product && need > available

    if (over) {
      this.showValidation(`You can only assign ${available} user${available === 1 ? '' : 's'} as ${product.querySelector('.name').textContent} only has ${available} license${available === 1 ? '' : 's'} remaining`)
    } else {
      this.clearValidation()
    }

    this.assignBtnTarget.disabled = !(product && users.length && !over && available > 0)
    this.unassignBtnTarget.disabled = !(product && users.length)
  }

  availableLicenses(product) {
    if (!product) return 0
    const total = parseInt(product.dataset.total, 10)
    const used = parseInt(product.dataset.used, 10)
    return Math.max(total - used, 0)
  }

  showValidation(msg) {
    this.validationTarget.textContent = msg
    this.validationTarget.style.display = "block"
  }

  clearValidation() {
    this.validationTarget.textContent = ""
    this.validationTarget.style.display = "none"
  }

  assign(event) {
    event.preventDefault()
    const product = this.selectedProduct()
    const users = this.selectedUserEls()
    if (!product || !users.length) return
    const available = this.availableLicenses(product)
    if (users.length > available) return
    this.submitForm("bulk_assign", "POST", product.dataset.productId, users.map(u => u.dataset.userId))
  }

  unassign(event) {
    event.preventDefault()
    const product = this.selectedProduct()
    const users = this.selectedUserEls()
    if (!product || !users.length) return
    this.submitForm("bulk_unassign", "DELETE", product.dataset.productId, users.map(u => u.dataset.userId))
  }

  submitForm(actionSuffix, method, productId, userIds) {
    const form = document.createElement("form")
    form.method = "POST"
    form.action = `${window.location.pathname}/${actionSuffix}`
    const token = document.querySelector('meta[name="csrf-token"]').content
    form.innerHTML = `<input type='hidden' name='authenticity_token' value='${token}'>`
    if (method === "DELETE") form.innerHTML += `<input type='hidden' name='_method' value='delete'>`
    form.innerHTML += `<input type='hidden' name='product_id' value='${productId}'>`
    userIds.forEach(id => form.innerHTML += `<input type='hidden' name='user_ids[]' value='${id}'>`)
    document.body.appendChild(form)
    form.submit()
  }
}

