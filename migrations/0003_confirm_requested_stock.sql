-- Merchant confirmed availability for these exact 18 products on 2026-12-01.
-- Keep real quantities if present; no artificial quantity is assigned.
-- Newer administrator edits remain authoritative.
UPDATE shop_documents
SET content = (
  SELECT json_group_array(json(CASE WHEN json_extract(value, '$.slug') IN (
    'dermafirm-rx-melavita-c-exosome-cream-50',
    'dermafirm-peptology-boosting-cream-pdrn-50',
    'dermafirm-rx-hydra-exosome-toner-200',
    'sensilis-skin-glow-pearl-30',
    'sensilis-origin-pro-egf5-serum-30',
    'sensilis-supreme-booster-30',
    'hydropeptide-vital-eyes-15',
    'hydropeptide-cashmere-cleanse-200',
    'hydropeptide-micellar-facial-cloths-30',
    'hydropeptide-face-lift-30',
    'hydropeptide-miracle-mask-30',
    'hydropeptide-daily-drench-30',
    'hydropeptide-travel-size-cashmere-cleanse-30',
    'hydropeptide-firm-a-fix-nectar-50',
    'hydropeptide-rejuvenating-mask-30',
    'hydropeptide-balancing-mask-30',
    'hydropeptide-aquaboost-30',
    'hydropeptide-purifying-cleanser-200'
  ) AND COALESCE(julianday(json_extract(value, '$.updated_at')), 0) < julianday('2026-12-01T18:25:00.000Z')
    THEN json_set(value,
      '$.inventory_status', 'auto',
      '$.track_stock', json(CASE WHEN json_extract(value, '$.track_stock') = 1
        AND CAST(json_extract(value, '$.stock_quantity') AS REAL) > 0
        THEN 'true' ELSE 'false' END),
      '$.updated_at', '2026-12-01T18:25:00.000Z')
    ELSE value END))
  FROM json_each(shop_documents.content)
),
version = version + 1,
updated_at = datetime('now')
WHERE pathname = 'data/products.json'
  AND EXISTS (SELECT 1 FROM json_each(shop_documents.content) WHERE json_extract(value, '$.slug') IN (
    'dermafirm-rx-melavita-c-exosome-cream-50',
    'dermafirm-peptology-boosting-cream-pdrn-50',
    'dermafirm-rx-hydra-exosome-toner-200',
    'sensilis-skin-glow-pearl-30',
    'sensilis-origin-pro-egf5-serum-30',
    'sensilis-supreme-booster-30',
    'hydropeptide-vital-eyes-15',
    'hydropeptide-cashmere-cleanse-200',
    'hydropeptide-micellar-facial-cloths-30',
    'hydropeptide-face-lift-30',
    'hydropeptide-miracle-mask-30',
    'hydropeptide-daily-drench-30',
    'hydropeptide-travel-size-cashmere-cleanse-30',
    'hydropeptide-firm-a-fix-nectar-50',
    'hydropeptide-rejuvenating-mask-30',
    'hydropeptide-balancing-mask-30',
    'hydropeptide-aquaboost-30',
    'hydropeptide-purifying-cleanser-200'
  ) AND COALESCE(julianday(json_extract(value, '$.updated_at')), 0) < julianday('2026-12-01T18:25:00.000Z'));
