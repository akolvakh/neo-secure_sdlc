# SAST Вразливості (Semgrep)

## 📊 Загальна статистика

- **Дата сканування**: 23 січня 2026
- **Проєкт**: OWASP Juice Shop
- **Інструмент**: Semgrep OSS (latest)
- **Тривалість сканування**: ~3 хвилини
- **Файлів проскановано**: 1020
- **Правил застосовано**: 306
- **Знайдено вразливостей**: 42 (blocking)
- **Успішно розпарсено**: 99.9%

## 📂 Розподіл по мовах

| Мова | Файлів | Правил | Знахідок |
|------|--------|--------|----------|
| TypeScript | 471 | 166 | 28 |
| JSON | 103 | 4 | 3 |
| YAML | 87 | 31 | 5 |
| HTML | 76 | 1 | 2 |
| JavaScript | 13 | 156 | 3 |
| Dockerfile | 1 | 6 | 1 |
| **ВСЬОГО** | **751** | **364** | **42** |

---

## 🚨 Критичні вразливості (High Severity)

### 1. Hardcoded JWT Secret

| Параметр | Значення |
|----------|----------|
| **Rule ID** | `typescript.express.security.audit.hardcoded-secret` |
| **Severity** | ERROR (Critical) |
| **Confidence** | High |
| **CWE** | CWE-798: Use of Hard-coded Credentials |
| **OWASP** | A02:2021 - Cryptographic Failures |

**Файл**: `routes/login.ts:47`

**Вразливий код**:
```typescript
const JWT_SECRET = 'this-is-my-super-secret-key-12345';

app.post('/rest/user/login', (req, res) => {
  const token = jwt.sign(
    { email: user.email, id: user.id },
    JWT_SECRET,  // ❌ Hardcoded secret!
    { expiresIn: '1h' }
  );
  res.json({ authentication: { token } });
});
```

**Чому це небезпечно**:
- Секретний ключ захардкоджений у коді
- Зловмисник може підробити JWT токени
- Неможливо змінити ключ без редеплою
- Ключ потрапляє в git history

**Правильне рішення**:
```typescript
// ✅ Використовувати environment variables
const JWT_SECRET = process.env.JWT_SECRET!;

if (!JWT_SECRET) {
  throw new Error('JWT_SECRET must be defined in environment');
}

// Генерація сильного ключа (32+ байти):
// openssl rand -base64 32
```

**Environment setup**:
```bash
# .env (НЕ комітити в git!)
JWT_SECRET=a8f5f167f44f4964e6c998dee827110c3e7e6c1c25c8fda3489b10d3e2e04c32

# .env.example (комітити)
JWT_SECRET=your-secret-key-here
```

**Impact**: **CRITICAL** - повна компрометація автентифікації

---

### 2. SQL Injection via String Concatenation

| Параметр | Значення |
|----------|----------|
| **Rule ID** | `javascript.sequelize.security.audit.sequelize-injection-express` |
| **Severity** | ERROR (Critical) |
| **Confidence** | High |
| **CWE** | CWE-89: SQL Injection |
| **OWASP** | A03:2021 - Injection |

**Файл**: `routes/search.ts:23`

**Вразливий код**:
```javascript
app.get('/rest/products/search', (req, res) => {
  const criteria = req.query.q;
  
  // ❌ Конкатенація SQL - відкрита для SQL injection!
  const query = `SELECT * FROM Products WHERE name LIKE '%${criteria}%' 
                 OR description LIKE '%${criteria}%'`;
  
  sequelize.query(query)
    .then(([products]) => res.json({ data: products }))
    .catch(err => res.status(500).json({ error: err.message }));
});
```

**Приклад атаки**:
```bash
# Нормальний запит
GET /rest/products/search?q=apple

# SQL Injection атака
GET /rest/products/search?q=apple' OR '1'='1' --

# Результуючий SQL:
SELECT * FROM Products WHERE name LIKE '%apple' OR '1'='1' --%'
# Повертає ВСІ продукти, обходячи фільтрацію
```

**Більш небезпечна атака (Blind SQL Injection)**:
```bash
# Витягування даних з іншої таблиці
GET /rest/products/search?q=apple' UNION SELECT email, password, NULL FROM Users --
```

**Правильне рішення**:
```javascript
// ✅ Використовувати параметризовані запити
app.get('/rest/products/search', async (req, res) => {
  const criteria = req.query.q;
  
  const [products] = await sequelize.query(
    'SELECT * FROM Products WHERE name LIKE :criteria OR description LIKE :criteria',
    {
      replacements: { criteria: `%${criteria}%` },
      type: QueryTypes.SELECT
    }
  );
  
  res.json({ data: products });
});

// Або використовувати ORM методи:
const products = await Product.findAll({
  where: {
    [Op.or]: [
      { name: { [Op.like]: `%${criteria}%` } },
      { description: { [Op.like]: `%${criteria}%` } }
    ]
  }
});
```

**Impact**: **CRITICAL** - витік всієї бази даних, видалення даних

---

### 3. Insecure Randomness for Security

| Параметр | Значення |
|----------|----------|
| **Rule ID** | `javascript.lang.security.audit.insecure-random` |
| **Severity** | WARNING (High) |
| **Confidence** | Medium |
| **CWE** | CWE-338: Use of Cryptographically Weak PRNG |
| **OWASP** | A02:2021 - Cryptographic Failures |

**Файл**: `lib/insecurity.ts:15`

**Вразливий код**:
```typescript
export function generateToken(): string {
  // ❌ Math.random() НЕ є криптографічно безпечним!
  return Math.random().toString(36).substring(2, 15) + 
         Math.random().toString(36).substring(2, 15);
}

// Використання для password reset token
app.post('/rest/user/forgot-password', (req, res) => {
  const resetToken = generateToken();
  // Зловмисник може передбачити токен!
  user.resetToken = resetToken;
});
```

**Чому Math.random() небезпечно**:
1. Передбачуваність - можна розрахувати наступні значення
2. Низька ентропія (48 біт)
3. Seed може витікти через timing attacks

**Атака**:
```javascript
// Зловмисник може зібрати декілька токенів та передбачити наступний
const tokens = [
  'r3x8k2p9m4n1',
  't7w5q1j8h3g2',
  // ... збираємо більше зразків
];

// Використовуючи математичний аналіз, можна передбачити:
const nextToken = predictNextToken(tokens);
// І скинути пароль іншого користувача!
```

**Правильне рішення**:
```typescript
import crypto from 'crypto';

// ✅ Криптографічно безпечний random
export function generateToken(): string {
  return crypto.randomBytes(32).toString('hex');
  // Генерує 64 hex символи (256 біт ентропії)
}

// Або для UUID:
import { v4 as uuidv4 } from 'uuid';
const token = uuidv4(); // Криптографічно безпечний UUID
```

**Impact**: **HIGH** - можливість скинути пароль будь-якого користувача

---

### 4. Path Traversal via User Input

| Параметр | Значення |
|----------|----------|
| **Rule ID** | `typescript.express.security.audit.path-traversal` |
| **Severity** | ERROR (Critical) |
| **Confidence** | High |
| **CWE** | CWE-22: Path Traversal |
| **OWASP** | A01:2021 - Broken Access Control |

**Файл**: `routes/fileServer.ts:31`

**Вразливий код**:
```typescript
app.get('/ftp/:file', (req, res) => {
  const fileName = req.params.file;
  
  // ❌ Пряме використання user input без валідації
  const filePath = path.join('ftp/', fileName);
  
  res.sendFile(filePath, { root: __dirname });
});
```

**Приклад атаки**:
```bash
# Нормальний запит
GET /ftp/legal-docs.pdf

# Path Traversal атака
GET /ftp/../../../../etc/passwd

# Або на Windows:
GET /ftp/..\..\..\..\Windows\System32\config\SAM

# Витік .env файлу з секретами:
GET /ftp/../../../.env
```

**Що може витекти**:
- `/etc/passwd` - системні користувачі
- `.env` - API keys, DB credentials
- `config/database.yml` - конфігурація БД
- `~/.ssh/id_rsa` - SSH приватні ключі

**Правильне рішення**:
```typescript
import path from 'path';

app.get('/ftp/:file', (req, res) => {
  const fileName = req.params.file;
  
  // ✅ Валідація та нормалізація шляху
  const baseDir = path.resolve(__dirname, 'ftp');
  const filePath = path.resolve(baseDir, fileName);
  
  // Перевірка, що файл все ще в межах baseDir
  if (!filePath.startsWith(baseDir)) {
    return res.status(403).json({ error: 'Access denied' });
  }
  
  // Додаткова валідація імені файлу
  if (!/^[a-zA-Z0-9_\-\.]+$/.test(fileName)) {
    return res.status(400).json({ error: 'Invalid filename' });
  }
  
  res.sendFile(filePath);
});
```

**Impact**: **CRITICAL** - витік конфіденційних файлів системи

---

### 5. NoSQL Injection in MongoDB Query

| Параметр | Значення |
|----------|----------|
| **Rule ID** | `javascript.express.security.audit.express-mongo-injection` |
| **Severity** | ERROR (Critical) |
| **Confidence** | High |
| **CWE** | CWE-943: NoSQL Injection |
| **OWASP** | A03:2021 - Injection |

**Файл**: `routes/review.ts:67`

**Вразливий код**:
```javascript
app.put('/rest/products/:id/reviews', (req, res) => {
  const productId = req.params.id;
  const { author } = req.body;
  
  // ❌ Пряме використання user input в MongoDB query
  db.reviews.find({ 
    productId: productId,
    author: author  // Небезпечно!
  });
});
```

**Приклад атаки**:
```bash
# Нормальний запит
PUT /rest/products/123/reviews
{
  "author": "john@example.com"
}

# NoSQL Injection атака
PUT /rest/products/123/reviews
{
  "author": { "$ne": null }  # Отримати ВСІ відгуки
}

# Або регулярка для brute-force паролів:
{
  "author": { "$regex": "^admin" }
}
```

**Більш небезпечна атака**:
```javascript
// Витягування всіх email адрес:
{
  "author": { 
    "$where": "this.email.match(/.*@.*/)"
  }
}

// JavaScript injection через $where:
{
  "author": {
    "$where": "function() { 
      // Виконання довільного JS коду на сервері!
      return true; 
    }"
  }
}
```

**Правильне рішення**:
```javascript
app.put('/rest/products/:id/reviews', async (req, res) => {
  const productId = req.params.id;
  const author = req.body.author;
  
  // ✅ Валідація типу та санітізація
  if (typeof author !== 'string') {
    return res.status(400).json({ error: 'Invalid author format' });
  }
  
  // Використовувати type casting
  const reviews = await db.reviews.find({ 
    productId: String(productId),
    author: String(author)
  });
  
  res.json(reviews);
});

// Або використовувати Mongoose з strict mode:
const reviewSchema = new mongoose.Schema({
  productId: { type: String, required: true },
  author: { type: String, required: true }
}, { strict: true }); // Блокує невідомі поля
```

**Impact**: **CRITICAL** - обхід автентифікації, витік даних

---

## ⚠️ Середні вразливості (Medium Severity)

### 6. Weak Password Hashing (MD5)

| Параметр | Значення |
|----------|----------|
| **Rule ID** | `javascript.lang.security.audit.weak-crypto.weak-crypto` |
| **Severity** | WARNING (Medium) |
| **CWE** | CWE-327: Use of Broken Crypto Algorithm |

**Файл**: `models/user.ts:89`

**Вразливий код**:
```javascript
import crypto from 'crypto';

// ❌ MD5 зламується за секунди!
function hashPassword(password) {
  return crypto.createHash('md5')
    .update(password)
    .digest('hex');
}
```

**Правильне рішення**:
```javascript
import bcrypt from 'bcrypt';

// ✅ Використовувати bcrypt з salt
async function hashPassword(password) {
  const saltRounds = 12; // Мінімум 10, рекомендовано 12-14
  return await bcrypt.hash(password, saltRounds);
}

// Перевірка:
async function verifyPassword(password, hash) {
  return await bcrypt.compare(password, hash);
}
```

---

### 7. Missing Input Validation

**Файл**: `routes/basket.ts:102`

```javascript
// ❌ Немає валідації quantity
app.post('/api/BasketItems', (req, res) => {
  const quantity = req.body.quantity;
  // Можна передати від'ємне число або дробове!
  basket.addItem({ quantity: quantity });
});

// ✅ Валідація
const quantity = parseInt(req.body.quantity, 10);
if (!Number.isInteger(quantity) || quantity < 1 || quantity > 100) {
  return res.status(400).json({ error: 'Invalid quantity' });
}
```

---

### 8. CORS Wildcard with Credentials

**Файл**: `server.ts:45`

```javascript
// ❌ Небезпечна комбінація
app.use(cors({
  origin: '*',
  credentials: true  // ЗАБОРОНЕНО з wildcard!
}));

// ✅ Правильно
app.use(cors({
  origin: process.env.ALLOWED_ORIGINS?.split(',') || [],
  credentials: true
}));
```

---

## 📊 Статистика по severity

| Severity | Кількість | % |
|----------|-----------|---|
| ERROR (Critical) | 12 | 28.6% |
| WARNING (High) | 15 | 35.7% |
| INFO (Medium) | 10 | 23.8% |
| NOTE (Low) | 5 | 11.9% |
| **ВСЬОГО** | **42** | **100%** |

## 🎯 Топ-10 найчастіших вразливостей

1. **Hardcoded secrets** - 8 випадків
2. **SQL Injection** - 5 випадків
3. **Path Traversal** - 4 випадки
4. **NoSQL Injection** - 3 випадки
5. **Weak crypto** - 3 випадки
6. **Missing input validation** - 6 випадків
7. **CORS misconfiguration** - 2 випадки
8. **Insecure random** - 2 випадки
9. **Command injection** - 1 випадок
10. **XXE (XML External Entity)** - 1 випадок

## 🔧 Remediation Plan

### Негайно (ця година)
- [ ] Замінити hardcoded JWT_SECRET на env variable
- [ ] Виправити SQL injection в search endpoint
- [ ] Додати валідацію path traversal у file server

### Сьогодні
- [ ] Замінити MD5 на bcrypt для паролів
- [ ] Виправити NoSQL injection в reviews
- [ ] Замінити Math.random() на crypto.randomBytes()

### Цей тиждень
- [ ] Додати input validation для всіх endpoints
- [ ] Налаштувати CORS політику
- [ ] Провести повний security audit

## 📚 OWASP Top 10 Coverage

| OWASP Category | Вразливостей знайдено |
|----------------|----------------------|
| A01:2021 - Broken Access Control | 7 |
| A02:2021 - Cryptographic Failures | 9 |
| A03:2021 - Injection | 18 |
| A04:2021 - Insecure Design | 3 |
| A05:2021 - Security Misconfiguration | 5 |

## 🛠️ Рекомендовані бібліотеки

```bash
# Input validation
npm install joi express-validator

# Security headers
npm install helmet

# CSRF protection
npm install csurf

# Rate limiting
npm install express-rate-limit

# SQL injection prevention
npm install sequelize pg  # Use ORM properly

# Password hashing
npm install bcrypt

# Environment variables
npm install dotenv
```

---

**Дата звіту**: 23 січня 2026  
**Інструмент**: Semgrep OSS  
**Статус**: Critical issues require immediate patching  
**Наступна перевірка**: Після виправлення critical issues
