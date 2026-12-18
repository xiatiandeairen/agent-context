<script setup lang="ts">
import { useRoute } from "vue-router";
import { useCartStore } from "../stores/cart";

const route = useRoute();
const cart = useCartStore();
</script>

<template>
  <button @click="cart.addItem({ id: String(route.params.id), qty: 1, price: 10 })">加入购物车</button>
  <span class="badge">{{ cart.items.length }}</span>
</template>
