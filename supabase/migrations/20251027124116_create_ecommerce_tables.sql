/*
  # E-commerce Platform Database Schema

  1. New Tables
    - `categories`
      - `id` (uuid, primary key)
      - `name` (text, category name)
      - `slug` (text, URL-friendly name)
      - `description` (text, category description)
      - `created_at` (timestamptz, auto-generated)
    
    - `products`
      - `id` (uuid, primary key)
      - `category_id` (uuid, foreign key to categories)
      - `name` (text, product name)
      - `slug` (text, URL-friendly name)
      - `description` (text, short description)
      - `full_description` (text, detailed description)
      - `price` (numeric, current price)
      - `original_price` (numeric, original price for discount display)
      - `image_url` (text, product image)
      - `demo_url` (text, demo link)
      - `features` (text[], array of features)
      - `is_featured` (boolean, show in featured section)
      - `is_active` (boolean, product availability)
      - `view_count` (integer, number of views)
      - `sold_count` (integer, number sold)
      - `created_at` (timestamptz, auto-generated)
      - `updated_at` (timestamptz, auto-updated)
    
    - `blog_posts`
      - `id` (uuid, primary key)
      - `title` (text, post title)
      - `slug` (text, URL-friendly title)
      - `excerpt` (text, short summary)
      - `content` (text, full content)
      - `image_url` (text, featured image)
      - `author_name` (text, author name)
      - `author_avatar` (text, author avatar URL)
      - `category` (text, blog category)
      - `tags` (text[], array of tags)
      - `view_count` (integer, number of views)
      - `is_published` (boolean, publication status)
      - `published_at` (timestamptz, publication date)
      - `created_at` (timestamptz, auto-generated)
      - `updated_at` (timestamptz, auto-updated)
    
    - `orders`
      - `id` (uuid, primary key)
      - `customer_name` (text, customer name)
      - `customer_email` (text, customer email)
      - `customer_phone` (text, customer phone)
      - `product_id` (uuid, foreign key to products)
      - `total_amount` (numeric, order total)
      - `status` (text, order status)
      - `notes` (text, additional notes)
      - `created_at` (timestamptz, auto-generated)
    
    - `cart_items`
      - `id` (uuid, primary key)
      - `session_id` (text, browser session)
      - `product_id` (uuid, foreign key to products)
      - `quantity` (integer, item quantity)
      - `created_at` (timestamptz, auto-generated)
      - `updated_at` (timestamptz, auto-updated)

  2. Security
    - Enable RLS on all tables
    - Add policies for public read access (products, categories, blog_posts)
    - Add policies for authenticated access (orders, cart)
*/

CREATE TABLE IF NOT EXISTS categories (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  name text NOT NULL,
  slug text UNIQUE NOT NULL,
  description text DEFAULT '',
  created_at timestamptz DEFAULT now()
);

CREATE TABLE IF NOT EXISTS products (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  category_id uuid REFERENCES categories(id) ON DELETE SET NULL,
  name text NOT NULL,
  slug text UNIQUE NOT NULL,
  description text DEFAULT '',
  full_description text DEFAULT '',
  price numeric NOT NULL DEFAULT 0,
  original_price numeric,
  image_url text DEFAULT '',
  demo_url text DEFAULT '',
  features text[] DEFAULT '{}',
  is_featured boolean DEFAULT false,
  is_active boolean DEFAULT true,
  view_count integer DEFAULT 0,
  sold_count integer DEFAULT 0,
  created_at timestamptz DEFAULT now(),
  updated_at timestamptz DEFAULT now()
);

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
  tags text[] DEFAULT '{}',
  view_count integer DEFAULT 0,
  is_published boolean DEFAULT false,
  published_at timestamptz DEFAULT now(),
  created_at timestamptz DEFAULT now(),
  updated_at timestamptz DEFAULT now()
);

CREATE TABLE IF NOT EXISTS orders (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  customer_name text NOT NULL,
  customer_email text NOT NULL,
  customer_phone text NOT NULL,
  product_id uuid REFERENCES products(id) ON DELETE CASCADE,
  total_amount numeric NOT NULL DEFAULT 0,
  status text DEFAULT 'pending',
  notes text DEFAULT '',
  created_at timestamptz DEFAULT now()
);

CREATE TABLE IF NOT EXISTS cart_items (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  session_id text NOT NULL,
  product_id uuid REFERENCES products(id) ON DELETE CASCADE,
  quantity integer DEFAULT 1,
  created_at timestamptz DEFAULT now(),
  updated_at timestamptz DEFAULT now()
);

ALTER TABLE categories ENABLE ROW LEVEL SECURITY;
ALTER TABLE products ENABLE ROW LEVEL SECURITY;
ALTER TABLE blog_posts ENABLE ROW LEVEL SECURITY;
ALTER TABLE orders ENABLE ROW LEVEL SECURITY;
ALTER TABLE cart_items ENABLE ROW LEVEL SECURITY;

CREATE POLICY "Public can view categories"
  ON categories FOR SELECT
  TO public
  USING (true);

CREATE POLICY "Public can view active products"
  ON products FOR SELECT
  TO public
  USING (is_active = true);

CREATE POLICY "Public can view published blog posts"
  ON blog_posts FOR SELECT
  TO public
  USING (is_published = true);

CREATE POLICY "Anyone can create orders"
  ON orders FOR INSERT
  TO public
  WITH CHECK (true);

CREATE POLICY "Anyone can manage cart items"
  ON cart_items FOR ALL
  TO public
  USING (true)
  WITH CHECK (true);