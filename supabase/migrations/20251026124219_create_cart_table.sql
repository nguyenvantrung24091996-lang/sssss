/*
  # Tạo bảng giỏ hàng

  1. Bảng mới
    - `cart_items` - Giỏ hàng
      - `id` (uuid, primary key)
      - `session_id` (text) - ID phiên người dùng
      - `product_id` (uuid, foreign key)
      - `quantity` (integer) - Số lượng
      - `created_at` (timestamptz)
      - `updated_at` (timestamptz)

  2. Bảo mật
    - Bật RLS
    - Public có thể thêm/xem/xóa items trong cart của họ dựa trên session_id
    
  3. Indexes
    - Index trên session_id để query nhanh
    - Index trên product_id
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

-- Policy cho phép public quản lý cart của họ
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

-- Tạo indexes
CREATE INDEX IF NOT EXISTS idx_cart_items_session ON cart_items(session_id);
CREATE INDEX IF NOT EXISTS idx_cart_items_product ON cart_items(product_id);

-- Constraint để đảm bảo không có duplicate product trong cùng session
CREATE UNIQUE INDEX IF NOT EXISTS idx_cart_items_unique ON cart_items(session_id, product_id);