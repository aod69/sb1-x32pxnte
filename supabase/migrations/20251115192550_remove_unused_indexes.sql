/*
  # Remove unused database indexes

  1. Changes
    - Drop unused indexes that are not being utilized by queries
    - Keep primary keys and unique constraints intact
    - This improves database write performance and reduces storage overhead

  2. Security
    - No impact on RLS policies or data access
    - Removes maintenance overhead from unused indexes
*/

-- Drop unused indexes
DROP INDEX IF EXISTS idx_payments_user;
DROP INDEX IF EXISTS idx_sale_items_product;
DROP INDEX IF EXISTS idx_sales_user;
DROP INDEX IF EXISTS idx_stock_movements_user;
DROP INDEX IF EXISTS idx_products_category;
DROP INDEX IF EXISTS idx_stock_movements_product;
DROP INDEX IF EXISTS idx_sales_customer;
DROP INDEX IF EXISTS idx_sales_statut;
DROP INDEX IF EXISTS idx_payments_sale;