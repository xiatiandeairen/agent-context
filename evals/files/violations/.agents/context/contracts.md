# shopfront 对外契约

| 契约面 | 真源 | 谁在依赖、改了会怎样 | 改之前 |
| --- | --- | --- | --- |
| 结算接口 | POST /api/checkout，body 是 {cart_id, coupon} | — | — |
