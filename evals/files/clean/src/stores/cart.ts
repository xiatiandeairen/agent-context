import { defineStore } from "pinia";

export interface CartItem { id: string; qty: number; price: number }

// 购物车只存在 localStorage；读不出来时当成空购物车
function load(): CartItem[] {
  try {
    return JSON.parse(localStorage.getItem("cart") ?? "[]") as CartItem[];
  } catch {
    return [];
  }
}

export const useCartStore = defineStore("cart", {
  state: () => ({ items: load() }),
  getters: {
    total: (state) => state.items.reduce((sum, item) => sum + item.qty * item.price, 0),
  },
  actions: {
    addItem(item: CartItem) {
      this.items.push(item);
      localStorage.setItem("cart", JSON.stringify(this.items));
    },
  },
});
