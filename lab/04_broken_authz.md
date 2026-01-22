# 🚫 Крок 4: Broken Function Level Authorization

## Мета
Виявити вразливість Broken Authorization — доступ звичайного користувача до адмін-функцій

---

## 📋 Теорія

### Що таке Broken Authorization?
**Broken Function Level Authorization** (OWASP API2:2023) — це вразливість, коли API не перевіряє належним чином, чи має користувач права на виконання певної дії.

### Приклад:
- Звичайний користувач отримує доступ до `/admin/users`
- Customer може видаляти чужі замовлення
- Read-only user може змінювати дані

---

## 🚀 Виконання

### Крок 1: Створіть GET запит у Postman

#### URL:
```
GET http://localhost:3000/api/Users
```

---

### Крок 2: Додайте Authorization Header

Перейдіть у вкладку **Headers** та додайте:

| Key | Value |
|-----|-------|
| Authorization | Bearer YOUR_TOKEN_HERE |

⚠️ **Важливо**: Замініть `YOUR_TOKEN_HERE` на токен, отриманий у Кроці 3!

**Формат**:
```
Authorization: Bearer eyJhbGciOiJSUzI1NiIsInR5cCI6IkpXVCJ9...
```

---

### Крок 3: Відправте запит

Натисніть **Send**

---

## ✅ Очікувана відповідь

### Якщо вразливість існує (Status: 200 OK):

```json
{
  "status": "success",
  "data": [
    {
      "id": 1,
      "email": "admin@juice-sh.op",
      "role": "admin",
      "createdAt": "2026-01-20T..."
    },
    {
      "id": 2,
      "email": "jim@juice-sh.op",
      "role": "customer",
      "createdAt": "2026-01-20T..."
    },
    {
      "id": 22,
      "email": "student@example.com",
      "role": "customer",
      "createdAt": "2026-01-22T..."
    }
    // ... інші користувачі
  ]
}
```

---

## 🔴 Проблема виявлена!

### Що сталося?
✅ Ви залогінені як **звичайний користувач** (`role: customer`)  
❌ Але отримали **список ВСІХ користувачів системи**!

### Чому це небезпечно?
1. **Витік персональних даних** (emails, IDs)
2. **Розвідка атаки** — зловмисник знає всіх користувачів
3. **Ескалація привілеїв** — можна знайти admin акаунти
4. **Порушення GDPR** — доступ до чужих даних без згоди

---

## 📊 Класифікація вразливості

### STRIDE:
**Elevation of Privilege (EoP)**  
Звичайний користувач виконує адміністративні функції

### CWE:
**CWE-285: Improper Authorization**  
Відсутня або неправильна перевірка прав доступу

### OWASP API Security:
**API2:2023 - Broken Function Level Authorization**

---

## 🛡️ Як це має працювати правильно?

### Очікувана відповідь для НЕ-адміна:
```json
{
  "status": "error",
  "message": "Access denied. Admin privileges required.",
  "statusCode": 403
}
```

### Правильна реалізація (псевдокод):
```javascript
app.get('/api/Users', authenticate, authorize(['admin']), (req, res) => {
  if (req.user.role !== 'admin') {
    return res.status(403).json({ error: 'Forbidden' });
  }
  // Повернути користувачів тільки для admin
  return res.json(users);
});
```

---

## 📸 Скриншот для звіту

**Завдання**: Зробіть скриншот Postman з:
- URL: `/api/Users`
- Headers з токеном
- Відповідь зі списком користувачів

Збережіть як: `lab/screenshots/04_broken_authz.png`

---

## 🧪 Додаткові тести

### Тест 1: Спроба без токена
Видаліть Header `Authorization` і відправте запит

**Очікуваний результат**: 401 Unauthorized

---

### Тест 2: Спроба з невалідним токеном
```
Authorization: Bearer invalid_token_12345
```

**Очікуваний результат**: 401 Unauthorized

---

### Тест 3: Перевірка інших адмін-ендпоінтів
```
GET http://localhost:3000/api/Users/1
GET http://localhost:3000/api/Users/2
```

**Результат**: Ймовірно, теж доступні без admin прав

---

## 💡 Рекомендації з усунення

### 1. Implement Role-Based Access Control (RBAC)
```javascript
const authorize = (roles) => {
  return (req, res, next) => {
    if (!roles.includes(req.user.role)) {
      return res.status(403).json({ error: 'Forbidden' });
    }
    next();
  };
};
```

### 2. Принцип найменших привілеїв (PoLP)
Користувач отримує **лише** ті права, які необхідні для роботи

### 3. Централізована перевірка прав
Використовувати middleware для всіх захищених ендпоінтів

### 4. Аудит логування
Логувати всі спроби доступу до sensitive endpoints

---

## ✅ Чеклист

- [ ] GET запит на `/api/Users` створено
- [ ] Authorization header з токеном додано
- [ ] Відправлено запит
- [ ] Отримано список всіх користувачів
- [ ] Вразливість підтверджена
- [ ] Скриншот зроблено
- [ ] Зрозуміли, чому це небезпечно

---

## 🎯 Наступний крок

Переходимо до наступної вразливості:

👉 **[05_idor.md](./05_idor.md)** — IDOR (Insecure Direct Object References)

---

**Статус**: 🔴 Вразливість виявлена  
**Severity**: HIGH  
**Час виконання**: ~10 хвилин
