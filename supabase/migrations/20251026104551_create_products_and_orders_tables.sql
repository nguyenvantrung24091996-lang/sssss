/*
  # Tạo hệ thống bán hàng sản phẩm số

  1. Bảng mới
    - `categories` - Danh mục sản phẩm
      - `id` (uuid, primary key)
      - `name` (text) - Tên danh mục
      - `slug` (text, unique) - URL slug
      - `description` (text) - Mô tả
      - `created_at` (timestamptz)
      
    - `products` - Sản phẩm
      - `id` (uuid, primary key)
      - `category_id` (uuid, foreign key)
      - `name` (text) - Tên sản phẩm
      - `slug` (text, unique) - URL slug
      - `description` (text) - Mô tả ngắn
      - `full_description` (text) - Mô tả đầy đủ
      - `price` (numeric) - Giá bán
      - `original_price` (numeric) - Giá gốc (để hiển thị giảm giá)
      - `image_url` (text) - Link ảnh sản phẩm
      - `demo_url` (text) - Link demo
      - `features` (jsonb) - Danh sách tính năng
      - `is_featured` (boolean) - Sản phẩm nổi bật
      - `is_active` (boolean) - Đang bán
      - `view_count` (integer) - Số lượt xem
      - `sold_count` (integer) - Số lượt bán
      - `created_at` (timestamptz)
      - `updated_at` (timestamptz)
      
    - `orders` - Đơn hàng
      - `id` (uuid, primary key)
      - `customer_name` (text) - Tên khách hàng
      - `customer_email` (text) - Email
      - `customer_phone` (text) - Số điện thoại
      - `product_id` (uuid, foreign key)
      - `total_amount` (numeric) - Tổng tiền
      - `status` (text) - Trạng thái đơn hàng
      - `notes` (text) - Ghi chú
      - `created_at` (timestamptz)

  2. Bảo mật
    - Bật RLS cho tất cả các bảng
    - Cho phép đọc public với categories và products
    - Chỉ admin mới được tạo/sửa/xóa
    - Orders chỉ cho phép insert từ public (để khách đặt hàng)
*/

-- Tạo bảng categories
CREATE TABLE IF NOT EXISTS categories (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  name text NOT NULL,
  slug text UNIQUE NOT NULL,
  description text DEFAULT '',
  created_at timestamptz DEFAULT now()
);

-- Tạo bảng products
CREATE TABLE IF NOT EXISTS products (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  category_id uuid REFERENCES categories(id) ON DELETE SET NULL,
  name text NOT NULL,
  slug text UNIQUE NOT NULL,
  description text DEFAULT '',
  full_description text DEFAULT '',
  price numeric NOT NULL,
  original_price numeric,
  image_url text DEFAULT '',
  demo_url text DEFAULT '',
  features jsonb DEFAULT '[]'::jsonb,
  is_featured boolean DEFAULT false,
  is_active boolean DEFAULT true,
  view_count integer DEFAULT 0,
  sold_count integer DEFAULT 0,
  created_at timestamptz DEFAULT now(),
  updated_at timestamptz DEFAULT now()
);

-- Tạo bảng orders
CREATE TABLE IF NOT EXISTS orders (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  customer_name text NOT NULL,
  customer_email text NOT NULL,
  customer_phone text NOT NULL,
  product_id uuid REFERENCES products(id) ON DELETE CASCADE,
  total_amount numeric NOT NULL,
  status text DEFAULT 'pending',
  notes text DEFAULT '',
  created_at timestamptz DEFAULT now()
);

-- Bật RLS
ALTER TABLE categories ENABLE ROW LEVEL SECURITY;
ALTER TABLE products ENABLE ROW LEVEL SECURITY;
ALTER TABLE orders ENABLE ROW LEVEL SECURITY;

-- Policies cho categories (public có thể đọc)
CREATE POLICY "Anyone can view categories"
  ON categories FOR SELECT
  USING (true);

-- Policies cho products (public có thể đọc products đang active)
CREATE POLICY "Anyone can view active products"
  ON products FOR SELECT
  USING (is_active = true);

-- Policies cho orders (public có thể tạo đơn hàng)
CREATE POLICY "Anyone can create orders"
  ON orders FOR INSERT
  WITH CHECK (true);

-- Tạo index để tối ưu query
CREATE INDEX IF NOT EXISTS idx_products_category ON products(category_id);
CREATE INDEX IF NOT EXISTS idx_products_slug ON products(slug);
CREATE INDEX IF NOT EXISTS idx_products_featured ON products(is_featured) WHERE is_featured = true;
CREATE INDEX IF NOT EXISTS idx_orders_product ON orders(product_id);
CREATE INDEX IF NOT EXISTS idx_orders_created ON orders(created_at DESC);

-- Insert dữ liệu mẫu
INSERT INTO categories (name, slug, description) VALUES
  ('Landing Page', 'landing-page', 'Mẫu landing page chuyên nghiệp, tỷ lệ chuyển đổi cao'),
  ('Zalo Mini App', 'zalo-mini-app', 'Template Zalo Mini App đầy đủ tính năng'),
  ('Website Bán Hàng', 'website-ban-hang', 'Website thương mại điện tử hoàn chỉnh'),
  ('Website Quản Lý', 'website-quan-ly', 'Hệ thống quản lý doanh nghiệp')
ON CONFLICT (slug) DO NOTHING;

-- Insert sản phẩm mẫu
INSERT INTO products (category_id, name, slug, description, full_description, price, original_price, image_url, demo_url, features, is_featured, is_active) 
SELECT 
  c.id,
  'Landing Page Bất Động Sản',
  'landing-page-bat-dong-san',
  'Mẫu landing page chuyên nghiệp cho ngành bất động sản, tối ưu chuyển đổi',
  'Landing page được thiết kế đặc biệt cho ngành bất động sản với đầy đủ các section: Hero banner ấn tượng, giới thiệu dự án, bảng giá, vị trí, tiện ích, form đăng ký tư vấn. Tích hợp sẵn Facebook Pixel, Google Analytics.',
  2990000,
  4990000,
  'https://images.pexels.com/photos/1396122/pexels-photo-1396122.jpeg?auto=compress&cs=tinysrgb&w=800',
  'https://demo.example.com',
  '["Responsive 100%", "Tối ưu SEO", "Tích hợp Facebook Pixel", "Form đăng ký thông minh", "Hỗ trợ đa ngôn ngữ", "Tài liệu hướng dẫn chi tiết"]'::jsonb,
  true,
  true
FROM categories c WHERE c.slug = 'landing-page'
ON CONFLICT (slug) DO NOTHING;

INSERT INTO products (category_id, name, slug, description, full_description, price, original_price, image_url, demo_url, features, is_featured, is_active) 
SELECT 
  c.id,
  'Zalo Mini App Đặt Món Ăn',
  'zalo-mini-app-dat-mon-an',
  'Template hoàn chỉnh cho app đặt món ăn trên Zalo',
  'Ứng dụng đặt món ăn hoàn chỉnh trên nền tảng Zalo Mini App. Bao gồm: trang chủ, danh mục món ăn, giỏ hàng, thanh toán, lịch sử đơn hàng, quản lý tài khoản. Tích hợp sẵn ZaloPay.',
  5990000,
  9990000,
  'https://images.pexels.com/photos/1639562/pexels-photo-1639562.jpeg?auto=compress&cs=tinysrgb&w=800',
  'https://demo.example.com',
  '["UI/UX chuẩn Zalo", "Tích hợp ZaloPay", "Quản lý đơn hàng", "Thông báo real-time", "Backend Node.js", "Database MongoDB", "Source code đầy đủ"]'::jsonb,
  true,
  true
FROM categories c WHERE c.slug = 'zalo-mini-app'
ON CONFLICT (slug) DO NOTHING;

INSERT INTO products (category_id, name, slug, description, full_description, price, original_price, image_url, demo_url, features, is_featured, is_active) 
SELECT 
  c.id,
  'Website Bán Hàng Thời Trang',
  'website-ban-hang-thoi-trang',
  'Website thương mại điện tử chuyên ngành thời trang',
  'Hệ thống website bán hàng thời trang hoàn chỉnh với đầy đủ tính năng: quản lý sản phẩm, giỏ hàng, thanh toán, quản lý đơn hàng, khách hàng. Giao diện hiện đại, responsive, tối ưu trải nghiệm người dùng.',
  12990000,
  19990000,
  'https://images.pexels.com/photos/972995/pexels-photo-972995.jpeg?auto=compress&cs=tinysrgb&w=800',
  'https://demo.example.com',
  '["React + TypeScript", "Admin Dashboard", "Thanh toán online", "Quản lý kho", "SEO tối ưu", "PWA ready", "Tài liệu API đầy đủ"]'::jsonb,
  true,
  true
FROM categories c WHERE c.slug = 'website-ban-hang'
ON CONFLICT (slug) DO NOTHING;

INSERT INTO products (category_id, name, slug, description, full_description, price, original_price, image_url, demo_url, features, is_featured, is_active) 
SELECT 
  c.id,
  'Hệ Thống Quản Lý Nhân Sự',
  'he-thong-quan-ly-nhan-su',
  'Phần mềm quản lý nhân sự toàn diện cho doanh nghiệp',
  'Giải pháp quản lý nhân sự hoàn chỉnh: chấm công, tính lương, quản lý phép, đánh giá KPI, tuyển dụng. Dashboard trực quan, báo cáo chi tiết, phân quyền linh hoạt.',
  24990000,
  39990000,
  'https://images.pexels.com/photos/3184291/pexels-photo-3184291.jpeg?auto=compress&cs=tinysrgb&w=800',
  'https://demo.example.com',
  '["Quản lý chấm công", "Tính lương tự động", "Báo cáo chi tiết", "Phân quyền người dùng", "API mở rộng", "Hỗ trợ đa chi nhánh", "Training miễn phí"]'::jsonb,
  true,
  true
FROM categories c WHERE c.slug = 'website-quan-ly'
ON CONFLICT (slug) DO NOTHING;

INSERT INTO products (category_id, name, slug, description, full_description, price, original_price, image_url, demo_url, features, is_featured, is_active) 
SELECT 
  c.id,
  'Landing Page Spa & Beauty',
  'landing-page-spa-beauty',
  'Mẫu landing page sang trọng cho spa, thẩm mỹ viện',
  'Landing page thiết kế tinh tế cho ngành làm đẹp. Highlight dịch vụ, bảng giá, đội ngũ chuyên gia, hình ảnh trước/sau, testimonials, form đặt lịch online.',
  1990000,
  3990000,
  'https://images.pexels.com/photos/3757942/pexels-photo-3757942.jpeg?auto=compress&cs=tinysrgb&w=800',
  'https://demo.example.com',
  '["Design sang trọng", "Form đặt lịch", "Tích hợp lịch", "Tối ưu mobile", "Animation mượt mà", "Cài đặt dễ dàng"]'::jsonb,
  false,
  true
FROM categories c WHERE c.slug = 'landing-page'
ON CONFLICT (slug) DO NOTHING;

INSERT INTO products (category_id, name, slug, description, full_description, price, original_price, image_url, demo_url, features, is_featured, is_active) 
SELECT 
  c.id,
  'Zalo Mini App Shop Online',
  'zalo-mini-app-shop-online',
  'Template bán hàng online đa ngành hàng trên Zalo',
  'Giải pháp bán hàng toàn diện trên Zalo với quản lý sản phẩm đa dạng, flash sale, voucher, affiliate marketing, chat với shop.',
  7990000,
  12990000,
  'https://images.pexels.com/photos/230544/pexels-photo-230544.jpeg?auto=compress&cs=tinysrgb&w=800',
  'https://demo.example.com',
  '["Multi-category", "Flash sale", "Voucher system", "Affiliate marketing", "Chat tích hợp", "Push notification", "Analytics dashboard"]'::jsonb,
  false,
  true
FROM categories c WHERE c.slug = 'zalo-mini-app'
ON CONFLICT (slug) DO NOTHING;