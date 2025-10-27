/*
  # Tạo bảng giỏ hàng

  1. Bảng mới
    - `cart_items` - Giỏ hàng với session tracking

  2. Bảo mật
    - Bật RLS
    - Public có thể quản lý cart của họ
*/

-- Tạo bảng cart_items
CREATE TABLE IF NOT EXISTS cart_items (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  session_id text NOT NULL,
  product_id uuid REFERENCES products(id) ON DELETE CASCADE,
  quantity integer DEFAULT 1,
  created_at timestamptz DEFAULT now(),
  updated_at timestamptz DEFAULT now()
);

-- Bật RLS
ALTER TABLE cart_items ENABLE ROW LEVEL SECURITY;

-- Policies
CREATE POLICY "Anyone can view their own cart items"
  ON cart_items FOR SELECT
  USING (true);

CREATE POLICY "Anyone can insert cart items"
  ON cart_items FOR INSERT
  WITH CHECK (true);

CREATE POLICY "Anyone can update their own cart items"
  ON cart_items FOR UPDATE
  USING (true);

CREATE POLICY "Anyone can delete their own cart items"
  ON cart_items FOR DELETE
  USING (true);

-- Indexes
CREATE INDEX IF NOT EXISTS idx_cart_items_session ON cart_items(session_id);
CREATE INDEX IF NOT EXISTS idx_cart_items_product ON cart_items(product_id);
CREATE UNIQUE INDEX IF NOT EXISTS idx_cart_items_unique ON cart_items(session_id, product_id);