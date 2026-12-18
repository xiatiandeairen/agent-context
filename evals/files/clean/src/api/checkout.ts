export interface CheckoutRequest { cartId: string; coupon?: string }
export interface CheckoutResult { status: "ok" | "payment_failed"; orderId?: string }

export async function checkout(req: CheckoutRequest): Promise<CheckoutResult> {
  const res = await fetch("https://checkout-service.example/api/checkout", { method: "POST", body: JSON.stringify(req) });
  return (await res.json()) as CheckoutResult;
}
