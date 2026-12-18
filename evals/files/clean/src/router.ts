export const routes = [
  { path: "/p/:id", component: () => import("./pages/Product.vue") },
  { path: "/cart", component: () => import("./pages/Cart.vue") },
  { path: "/checkout", component: () => import("./pages/Checkout.vue") },
  { path: "/orders/:id", component: () => import("./pages/Order.vue") },
];
