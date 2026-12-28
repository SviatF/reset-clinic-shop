import { NextResponse } from "next/server";
import type { OrderRecord } from "@/lib/commerce-types";
import { appendActivity, mutateOrders, mutateProducts, readOrders } from "@/lib/commerce-json";
import { jsonStoreWriteConfigured } from "@/lib/json-store";
import { verifyMonoWebhook } from "@/lib/mono";
import { isCertificateSlug } from "@/lib/certificate-products";
import { queueOrderTelegram } from "@/lib/telegram-orders";

export const runtime = "nodejs";
export const dynamic = "force-dynamic";

function orderStatus(paymentStatus: string): OrderRecord["status"] {
  if (paymentStatus === "success") return "paid";
  if (paymentStatus === "reversed") return "refunded";
  if (paymentStatus === "failure" || paymentStatus === "expired") return "cancelled";
  return "awaiting_payment";
}

async function decrementStock(order: OrderRecord) {
  if (order.stock_decremented) return;
  const physicalProducts = order.items.filter(line => !isCertificateSlug(line.slug));
  if (physicalProducts.length) await mutateProducts(`Order ${order.order_number}: decrement stock`, (products) => products.map((product) => {
    const lines = physicalProducts.filter(item => item.product_id === product.id || item.slug === product.slug);
    if (!lines.length || !product.track_stock) return product;
    const baseQty = lines.filter(line => line.slug === product.slug).reduce((sum,line) => sum + line.quantity, 0);
    const volumes = product.volumes?.map(volume => {
      const qty = lines.filter(line => line.slug === `${product.slug}~vol~${volume.ml}`).reduce((sum,line) => sum + line.quantity, 0);
      return { ...volume, stock_quantity: Math.max(0, volume.stock_quantity - qty) };
    });
    return { ...product, ...(volumes ? {volumes} : {}), stock_quantity: Math.max(0, Number(product.stock_quantity || 0) - baseQty), updated_at: new Date().toISOString() };
  }));
  await mutateOrders(`Order ${order.order_number}: mark stock`, (orders) => orders.map((item) => item.id === order.id ? { ...item, stock_decremented: true, updated_at: new Date().toISOString() } : item));
  for (const line of physicalProducts) await appendActivity({ event_type: "stock_decremented", entity_type: "product", entity_id: line.product_id, title: `Stock списано: ${line.name} · ${line.quantity} шт.`, metadata: { orderId: order.id, quantity: line.quantity } });
}

export async function POST(request: Request) {
  const rawBody = await request.text();
  const signature = request.headers.get("x-sign") || "";
  if (!(await verifyMonoWebhook(rawBody, signature))) return NextResponse.json({ error: "Invalid mono webhook signature" }, { status: 401 });
  try {
    const payload = JSON.parse(rawBody) as { invoiceId?: string; status?: string; amount?: number; finalAmount?: number; modifiedDate?: string; reference?: string; paymentInfo?: unknown };
    if (!payload.invoiceId || !payload.status) return NextResponse.json({ ok: true });
    if (!jsonStoreWriteConfigured()) {
      // Never acknowledge a payment notification without durable persistence.
      // A 5xx response allows Monobank to retry it.
      console.error("Mono webhook persistence is not configured");
      return NextResponse.json({ error: "Order persistence unavailable" }, { status: 503 });
    }
    const before = (await readOrders()).find((item) => item.invoice_id === payload.invoiceId);
    if (!before) return NextResponse.json({ ok: true });
    // Validate a successful charge against the persisted invoice before accepting it.
    // Bank amounts use integer minor units; we never trust a browser-entered price.
    if (payload.status === "success") {
      const expected=Math.round(Number(before.total)*100);
      if (!Number.isFinite(payload.amount) || payload.amount!==expected) {
        console.error("Signed Mono payment amount differs from order",before.order_number);
        return NextResponse.json({error:"Payment amount mismatch"},{status:409});
      }
    }
    const nextOrders = await mutateOrders(`Payment ${before.order_number}: ${payload.status}`, (orders) => orders.map((order) => {
      if(order.id !== before.id)return order;
      // Repeat or out-of-order callbacks must never undo a successful payment.
      if(order.payment_status==="reversed" ||
         (order.payment_status==="success" && payload.status!=="reversed"))return order;
      return {
        ...order,
        payment_status: payload.status!,
        status: orderStatus(payload.status!),
        mono_payload: payload as Record<string, unknown>,
        paid_at: payload.status === "success" ? payload.modifiedDate || order.paid_at || new Date().toISOString() : order.paid_at,
        updated_at: new Date().toISOString(),
      } as OrderRecord;
    }));
    const updated = nextOrders.find((item) => item.id === before.id);
    if (!updated) return NextResponse.json({ ok: true });
    // Signed Mono webhook is authoritative. Ignore duplicate webhook statuses.
    if (before.payment_status !== updated.payment_status) {
      const event = payload.status === "success" ? "paid"
        : payload.status === "reversed" ? "refunded"
        : payload.status === "failure" || payload.status === "expired" ? "cancelled"
        : null;
      if (event) await queueOrderTelegram(updated,event);
    }
    try {
      await appendActivity({ event_type: `payment_${payload.status}`, entity_type: "order", entity_id: updated.id, title: `Оплата ${updated.order_number}: ${payload.status}`, metadata: { invoiceId: payload.invoiceId, amount: (payload.finalAmount || payload.amount || 0) / 100 } });
    } catch (auditError) {
      console.error("Mono audit event failed",auditError instanceof Error?auditError.name:"UNKNOWN");
    }
    if (payload.status === "success" && !updated.stock_decremented) await decrementStock(updated);
  } catch (error) {
    console.error("mono webhook processing error", error);
    return NextResponse.json({ error: "Invalid webhook payload" }, { status: 400 });
  }
  return NextResponse.json({ ok: true });
}
