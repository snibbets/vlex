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
    // multi-select: toggle
    li.classList.toggle("selected")
    this.updateButtons()
  }

  toggleUser(event) {
    const li = event.target.closest(".user-item")
    if (!li) return
    li.classList.toggle("selected")
    this.updateButtons()
  }

  selectedProducts() { return Array.from(this.productsTarget.querySelectorAll(".product-item.selected")) }
  selectedProduct() { return this.selectedProducts()[0] }
  selectedUserEls() { return Array.from(this.usersTarget.querySelectorAll(".user-item.selected")) }

  updateButtons() {
    const products = this.selectedProducts()
    const users = this.selectedUserEls()
    const availablePerProduct = products.map(p => this.availableLicenses(p))
    const anyOver = products.some(p => users.length > this.availableLicenses(p))

    if (anyOver) {
      const msgs = products.filter(p => users.length > this.availableLicenses(p)).map(p => {
        const avail = this.availableLicenses(p)
        return `${p.querySelector('.name').textContent}: only ${avail} license${avail === 1 ? '' : 's'} remaining`
      })
      this.showValidation(`Cannot assign for: ${msgs.join(' | ')}`)
    } else {
      this.clearValidation()
    }

    const productsReady = products.length > 0 && !anyOver && users.length > 0 && availablePerProduct.some(av => av > 0)
    this.assignBtnTarget.disabled = !productsReady
    this.unassignBtnTarget.disabled = !(products.length && users.length)
    this.assignBtnTarget.textContent = products.length > 1 ? "Assign Licenses" : "Assign"
    this.unassignBtnTarget.textContent = products.length > 1 ? "Unassign Licenses" : "Unassign"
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
    const products = this.selectedProducts()
    const users = this.selectedUserEls()
    if (!products.length || !users.length) return
    const anyOver = products.some(p => users.length > this.availableLicenses(p))
    if (anyOver) return
    if (products.length === 1) {
      this.submitForm("bulk_assign", "POST", products[0].dataset.productId, users.map(u => u.dataset.userId))
    } else {
      this.submitMultiForm("bulk_multi_assign", "POST", products.map(p => p.dataset.productId), users.map(u => u.dataset.userId))
    }
  }

  unassign(event) {
    event.preventDefault()
    const products = this.selectedProducts()
    const users = this.selectedUserEls()
    if (!products.length || !users.length) return
    if (products.length === 1) {
      this.submitForm("bulk_unassign", "DELETE", products[0].dataset.productId, users.map(u => u.dataset.userId))
    } else {
      this.submitMultiForm("bulk_multi_unassign", "DELETE", products.map(p => p.dataset.productId), users.map(u => u.dataset.userId))
    }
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

  submitMultiForm(actionSuffix, method, productIds, userIds) {
    const form = document.createElement("form")
    form.method = "POST"
    form.action = `${window.location.pathname}/${actionSuffix}`
    const token = document.querySelector('meta[name="csrf-token"]').content
    form.innerHTML = `<input type='hidden' name='authenticity_token' value='${token}'>`
    if (method === "DELETE") form.innerHTML += `<input type='hidden' name='_method' value='delete'>`
    productIds.forEach(id => form.innerHTML += `<input type='hidden' name='product_ids[]' value='${id}'>`)
    userIds.forEach(id => form.innerHTML += `<input type='hidden' name='user_ids[]' value='${id}'>`)
    document.body.appendChild(form)
    form.submit()
  }
}
