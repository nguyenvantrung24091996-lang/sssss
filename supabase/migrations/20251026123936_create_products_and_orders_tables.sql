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
      
    - `blog_posts` - Bài viết blog
      - `id` (uuid, primary key)
      - `title` (text) - Tiêu đề
      - `slug` (text, unique) - URL slug
      - `excerpt` (text) - Mô tả ngắn
      - `content` (text) - Nội dung đầy đủ
      - `image_url` (text) - Link ảnh
      - `author_name` (text) - Tác giả
      - `author_avatar` (text) - Avatar tác giả
      - `category` (text) - Danh mục
      - `tags` (jsonb) - Tags
      - `view_count` (integer) - Số lượt xem
      - `is_published` (boolean) - Đã xuất bản
      - `published_at` (timestamptz) - Ngày xuất bản
      - `created_at` (timestamptz)
      - `updated_at` (timestamptz)

  2. Bảo mật
    - Bật RLS cho tất cả các bảng
    - Cho phép đọc public với categories, products và blog_posts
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

-- Tạo bảng blog_posts
CREATE TABLE IF NOT EXISTS blog_posts (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  title text NOT NULL,
  slug text UNIQUE NOT NULL,
  excerpt text DEFAULT '',
  content text DEFAULT '',
  image_url text DEFAULT '',
  author_name text DEFAULT '',
  author_avatar text DEFAULT '',
  category text DEFAULT '',
  tags jsonb DEFAULT '[]'::jsonb,
  view_count integer DEFAULT 0,
  is_published boolean DEFAULT false,
  published_at timestamptz DEFAULT now(),
  created_at timestamptz DEFAULT now(),
  updated_at timestamptz DEFAULT now()
);

-- Bật RLS
ALTER TABLE categories ENABLE ROW LEVEL SECURITY;
ALTER TABLE products ENABLE ROW LEVEL SECURITY;
ALTER TABLE orders ENABLE ROW LEVEL SECURITY;
ALTER TABLE blog_posts ENABLE ROW LEVEL SECURITY;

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

-- Policies cho blog_posts (public có thể đọc bài viết đã publish)
CREATE POLICY "Anyone can view published blog posts"
  ON blog_posts FOR SELECT
  USING (is_published = true);

-- Tạo index để tối ưu query
CREATE INDEX IF NOT EXISTS idx_products_category ON products(category_id);
CREATE INDEX IF NOT EXISTS idx_products_slug ON products(slug);
CREATE INDEX IF NOT EXISTS idx_products_featured ON products(is_featured) WHERE is_featured = true;
CREATE INDEX IF NOT EXISTS idx_orders_product ON orders(product_id);
CREATE INDEX IF NOT EXISTS idx_orders_created ON orders(created_at DESC);
CREATE INDEX IF NOT EXISTS idx_blog_posts_slug ON blog_posts(slug);
CREATE INDEX IF NOT EXISTS idx_blog_posts_published ON blog_posts(published_at DESC) WHERE is_published = true;

-- Insert dữ liệu mẫu categories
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

-- Insert blog posts mẫu
INSERT INTO blog_posts (title, slug, excerpt, content, image_url, author_name, author_avatar, category, tags, view_count, is_published, published_at) VALUES
  (
    'Top 5 Xu Hướng Thiết Kế Website 2024',
    'top-5-xu-huong-thiet-ke-website-2024',
    'Khám phá những xu hướng thiết kế website hàng đầu năm 2024 mà các doanh nghiệp nên biết',
    'Năm 2024 chứng kiến sự phát triển mạnh mẽ của các xu hướng thiết kế website mới. Từ minimalism đến dark mode, từ micro-interactions đến 3D elements. Bài viết này sẽ giúp bạn hiểu rõ hơn về những xu hướng này và cách áp dụng chúng vào website của bạn.\n\n1. Minimalism và Clean Design\nThiết kế tối giản vẫn là xu hướng chủ đạo, giúp người dùng tập trung vào nội dung quan trọng.\n\n2. Dark Mode\nChế độ tối không chỉ bảo vệ mắt mà còn mang lại trải nghiệm hiện đại.\n\n3. Micro-interactions\nNhững animation nhỏ tạo nên trải nghiệm tương tác thú vị.\n\n4. 3D Elements và Immersive Design\nSử dụng các yếu tố 3D để tạo chiều sâu và sự chân thực.\n\n5. Sustainable Web Design\nThiết kế web xanh, tối ưu hiệu năng và giảm carbon footprint.',
    'https://images.pexels.com/photos/196644/pexels-photo-196644.jpeg?auto=compress&cs=tinysrgb&w=800',
    'Nguyễn Văn A',
    'https://images.pexels.com/photos/220453/pexels-photo-220453.jpeg?auto=compress&cs=tinysrgb&w=200',
    'Thiết Kế Web',
    '["web design", "trends 2024", "UI/UX"]'::jsonb,
    1250,
    true,
    now() - interval '2 days'
  ),
  (
    'Zalo Mini App: Cơ Hội Kinh Doanh Mới Cho Doanh Nghiệp',
    'zalo-mini-app-co-hoi-kinh-doanh',
    'Tìm hiểu về Zalo Mini App và cách nền tảng này đang tạo ra cơ hội kinh doanh mới',
    'Zalo Mini App là một nền tảng ứng dụng nhẹ chạy trong ứng dụng Zalo, cho phép doanh nghiệp tiếp cận hàng triệu người dùng Việt Nam.\n\nLợi ích của Zalo Mini App:\n- Tiếp cận 70+ triệu người dùng Zalo\n- Chi phí phát triển thấp hơn app native\n- Không cần cài đặt, trải nghiệm mượt mà\n- Tích hợp sẵn thanh toán ZaloPay\n- Marketing hiệu quả qua Zalo OA\n\nCác ngành nghề phù hợp:\n- F&B: Đặt món, đặt bàn\n- Retail: Bán hàng online\n- Services: Đặt lịch dịch vụ\n- Education: Học online\n\nKết luận: Zalo Mini App là cơ hội tuyệt vời để doanh nghiệp số hóa và tiếp cận khách hàng hiệu quả.',
    'https://images.pexels.com/photos/887751/pexels-photo-887751.jpeg?auto=compress&cs=tinysrgb&w=800',
    'Trần Thị B',
    'https://images.pexels.com/photos/774909/pexels-photo-774909.jpeg?auto=compress&cs=tinysrgb&w=200',
    'Mini App',
    '["zalo", "mini app", "business"]'::jsonb,
    2840,
    true,
    now() - interval '5 days'
  ),
  (
    'SEO Cơ Bản: Hướng Dẫn Tối Ưu Website Lên Top Google',
    'seo-co-ban-huong-dan-toi-uu-website',
    'Bí quyết SEO cơ bản giúp website của bạn xuất hiện trên trang đầu Google',
    'SEO (Search Engine Optimization) là kỹ thuật tối ưu website để đạt thứ hạng cao trên công cụ tìm kiếm.\n\nCác yếu tố SEO cơ bản:\n\n1. On-page SEO\n- Title tag và meta description\n- Heading tags (H1, H2, H3)\n- Nội dung chất lượng\n- URL thân thiện\n- Internal linking\n- Image alt text\n\n2. Technical SEO\n- Tốc độ tải trang\n- Mobile-friendly\n- HTTPS\n- Sitemap XML\n- Robots.txt\n\n3. Off-page SEO\n- Backlinks chất lượng\n- Social signals\n- Brand mentions\n\n4. Content Strategy\n- Nghiên cứu từ khóa\n- Tạo nội dung giá trị\n- Cập nhật thường xuyên\n\nKết luận: SEO là quá trình dài hạn nhưng mang lại hiệu quả bền vững.',
    'https://images.pexels.com/photos/270637/pexels-photo-270637.jpeg?auto=compress&cs=tinysrgb&w=800',
    'Lê Văn C',
    'https://images.pexels.com/photos/1222271/pexels-photo-1222271.jpeg?auto=compress&cs=tinysrgb&w=200',
    'SEO & Marketing',
    '["SEO", "Google", "marketing"]'::jsonb,
    3120,
    true,
    now() - interval '7 days'
  ),
  (
    'Landing Page Hiệu Quả: Bí Quyết Chuyển Đổi Cao',
    'landing-page-hieu-qua-bi-quyet-chuyen-doi',
    'Những yếu tố quan trọng tạo nên một landing page có tỷ lệ chuyển đổi cao',
    'Landing page là trang đích được thiết kế để chuyển đổi khách truy cập thành khách hàng tiềm năng hoặc khách hàng thực sự.\n\nCác yếu tố quan trọng:\n\n1. Headline Hấp Dẫn\n- Rõ ràng, súc tích\n- Giải quyết pain points\n- Tạo sự tò mò\n\n2. Visual Design\n- Hình ảnh chất lượng cao\n- Màu sắc phù hợp\n- Layout clean, dễ đọc\n\n3. Call-to-Action (CTA)\n- Nổi bật, dễ nhìn\n- Text thúc đẩy hành động\n- Vị trí chiến lược\n\n4. Social Proof\n- Testimonials\n- Case studies\n- Số liệu thống kê\n\n5. Form Tối Ưu\n- Ít field nhất có thể\n- Rõ ràng, dễ điền\n- Xác nhận thành công\n\nKết luận: Landing page hiệu quả là sự kết hợp hoàn hảo giữa design, copywriting và psychology.',
    'https://images.pexels.com/photos/265087/pexels-photo-265087.jpeg?auto=compress&cs=tinysrgb&w=800',
    'Phạm Thị D',
    'https://images.pexels.com/photos/415829/pexels-photo-415829.jpeg?auto=compress&cs=tinysrgb&w=200',
    'Marketing',
    '["landing page", "conversion", "marketing"]'::jsonb,
    1890,
    true,
    now() - interval '10 days'
  ),
  (
    'React vs Vue: Framework Nào Phù Hợp Với Dự Án Của Bạn?',
    'react-vs-vue-framework-phu-hop',
    'So sánh chi tiết giữa React và Vue để lựa chọn framework phù hợp nhất',
    'React và Vue đều là những framework JavaScript phổ biến nhất hiện nay. Vậy nên chọn framework nào?\n\nReact:\nƯu điểm:\n- Được Facebook hỗ trợ\n- Cộng đồng lớn\n- Ecosystem phong phú\n- React Native cho mobile\n- Linh hoạt cao\n\nNhược điểm:\n- Learning curve cao hơn\n- JSX có thể khó quen\n- Cần nhiều dependencies\n\nVue:\nƯu điểm:\n- Dễ học, dễ sử dụng\n- Documentation xuất sắc\n- Single File Components\n- Nhẹ hơn\n- Progressive framework\n\nNhược điểm:\n- Cộng đồng nhỏ hơn React\n- Ít job opportunities hơn\n- Ecosystem nhỏ hơn\n\nKết luận: Chọn React nếu cần ecosystem lớn và khả năng mở rộng. Chọn Vue nếu ưu tiên dễ học và nhanh chóng.',
    'https://images.pexels.com/photos/11035380/pexels-photo-11035380.jpeg?auto=compress&cs=tinysrgb&w=800',
    'Hoàng Văn E',
    'https://images.pexels.com/photos/1181690/pexels-photo-1181690.jpeg?auto=compress&cs=tinysrgb&w=200',
    'Lập Trình',
    '["React", "Vue", "JavaScript"]'::jsonb,
    2560,
    true,
    now() - interval '12 days'
  ),
  (
    'E-commerce 2024: Xu Hướng Và Chiến Lược Bán Hàng',
    'ecommerce-2024-xu-huong-chien-luoc',
    'Những xu hướng thương mại điện tử nổi bật và chiến lược bán hàng hiệu quả năm 2024',
    'Thương mại điện tử Việt Nam tiếp tục tăng trưởng mạnh mẽ trong năm 2024 với nhiều xu hướng mới.\n\nXu hướng nổi bật:\n\n1. Social Commerce\n- Bán hàng trực tiếp trên mạng xã hội\n- Live streaming commerce\n- Influencer marketing\n\n2. Personalization\n- AI recommendation\n- Personalized email\n- Dynamic content\n\n3. Omnichannel Experience\n- Tích hợp online-offline\n- Trải nghiệm nhất quán\n- Flexible fulfillment\n\n4. Mobile-First\n- PWA\n- Mobile payment\n- App integration\n\n5. Sustainability\n- Eco-friendly products\n- Green shipping\n- Transparent supply chain\n\nChiến lược thành công:\n- Tập trung vào trải nghiệm khách hàng\n- Đầu tư vào technology\n- Data-driven decisions\n- Build community\n\nKết luận: E-commerce 2024 đòi hỏi doanh nghiệp phải linh hoạt và đổi mới liên tục.',
    'https://images.pexels.com/photos/3944405/pexels-photo-3944405.jpeg?auto=compress&cs=tinysrgb&w=800',
    'Vũ Thị F',
    'https://images.pexels.com/photos/1239291/pexels-photo-1239291.jpeg?auto=compress&cs=tinysrgb&w=200',
    'E-commerce',
    '["ecommerce", "trends", "strategy"]'::jsonb,
    1670,
    true,
    now() - interval '15 days'
  )
ON CONFLICT (slug) DO NOTHING;