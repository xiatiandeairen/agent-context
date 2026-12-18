<script setup lang="ts">
import { useRoute } from "vue-router";

const route = useRoute();
</script>

<template>
  <p>订单 {{ route.params.id }} 已提交</p>
</template>
