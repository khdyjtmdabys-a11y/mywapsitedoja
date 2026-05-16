# متجر خديجة مدبس للأخصائية النفسانية

متجر إلكتروني احترافي لبيع المنتجات الرقمية والدورات التدريبية في مجال علم النفس.

## 🚀 المميزات

- ✅ تصميم فاخر واحترافي (Premium UI/UX)
- ✅ دعم كامل للغة العربية (RTL)
- ✅ متجاوب مع جميع الأجهزة (Mobile First)
- ✅ نظام إدارة محتوى (Admin Dashboard)
- ✅ طلب عبر الواتساب
- ✅ طرق دفع متعددة حسب الدولة
- ✅ Animations سلسة باستخدام Framer Motion
- ✅ SEO Optimized

## 🛠️ التقنيات المستخدمة

### Frontend
- React 19
- TypeScript
- Tailwind CSS 4
- Framer Motion
- React Router DOM
- Zustand (State Management)
- React Hot Toast

### Backend (Ready for Integration)
- Supabase (Database, Auth, Storage)

## 📦 التثبيت والتشغيل

### 1. تثبيت المكتبات
```bash
npm install
```

### 2. إعداد متغيرات البيئة
```bash
cp .env.example .env
```

ثم قم بتحديث القيم في ملف `.env`:
- `VITE_SUPABASE_URL`: رابط مشروع Supabase
- `VITE_SUPABASE_ANON_KEY`: مفتاح API

### 3. تشغيل المشروع
```bash
# وضع التطوير
npm run dev

# البناء للإنتاج
npm run build

# معاينة الإنتاج
npm run preview
```

## 🎯 صفحات المتجر

1. **الرئيسية** (`/`)
   - Hero Section احترافي
   - المنتجات المميزة
   - آراء العملاء
   - الأسئلة الشائعة
   - طرق الدفع

2. **المنتجات** (`/products`)
   - عرض جميع المنتجات
   - نظام فلترة وتصنيف
   - بحث متقدم

3. **الدورات** (`/courses`)
   - عرض الدورات التدريبية
   - تفاصيل كل دورة

4. **من نحن** (`/about`)
   - تعريف بالأخصائية
   - المؤهلات والخبرات

5. **تواصل معنا** (`/contact`)
   - نموذج تواصل
   - معلومات الاتصال
   - روابط السوشيال ميديا

## 🔐 لوحة التحكم

### الدخول
- الرابط: `/admin`
- البريد: `admin@khadijamedabis.com`
- كلمة المرور: `admin123`

### المميزات
- ✅ إضافة/تعديل/حذف المنتجات
- ✅ إدارة الدورات
- ✅ رفع الصور والملفات
- ✅ إدارة التصنيفات

## 📱 طرق الدفع

### الجزائر
- CCP بريد الجزائر
- الحساب: 71 / 10713087
- RIP: 00799999001071308752

### السعودية
- تحويل بنكي
- IBAN: SA77 8000 0866 6080 1137 0113

### مصر
- InstaPay: 01096069744
- Vodafone Cash

### سلطنة عمان
- حساب بنكي دولي
- IBAN: OM520270215081292360011

### التحويلات الدولية
- Western Union
- Remitly

## 🎨 التصميم

### الألوان
- Primary: `#1e3a5f` (أزرق داكن)
- Secondary: `#7c5a9e` (بنفسجي)
- Accent: `#d4af37` (ذهبي)
- Background: `#faf9f7` (أوف وايت)

### الخطوط
- Tajawal (Google Fonts)

## 📊 بنية قاعدة البيانات (Supabase)

### جدول المنتجات (products)
```sql
- id: uuid
- title: text
- description: text
- price: numeric
- image: text
- category: text (books, courses, tools, offers)
- type: text (pdf, course, tool)
- pdf_url: text
- course_url: text
- featured: boolean
- created_at: timestamp
```

### جدول الطلبات (orders)
```sql
- id: uuid
- customer_name: text
- whatsapp: text
- product_name: text
- payment_method: text
- status: text (pending, paid, completed, cancelled)
- created_at: timestamp
```

## 🔗 روابط مهمة

- [واتساب](https://wa.me/213772567358)
- [البريد الإلكتروني](mailto:contact@khadijamedabis.com)

## 📝 ملاحظات

- جميع الطلبات تتم عبر الواتساب
- بعد الدفع، يجب إرسال وصل التحويل لتأكيد الطلب
- المنتجات الرقمية تُرسل فوراً بعد تأكيد الدفع

## 👨‍💻 التطوير

لإضافة ميزات جديدة:

1. أضف المكونات في `src/components/`
2. أضف الصفحات في `src/pages/`
3. حدّث التوجيه في `src/App.tsx`
4. حدّث الحالة في `src/store/useStore.ts`

## 📄 الترخيص

جميع الحقوق محفوظة © 2024 متجر خديجة مدبس

---

**تم التطوير بواسطة فريق محترف** 🚀
