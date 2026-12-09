-- Step 3: Isolate affected settlements for Treasury freeze
SELECT
    settlement_id,
    waybill_id,
    corridor,
    settlement_date,
    payout_ngn
FROM freight_settlements
WHERE corridor = 'LOS-TEMA'
  AND settlement_date BETWEEN '2026-09-14' AND '2026-09-18'
ORDER BY payout_ngn DESC
LIMIT 50;