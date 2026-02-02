---

# ClaudiusCast

![ClaudiusCast Preview](https://raw.githubusercontent.com/AldeabAhmed/ClaudiusCast/main/Claudius.png)

**كلاديوس كاست** هو مشروع **مفتوح المصدر** لبث القنوات الرياضية ويهدف إلى توفير تجربة **مجانية** و مشاهدة **سريعة، نظيفة، وبدون أي إعلانات أو اشتراكات**.


> 🎯 لا إعلانات
> 🎯 لا تتبع
> 🎯 لا اشتراك
> 🎯 مجاني للجميع

---

## 🧠 فكرة المشروع

يقوم ClaudiusCast بـ:

* جلب رابط البث الحقيقي ديناميكيًا
* تجاوز التعقيدات اليدوية
* تشغيل البث عبر **mpv** أو **VLC**
* إتاحة الرابط للمستخدم لاستخدامه كما يشاء

المشروع **قابل للتعديل بالكامل** حسب:

* نظام التشغيل
* نوع المعالج
* مشغل الوسائط المفضل

---

## ✨ المميزات

* 📺 بث مباشر بجودة عالية
* 🚫 بدون إعلانات نهائيًا
* 🧩 مفتوح المصدر وقابل للتطوير
* 🖥️ يعمل على macOS / Linux / Windows (WSL)
* 🎥 يدعم **mpv** و **VLC**
* 🔗 إمكانية استخراج رابط البث

---

## ⚙️ المتطلبات

* `bash`
* `curl`
* `jq`
* أحد المشغلات:

  * `mpv` (افتراضي)
  * `vlc` (اختياري)

---

## 🍎 macOS (Intel & Apple Silicon)

> ✅ **متوافق بالكامل مع Apple Silicon (M1 / M2 / M3)**
> تم بناء المشروع واختباره على هذه البيئة.

### تثبيت المتطلبات

```bash
brew update
brew install mpv vlc jq curl
```

### التشغيل

```bash
git clone https://github.com/AldeabAhmed/ClaudiusCast.git
cd ClaudiusCast
chmod +x claudiusCast.sh
./claudiusCast.sh
```

---

## 🐧 Linux (Ubuntu / Debian)

### تثبيت المتطلبات

```bash
sudo apt update
sudo apt install -y mpv vlc jq curl
```

### التشغيل

```bash
git clone https://github.com/AldeabAhmed/ClaudiusCast.git
cd ClaudiusCast
chmod +x claudiusCast.sh
./claudiusCast.sh
```

---

## 🎥 التشغيل عبر VLC بدل mpv

### 1️⃣ طباعة رابط البث (Echo Mode)

يمكنك تعديل السكربت وإضافة السطر التالي **بعد استخراج `STREAM_URL`**:

```bash
echo "[STREAM URL]"
echo "$STREAM_URL"
```

بهذا الشكل سيقوم السكربت بـ:

* جلب الرابط
* طباعته في الطرفية
* تمكينك من نسخه وتشغيله يدويًا في VLC

---

### 2️⃣ تشغيل VLC مباشرة من السكربت (اختياري)

استبدل أمر mpv بـ:

```bash
vlc "$STREAM_URL" --fullscreen --quiet
```

---

## 🪟 Windows (WSL + VLC)

> ⚠️ Windows غير مدعوم مباشرة
> ✔️ **مدعوم عبر WSL (Ubuntu)**

### الخطوات

#### 1️⃣ تثبيت WSL

من PowerShell:

```powershell
wsl --install
```

#### 2️⃣ داخل Ubuntu (WSL)

```bash
sudo apt update
sudo apt install -y jq curl
```

> ⚠️ لا حاجة لتثبيت mpv داخل WSL إذا كنت ستستخدم VLC على Windows

---

### 3️⃣ استخراج رابط البث فقط

شغّل السكربت داخل WSL، وبعد ظهور الرابط:

```text
[STREAM URL]
https://example-stream.m3u8
```

---

### 4️⃣ التشغيل عبر VLC (Windows)

* افتح **VLC**
* Media → Open Network Stream
* الصق الرابط
* Play ▶️

---

## 🔧 التخصيص والتعديل

يمكنك تعديل:

* القنوات: `CHANNEL_NAMES`
* المعرفات: `CHANNEL_IDS`
* الدولة: `region`
* المشغل: mpv / vlc
* شكل الواجهة بالكامل
 ---

## ⚠️ إخلاء المسؤولية

هذا المشروع:

* غير رسمي
* لأغراض تعليمية وبحثية فقط
* لا يتحمل المطور أي مسؤولية قانونية عن سوء الاستخدام

**أنت وحدك المسؤول عن استخدامك.**

---

## 💖 دعم المشروع

ClaudiusCast **مجاني بالكامل وبدون إعلانات**.
إذا أحببت المشروع ورغبت بدعمه ولو بالقليل:

**PayPal:**
📧 `aldeab.ahmed@gmail.com`

دعمك يساعد في:

* تطوير المشروع
* تحسين الاستقرار
* إضافة ميزات جديدة

---

## 📄 الترخيص

هذا المشروع مرخص تحت **MIT License**
الاستخدام، التعديل، والتوزيع مسموح مع الإشارة للمصدر.

---

## 👨‍💻 المطور

**Ahmed Aldeab**
Twitter: [@0xfa7b](https://x.com/0xfa7b)

---

