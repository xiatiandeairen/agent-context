<script setup lang="ts">
import { onMounted, ref } from "vue";
import { useRouter } from "vue-router";
import { checkout } from "../api/checkout";
import { trackCheckoutViewed } from "../analytics/events";
import { useCartStore } from "../stores/cart";

const router = useRouter();
const cart = useCartStore();
const error = ref("");

onMounted(() => trackCheckoutViewed({ cart_total: cart.total, item_count: cart.items.length, coupon_used: false }));

async function submit() {
  const result = await checkout({ cartId: "local" });
  if (result.status === "ok") {
    router.push(`/orders/${result.orderId}`);
  } else {
    error.value = "支付失败，请换一种支付方式"; // 购物车不清空，顾客可以直接重试
  }
}
</script>

<template>
  <p>合计 {{ cart.total }}</p>
  <button @click="submit">提交订单</button>
  <p v-if="error">{{ error }}</p>
</template>
