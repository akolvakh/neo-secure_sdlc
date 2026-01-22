# 🧪 Моя лабораторна робота: Тестування REST API OWASP Juice Shop

**Студент**: Антон  
**Дата**: 22 січня 2026  
**Мета**: Виявити вразливості в REST API застосунку OWASP Juice Shop

---

## ✅ Крок 1: Підготовка середовища (ЗАВЕРШЕНО)

- [x] Docker встановлено
- [x] OWASP Juice Shop запущено: `http://localhost:3000`
- [x] Скриншот головної сторінки зроблено

---

## ✅ Крок 2: Реєстрація та отримання JWT токена (ЗАВЕРШЕНО)

### Облікові дані:
- **Email**: `test@juice-sh.op`
- **Password**: `Password123!`
- **User ID**: 23
- **Role**: customer

### JWT токен:
```
eyJ0eXAiOiJKV1QiLCJhbGciOiJSUzI1NiJ9.eyJzdGF0dXMiOiJzdWNjZXNzIiwiZGF0YSI6eyJpZCI6MjMsInVzZXJuYW1lIjoiIiwiZW1haWwiOiJ0ZXN0QGp1aWNlLXNoLm9wIiwicGFzc3dvcmQiOiIyYzEwM2YyYzRlZDFlNTljMGI0ZTJlMDE4MjE3NzBmYSIsInJvbGUiOiJjdXN0b21lciIsImRlbHV4ZVRva2VuIjoiIiwibGFzdExvZ2luSXAiOiIwLjAuMC4wIiwicHJvZmlsZUltYWdlIjoiL2Fzc2V0cy9wdWJsaWMvaW1hZ2VzL3VwbG9hZHMvZGVmYXVsdC5zdmciLCJ0b3RwU2VjcmV0IjoiIiwiaXNBY3RpdmUiOnRydWUsImNyZWF0ZWRBdCI6IjIwMjYtMDEtMjIgMTE6NDI6NTUuNzA3ICswMDowMCIsInVwZGF0ZWRBdCI6IjIwMjYtMDEtMjIgMTE6NDI6NTUuNzA3ICswMDowMCIsImRlbGV0ZWRBdCI6bnVsbH0sImlhdCI6MTc2OTA4MjE4Nn0.CcduppujmMzg5GkIQ5MdQ-i8P0oSMcmGFFO0KcyqD3XnxhHfAfeLgnOSmjg7UMf1vRThzWGa3zTTyprCZ5HhBXlHSviYK30kF3OzcjZS4Yeup6BTppfFgXitbKUloq_06w64JGxsxy4vg29yrrFnYMCsFJZ-lcJgkIllRRaScc4
```

---

## 📋 Крок 3: Аналіз JWT токена

**Наступна дія**: Декодувати токен на jwt.io

---

## 🔍 Таблиця виявлених вразливостей

| Ендпоінт | Метод | Токен? | Уразливість | STRIDE | CWE |
|----------|-------|--------|-------------|--------|-----|
| `/api/Users` | GET | ✅ Так | Broken Authorization | Elevation of Privilege | CWE-285 |
| `/rest/basket/{id}` | GET | ✅ Так | IDOR | Information Disclosure | CWE-639 |
| `/api/Users` | POST | ❌ Ні | Mass Assignment | Elevation of Privilege | CWE-915 |
| `/rest/products/search` | GET | ❌ Ні | SQL Injection | Tampering | CWE-89 |

---

## 📊 Детальний аналіз вразливостей

### 1. Broken Authorization (Порушення авторизації)

**Суть проблеми:**
API ендпоінт `/api/Users` дозволяє звичайному користувачу з роллю `customer` отримати список ВСІХ користувачів системи (22 користувачі), включаючи адміністраторів, їхні email-адреси та ролі.

**Небезпека:**
Зловмисник може отримати конфіденційну інформацію про всіх користувачів, включаючи admin-акаунти (`admin@juice-sh.op`, `support@juice-sh.op`), що може використовуватись для цільових атак, соціальної інженерії або спроб брутфорсу паролів.

**Рішення:**
1. Додати перевірку ролі користувача: доступ до `/api/Users` тільки для ролі `admin`
2. Реалізувати RBAC (Role-Based Access Control) на рівні API
3. Приклад коду: `if (user.role !== 'admin') return res.status(403).json({error: 'Forbidden'})`


---

### 2. IDOR (Insecure Direct Object Reference)

**Суть проблеми:**
API ендпоінт `/rest/basket/{id}` дозволяє користувачу отримати доступ до кошиків інших користувачів, просто змінивши ID у URL. Користувач з ID=23 (basket ID=6) може отримати доступ до basket ID=1, 2, 3 тощо, які належать іншим користувачам.

**Небезпека:**
Зловмисник може переглядати замовлення та вміст кошиків інших користувачів, що порушує конфіденційність даних. Це може призвести до витоку персональної інформації про покупки, адреси доставки та платіжні дані клієнтів.

**Рішення:**
1. Додати перевірку власності: `if (basket.userId !== req.user.id) return res.status(403)`
2. Не використовувати передбачувані ID (1, 2, 3...), а UUID або хеші
3. Логувати всі спроби доступу до чужих ресурсів для виявлення атак


---

### 3. Mass Assignment (Масове присвоєння)

**Суть проблеми:**
API ендпоінт `/api/Users` (реєстрація) приймає всі параметри з JSON без фільтрації. Зловмисник може додати поле `"role": "admin"` у запит реєстрації і одразу отримати адміністративні права. Створено користувача `hacker@test.com` з ID=24 та роллю `admin`.

**Небезпека:**
Будь-хто може стати адміністратором системи без жодних перевірок! Це дає повний контроль над застосунком: зміна цін, видалення користувачів, доступ до всіх даних. Критична вразливість, яка компрометує всю систему безпеки.

**Рішення:**
1. Використовувати whitelist дозволених полів: `const allowed = ['email', 'password', 'passwordRepeat', 'securityQuestion', 'securityAnswer']`
2. Ігнорувати небезпечні поля: ніколи не приймати `role`, `isAdmin`, `permissions` з клієнта
3. Встановлювати роль тільки на сервері: `user.role = 'customer'` (hardcoded)


---

### 4. SQL Injection (SQL-ін'єкція)

**Суть проблеми:**
API ендпоінт `/rest/products/search?q=` вставляє параметр `q` безпосередньо в SQL-запит без валідації. Використовуючи спеціальну послідовність `'))--`, зловмисник може закрити SQL-запит і закоментувати решту коду, що призводить до повернення всіх 46 продуктів з бази даних замість фільтрованих результатів.

**Небезпека:**
SQL-ін'єкція — одна з найнебезпечніших вразливостей! Зловмисник може: отримати всі дані з БД (включаючи паролі), видалити таблиці (`DROP TABLE users`), обійти авторизацію (`' OR 1=1--`), або навіть виконати системні команди на сервері через SQL.

**Рішення:**
1. Використовувати параметризовані запити (prepared statements): `db.query('SELECT * FROM products WHERE name LIKE ?', [`%${query}%`])`
2. Екранувати спеціальні символи: видаляти `'`, `"`, `--`, `;` з користувацького вводу
3. Використовувати ORM (Sequelize, TypeORM) замість raw SQL-запитів


---

## 🎯 STRIDE та CWE пояснення

### Вразливість #1: Broken Authorization

**Чому STRIDE: Elevation of Privilege (Підвищення привілеїв)**
Звичайний користувач (`customer`) може виконувати дії, які повинні бути доступні тільки адміністратору — отримувати список всіх користувачів системи. Це класичне підвищення привілеїв, оскільки користувач діє поза межами своїх дозволених прав.

**Чому CWE-285: Improper Authorization**
CWE-285 описує ситуацію, коли система не перевіряє належним чином права доступу користувача до ресурсу. У нашому випадку API взагалі не перевіряє роль користувача перед наданням доступу до `/api/Users`, що є прямим прикладом неправильної авторизації.

---

### Вразливість #2: IDOR

**Чому STRIDE: Information Disclosure (Розкриття інформації)**
Користувач отримує доступ до конфіденційної інформації (кошиків інших користувачів), яка йому не призначена. Це порушує принцип конфіденційності даних і класифікується як розкриття інформації в моделі STRIDE.

**Чому CWE-639: Authorization Bypass Through User-Controlled Key**
CWE-639 описує вразливість, коли система використовує ключ, контрольований користувачем (ID у URL), для доступу до ресурсів без перевірки прав власності. Змінюючи `basket/1` на `basket/2`, користувач обходить авторизацію через маніпуляцію ключем.


---

## 📸 Скриншоти

- [ ] Скриншот #1: Головна сторінка Juice Shop
- [ ] Скриншот #2: jwt.io з декодованим токеном
- [ ] Скриншот #3: Postman - Broken Authorization
- [ ] Скриншот #4: Postman - IDOR
- [ ] Скриншот #5: Postman - Mass Assignment
- [ ] Скриншот #6: Postman - SQL Injection

---

## ✅ Прогрес виконання

- [x] Крок 1: Запуск Docker
- [x] Крок 2: Реєстрація користувача
- [x] Крок 3: Аналіз JWT
- [x] Крок 4: Тест Broken Authorization
- [x] Крок 5: Тест IDOR
- [x] Крок 6: Тест Mass Assignment
- [x] Крок 7: Тест SQL Injection
- [x] Крок 8: Фінальний звіт створено ✅
