# 🔑 Крок 3: Логін і аналіз JWT токена

## Мета
Отримати JWT токен авторизації та проаналізувати його структуру

---

## 📋 Теорія: Що таке JWT?

### JWT (JSON Web Token)
**JWT** — це відкритий стандарт (RFC 7519) для безпечної передачі інформації між сторонами у вигляді JSON-об'єкта.

### Структура JWT:
```
HEADER.PAYLOAD.SIGNATURE
```

#### Приклад:
```
eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.
eyJzdWIiOiIxMjM0NTY3ODkwIiwibmFtZSI6IkpvaG4gRG9lIiwiaWF0IjoxNTE2MjM5MDIyfQ.
SflKxwRJSMeKKF2QT4fwpMeJf36POk6yJV_adQssw5c
```

### Частини JWT:

1. **Header** (заголовок):
```json
{
  "alg": "HS256",  // Алгоритм підпису
  "typ": "JWT"     // Тип токена
}
```

2. **Payload** (корисне навантаження):
```json
{
  "email": "student@example.com",
  "userId": 22,
  "iat": 1642857600,  // Issued At
  "exp": 1642944000   // Expiration
}
```

3. **Signature** (підпис):
```
HMACSHA256(
  base64UrlEncode(header) + "." +
  base64UrlEncode(payload),
  secret
)
```

---

## 🚀 Виконання

### Крок 1: Створіть новий запит у Postman

#### URL:
```
POST http://localhost:3000/rest/user/login
```

#### Method:
Виберіть **POST**

---

### Крок 2: Налаштуйте Headers

| Key | Value |
|-----|-------|
| Content-Type | application/json |

---

### Крок 3: Налаштуйте Body

Вкладка **Body** → **raw** → **JSON**:

```json
{
  "email": "student@example.com",
  "password": "Student123!"
}
```

---

### Крок 4: Відправте запит

Натисніть **Send**

---

## ✅ Очікувана відповідь

### Успішний логін (Status: 200 OK):

```json
{
  "authentication": {
    "token": "eyJhbGciOiJSUzI1NiIsInR5cCI6IkpXVCJ9.eyJzdGF0dXMiOiJzdWNjZXNzIiwiZGF0YSI6eyJpZCI6MjIsInVzZXJuYW1lIjoiIiwiZW1haWwiOiJzdHVkZW50QGV4YW1wbGUuY29tIiwicGFzc3dvcmQiOiIkMmEkMTAkRXhBbXBsZSIsInJvbGUiOiJjdXN0b21lciIsImRlbHV4ZVRva2VuIjoiIiwibGFzdExvZ2luSXAiOiIxMjcuMC4wLjEiLCJwcm9maWxlSW1hZ2UiOiJkZWZhdWx0LnN2ZyIsInRvdHBTZWNyZXQiOiIiLCJpc0FjdGl2ZSI6dHJ1ZSwiY3JlYXRlZEF0IjoiMjAyNi0wMS0yMiAxMDozMDo0NS4xMjMgKzAwOjAwIiwidXBkYXRlZEF0IjoiMjAyNi0wMS0yMiAxMDozMDo0NS4xMjMgKzAwOjAwIiwiZGVsZXRlZEF0IjpudWxsfSwiaWF0IjoxNzA1OTIwMDAwLCJleHAiOjE3MDU5Mzc2MDB9.signature_here",
    "bid": 7,
    "umail": "student@example.com"
  }
}
```

---

### Крок 5: Скопіюйте токен

1. Знайдіть поле `"token"`
2. Скопіюйте значення (весь текст після `"token": "`)
3. **ВАЖЛИВО**: Збережіть токен у текстовий файл — він знадобиться далі!

---

## 🔍 Аналіз JWT токена

### Крок 1: Відкрийте jwt.io

Перейдіть на: **https://jwt.io**

---

### Крок 2: Вставте токен

1. У полі **Encoded** вставте ваш токен
2. Ліворуч побачите декодовані Header і Payload

---

### Крок 3: Проаналізуйте вміст

#### Header:
```json
{
  "alg": "RS256",
  "typ": "JWT"
}
```

**Що це означає?**
- `alg: RS256` — RSA підпис з SHA-256
- `typ: JWT` — це JSON Web Token

---

#### Payload:
```json
{
  "status": "success",
  "data": {
    "id": 22,
    "email": "student@example.com",
    "role": "customer",
    "profileImage": "default.svg",
    "isActive": true,
    "createdAt": "2026-01-22 10:30:45.123 +00:00",
    "updatedAt": "2026-01-22 10:30:45.123 +00:00"
  },
  "iat": 1705920000,    // Issued At: коли виданий токен
  "exp": 1705937600     // Expiration: коли закінчиться
}
```

---

## 🔐 Безпекові питання для аналізу

### 1. Чи є інформація у токені конфіденційною?
✅ **Так!** Токен містить:
- Email користувача
- User ID
- Роль (customer/admin)
- Час створення акаунту

⚠️ **Проблема**: JWT не шифрується, лише підписується!  
🔍 Будь-хто може декодувати Base64 і прочитати дані

---

### 2. Чи можна змінити роль у токені?
❌ **Ні**, бо є **Signature** (підпис)

Якщо змінити `"role": "customer"` на `"role": "admin"`, підпис стане невалідним.

---

### 3. Чи можна використати токен без терміну дії?
❌ **Ні**, є поле `exp` (expiration)

Після цього часу токен стане невалідним.

---

### 4. Чи захищений токен від перехоплення?
⚠️ **Потенційна проблема**:
- Без HTTPS токен передається у відкритому вигляді
- Якщо зловмисник перехопить токен, він може діяти від вашого імені

---

## 📸 Скриншоти для звіту

**Завдання**: Зробіть 2 скриншоти

1. **Скриншот 1**: Postman з відповіддю логіну (token видимий)
   - Збережіть як: `lab/screenshots/03_login_response.png`

2. **Скриншот 2**: jwt.io з декодованим токеном
   - Збережіть як: `lab/screenshots/03_jwt_decoded.png`

---

## 🧪 Експерименти

### Експеримент 1: Спроба логіну з неправильним паролем
```json
{
  "email": "student@example.com",
  "password": "WrongPassword!"
}
```

**Очікуваний результат**: 401 Unauthorized

---

### Експеримент 2: Логін неіснуючого користувача
```json
{
  "email": "notexist@example.com",
  "password": "Password123!"
}
```

**Очікуваний результат**: 401 Unauthorized

---

### Експеримент 3: Перевірка терміну дії токена
1. Скопіюйте поле `exp` з декодованого JWT
2. Конвертуйте Unix timestamp:
   ```
   https://www.epochconverter.com/
   ```
3. Перевірте, коли токен закінчиться

---

## 💡 Рекомендації з безпеки

### ✅ Правильно:
- Використовувати HTTPS для передачі токенів
- Встановлювати короткий термін дії (exp)
- Зберігати токени у httpOnly cookies
- Використовувати refresh tokens
- Логувати всі логін-спроби

### ❌ Неправильно:
- Зберігати конфіденційні дані у JWT
- Використовувати слабкі алгоритми (none, HS256 з weak secret)
- Зберігати токени у localStorage без захисту
- Не перевіряти підпис на сервері
- Не обмежувати термін дії

---

## ✅ Чеклист

- [ ] POST запит на `/rest/user/login` налаштовано
- [ ] Успішно залогінено як `student@example.com`
- [ ] JWT токен отримано
- [ ] Токен збережено у текстовий файл
- [ ] Токен декодовано на jwt.io
- [ ] Проаналізовано Header, Payload, Signature
- [ ] Скриншоти зроблені (2 шт)
- [ ] Зрозуміли, що JWT не шифрується

---

## 🎯 Наступний крок

Тепер, маючи токен, можемо тестувати авторизацію:

👉 **[04_broken_authz.md](./04_broken_authz.md)** — Broken Authorization

---

**Статус**: ✅ JWT отримано та проаналізовано  
**Час виконання**: ~15 хвилин
