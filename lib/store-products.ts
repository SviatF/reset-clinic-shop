import "server-only";
import { relatedVolumes, type RelatedVolume } from "@/lib/related-volumes";
import type { ProductRecord, ProductVolume } from "@/lib/commerce-types";
import { readProducts } from "@/lib/commerce-json";
import { productSubcategories } from "@/lib/catalog-taxonomy";
import { productDisplayName, productModelBySlug } from "@/lib/product-display";
import { getProductPricing } from "@/lib/product-pricing";
import { withOneUahTestProduct } from "@/lib/payment-test-product";
export type StoreProduct = {
  id: string | null; slug: string; name: string; brand: string; sku: string | null;
  category: "face" | "body" | "hair" | "other"; subcategories: string[]; productLine: string;
  price: number; originalPrice: number; discountPercent: number; currency: string; stockQuantity: number; trackStock: boolean;
  inventoryStatus?: "auto" | "unknown" | "out_of_stock";
  relatedVolumes?: RelatedVolume[]; volumes: ProductVolume[]; size: string; imageUrl: string | null; secondaryImageUrl: string | null;
  shortDescription: string; description: string; hoverLabel: string;
  hoverTitle: string; hoverText: string; howToUse: string; keyIngredients: string[];
  inci: string; seoTitle: string; seoDescription: string; featured: boolean; updatedAt: string;
};
function mapRecord(row: ProductRecord): StoreProduct {
  const displayName = productDisplayName(row);
  const pricing = getProductPricing(row);
  return {
    id: row.id,
    slug: row.slug,
    name: displayName,
    brand: row.brand,
    sku: row.sku,
    category: row.category,
    subcategories: productSubcategories(row),
    productLine: row.product_line || productModelBySlug(row.slug),
    price: pricing.price,
    originalPrice: pricing.originalPrice,
    discountPercent: pricing.discountPercent,
    currency: row.currency || "UAH",
    stockQuantity: Number(row.stock_quantity || 0),
    trackStock: row.track_stock,
    inventoryStatus: row.inventory_status,
    volumes: row.volumes || [],
    size: row.size || "",
    imageUrl: row.image_url,
    secondaryImageUrl: row.secondary_image_url,
    shortDescription: row.short_description || row.description || "",
    description: row.description || row.short_description || "",
    hoverLabel: row.hover_label || "ПРИЗНАЧЕННЯ",
    hoverTitle: row.hover_title || row.short_description || "Професійний догляд",
    hoverText: row.hover_text || row.size || row.brand,
    howToUse: row.how_to_use || "",
    keyIngredients: row.key_ingredients || [],
    inci: row.inci || "",
    seoTitle: row.seo_title && !row.seo_title.startsWith(row.name) ? row.seo_title : displayName,
    seoDescription: row.seo_description || row.description || row.short_description || "",
    featured: row.featured,
    updatedAt: row.updated_at,
  };
}


export async function getAllProductRecords(){return withOneUahTestProduct(await readProducts());}
export type CatalogQuery = {category?:string;subcategory?:string;brand?:string;featured?:boolean;limit?:number;page?:number;search?:string;line?:string;sort?:"default"|"price-asc"|"price-desc"|"name"};
export async function getStoreProductsPage(options:CatalogQuery={},prefetched?:ProductRecord[]){
  const data=withOneUahTestProduct(prefetched ?? await readProducts());
  const query=(options.search||"").toLocaleLowerCase("uk").trim();
  const filtered=data.filter(row=>row.status==="active")
    .filter(row=>!options.category||row.category===options.category)
    .filter(row=>!options.subcategory||productSubcategories(row).includes(options.subcategory))
    .filter(row=>!options.brand||row.brand.toLocaleLowerCase("uk")===options.brand.toLocaleLowerCase("uk"))
    .filter(row=>!options.line||row.product_line===options.line)
    .filter(row=>options.featured===undefined||row.featured===options.featured)
    .filter(row=>!query||[row.name,productDisplayName(row),row.brand,row.description,row.sku||""].some(v=>v.toLocaleLowerCase("uk").includes(query)));
  if(options.sort==="price-asc")filtered.sort((a,b)=>getProductPricing(a).price-getProductPricing(b).price);
  else if(options.sort==="price-desc")filtered.sort((a,b)=>getProductPricing(b).price-getProductPricing(a).price);
  else if(options.sort==="name")filtered.sort((a,b)=>productDisplayName(a).localeCompare(productDisplayName(b),"uk"));
  else filtered.sort((a,b)=>a.sort_order-b.sort_order||new Date(b.created_at).getTime()-new Date(a.created_at).getTime());
  const limit=Math.max(1,Math.min(500,options.limit||50));
  const pages=Math.max(1,Math.ceil(filtered.length/limit));
  const page=Math.max(1,Math.min(pages,Math.trunc(options.page||1)));
  return {items:filtered.slice((page-1)*limit,page*limit).map(mapRecord),total:filtered.length,page,pages};
}
export async function getStoreProducts(options:CatalogQuery={}){return (await getStoreProductsPage(options)).items;}
export async function getStoreProductBySlug(slug:string){
 const products=withOneUahTestProduct(await readProducts());
 const row=products.find(item=>item.slug===slug&&item.status==="active");
 return row ? {...mapRecord(row), relatedVolumes:relatedVolumes(row,products)} : null;
}
