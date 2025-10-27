import { createClient } from '@supabase/supabase-js';

const supabaseUrl = import.meta.env.VITE_SUPABASE_URL;
const supabaseAnonKey = import.meta.env.VITE_SUPABASE_ANON_KEY;

if (!supabaseUrl || !supabaseAnonKey) {
  throw new Error('Missing Supabase environment variables');
}

export const supabase = createClient(supabaseUrl, supabaseAnonKey);

export interface Category {
  id: string;
  name: string;
  slug: string;
  description: string;
  created_at: string;
}

export interface Product {
  id: string;
  category_id: string;
  name: string;
  slug: string;
  description: string;
  full_description: string;
  price: number;
  original_price: number | null;
  image_url: string;
  demo_url: string;
  features: string[];
  is_featured: boolean;
  is_active: boolean;
  view_count: number;
  sold_count: number;
  created_at: string;
  updated_at: string;
}

export interface Order {
  id?: string;
  customer_name: string;
  customer_email: string;
  customer_phone: string;
  product_id: string;
  total_amount: number;
  status?: string;
  notes?: string;
  created_at?: string;
}

export interface BlogPost {
  id: string;
  title: string;
  slug: string;
  excerpt: string;
  content: string;
  image_url: string;
  author_name: string;
  author_avatar: string;
  category: string;
  tags: string[];
  view_count: number;
  is_published: boolean;
  published_at: string;
  created_at: string;
  updated_at: string;
}
