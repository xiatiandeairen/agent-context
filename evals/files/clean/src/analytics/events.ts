export interface CheckoutViewed { cart_total: number; item_count: number; coupon_used: boolean }

export function trackCheckoutViewed(event: CheckoutViewed): void {
  navigator.sendBeacon("/analytics/checkout_viewed", JSON.stringify(event));
}
