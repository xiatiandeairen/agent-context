<script setup lang="ts">
import { useCartStore } from "../stores/cart";

const cart = useCartStore();
</script>

<template>
  <div v-for="item in cart.items" :key="item.id">{{ item.id }} × {{ item.qty }}</div>
  <RouterLink to="/checkout">去结算</RouterLink>
</template>
