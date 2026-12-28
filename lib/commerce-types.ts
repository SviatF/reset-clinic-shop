export type ProductVolume = { ml: number; price: number; stock_quantity: number; sku: string | null };

export type ProductRecord = {
  volumes?: ProductVolume[];
  id: string;
  slug: string;
  name: string;
  brand: string;
  sku: string | null;
  category: "face" | "body" | "hair" | "other";
  subcategory_slugs?: string[];
  product_line?: string | null;
  status: "draft" | "active" | "archived";
  short_description: string;
  description: string;
  price: number | string;
  /** Final promotional price, when enabled; regular price stays in price. */
  sale_price?: number | null;
  currency: string;
  stock_quantity: number;
  track_stock: boolean;
  /** Merchant-confirmed availability; auto preserves inventory quantity logic. */
  inventory_status?: "auto" | "unknown" | "out_of_stock";
  size: string | null;
  image_url: string | null;
  secondary_image_url: string | null;
  hover_label: string | null;
  hover_title: string | null;
  hover_text: string | null;
  how_to_use: string | null;
  key_ingredients: string[];
  inci: string | null;
  seo_title: string | null;
  seo_description: string | null;
  seo_keywords: string[];
  featured: boolean;
  sort_order: number;
  published_at: string | null;
  created_at: string;
  updated_at: string;
};

export type OrderItemRecord = {
  product_id: string | null;
  slug: string;
  name: string;
  sku: string | null;
  unit_price: number;
  quantity: number;
  line_total: number;
};

/** Optional first/last-touch attribution and GA4 IDs persisted with each checkout. */
export type OrderAttribution = {
  utm_source?: string; utm_medium?: string; utm_campaign?: string;
  utm_content?: string; utm_term?: string;
  gclid?: string; fbclid?: string; gbraid?: string; wbraid?: string;
  landing_page?: string;
  ga4_client_id?: string; ga4_session_id?: string;
  ga4_measurement_id?: string;
};

export type OrderRecord = {
  id: string;
  order_number: string;
  invoice_id: string | null;
  reference: string | null;
  status: "new" | "awaiting_payment" | "paid" | "processing" | "shipped" | "completed" | "cancelled" | "refunded";
  payment_status: string;
  /** Optional for legacy Monobank orders; cash pickup has no invoice. */
  payment_method?: "monobank" | "cash_on_pickup";
  attribution?: OrderAttribution | null;
  customer_name: string;
  phone: string;
  email: string;
  delivery_method: string;
  city: string;
  branch: string;
  comment: string;
  certificate_recipient_email?: string | null;
  certificate_message?: string | null;
  tracking_number: string | null;
  admin_notes: string | null;
  subtotal: number | string;
  shipping: number | string;
  total: number | string;
  currency: string;
  items: OrderItemRecord[];
  mono_payload?: Record<string, unknown> | null;
  stock_decremented?: boolean;
  paid_at: string | null;
  created_at: string;
  updated_at: string;
};

export type ActivityRecord = {
  id: number;
  event_type: string;
  entity_type: string;
  entity_id: string | null;
  title: string;
  metadata: Record<string, unknown>;
  created_at: string;
};
