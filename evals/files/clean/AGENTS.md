# shopfront

浏览器里的店面页面。

## 职责范围
shopfront 只管浏览器里的店面页面；下单、支付、库存由 checkout-service 负责，页面只调它的接口（`src/api/checkout.ts`）。
- 负责：商品页、购物车、结算页、订单页的展示和交互
- 不负责：支付失败重试：归 checkout-service，页面只展示它返回的状态

## 完成标准
`npm run check` 全绿才算完成。

## 硬约束
- 类型都写具体类型（由 `npm run lint` 的 `no-explicit-any` 兜底）

## 决策偏好
- 首屏速度优先于动效：新增动画不能让首屏 LCP 变慢（店面转化对首屏最敏感）

## 先问人
- 升级 Vue 大版本前（第三方组件要逐个评估兼容）

## 做什么读什么
| 任务 | 读 |
| --- | --- |
| 出方案、加机制、改架构，或决定不做某事 | `.agents/context/decisions.md` |
| 改对外命令、输出、数据格式，或判断一处改动算不算契约变化 | `.agents/context/contracts.md` |
| 定验收、判断改动影响哪些使用场景 | `.agents/context/scenarios.md` |
