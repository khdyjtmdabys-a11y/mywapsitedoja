# دليل النشر والإعداد الكامل

## 🚀 النشر على Vercel

### الخطوة 1: رفع المشروع على GitHub
```bash
git init
git add .
git commit -m "Initial commit"
git branch -M main
git remote add origin https://github.com/yourusername/khadija-store.git
git push -u origin main
```

### الخطوة 2: ربط المشروع بـ Vercel
1. اذهب إلى [Vercel](https://vercel.com)
2. سجل الدخول بحسابك
3. اضغط على "Add New Project"
4. اختر مستودع GitHub
5. اضغط "Import"

### الخطوة 3: إعداد متغيرات البيئة
في Vercel Dashboard، أضف المتغيرات التالية:
- `VITE_SUPABASE_URL`
- `VITE_SUPABASE_ANON_KEY`

### الخطوة 4: النشر
اضغط "Deploy" وسيتم نشر المشروع تلقائياً.

---

## 🗄️ إعداد Supabase

### الخطوة 1: إنشاء مشروع جديد
1. اذهب إلى [Supabase](https://supabase.com)
2. سجل الدخول أو أنشئ حساباً جديداً
3. اضغط "New Project"
4. اختر Organization واسم المشروع
5. احفظ كلمة مرور قاعدة البيانات

### الخطوة 2: إنشاء الجداول

اذهب إلى SQL Editor في Supabase ونفذ الأكواد التالية:

#### جدول المنتجات (products)
```sql
CREATE TABLE products (
  id UUID DEFAULT gen_random_uuid() PRIMARY KEY,
  title TEXT NOT NULL,
  description TEXT NOT NULL,
  price NUMERIC NOT NULL,
  image TEXT NOT NULL,
  category TEXT NOT NULL CHECK (category IN ('books', 'courses', 'tools', 'offers')),
  type TEXT NOT NULL CHECK (type IN ('pdf', 'course', 'tool')),
  pdf_url TEXT,
  course_url TEXT,
  featured BOOLEAN DEFAULT false,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- إنشاء فهرس للبحث
CREATE INDEX idx_products_category ON products(category);
CREATE INDEX idx_products_featured ON products(featured);
```

#### جدول الطلبات (orders)
```sql
CREATE TABLE orders (
  id UUID DEFAULT gen_random_uuid() PRIMARY KEY,
  customer_name TEXT NOT NULL,
  whatsapp TEXT NOT NULL,
  product_name TEXT NOT NULL,
  payment_method TEXT NOT NULL,
  status TEXT NOT NULL DEFAULT 'pending' CHECK (status IN ('pending', 'paid', 'completed', 'cancelled')),
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- إنشاء فهرس
CREATE INDEX idx_orders_status ON orders(status);
CREATE INDEX idx_orders_created_at ON orders(created_at);
```

#### جدول المستخدمين (للمسؤولين)
```sql
CREATE TABLE admin_users (
  id UUID DEFAULT gen_random_uuid() PRIMARY KEY,
  email TEXT UNIQUE NOT NULL,
  password_hash TEXT NOT NULL,
  role TEXT NOT NULL DEFAULT 'admin',
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);
```

### الخطوة 3: إعداد Storage (لتخزين الصور والملفات)

1. اذهب إلى Storage في Supabase
2. أنشئ Bucket جديد باسم `products`
3. اجعله Public
4. أضف سياسة الوصول:

```sql
-- السماح للجميع بالقراءة
CREATE POLICY "Public Access" ON storage.objects
FOR SELECT USING (bucket_id = 'products');

-- السماح للمسؤولين بالرفع
CREATE POLICY "Admin Upload" ON storage.objects
FOR INSERT WITH CHECK (bucket_id = 'products');
```

### الخطوة 4: الحصول على مفاتيح API

1. اذهب إلى Settings > API
2. انسخ `Project URL` → هذا هو `VITE_SUPABASE_URL`
3. انسخ `anon public` key → هذا هو `VITE_SUPABASE_ANON_KEY`

---

## 🔐 إعداد المصادقة (Authentication)

### إنشاء حساب المسؤول

```sql
-- إضافة مستخدم مسؤول (كلمة المرور مشفرة)
INSERT INTO admin_users (email, password_hash, role)
VALUES (
  'admin@khadijamedabis.com',
  '$2b$10$YourHashedPasswordHere',
  'admin'
);
```

**ملاحظة:** في الإنتاج، استخدم Supabase Auth بدلاً من التخزين المباشر لكلمات المرور.

### تفعيل Supabase Auth

1. اذهب إلى Authentication > Providers
2. فعّل Email Provider
3. أضف نطاق البريد الإلكتروني المسموح به

---

## 📊 إضافة بيانات تجريبية

```sql
-- إضافة منتجات تجريبية
INSERT INTO products (title, description, price, image, category, type, featured) VALUES
('دليل العلاج المعرفي السلوكي', 'دليل شامل للعلاج المعرفي السلوكي مع تطبيقات عملية', 2500, 'https://images.unsplash.com/photo-1544716278-ca5e3f4abd8c?w=500', 'books', 'pdf', true),
('دورة أساسيات الاستشارة النفسية', 'دورة متكاملة لتعلم أساسيات الاستشارة النفسية', 4900, 'https://images.unsplash.com/photo-1516321318423-f06f85e504b3?w=500', 'courses', 'course', true),
('مقياس القلق والاكتئاب', 'أداة احترافية لقياس مستويات القلق والاكتئاب', 1500, 'https://images.unsplash.com/photo-1454165804606-c3d57bc86b40?w=500', 'tools', 'tool', false);
```

---

## 🔧 تحسينات الأداء

### 1. تمكين Caching
في `vite.config.ts`:
```javascript
export default {
  build: {
    rollupOptions: {
      output: {
        manualChunks: {
          vendor: ['react', 'react-dom'],
          motion: ['framer-motion'],
          router: ['react-router-dom']
        }
      }
    }
  }
}
```

### 2. تحسين الصور
استخدم خدمة مثل Cloudinary أو Imgix لضغط الصور تلقائياً.

### 3. تمكين Gzip/Brotli
Vercel يفعل ذلك تلقائياً.

---

## 📱 اختبار المشروع

### قبل النشر
```bash
# تشغيل محلي
npm run dev

# بناء للإنتاج
npm run build

# معاينة الإنتاج
npm run preview
```

### بعد النشر
1. اختبر جميع الصفحات
2. تأكد من عمل نموذج التواصل
3. اختبر لوحة التحكم
4. تأكد من روابط الواتساب
5. اختبر على الجوال

---

## 🎯 قائمة التحقق قبل الإطلاق

- [ ] تحديث جميع الروابط الاجتماعية
- [ ] تحديث معلومات الاتصال
- [ ] اختبار جميع طرق الدفع
- [ ] إضافة شعار المتجر
- [ ] تحسين محركات البحث (SEO)
- [ ] إعداد Google Analytics
- [ ] إضافة خريطة الموقع (Sitemap)
- [ ] اختبار الأمان
- [ ] نسخ احتياطي لقاعدة البيانات

---

## 📞 الدعم

للدعم الفني، تواصل عبر:
- واتساب: +213 77 25 67 35 8
- البريد: contact@khadijamedabis.com

---

**آخر تحديث:** 2024
**الإصدار:** 1.0.0
