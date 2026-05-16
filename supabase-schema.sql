-- ============================================
-- متجر خديجة مدبس - Supabase Database Schema
-- ============================================

-- Enable UUID extension
CREATE EXTENSION IF NOT EXISTS "uuid-ossp";

-- ============================================
-- 1. PRODUCTS TABLE
-- ============================================
CREATE TABLE IF NOT EXISTS products (
  id UUID DEFAULT uuid_generate_v4() PRIMARY KEY,
  title TEXT NOT NULL,
  description TEXT NOT NULL,
  price NUMERIC NOT NULL DEFAULT 0,
  image TEXT NOT NULL,
  category TEXT NOT NULL CHECK (category IN ('books', 'courses', 'tools', 'offers')),
  type TEXT NOT NULL CHECK (type IN ('pdf', 'course', 'tool')),
  pdf_url TEXT,
  course_url TEXT,
  featured BOOLEAN DEFAULT FALSE,
  stock INTEGER DEFAULT 999,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Indexes for products
CREATE INDEX IF NOT EXISTS idx_products_category ON products(category);
CREATE INDEX IF NOT EXISTS idx_products_featured ON products(featured);
CREATE INDEX IF NOT EXISTS idx_products_type ON products(type);
CREATE INDEX IF NOT EXISTS idx_products_created_at ON products(created_at);

-- ============================================
-- 2. ORDERS TABLE
-- ============================================
CREATE TABLE IF NOT EXISTS orders (
  id UUID DEFAULT uuid_generate_v4() PRIMARY KEY,
  user_id UUID REFERENCES auth.users(id),
  customer_name TEXT NOT NULL,
  customer_email TEXT NOT NULL,
  customer_whatsapp TEXT NOT NULL,
  product_id UUID REFERENCES products(id),
  product_name TEXT NOT NULL,
  quantity INTEGER DEFAULT 1,
  total_price NUMERIC NOT NULL,
  payment_method TEXT NOT NULL,
  payment_status TEXT DEFAULT 'pending' CHECK (payment_status IN ('pending', 'paid', 'refunded')),
  status TEXT DEFAULT 'pending' CHECK (status IN ('pending', 'processing', 'completed', 'cancelled')),
  affiliate_id UUID,
  notes TEXT,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Indexes for orders
CREATE INDEX IF NOT EXISTS idx_orders_user_id ON orders(user_id);
CREATE INDEX IF NOT EXISTS idx_orders_status ON orders(status);
CREATE INDEX IF NOT EXISTS idx_orders_payment_status ON orders(payment_status);
CREATE INDEX IF NOT EXISTS idx_orders_created_at ON orders(created_at);
CREATE INDEX IF NOT EXISTS idx_orders_affiliate_id ON orders(affiliate_id);

-- ============================================
-- 3. AFFILIATES TABLE
-- ============================================
CREATE TABLE IF NOT EXISTS affiliates (
  id UUID DEFAULT uuid_generate_v4() PRIMARY KEY,
  user_id UUID REFERENCES auth.users(id) NOT NULL,
  name TEXT NOT NULL,
  email TEXT NOT NULL UNIQUE,
  code TEXT NOT NULL UNIQUE,
  commission_rate NUMERIC DEFAULT 10,
  total_clicks INTEGER DEFAULT 0,
  total_sales INTEGER DEFAULT 0,
  total_earnings NUMERIC DEFAULT 0,
  status TEXT DEFAULT 'active' CHECK (status IN ('active', 'inactive', 'banned')),
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Indexes for affiliates
CREATE INDEX IF NOT EXISTS idx_affiliates_code ON affiliates(code);
CREATE INDEX IF NOT EXISTS idx_affiliates_user_id ON affiliates(user_id);
CREATE INDEX IF NOT EXISTS idx_affiliates_status ON affiliates(status);

-- ============================================
-- 4. AFFILIATE CLICKS TABLE
-- ============================================
CREATE TABLE IF NOT EXISTS affiliate_clicks (
  id UUID DEFAULT uuid_generate_v4() PRIMARY KEY,
  affiliate_id UUID REFERENCES affiliates(id) NOT NULL,
  clicked_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  ip_address INET,
  user_agent TEXT,
  referrer TEXT
);

-- Indexes for affiliate clicks
CREATE INDEX IF NOT EXISTS idx_affiliate_clicks_affiliate_id ON affiliate_clicks(affiliate_id);
CREATE INDEX IF NOT EXISTS idx_affiliate_clicks_clicked_at ON affiliate_clicks(clicked_at);

-- ============================================
-- 5. AFFILIATE SALES TABLE
-- ============================================
CREATE TABLE IF NOT EXISTS affiliate_sales (
  id UUID DEFAULT uuid_generate_v4() PRIMARY KEY,
  affiliate_id UUID REFERENCES affiliates(id) NOT NULL,
  order_id UUID REFERENCES orders(id) NOT NULL,
  commission NUMERIC NOT NULL,
  status TEXT DEFAULT 'pending' CHECK (status IN ('pending', 'paid', 'cancelled')),
  paid_at TIMESTAMP WITH TIME ZONE,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Indexes for affiliate sales
CREATE INDEX IF NOT EXISTS idx_affiliate_sales_affiliate_id ON affiliate_sales(affiliate_id);
CREATE INDEX IF NOT EXISTS idx_affiliate_sales_order_id ON affiliate_sales(order_id);
CREATE INDEX IF NOT EXISTS idx_affiliate_sales_status ON affiliate_sales(status);

-- ============================================
-- 6. CATEGORIES TABLE
-- ============================================
CREATE TABLE IF NOT EXISTS categories (
  id UUID DEFAULT uuid_generate_v4() PRIMARY KEY,
  name TEXT NOT NULL,
  slug TEXT NOT NULL UNIQUE,
  icon TEXT,
  description TEXT,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- ============================================
-- 7. CUSTOMERS TABLE
-- ============================================
CREATE TABLE IF NOT EXISTS customers (
  id UUID DEFAULT uuid_generate_v4() PRIMARY KEY,
  email TEXT UNIQUE,
  name TEXT NOT NULL,
  whatsapp TEXT,
  total_orders INTEGER DEFAULT 0,
  total_spent NUMERIC DEFAULT 0,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Indexes for customers
CREATE INDEX IF NOT EXISTS idx_customers_email ON customers(email);

-- ============================================
-- 8. ADMIN USERS TABLE (for custom auth)
-- ============================================
CREATE TABLE IF NOT EXISTS admin_users (
  id UUID DEFAULT uuid_generate_v4() PRIMARY KEY,
  email TEXT UNIQUE NOT NULL,
  password_hash TEXT NOT NULL,
  role TEXT DEFAULT 'admin' CHECK (role IN ('admin', 'superadmin')),
  last_login TIMESTAMP WITH TIME ZONE,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- ============================================
-- TRIGGERS FOR UPDATED_AT
-- ============================================
CREATE OR REPLACE FUNCTION update_updated_at_column()
RETURNS TRIGGER AS $$
BEGIN
  NEW.updated_at = NOW();
  RETURN NEW;
END;
$$ LANGUAGE plpgsql;

-- Apply trigger to products
CREATE TRIGGER update_products_updated_at
  BEFORE UPDATE ON products
  FOR EACH ROW
  EXECUTE FUNCTION update_updated_at_column();

-- Apply trigger to orders
CREATE TRIGGER update_orders_updated_at
  BEFORE UPDATE ON orders
  FOR EACH ROW
  EXECUTE FUNCTION update_updated_at_column();

-- Apply trigger to affiliates
CREATE TRIGGER update_affiliates_updated_at
  BEFORE UPDATE ON affiliates
  FOR EACH ROW
  EXECUTE FUNCTION update_updated_at_column();

-- Apply trigger to customers
CREATE TRIGGER update_customers_updated_at
  BEFORE UPDATE ON customers
  FOR EACH ROW
  EXECUTE FUNCTION update_updated_at_column();

-- ============================================
-- STORAGE BUCKETS
-- ============================================
-- Run this in Supabase Dashboard > Storage

-- Create buckets:
-- 1. products (for product images)
-- 2. digital-files (for PDFs and course files)
-- 3. receipts (for payment receipts)

-- ============================================
-- STORAGE POLICIES
-- ============================================

-- Products bucket (public read, admin write)
CREATE POLICY "Public Access to Products" ON storage.objects
  FOR SELECT USING (bucket_id = 'products');

CREATE POLICY "Admin Upload to Products" ON storage.objects
  FOR INSERT WITH CHECK (bucket_id = 'products' AND auth.uid() IN (SELECT id FROM admin_users));

-- Digital files bucket (authenticated read, admin write)
CREATE POLICY "Authenticated Access to Digital Files" ON storage.objects
  FOR SELECT USING (bucket_id = 'digital-files' AND auth.role() = 'authenticated');

CREATE POLICY "Admin Upload to Digital Files" ON storage.objects
  FOR INSERT WITH CHECK (bucket_id = 'digital-files' AND auth.uid() IN (SELECT id FROM admin_users));

-- ============================================
-- SAMPLE DATA
-- ============================================

-- Insert sample categories
INSERT INTO categories (name, slug, icon, description) VALUES
  ('كتب PDF', 'books', '📚', 'كتب إلكترونية في علم النفس'),
  ('دورات تدريبية', 'courses', '🎓', 'دورات متخصصة للأخصائيين'),
  ('أدوات نفسية', 'tools', '🛠️', 'مقاييس واختبارات نفسية'),
  ('عروض خاصة', 'offers', '🎁', 'حزم وعروض مميزة');

-- Insert sample products
INSERT INTO products (title, description, price, image, category, type, featured) VALUES
  ('دليل العلاج المعرفي السلوكي', 'دليل شامل للعلاج المعرفي السلوكي مع تطبيقات عملية وتمارين', 2500, 'https://images.unsplash.com/photo-1544716278-ca5e3f4abd8c?w=500', 'books', 'pdf', true),
  ('دورة أساسيات الاستشارة النفسية', 'دورة متكاملة لتعلم أساسيات الاستشارة النفسية من الصفر', 4900, 'https://images.unsplash.com/photo-1516321318423-f06f85e504b3?w=500', 'courses', 'course', true),
  ('مقياس القلق والاكتئاب', 'أداة احترافية لقياس مستويات القلق والاكتئاب', 1500, 'https://images.unsplash.com/photo-1454165804606-c3d57bc86b40?w=500', 'tools', 'tool', false),
  ('حزمة العلاج النفسي الشاملة', 'حزمة متكاملة تحتوي على كتب وأدوات ودورات', 9900, 'https://images.unsplash.com/photo-1553729459-efe14ef6055d?w=500', 'offers', 'pdf', true),
  ('كتاب فن الإصغاء الفعال', 'تعلم مهارات الإصغاء الفعال في الجلسات العلاجية', 1800, 'https://images.unsplash.com/photo-1589829545856-d10d557cf95f?w=500', 'books', 'pdf', false),
  ('دورة تشخيص الاضطرابات النفسية', 'دورة متقدمة في تشخيص الاضطرابات النفسية حسب DSM-5', 5500, 'https://images.unsplash.com/photo-1576091160550-217358c7e618?w=500', 'courses', 'course', true);

-- ============================================
-- FUNCTIONS
-- ============================================

-- Function to track affiliate click
CREATE OR REPLACE FUNCTION track_affiliate_click(p_affiliate_id UUID, p_ip_address INET DEFAULT NULL, p_user_agent TEXT DEFAULT NULL)
RETURNS VOID AS $$
BEGIN
  INSERT INTO affiliate_clicks (affiliate_id, ip_address, user_agent)
  VALUES (p_affiliate_id, p_ip_address, p_user_agent);
  
  UPDATE affiliates SET total_clicks = total_clicks + 1
  WHERE id = p_affiliate_id;
END;
$$ LANGUAGE plpgsql;

-- Function to track affiliate sale
CREATE OR REPLACE FUNCTION track_affiliate_sale(p_affiliate_id UUID, p_order_id UUID, p_commission NUMERIC)
RETURNS VOID AS $$
BEGIN
  INSERT INTO affiliate_sales (affiliate_id, order_id, commission)
  VALUES (p_affiliate_id, p_order_id, p_commission);
  
  UPDATE affiliates 
  SET total_sales = total_sales + 1,
      total_earnings = total_earnings + p_commission
  WHERE id = p_affiliate_id;
  
  UPDATE orders SET affiliate_id = p_affiliate_id
  WHERE id = p_order_id;
END;
$$ LANGUAGE plpgsql;

-- ============================================
-- ROW LEVEL SECURITY (RLS)
-- ============================================

-- Enable RLS on all tables
ALTER TABLE products ENABLE ROW LEVEL SECURITY;
ALTER TABLE orders ENABLE ROW LEVEL SECURITY;
ALTER TABLE affiliates ENABLE ROW LEVEL SECURITY;
ALTER TABLE affiliate_clicks ENABLE ROW LEVEL SECURITY;
ALTER TABLE affiliate_sales ENABLE ROW LEVEL SECURITY;

-- Products: Everyone can read, only admins can write
CREATE POLICY "Public can view products" ON products
  FOR SELECT USING (true);

-- Orders: Users can view their own orders, admins can view all
CREATE POLICY "Users can view own orders" ON orders
  FOR SELECT USING (auth.uid() = user_id OR auth.uid() IN (SELECT id FROM admin_users));

CREATE POLICY "Users can create own orders" ON orders
  FOR INSERT WITH CHECK (auth.uid() = user_id);

-- ============================================
-- END OF SCHEMA
-- ============================================
