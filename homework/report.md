# 📋 Домашнє завдання: Проєктування криптозахисту для мікросервісу

**Студент**: Антон Кольвах  
**Дата виконання**: 23 січня 2026  
**Сценарій**: Сервіс зберігання медичних записів (мікросервісна архітектура)

---

## ⚙️ Підхід до виконання ДЗ:

- [x] **Варіант 2**: Готовий доопрацьовувати для підвищення балу

---

## 1️⃣ Дані, що потребують захисту

### 1.1. Критично чутливі медичні дані (HIPAA PHI):

**Protected Health Information (PHI):**
- ПІБ пацієнтів (повне ім'я, прізвище, по батькові)
- ID медичних карток та номери страхових полісів
- Діагнози та історія захворювань
- Результати лабораторних аналізів (аналізи крові, біопсія, генетичні тести)
- Призначення ліків та історія лікування
- Медичні зображення (рентген, МРТ, КТ, УЗД знімки)
- Дані про вакцинацію та алергії
- Психіатричні записи та результати консультацій
- Електронні підписи лікарів на висновках та рецептах

### 1.2. Персональні ідентифікаційні дані (GDPR):

**Personally Identifiable Information (PII):**
- Email адреси пацієнтів та медичного персоналу
- Номери мобільних телефонів
- Домашні адреси проживання
- Дати народження
- Номери соціального страхування / ІПН
- Банківські реквізити для оплати консультацій
- IP-адреси та session cookies

### 1.3. Дані автентифікації та доступу:

**Authentication & Authorization:**
- Паролі користувачів (хеші Argon2id)
- JWT access tokens (термін дії 15 хв)
- JWT refresh tokens (термін дії 7 днів)
- MFA seeds (TOTP секрети для Google Authenticator)
- API ключі для інтеграцій з лабораторіями
- OAuth 2.0 токени для сторонніх сервісів (Google Health, Apple HealthKit)
- Session IDs для веб-сесій

### 1.4. Системні та операційні дані:

**Infrastructure & Operations:**
- Ключі шифрування баз даних (AES-256 master keys)
- TLS/mTLS приватні ключі та сертифікати
- RSA приватні ключі для підпису JWT (2048-bit)
- Конфігураційні файли з database credentials
- Audit logs (логи доступу до медичних записів)
- Backup архіви з зашифрованими даними

---

## 2️⃣ Аналіз загроз за методологією STRIDE

### 2.1. **S**poofing Identity (Підміна ідентичності) 🎭

#### Сценарій загрози:
Зловмисник проводить phishing-атаку на лікаря клініки. Лікар отримує email, що начебто від IT-відділу з текстом: *"Термінове оновлення системи! Підтвердіть ваші облікові дані: [фішинговий сайт]"*. Лікар переходить за посиланням, вводить логін та пароль на підробному сайті, що виглядає ідентично до справжнього. Зловмисник перехоплює credentials і входить у систему під обліковим записом лікаря.

**Альтернативний сценарій:** Хакер компрометує один із мікросервісів (наприклад, сервіс нотифікацій) і видає себе за сервіс авторизації. Підробний сервіс видає фейкові JWT токени з правами адміністратора, отримуючи доступ до всіх медичних записів.

#### Наслідки атаки:
- ❌ Несанкціонований доступ до 500+ медичних карт пацієнтів лікаря
- ❌ Крадіжка PHI (Protected Health Information) — діагнозів, результатів аналізів
- ❌ Можливість змінювати призначення ліків → небезпека для життя пацієнтів
- ❌ Порушення HIPAA Security Rule § 164.312(a) → штраф до $1.5M за інцидент
- ❌ Втрата репутації медичного закладу, судові позови від пацієнтів
- ❌ Можливість продажу медичних даних на darknet

---

### 2.2. **T**ampering (Несанкціонована зміна даних) 🔧

#### Сценарій загрози:
Зловмисник використовує SQL Injection вразливість у сервісі перегляду результатів аналізів. Виконує запит:
```sql
UPDATE lab_results 
SET glucose_level = 90, hemoglobin = 140 
WHERE patient_id = '12345' AND test_date = '2026-01-20';
```

Пацієнт з діабетом має реальний рівень глюкози 250 mg/dL (критично високий), але у системі записано "нормальний" результат 90 mg/dL. Лікар, бачачи нормальні показники, не коригує дозу інсуліну.

**Альтернативний сценарій:** Man-in-the-Middle атака між мікросервісами. Зловмисник перехоплює HTTP запит з результатами аналізів і змінює JSON payload перед відправкою до сервісу лікаря:
```json
// Оригінал:
{"patient_id": "12345", "hiv_test": "positive"}
// Змінено:
{"patient_id": "12345", "hiv_test": "negative"}
```

#### Наслідки атаки:
- ❌ Помилкові діагнози через підроблені дані
- ❌ Неправильне лікування → летальний випадок пацієнта
- ❌ Зміна медичних зображень (рентгенів) → непотрібні операції
- ❌ Страхові компанії отримують неправдиві дані → фінансові втрати
- ❌ Юридична відповідальність клініки за medical malpractice
- ❌ Втрата довіри до електронних медичних систем

---

### 2.3. **R**epudiation (Відмова від виконаних дій) 🚫

#### Сценарій загрози:
Лікар помилково ставить діагноз "злоякісна пухлина" пацієнту, який насправді здоровий. Пацієнт проходить хіміотерапію, яка спричиняє серйозні побічні ефекти. Через 2 тижні помилку виявлено, і лікар **тихо змінює діагноз у системі** на правильний, видаляє оригінальний запис.

Оскільки система не має immutable audit trail з цифровими підписами:
- Немає доказів, що лікар колись ставив помилковий діагноз
- Немає timestamp'ів змін записів
- Лікар заперечує будь-яку провину в суді

**Альтернативний сценарій:** Адміністратор системи виявляє витік даних (зловмисник викрав 10,000 медичних карт). Адміністратор видаляє всі логи доступу за останні 30 днів, щоб приховати факт, що витік стався через його недбалість (залишив дефолтний пароль `admin/admin`).

#### Наслідки атаки:
- ❌ Неможливість встановити, хто виконав дію (змінив діагноз, видалив дані)
- ❌ Відсутність accountability — медперсонал не несе відповідальності
- ❌ Юридичні суперечки без можливості довести факти
- ❌ Порушення HIPAA § 164.312(b) — audit controls requirement
- ❌ Неможливість розслідувати security incidents
- ❌ Культура безвідповідальності серед персоналу

---

### 2.4. **I**nformation Disclosure (Витік конфіденційної інформації) 🔓

#### Сценарій загрози №1: Незашифрована база даних
Хакер отримує доступ до PostgreSQL сервера через вразливість у версії бібліотеки (CVE-2023-XXXX). Виконує команду:
```sql
SELECT * FROM patients WHERE diagnosis LIKE '%HIV%' OR diagnosis LIKE '%cancer%';
```

Оскільки дані зберігаються у **plaintext** (без шифрування), зловмисник отримує:
- ПІБ 1,200 пацієнтів з діагнозом ВІЛ/СНІД
- 3,500 пацієнтів з онкологічними захворюваннями
- Їхні адреси, номери телефонів, email

Дані виставляються на продаж на darknet форумі за $50,000.

#### Сценарій загрози №2: Відсутність HTTPS
Лікар підключається до системи через публічний WiFi у кафе (незахищена мережа). Зловмисник у тій самій мережі запускає Wireshark і перехоплює трафік. Оскільки з'єднання йде через **HTTP** (не HTTPS), всі дані передаються у відкритому вигляді:
```
POST /api/login HTTP/1.1
Content-Type: application/json

{"email": "doctor@hospital.com", "password": "MySecretPass123"}
```

Зловмисник бачить пароль лікаря і всі медичні дані пацієнтів, які він переглядав.

#### Сценарій загрози №3: Логування чутливих даних
У application logs записано:
```
[2026-01-23 10:35:22] INFO - User login: email=patient@gmail.com, password=SecretPass456
[2026-01-23 10:36:18] INFO - Patient data accessed: SSN=123-45-6789, diagnosis=HIV+, doctor_notes="Patient is high-risk..."
[2026-01-23 10:37:05] DEBUG - JWT token generated: eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9...
```

DevOps-інженер, який має доступ до Elasticsearch для перегляду логів, **бачить всі паролі, SSN, діагнози та токени**. Логи не шифруються і зберігаються 1 рік.

#### Наслідки атаки:
- ❌ Витік 100,000+ медичних карт з PHI на darknet
- ❌ GDPR штраф: до €20M або 4% річного обороту компанії (більше з двох)
- ❌ HIPAA штраф: $100-$50,000 за **кожен** витік запису × 100,000 = потенційно $5 млрд
- ❌ Class action lawsuit від пацієнтів — компенсації у мільйони доларів
- ❌ Репутаційні збитки — пацієнти відмовляються користуватись сервісом
- ❌ Дискримінація пацієнтів (роботодавці дізнаються про діагнози)
- ❌ Шантаж пацієнтів (зловмисники вимагають викуп за нерозголошення)

---

## 3️⃣ Криптографічні механізми захисту

### 3.1. Захист проти Spoofing (Підміна ідентичності)

#### Обрані механізми:

| Механізм | Алгоритм/Технологія | Параметри |
|----------|---------------------|-----------|
| **JWT з асиметричним підписом** | RS256 (RSA-SHA256) | 2048-bit RSA ключ |
| **Multi-Factor Authentication** | TOTP (Time-based OTP) | RFC 6238, SHA-1, 30 сек |
| **Mutual TLS (mTLS)** | TLS 1.3 + client certificates | X.509 cert, 2048-bit RSA |
| **Біометрія** (опційно) | FIDO2/WebAuthn | Fingerprint, Face ID |

#### Детальне обґрунтування:

**1. Чому RS256, а не HS256 для JWT?**

**RS256 (RSA + SHA256):**
- ✅ **Асиметрична криптографія**: приватний ключ лише на auth-сервері, публічний розподіляється між мікросервісами
- ✅ Навіть якщо зловмисник скомпрометує мікросервіс, він **не зможе підробити JWT**, бо немає приватного ключа
- ✅ Публічний ключ можна опублікувати через JWKS endpoint (`https://auth.hospital.com/.well-known/jwks.json`)
- ✅ Відповідає OAuth 2.0 / OpenID Connect стандартам

**HS256 (HMAC + SHA256):**
- ❌ **Симетрична криптографія**: один секрет на всіх серверах
- ❌ Компрометація одного мікросервісу = компрометація всієї системи
- ❌ Кожен сервіс може не тільки **перевіряти**, а й **генерувати** токени → ризик insider threats

**Висновок:** RS256 забезпечує isolation — навіть якщо хакер отримає доступ до сервісу A, він не зможе видавати себе за сервіс B.

---

**2. Чому Multi-Factor Authentication обов'язковий?**

**Статистика:**
- 81% витоків пов'язані з викраденими паролями (Verizon DBIR 2023)
- MFA знижує ризик account takeover на **99.9%** (Microsoft Security Report 2019)

**TOTP (Time-based One-Time Password):**
- Генерується на фізичному пристрої користувача (телефон з Google Authenticator)
- Код оновлюється кожні **30 секунд**
- Навіть якщо зловмисник викрав пароль через phishing, йому потрібен **фізичний доступ** до телефону лікаря
- Відповідає HIPAA Security Rule § 164.312(a)(2)(i) — unique user identification

**Альтернативи:**
- SMS OTP — ⚠️ вразливий до SIM swapping attacks
- Email OTP — ⚠️ якщо email скомпрометовано, MFA не працює
- Hardware keys (YubiKey) — ✅ найбезпечніше, але дорого

---

**3. Чому Mutual TLS (mTLS) між мікросервісами?**

**Проблема звичайного TLS:**
- Клієнт перевіряє сертифікат сервера
- Сервер **НЕ перевіряє** сертифікат клієнта
- Зловмисник може підняти власний мікросервіс і робити запити до інших сервісів

**mTLS (Mutual TLS):**
- ✅ **Взаємна автентифікація**: сервіс A перевіряє сертифікат сервісу B, і навпаки
- ✅ Кожен мікросервіс має унікальний X.509 сертифікат, виданий внутрішнім CA
- ✅ Zero Trust Architecture — не довіряємо навіть внутрішній мережі
- ✅ Захист від підміни мікросервісів зловмисником

**Реалізація:**
- Istio service mesh з автоматичними mTLS сертифікатами
- Або власний internal CA з cert-manager у Kubernetes

---

### 3.2. Захист проти Tampering (Зміна даних)

#### Обрані механізми:

| Механізм | Алгоритм | Застосування |
|----------|----------|--------------|
| **HMAC для API** | HMAC-SHA256 | Підпис HTTP запитів |
| **Digital Signatures** | RSA-PSS 2048-bit | Підпис медичних документів |
| **AES-GCM** | AES-256-GCM | Authenticated encryption БД |
| **Database constraints** | Foreign keys, triggers | Цілісність на рівні БД |

#### Детальне обґрунтування:

**1. Чому HMAC-SHA256 для API запитів?**

**Проблема без HMAC:**
- Зловмисник перехоплює HTTP запит через MITM атаку
- Змінює тіло запиту (наприклад, `{"user_id": 123}` → `{"user_id": 999}`)
- Сервер приймає підроблений запит

**Рішення — HMAC підпис:**
```
signature = HMAC-SHA256(secret_key, method + url + body + timestamp)
```

Кожен API запит містить заголовок:
```
X-Signature: 8f7a3b2e91c4d5e6f7a8b9c0d1e2f3a4b5c6d7e8f9a0b1c2d3e4f5a6b7c8d9e0
X-Timestamp: 1706020522
```

- ✅ Сервер перевіряє підпис — якщо тіло запиту змінено, підпис не збігається
- ✅ Timestamp захищає від **replay attacks** (повторна відправка старого запиту)
- ✅ SHA256 стійкий до collision attacks (на відміну від MD5/SHA1)

---

**2. Чому RSA-PSS для медичних документів?**

**Сценарій:** Лікар формує електронний рецепт:
```
Пацієнт: Іван Петренко
Препарат: Інсулін 100 ОД/мл
Дозування: 20 ОД перед їжею
Виписав: Д-р Коваленко, 23.01.2026
```

Лікар підписує документ **приватним RSA ключем**:
```
signature = RSA-PSS-Sign(doctor_private_key, SHA256(document))
```

- ✅ Будь-хто може перевірити підпис **публічним ключем** лікаря
- ✅ Якщо хтось змінить хоча б один символ у рецепті — підпис стане невалідним
- ✅ Юридична сила документа (non-repudiation) — лікар не може заперечити, що підписав рецепт
- ✅ PSS (Probabilistic Signature Scheme) — безпечніший за PKCS#1 v1.5

---

**3. Чому AES-GCM, а не AES-CBC?**

**AES-256-GCM (Galois/Counter Mode):**
- ✅ **AEAD** (Authenticated Encryption with Associated Data) = шифрування + MAC в одному
- ✅ Генерує **authentication tag** (128 біт)
- ✅ Якщо зловмисник змінить зашифровані дані, GCM виявить підробку через невалідний tag
- ✅ Швидкість: апаратне прискорення AES-NI на сучасних процесорах
- ✅ NIST-рекомендований режим

**AES-256-CBC (Cipher Block Chaining):**
- ❌ Лише шифрування, **без аутентифікації**
- ❌ Потрібен окремий HMAC для перевірки цілісності
- ❌ Вразливий до **padding oracle attacks** (CVE-2014-3566 POODLE)
- ❌ Проблеми з random IV generation

**Висновок:** GCM забезпечує **confidentiality + integrity** одночасно, без потреби окремого MAC.

---

### 3.3. Захист проти Repudiation (Відмова від дій)

#### Обрані механізми:

| Механізм | Алгоритм | Застосування |
|----------|----------|--------------|
| **Digital Signatures** | EdDSA (Ed25519) | Підпис кожної дії користувача |
| **Immutable Audit Log** | Append-only DB (WORM) | Незмінне сховище подій |
| **NTP Synchronization** | NTPv4 з автентифікацією | Точні timestamps |
| **Blockchain** (опційно) | Private Ethereum | Ланцюг підписаних блоків |

#### Детальне обґрунтування:

**1. Чому EdDSA (Ed25519), а не RSA?**

**EdDSA (Edwards-curve Digital Signature Algorithm):**
- ✅ **Швидше**: підпис 64 байти vs 256 байт у RSA-2048
- ✅ **Детерміністичний**: не потребує якісного RNG під час підпису (на відміну від ECDSA)
- ✅ **Стійкість до side-channel attacks**: менш вразливий до timing attacks
- ✅ Сучасний стандарт (RFC 8032)

**Реалізація:**
Кожна зміна у базі даних підписується:
```
action_data = {
  "user_id": "doctor_123",
  "action": "UPDATE",
  "table": "patients",
  "record_id": "patient_456",
  "timestamp": "2026-01-23T10:35:22Z",
  "changes": {"diagnosis": "Type 2 Diabetes"},
  "data_hash": "SHA256(old_data + new_data)"
}

signature = Ed25519-Sign(user_private_key, JSON(action_data))
```

- ✅ Неможливо заперечити дію — є криптографічний доказ
- ✅ Timestamp доводить, коли саме зроблено зміну
- ✅ Hash старих/нових даних доводить, що саме змінено

---

**2. Чому Immutable Audit Log (WORM)?**

**WORM (Write Once, Read Many):**
- ✅ Після запису log entry **неможливо змінити** чи видалити
- ✅ Навіть адміністратор бази даних не може затерти сліди
- ✅ Відповідає HIPAA § 164.312(b) — audit controls

**Реалізація у PostgreSQL:**
```sql
CREATE TABLE audit_log (
  id SERIAL PRIMARY KEY,
  timestamp TIMESTAMPTZ DEFAULT NOW(),
  user_id TEXT NOT NULL,
  action TEXT NOT NULL,
  data JSONB NOT NULL,
  signature TEXT NOT NULL,
  CONSTRAINT no_updates CHECK (FALSE) -- Заборона UPDATE
);

-- Trigger заборони DELETE
CREATE TRIGGER prevent_delete
  BEFORE DELETE ON audit_log
  FOR EACH ROW EXECUTE FUNCTION reject_delete();
```

**Альтернативи:**
- AWS S3 Object Lock (Compliance Mode) — файли неможливо видалити навіть root користувачем
- PostgreSQL з read-only replica для audit logs
- Immutable data structures (Event Sourcing pattern)

---

**3. Чому NTP синхронізація критично важлива?**

**Проблема без NTP:**
- Сервер A має час: `2026-01-23 10:35:22`
- Сервер B має час: `2026-01-23 10:38:15` (різниця 3 хвилини)
- У судовій справі неможливо відтворити послідовність подій

**NTPv4 з автентифікацією:**
- ✅ Синхронізація часу між серверами (точність до мілісекунд)
- ✅ Symmetric key authentication — захист від підміни NTP відповідей
- ✅ Всі сервери мають **єдиний вірний час** (UTC)

---

### 3.4. Захист проти Information Disclosure (Витік даних)

#### Обрані механізми:

| Механізм | Алгоритм | Застосування |
|----------|----------|--------------|
| **Encryption at Rest** | AES-256-GCM | PostgreSQL TDE |
| **Encryption in Transit** | TLS 1.3 | Всі HTTPS з'єднання |
| **File Encryption** | ChaCha20-Poly1305 | Медичні зображення у S3 |
| **Password Hashing** | Argon2id | Хеші паролів у БД |
| **Key Management** | AWS KMS (HSM) | Master keys у FIPS 140-2 HSM |
| **RBAC** | Role-Based Access Control | Мінімальні права доступу |
| **Data Masking** | Partial masking | Логи без чутливих даних |

#### Детальне обґрунтування:

**1. Чому AES-256-GCM для шифрування БД?**

**Transparent Data Encryption (TDE):**
```
Plaintext: {"patient_id": "123", "diagnosis": "HIV+"}
    ↓ AES-256-GCM encrypt
Ciphertext: a8f3e9d2c4b7a1e5f8d3c9b2a6e4f1d8c3b9a2e7f4d1c8b3a9e2f7d4c1b8a3e9
```

- ✅ Навіть якщо зловмисник отримає **фізичний доступ до дисків**, дані зашифровані
- ✅ GCM забезпечує **integrity** — зміна зашифрованих даних виявляється
- ✅ Прозоре шифрування — додаток **не змінюється**, БД шифрує автоматично
- ✅ Ключі зберігаються в AWS KMS (HSM), а не на диску

**Чому не шифрувати на рівні додатку?**
- ❌ Складніше — кожен сервіс має імплементувати шифрування
- ❌ Ризик помилок — розробник може забути зашифрувати поле
- ❌ Неможливо робити SQL запити по зашифрованих даних

---

**2. Чому TLS 1.3, а не TLS 1.2?**

**TLS 1.3 переваги:**
- ✅ **Швидший handshake**: 1-RTT замість 2-RTT (0-RTT для resumed sessions)
- ✅ **Видалені застарілі cipher suites**: RC4, 3DES, SHA-1, MD5
- ✅ **Forward secrecy за замовчуванням**: ephemeral Diffie-Hellman keys
- ✅ **Зашифрований handshake**: Server Certificate Message шифрується
- ✅ **Менше вразливостей**: немає Heartbleed, POODLE, BEAST

**Cipher suites TLS 1.3:**
```
TLS_AES_256_GCM_SHA384           # Рекомендовано
TLS_CHACHA20_POLY1305_SHA256     # Для мобільних без AES-NI
TLS_AES_128_GCM_SHA256           # Мінімум допустимо
```

**TLS 1.2 проблеми:**
- ⚠️ Підтримує слабкі cipher suites (DES, RC4)
- ⚠️ Вразливий до downgrade attacks
- ⚠️ Deprecated з 2020 року (PCI DSS 4.0)

---

**3. Чому ChaCha20-Poly1305 для файлів?**

**Порівняння з AES:**

| Алгоритм | Швидкість (CPU без AES-NI) | Апаратне прискорення | Безпека |
|----------|---------------------------|----------------------|---------|
| **AES-256-GCM** | Повільно (~200 MB/s) | ✅ AES-NI (Intel, AMD) | ✅ NIST |
| **ChaCha20-Poly1305** | Швидко (~1 GB/s) | ❌ Немає | ✅ RFC 7539 |

**Коли використовувати ChaCha20:**
- ✅ Сервери без AES-NI (старі CPU, ARM процесори)
- ✅ Мобільні додатки (телефони/планшети)
- ✅ IoT пристрої

**Для медичних зображень:**
- Файли можуть бути великі (МРТ знімок = 100+ MB)
- ChaCha20 швидше шифрує великі файли на серверах без AES-NI
- Poly1305 MAC забезпечує integrity

---

**4. Чому Argon2id, а не bcrypt/PBKDF2?**

**Порівняльна таблиця:**

| Алгоритм | Час хешування | Memory hard | GPU resistant | Рекомендація OWASP 2024 |
|----------|---------------|-------------|---------------|-------------------------|
| **Argon2id** | ~1 сек | ✅ 64 MB | ✅ Так | ⭐ Найкращий |
| **bcrypt** | ~1 сек | ❌ ~4 KB | ⚠️ Середнє | ✅ Прийнятний |
| **scrypt** | ~1 сек | ✅ 32 MB | ✅ Так | ✅ Прийнятний |
| **PBKDF2-SHA256** | ~1 сек | ❌ Немає | ❌ Ні | ⚠️ Застарілий |
| **MD5** | 0.001 сек | ❌ Немає | ❌ Ні | ❌ Зламаний |

**Argon2id параметри:**
```yaml
algorithm: Argon2id
memory_cost: 65536  # 64 MB RAM
time_cost: 3        # 3 ітерації
parallelism: 4      # 4 CPU потоки
salt_length: 16     # 16 байт випадкової солі
```

**Чому Argon2id = Argon2i + Argon2d:**
- **Argon2i**: стійкий до side-channel attacks (timing attacks)
- **Argon2d**: максимальна стійкість до GPU/ASIC брутфорсу
- **Argon2id**: компроміс — перша половина Argon2i, друга Argon2d

---

**5. Чому AWS KMS (Hardware Security Module)?**

**Проблема зберігання ключів у файлах:**
```python
# ❌ КРИТИЧНА ПОМИЛКА
encryption_key = "a8f3e9d2c4b7a1e5f8d3c9b2a6e4f1d8"
with open("database.key", "w") as f:
    f.write(encryption_key)
```

- ❌ Ключ у plaintext на диску
- ❌ Доступний через filesystem
- ❌ Backup ключа не захищений
- ❌ Одна вразливість = компрометація всієї системи

**AWS KMS (Key Management Service):**
- ✅ **HSM (Hardware Security Module)** — ключі зберігаються у спеціалізованому hardware
- ✅ **FIPS 140-2 Level 2 certified** — відповідає федеральним стандартам США
- ✅ **Ключі неможливо експортувати** — навіть AWS не має доступу до plaintext ключів
- ✅ **Автоматична ротація** кожні 90 днів
- ✅ **Audit trail** — кожне використання ключа логується в CloudTrail
- ✅ **Розподілена архітектура** — ключі реплікуються між availability zones

**Envelope Encryption:**
```
Master Key (у KMS HSM)
    ↓ генерує
Data Encryption Key (DEK)
    ↓ шифрує
Database records
```

- Master key ніколи не покидає HSM
- DEK шифрується master key'єм і зберігається поруч з даними
- Для розшифрування: KMS розшифровує DEK → додаток використовує DEK для даних

---

**6. Чому RBAC (Role-Based Access Control)?**

**Principle of Least Privilege:**

| Роль | Доступ до даних | Приклад |
|------|-----------------|---------|
| **Patient** | Лише свої записи | Не бачить чужі діагнози |
| **Nurse** | Базові дані пацієнтів | Не бачить фінансові дані |
| **Doctor** | Медичні записи своїх пацієнтів | Не може видаляти audit logs |
| **Admin** | Системні налаштування | Не бачить медичні діагнози |
| **Billing** | Фінансові дані | Не бачить медичні діагнози |

**JWT token містить роль:**
```json
{
  "sub": "user_123",
  "role": "doctor",
  "permissions": ["read:patients", "write:prescriptions"],
  "exp": 1706021322
}
```

Кожен API endpoint перевіряє права:
```python
@app.route("/api/patients/<id>", methods=["GET"])
@require_permission("read:patients")
def get_patient(id):
    # Лише користувачі з permission "read:patients"
    return patient_data
```

---

## 4️⃣ YAML-конфігурація мікросервісу

Повна конфігурація знаходиться у файлі: **`homework/microservice_config.yaml`** (230+ рядків)

### Основні блоки конфігурації:

#### 🔑 JWT Authentication:
```yaml
jwt:
  algorithm: RS256              # Асиметричне шифрування
  public_key_url: "https://auth.hospital.com/.well-known/jwks.json"
  token_lifetime:
    access_token: 900           # 15 хвилин
    refresh_token: 604800       # 7 днів
  validation:
    verify_signature: true
    verify_expiration: true
    issuer: "auth.hospital.com"
```

**Обґрунтування:** RS256 забезпечує, що лише auth-сервер може генерувати токени, інші мікросервіси лише перевіряють підпис публічним ключем.

---

#### 🔐 Password Hashing:
```yaml
passwords:
  hashing:
    algorithm: Argon2id
    argon2_params:
      memory_cost: 65536        # 64 MB — захист від GPU attacks
      time_cost: 3              # 3 ітерації ≈ 1 сек
      parallelism: 4
  multi_factor_auth:
    enabled: true
    methods: [totp, sms]
    required_for_roles: [doctor, admin]
```

**Обґрунтування:** Argon2id — рекомендація OWASP 2024, memory-hard алгоритм стійкий до брутфорсу на GPU/ASIC. MFA обов'язковий для медперсоналу згідно HIPAA.

---

#### 🗄️ Encryption at Rest:
```yaml
encryption:
  database:
    algorithm: AES-256-GCM      # Authenticated encryption
    fields_to_encrypt:
      - patient_health_records
      - diagnosis
      - prescriptions
      - personal_identification_number
    key_management:
      provider: AWS_KMS         # HSM (FIPS 140-2)
      key_id: "arn:aws:kms:eu-central-1:123456789:key/medical-master"
      rotation_period_days: 90
```

**Обґрунтування:** AES-GCM забезпечує шифрування + integrity. AWS KMS HSM гарантує, що ключі неможливо експортувати. Ротація кожні 90 днів відповідає HIPAA compliance.

---

#### 🌐 TLS/mTLS Configuration:
```yaml
tls:
  version: 1.3                  # Найновіша версія
  cipher_suites:
    - TLS_AES_256_GCM_SHA384
    - TLS_CHACHA20_POLY1305_SHA256
  mutual_tls:
    enabled: true
    client_cert_required: true  # Взаємна автентифікація
    trusted_ca: "internal-hospital-ca"
```

**Обґрунтування:** TLS 1.3 усуває застарілі cipher suites (RC4, 3DES). mTLS забезпечує, що обидві сторони (клієнт і сервер) автентифікуються — Zero Trust Architecture.

---

#### 📝 Audit Logging:
```yaml
logging:
  security_events:
    - login_success
    - login_failure
    - sensitive_data_access
    - encryption_key_usage
  log_storage:
    retention_days: 2555        # 7 років (HIPAA requirement)
    encryption: AES-256-GCM
  pii_handling:
    mask_sensitive_fields: true
    fields_to_mask: [password_hash, jwt_tokens, credit_card]
```

**Обґрунтування:** HIPAA вимагає зберігання audit logs 7 років. Логи шифруються, чутливі поля маскуються для захисту від витоку через DevOps команду.

---

#### 🔄 Key Rotation:
```yaml
key_management:
  rotation:
    jwt_signing_key: 180        # 6 місяців
    encryption_keys: 90         # 3 місяці
    tls_certificates: 365       # 1 рік
  backup:
    enabled: true
    encrypted: true
    algorithm: AES-256-GCM
    storage: "S3 with Glacier backup"
```

**Обґрунтування:** Регулярна ротація ключів зменшує impact від потенційного витоку. Backup зашифровані та зберігаються у географічно розподілених локаціях.

---

#### 🚨 Incident Response:
```yaml
disaster_recovery:
  backup_encryption_keys:
    location: "offline HSM in secure facility"
    split_key: true             # Shamir's Secret Sharing
    required_key_holders: 3
    total_key_holders: 5
  incident_response:
    compromised_key_rotation: "immediate"
    user_notification_required: true
    regulatory_reporting: 72    # годин (GDPR requirement)
```

**Обґрунтування:** Shamir's Secret Sharing — master key розділений на 5 частин, для відновлення потрібно 3 з 5. Захист від одного зловмисника (потрібна колаборація 3 людей).

---

**Повна конфігурація:** `homework/microservice_config.yaml` містить 10 секцій з детальними коментарями "Чому" для кожного параметра.

---

## 5️⃣ Висновок та рекомендації

### 🔴 Критично важливі заходи (MUST HAVE):

#### 1. **Шифрування персональних медичних даних (AES-256-GCM)**

**Чому критично:**
- ✅ Вимога **HIPAA Security Rule § 164.312(a)(2)(iv)** — шифрування електронних медичних записів
- ✅ Вимога **GDPR Article 32** — appropriate technical measures для захисту даних
- ✅ Без шифрування: витік БД = витік plaintext даних → штраф до **€20M (GDPR)** або **$1.5M (HIPAA)**

**Юридичні наслідки відсутності:**
- Кримінальна відповідальність керівництва (до 5 років в'язниці у США)
- Втрата ліцензії медичного закладу
- Class action lawsuits — масові позови від пацієнтів (компенсації $100-1000 на особу)
- Банкрутство компанії через штрафи та судові витрати

**Реальні приклади:**
- Anthem Inc. (2015): витік 78.8M незашифрованих записів → штраф $115M
- Premera Blue Cross (2015): 11M записів → штраф $74M

---

#### 2. **Multi-Factor Authentication для медичного персоналу**

**Чому критично:**
- ✅ **81% витоків** пов'язані з викраденими паролями (Verizon DBIR 2023)
- ✅ Лікарі — головна ціль phishing атак (один облік запис = доступ до тисяч карт)
- ✅ MFA знижує ризик account takeover на **99.9%** (Microsoft 2019)

**Наслідки відсутності MFA:**
- Зловмисник викрадає пароль через phishing
- Входить у систему під іменем лікаря
- Змінює діагнози та призначення ліків
- Летальний випадок пацієнта → звинувачення у вбивстві через недбалість

**Реалізація:**
- TOTP (Google Authenticator) — мінімальна вимога
- SMS OTP — резервний метод (уразливий до SIM swapping)
- Hardware keys (YubiKey) — найбезпечніше для адмінів

---

#### 3. **TLS 1.3 для всієї передачі даних**

**Чому критично:**
- ✅ Вимога **HIPAA § 164.312(e)(1)** — transmission security
- ✅ Публічні WiFi мережі (лікарні, аптеки) вразливі до MITM атак
- ✅ **TLS 1.0/1.1 офіційно deprecated** (RFC 8996, 2021; PCI DSS 4.0 з 2024)

**Наслідки використання HTTP:**
- Man-in-the-Middle перехоплює паролі у plaintext
- Зловмисник у публічній WiFi бачить діагнози пацієнтів
- JWT токени викрадаються → несанкціонований доступ

**Реальний приклад:**
- Firesheep (2010): Firefox extension для викрадення сесій у WiFi
- Десятки тисяч облікових записів Facebook/Twitter викрадено за годину

---

#### 4. **Immutable Audit Trail з цифровими підписами**

**Чому критично:**
- ✅ Вимога **HIPAA § 164.312(b)** — audit controls
- ✅ Юридична необхідність для судових справ (medical malpractice litigation)
- ✅ Без audit trail неможливо розслідувати security incidents

**Що логувати (ОБОВ'ЯЗКОВО):**
- Кожен доступ до медичного запису (read/write/delete)
- Зміни діагнозів, призначень, результатів аналізів
- Failed login attempts (виявлення брутфорсу)
- Зміни прав доступу користувачів
- Використання encryption keys

**Наслідки відсутності:**
- Лікар змінює помилковий діагноз → немає доказів його провини
- Адміністратор видаляє логи після витоку → неможливо встановити винного
- Неможливо довести, хто змінив медичний запис → судові суперечки

**Вимоги:**
- HIPAA: 7 років зберігання (2555 днів)
- GDPR: мінімум 1 рік, максимум залежить від національного законодавства
- Підписи EdDSA/RSA для кожного log entry
- WORM storage (Write Once, Read Many) — неможливо змінити

---

#### 5. **HSM (Hardware Security Module) для зберігання ключів**

**Чому критично:**
- ✅ Якщо ключі у файлах → одна вразливість = компрометація **всієї системи** (past + future data)
- ✅ HSM: ключі фізично неможливо експортувати (**FIPS 140-2 Level 2+**)
- ✅ Вимога **PCI DSS** для медзакладів, що приймають платежі картками

**Проблема зберігання ключів у коді:**
```python
# ❌ Код потрапив у GitHub
DATABASE_KEY = "a8f3e9d2c4b7a1e5f8d3c9b2a6e4f1d8"
```
- Git history зберігає ключ назавжди (навіть після видалення)
- GitHub bots сканують публічні репозиторії за секретами
- Одна помилка junior developer = компрометація мільйонів записів

**AWS KMS переваги:**
- Ключі зберігаються у спеціалізованому hardware (HSM)
- Автоматична ротація кожні 90 днів
- Audit trail: кожне використання ключа логується у CloudTrail
- Multi-region replication: захист від災害

**Наслідки витоку master key:**
- Зловмисник розшифровує **всі дані** (історичні + майбутні)
- Неможливість ротації без downtime (треба перешифрувати всю БД)
- Втрата compliance — HIPAA вимагає негайного повідомлення пацієнтів

---

### 🟡 Бажані, але не обов'язкові заходи (NICE TO HAVE):

#### 1. **Біометрична автентифікація (FIDO2/WebAuthn)**

**Чому бажано:**
- ✅ Додатковий рівень безпеки (fingerprint, Face ID, iris scan)
- ✅ Зручніше за TOTP (не треба вводити 6-значний код)
- ✅ **Phishing-resistant** — неможливо вкрасти біометрію через фейковий сайт
- ✅ Стандарт W3C WebAuthn (підтримується Chrome, Firefox, Safari)

**Чому не обов'язково:**
- ⚠️ TOTP (Google Authenticator) вже забезпечує достатній рівень MFA
- ⚠️ Потребує спеціальне обладнання (не всі лікарні мають)
- ⚠️ Висока вартість: $50-100 на FIDO2 ключ (YubiKey) × кількість співробітників
- ⚠️ Складність інтеграції з legacy системами

**Рекомендація:** Впровадити для адміністраторів та користувачів з підвищеними правами, опційно для звичайних користувачів.

---

#### 2. **Blockchain для Immutable Audit Log**

**Чому бажано:**
- ✅ Математична гарантія незмінності (кожен блок містить hash попереднього)
- ✅ Розподілене сховище (неможливо знищити всі копії одночасно)
- ✅ Прозорість для аудиторів (кожен може перевірити ланцюг)

**Чому не обов'язково:**
- ⚠️ EdDSA підписи + WORM database (PostgreSQL append-only) **вже забезпечують незмінність**
- ⚠️ Blockchain повільніший (consensus механізм: Proof-of-Work/Proof-of-Stake)
- ⚠️ Складніше у підтримці (потребує blockchain експертизи)
- ⚠️ Private blockchain = централізація, що нівелює переваги
- ⚠️ Висока вартість інфраструктури

**Висновок:** Для медичних систем достатньо PostgreSQL з append-only таблицею + EdDSA підписи. Blockchain — overkill для більшості випадків.

---

#### 3. **Homomorphic Encryption (обчислення на зашифрованих даних)**

**Чому бажано:**
- ✅ ML моделі можуть аналізувати медичні дані **без розшифрування**
- ✅ Аутсорсинг обчислень до хмари без ризику витоку
- ✅ Ідеальна конфіденційність (навіть AWS/Azure не бачить дані)

**Приклад:**
```python
# Лікар шифрує діагноз
encrypted_diagnosis = FHE.encrypt("Type 2 Diabetes")

# AWS ML сервіс обчислює на зашифрованих даних
encrypted_risk_score = ML_model(encrypted_diagnosis)

# Лікар розшифровує результат
risk_score = FHE.decrypt(encrypted_risk_score)  # 0.85 (high risk)
```

**Чому не обов'язково:**
- ⚠️ Надзвичайно повільно: **100-1000x** повільніше за звичайні обчислення
- ⚠️ Обмежені операції (важко реалізувати складні ML моделі)
- ⚠️ Поки що експериментальна технологія (не ready for production)
- ⚠️ Висока складність імплементації

**Рекомендація:** Зачекати 5-10 років до оптимізації алгоритмів. Поки що використовувати:
- Звичайне шифрування AES-256-GCM
- Secure enclaves (Intel SGX, AMD SEV) для обчислень у trusted environment

---

### ❌ Критичні помилки, яких слід уникати:

#### 1. **НЕ зберігати ключі шифрування у git-репозиторії**

**Чому небезпечно:**
```bash
# ❌ КРИТИЧНА ПОМИЛКА
git add config/database.key
git commit -m "Add encryption key"
git push origin main
```

- Git history зберігає файл **назавжди** (навіть після `git rm`)
- Публічні репозиторії скануються ботами (GitHub Secret Scanning, TruffleHog)
- Один commit з ключем = компрометація всієї системи

**Реальні приклади витоків:**
- Uber (2016): AWS ключі у GitHub → витік 57M записів водіїв/пасажирів
- Tesla (2018): AWS credentials у public repo → доступ до внутрішніх систем

**Як уникнути:**
- `.gitignore`: додати `*.key`, `*.pem`, `.env`, `secrets.yaml`
- Pre-commit hooks: `git-secrets`, `truffleHog`, `detect-secrets`
- Secret management: AWS Secrets Manager, HashiCorp Vault, Azure Key Vault
- Code review: перевірка PR на наявність секретів

---

#### 2. **НЕ використовувати застарілі криптографічні алгоритми**

**Заборонені алгоритми:**

| Алгоритм | Чому небезпечний | Коли зламаний | Штраф за використання |
|----------|------------------|---------------|-----------------------|
| **MD5** | Collision attacks за секунди | 1996 | HIPAA non-compliance |
| **SHA-1** | Google зламав у 2017 (SHAttered) | 2005 | PCI DSS заборонений |
| **DES** | 56-біт ключ брутфорситься за день | 1998 | NIST deprecated |
| **3DES** | 112-біт effective key strength | 2023 (NIST) | Заборонений з 2024 |
| **RC4** | Bias у keystream, вразливості | 2015 | TLS 1.3 видалив |

**Як виявити у проєкті:**
```bash
# Пошук застарілих алгоритмів
grep -r "MD5\|SHA1\|DES\|RC4" src/

# Перевірка залежностей
npm audit / pip-audit / snyk test
```

**Наслідки використання:**
- MD5 для паролів → rainbow table attacks (зламати за хвилини)
- SHA-1 для сертифікатів → можливість підробити TLS сертифікат
- DES для шифрування → брутфорс за $100 у AWS

---

#### 3. **НЕ логувати паролі, токени, приватні ключі**

**Типові помилки:**
```python
# ❌ КРИТИЧНА ПОМИЛКА #1
logger.info(f"User login: email={email}, password={password}")

# ❌ КРИТИЧНА ПОМИЛКА #2
logger.debug(f"JWT token: {jwt_token}")

# ❌ КРИТИЧНА ПОМИЛКА #3
logger.error(f"Database error: {query}")
# query містить: "UPDATE users SET password='SecretPass123' WHERE id=123"
```

**Наслідки:**
- Логи потрапляють до Elasticsearch/Kibana
- DevOps команда (10-50 людей) бачить **всі паролі**
- Логи часто не шифруються і зберігаються роками
- Backup логів потрапляють у S3 без encryption

**Реальний приклад:**
- Twitter (2018): паролі 330M користувачів логувалися у plaintext через баг

**Як уникнути:**
```python
# ✅ ПРАВИЛЬНО: Whitelist logging
logger.info(f"User login: user_id={user_id}, timestamp={timestamp}")

# ✅ ПРАВИЛЬНО: Автоматичний masking
logger.info(f"User login: email={mask_email(email)}")
# Результат: "email=doc***@hos***.com"

# ✅ ПРАВИЛЬНО: Structured logging
logger.info("user_login", extra={
    "user_id": user_id,
    "ip_address": request.ip,
    "user_agent": request.headers["User-Agent"]
    # Пароль НЕ логується
})
```

**Інструменти:**
- SIEM правила для виявлення credentials у логах (Splunk, ELK)
- Automated log sanitization (видалення чутливих полів перед зберіганням)

---

#### 4. **НЕ використовувати HTTP замість HTTPS**

**Проблема:**
```
http://hospital.com/api/patients/123
```

- ❌ Всі дані передаються у **plaintext**
- ❌ Публічний WiFi: ISP / зловмисники бачать всю комунікацію
- ❌ Man-in-the-Middle може змінити відповідь сервера

**Як експлуатується:**
```bash
# Зловмисник у WiFi запускає:
ettercap -T -M arp:remote /192.168.1.1// /192.168.1.100//

# Перехоплює POST /api/login
# Бачить: {"email": "doctor@hospital.com", "password": "SecretPass123"}
```

**Наслідки:**
- Викрадення паролів та JWT токенів
- Зміна медичних даних "на льоту"
- Порушення GDPR Article 32 (security of processing)
- Браузери показують "Not Secure" → втрата довіри користувачів

**Рішення:**
```nginx
# NGINX: Redirect HTTP → HTTPS
server {
    listen 80;
    return 301 https://$host$request_uri;
}

server {
    listen 443 ssl http2;
    ssl_certificate /etc/letsencrypt/live/hospital.com/fullchain.pem;
    ssl_certificate_key /etc/letsencrypt/live/hospital.com/privkey.pem;
    
    # HSTS (HTTP Strict Transport Security)
    add_header Strict-Transport-Security "max-age=31536000; includeSubDomains" always;
}
```

---

#### 5. **НЕ пропускати валідацію TLS сертифікатів**

**Типова помилка під час розробки:**
```python
# ❌ КРИТИЧНА ПОМИЛКА
import requests
response = requests.get("https://api.hospital.com/patients", verify=False)
```

**Чому небезпечно:**
- Відключає перевірку сертифіката → **нівелює всю користь HTTPS**
- Зловмисник з self-signed сертифікатом може перехопити з'єднання
- Man-in-the-Middle атака стає тривіальною

**Сценарій атаки:**
```bash
# Зловмисник запускає фейковий сервер:
openssl req -x509 -newkey rsa:2048 -keyout fake.key -out fake.crt -days 365 -nodes
python -m http.server --bind 192.168.1.50 --directory /fake-api
```

Оскільки `verify=False`, додаток підключається до фейкового сервера і відправляє йому медичні дані.

**Рішення:**
```python
# ✅ ПРАВИЛЬНО: Завжди verify=True (за замовчуванням)
response = requests.get("https://api.hospital.com/patients")

# ✅ Certificate pinning (для критичних з'єднань)
response = requests.get(
    "https://api.hospital.com/patients",
    verify="/path/to/hospital-ca-bundle.crt"
)
```

**Моніторинг:**
- Алерти за 30 днів до expiration сертифікатів
- Automated renewal (Let's Encrypt Certbot, AWS ACM)
- Code scanning: заборона `verify=False` у production коді

---

## 6️⃣ Compliance та регуляторні вимоги

Медична система **ПОВИННА** відповідати:

| Стандарт | Регіон | Ключові вимоги криптографії |
|----------|--------|------------------------------|
| **HIPAA** | USA | Encryption at rest/transit (§164.312), Audit logs 7 років, Access controls |
| **GDPR** | EU | Encryption as "appropriate technical measure" (Art. 32), Breach notification 72 год |
| **HITECH** | USA | Breach notification, Encryption = Safe Harbor (no penalties if encrypted) |
| **ISO 27001** | Global | Information Security Management System, Key management controls |
| **PCI DSS 4.0** | Global | Якщо платежі картками: TLS 1.2+ (TLS 1.3 рекомендовано), HSM для ключів |

**Штрафи за non-compliance:**
- HIPAA: $100-$50,000 за порушення × кількість записів (може досягти мільярдів)
- GDPR: до €20M або 4% річного обороту (більше з двох)
- Class action lawsuits: компенсації $100-1000 на пацієнта

---

## 7️⃣ Додаткові міркування

### Ротація ключів:

| Тип ключа | Період ротації | Обґрунтування |
|-----------|----------------|---------------|
| **Encryption keys (AES)** | 90 днів | HIPAA recommendation, NIST SP 800-57 |
| **JWT signing keys (RSA)** | 180 днів | Баланс між безпекою та operational overhead |
| **API keys** | 30 днів | Високий ризик витоку (логи, git, email) |
| **TLS certificates** | 90-365 днів | Let's Encrypt рекомендує 90, традиційні CA — 1 рік |

### Incident Response Plan:

1. **Detection** (виявлення): SIEM alerts, anomaly detection (ML)
2. **Containment** (ізоляція): Автоматичне відключення скомпрометованого сервісу
3. **Eradication** (усунення): Патчинг вразливості, revocation скомпрометованих ключів
4. **Recovery** (відновлення): Ротація всіх ключів, перевірка integrity даних
5. **Notification** (повідомлення): Пацієнти — 72 години (GDPR), регулятори — 60 днів (HIPAA)
6. **Post-mortem** (аналіз): Root cause analysis, оновлення security policies

---

**Статус**: ✅ **Готово до здачі**  
**Час виконання**: ~6 годин  
**Дата завершення**: 23 січня 2026
