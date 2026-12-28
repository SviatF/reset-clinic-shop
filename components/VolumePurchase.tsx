"use client";

import { useState } from "react";
import ProductActions from "@/components/ProductActions";
import { getInventoryState } from "@/lib/inventory-state";
import { volumeSlug } from "@/lib/product-volumes";
import type { ProductVolume } from "@/lib/commerce-types";

type Props = {
  item: {slug:string; name:string; brand:string; size:string; price:number; originalPrice:number;
    discountPercent:number; imageUrl:string|null; trackStock:boolean; stockQuantity:number;
    inventoryStatus?:"auto"|"unknown"|"out_of_stock"; volumes:ProductVolume[]};
};

export default function VolumePurchase({item}:Props) {
  const [selected, setSelected] = useState<number | null>(null);
  const volume = item.volumes.find(v=>v.ml===selected);
  const price = volume ? volume.price : item.price;
  const stock = volume ? volume.stock_quantity : item.stockQuantity;
  const inventory = getInventoryState({brand:item.brand,price,track_stock:item.trackStock,stock_quantity:stock,inventory_status:item.inventoryStatus});
  const label = volume ? `${volume.ml} мл` : item.size;
  const onSale = !volume && item.discountPercent > 0;
  return <>
    <div role="group" aria-label="Об’єм товару" style={{marginBottom:16}}>
      <strong>Об’єм</strong>
      <div style={{display:"flex",flexWrap:"wrap",gap:8,marginTop:8}}>
        {[{ml:null,label:item.size || "Основний"}, ...item.volumes.map(v=>({ml:v.ml,label:`${v.ml} мл`}))].map(option=>
          <button key={option.ml ?? "base"} type="button" aria-pressed={selected===option.ml}
            onClick={()=>setSelected(option.ml)}
            style={{border:selected===option.ml?"2px solid currentColor":"1px solid #bbb",borderRadius:8,padding:"10px 16px",background:selected===option.ml?"#eee":"transparent",color:"#222",cursor:"pointer"}}>
            {option.label}
          </button>)}
      </div>
    </div>
    <div className="product-price-row product-price-card product-price-card-light" aria-live="polite">
      <div className="product-price-main"><span className="product-price-label">{onSale?"ЦІНА ЗІ ЗНИЖКОЮ":"ЦІНА"}</span>
        {onSale && <del className="shop-detail-price-before">{item.originalPrice.toFixed(2)} грн</del>}
        <strong className="product-price-number">{price.toFixed(2)} <em>грн</em></strong>
      </div>
      <div className="product-price-side"><span>RESET CLINIC</span><small>{inventory==="available"?"Доступно до замовлення":inventory==="unconfirmed"?"Наявність уточнюється":inventory==="priced_missing"?"Ціна уточнюється":"Немає в наявності"}</small></div>
    </div>
    {inventory==="available" ? <ProductActions key={selected ?? "base"} item={{
      slug:volume ? volumeSlug(item.slug, volume.ml) : item.slug,
      name:label ? `${item.name} — ${label}` : item.name,
      price,imageUrl:item.imageUrl,maxQty:item.trackStock?stock:20
    }}/> : inventory==="confirmed_out" ? <div className="checkout-payment-error">Товар тимчасово відсутній.</div>
      : <a href="/contacts" className="checkout-payment-error">Уточнити ціну та наявність →</a>}
  </>;
}
