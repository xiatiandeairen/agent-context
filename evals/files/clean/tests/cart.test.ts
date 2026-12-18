import { beforeEach, expect, test } from "vitest";
import { createPinia, setActivePinia } from "pinia";
import { useCartStore } from "../src/stores/cart";

beforeEach(() => {
  localStorage.clear();
  setActivePinia(createPinia());
});

test("addItem adds one line", () => {
  const cart = useCartStore();
  cart.addItem({ id: "a", qty: 1, price: 10 });
  expect(cart.items.length).toBe(1);
});
