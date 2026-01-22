# 👤 Крок 2: Реєстрація користувача через API

## Мета
Навчитися використовувати Postman для взаємодії з REST API та зареєструвати користувача

---

## 📋 Теорія

### Що таке REST API?
**REST API** (Representational State Transfer) — це архітектурний стиль для побудови веб-сервісів, який використовує HTTP-запити для створення, читання, оновлення та видалення даних.

### HTTP методи:
- **GET** — отримання даних
- **POST** — створення нових даних
- **PUT/PATCH** — оновлення даних
- **DELETE** — видалення даних

---

## 🚀 Виконання

### Крок 1: Відкрийте Postman

1. Запустіть Postman
2. Закрийте popup-вікна (якщо є)
3. Створіть нову **Collection**: `Juice Shop API Tests`
4. Додайте новий **Request**

---

### Крок 2: Налаштуйте POST-запит

#### URL:
```
POST http://localhost:3000/api/Users
```

#### Method:
Виберіть **POST** у випадаючому меню

---

### Крок 3: Налаштуйте Headers

Перейдіть у вкладку **Headers** та додайте:

| Key | Value |
|-----|-------|
| Content-Type | application/json |

---

### Крок 4: Налаштуйте Body

1. Перейдіть у вкладку **Body**
2. Виберіть **raw**
3. У випадаючому меню справа виберіть **JSON**
4. Вставте наступний JSON:

```json
{
  "email": "student@example.com",
  "password": "Student123!",
  "passwordRepeat": "Student123!",
  "securityQuestion": {
    "id": 1,
    "answer": "cat"
  }
}
```

---

### Крок 5: Відправте запит

1. Натисніть **Send**
2. Почекайте відповідь

---

## ✅ Очікувана відповідь

### Успішна реєстрація (Status: 201 Created):

```json
{
  "status": "success",
  "data": {
    "id": 22,
    "email": "student@example.com",
    "createdAt": "2026-01-22T10:30:45.123Z",
    "updatedAt": "2026-01-22T10:30:45.123Z"
  }
}
```

### Пояснення полів:
- **status**: "success" — користувач створений
- **id**: Унікальний ідентифікатор користувача
- **email**: Email користувача
- **createdAt/updatedAt**: Мітки часу

---

## 🔍 Аналіз запиту

### Що ми відправили?
```json
{
  "email": "student@example.com",        // Email для входу
  "password": "Student123!",             // Пароль
  "passwordRepeat": "Student123!",       // Підтвердження паролю
  "securityQuestion": {                  // Секретне питання
    "id": 1,                             // ID питання
    "answer": "cat"                      // Відповідь
  }
}
```

### Чому це небезпечно?
⚠️ **Паролі передаються у відкритому вигляді** (без HTTPS у локальному тесті)  
⚠️ **Немає обмеження на складність паролю**  
⚠️ **Відповідь на секретне питання зберігається у plain text**

---

## 📸 Скриншоти для звіту

**Завдання**: Зробіть 2 скриншоти

1. **Скриншот 1**: Postman з налаштованим запитом (Body + Headers)
   - Збережіть як: `lab/screenshots/02_registration_request.png`

2. **Скриншот 2**: Відповідь від сервера (status: success)
   - Збережіть як: `lab/screenshots/02_registration_response.png`

---

## 🧪 Додаткові тести

### Тест 1: Спроба зареєструвати того самого користувача
```json
{
  "email": "student@example.com",
  "password": "Student123!",
  "passwordRepeat": "Student123!",
  "securityQuestion": {
    "id": 1,
    "answer": "cat"
  }
}
```

**Очікуваний результат**: Помилка (email вже існує)

---

### Тест 2: Реєстрація другого користувача
```json
{
  "email": "student2@example.com",
  "password": "Password456!",
  "passwordRepeat": "Password456!",
  "securityQuestion": {
    "id": 2,
    "answer": "dog"
  }
}
```

**Результат**: Повинен успішно створитися з іншим ID

---

### Тест 3: Спроба без password
```json
{
  "email": "test@example.com",
  "securityQuestion": {
    "id": 1,
    "answer": "test"
  }
}
```

**Очікуваний результат**: Помилка валідації

---

## 🔐 Безпекові питання для роздумів

1. **Чи перевіряє API складність паролю?**
   - Спробуйте пароль "123"
   
2. **Чи можна відправити поле "role": "admin"?**
   - Перевіримо у Кроці 6 (Mass Assignment)

3. **Чи валідується email формат?**
   - Спробуйте "notanemail"

4. **Чи захищено від automated registration (bots)?**
   - Немає CAPTCHA

---

## ✅ Чеклист

- [ ] Postman відкрито
- [ ] POST запит на `/api/Users` налаштовано
- [ ] Headers містять `Content-Type: application/json`
- [ ] Body містить коректний JSON
- [ ] Користувач `student@example.com` створено
- [ ] Отримано status "success" у відповіді
- [ ] Скриншоти зроблені (2 шт)
- [ ] Збережено user ID для подальших тестів

---

## 🎯 Наступний крок

Тепер, коли користувач створений, переходимо до логіну:

👉 **[03_jwt_analysis.md](./03_jwt_analysis.md)** — Логін і аналіз JWT токена

---

**Статус**: ✅ Реєстрація завершена  
**Час виконання**: ~10 хвилин
