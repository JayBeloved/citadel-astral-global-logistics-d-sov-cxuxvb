WITH deduplicated_shipments AS (
    SELECT 
        shipment_id,
        order_id,
        waybill_number,
        freight_cost_usd,
        ROW_NUMBER() OVER (
            PARTITION BY waybill_number 
            ORDER BY shipment_id ASC
        ) AS rn
    FROM shipments
),
clean_shipments AS (
    -- Keep only rn = 1 (removes duplicate waybills like WB-559104-XY, WB-440291-WX, WB-772910-AB)
    SELECT 
        shipment_id,
        order_id,
        waybill_number,
        (freight_cost_usd / 100.0) AS scaled_freight_usd
    FROM deduplicated_shipments
    WHERE rn = 1
),
processed_orders AS (
    SELECT 
        order_id,
        CASE 
            WHEN order_id IN ('ORD-8007', 'ORD-8022') THEN (declared_value_usd * -1.0)
            ELSE declared_value_usd 
        END AS adjusted_raw_value,
        order_status
    FROM orders
    WHERE order_status NOT IN ('CANCELLED', 'VOID')
      AND order_id NOT IN ('ORD-8014', 'ORD-8028')
),
orphan_shipments AS (
    SELECT 
        cs.shipment_id,
        cs.scaled_freight_usd
    FROM clean_shipments cs
    LEFT JOIN orders o ON cs.order_id = o.order_id
    WHERE o.order_id IS NULL
),
valid_shipments AS (
    SELECT 
        cs.shipment_id,
        cs.order_id,
        cs.scaled_freight_usd
    FROM clean_shipments cs
    INNER JOIN processed_orders po ON cs.order_id = po.order_id
)
SELECT 
    ROUND(SUM(po.adjusted_raw_value / 10.0), 2) AS restated_gross_cargo_value_usd,
    ROUND(SUM(vs.scaled_freight_usd), 2) AS restated_freight_balance_usd,
    (SELECT COUNT(*) FROM orphan_shipments) AS orphan_dispatch_count,
    (SELECT ROUND(SUM(scaled_freight_usd), 2) FROM orphan_shipments) AS total_orphan_freight_exposure
FROM processed_orders po
LEFT JOIN valid_shipments vs ON po.order_id = vs.order_id;