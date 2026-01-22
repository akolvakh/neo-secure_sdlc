# 📝 Звіт: Аналіз вразливостей REST API OWASP Juice Shop

**Виконав**: [Ваше ім'я]  
**Група**: [Номер групи]  
**Дата**: 22 січня 2026

---

## 1. Таблиця виявлених вразливостей

| № | Ендпоінт | Метод | Токен? | Уразливість | STRIDE | CWE |
|---|----------|-------|--------|-------------|--------|-----|
| 1 | `/api/Users` | GET | Так | Broken AuthZ | Elevation of Privilege | CWE-285 |
| 2 | `/rest/basket/7` | GET | Так | IDOR | Information Disclosure | CWE-639 |
| 3 | `/api/Users` | POST | Ні | Mass Assignment | Elevation of Privilege | CWE-915 |
| 4 | `/rest/products/search` | GET | Ні | SQL Injection | Tampering | CWE-89 |

---

## 2. Детальний аналіз кожної вразливості

### 🔴 Вразливість №1: Broken Function Level Authorization

#### Опис проблеми:
Звичайний користувач (role: "customer") може отримати список всіх користувачів системи через ендпоінт `/api/Users`, який має бути доступний лише адміністраторам.

#### Чому це небезпечно:
- **Витік персональних даних**: зловмисник отримує emails, ID, ролі всіх користувачів
- **Розвідка атаки**: можна виявити admin-акаунти для подальших атак
- **Порушення конфіденційності**: доступ до чужих даних без згоди
- **Compliance порушення**: GDPR, HIPAA

#### Заходи захисту:
1. **Реалізувати RBAC (Role-Based Access Control)**:
   ```javascript
   app.get('/api/Users', authenticate, authorize(['admin']), getUsersHandler);
   ```
2. **Middleware для перевірки ролі**:
   - Перевіряти поле `role` в JWT токені
   - Повертати 403 Forbidden для не-адмінів

3. **Принцип найменших привілеїв (PoLP)**:
   - Користувач отримує лише мінімально необхідні права

4. **Аудит логування**:
   - Логувати всі спроби доступу до адмін-ендпоінтів

---

### 🔴 Вразливість №2: IDOR (Insecure Direct Object References)

#### Опис проблеми:
API дозволяє отримати доступ до кошика будь-якого користувача, просто змінивши ID в URL `/rest/basket/:id`. Немає перевірки, чи належить об'єкт поточному користувачу.

#### Чому це небезпечно:
- **Порушення конфіденційності**: доступ до чужих замовлень і товарів
- **Бізнес-логіка**: можна дізнатися, що купують конкуренти або клієнти
- **Fraud**: можливість змінювати чужі кошики (якщо є PUT/DELETE)
- **GDPR порушення**: доступ до PII (Personally Identifiable Information)

#### Заходи захисту:
1. **Перевірка ownership**:
   ```javascript
   const basket = await Basket.findOne({
     where: { 
       id: req.params.id,
       userId: req.user.id  // Перевірка власника!
     }
   });
   ```

2. **Використання UUID замість sequential ID**:
   - Замість `/basket/7` використовувати `/basket/a3f8c9d2-...`
   - Ускладнює перебір ID

3. **Індиректні посилання**:
   - Замість прямого ID використовувати mapping table

4. **Rate limiting**:
   - Обмеження кількості запитів для запобігання brute-force ID enumeration

---

### 🔴 Вразливість №3: Mass Assignment

#### Опис проблеми:
При реєстрації користувача API приймає будь-які поля з request body, включаючи привілейовані (`role`, `isAdmin`). Можна встановити собі admin права без перевірки.

#### Чому це небезпечно:
- **Ескалація привілеїв**: звичайний користувач стає адміністратором
- **Bypass бізнес-логіки**: можна встановити `balance: 1000000`
- **Повне компрометування**: admin може видалити всіх користувачів, дані
- **Обхід платних функцій**: встановити `isPremium: true` без оплати

#### Заходи захисту:
1. **Whitelist дозволених полів**:
   ```javascript
   const allowedFields = ['email', 'password', 'securityQuestion'];
   const userData = _.pick(req.body, allowedFields);
   ```

2. **DTO (Data Transfer Objects)**:
   ```typescript
   class CreateUserDto {
     @IsEmail()
     email: string;
     
     @MinLength(8)
     password: string;
     
     // role НЕ включено!
   }
   ```

3. **Використання ORM з захистом**:
   - Sequelize: `attributes: { exclude: ['role', 'isAdmin'] }`
   - Mongoose: `schema.set('strict', true)`

4. **Automatic field assignment**:
   - `role` завжди встановлюється як `'customer'` на сервері

---

### 🔴 Вразливість №4: SQL Injection

#### Опис проблеми:
Параметр пошуку `q` в `/rest/products/search?q=` вставляється безпосередньо в SQL-запит без санітизації. Можна виконати довільні SQL-команди через спеціальні символи (`'))--`, `' OR '1'='1`).

#### Чому це небезпечно:
- **Витік всієї БД**: `UNION SELECT * FROM users--`
- **Видалення даних**: `'; DROP TABLE users;--`
- **Bypass автентифікації**: `' OR '1'='1`
- **Зміна даних**: `'; UPDATE users SET role='admin'--`
- **Command execution**: в деяких СУБД можна виконати OS команди

#### Заходи захисту:
1. **Prepared Statements (параметризовані запити)**:
   ```javascript
   const query = 'SELECT * FROM Products WHERE name LIKE ?';
   const results = await db.query(query, [`%${q}%`]);
   ```

2. **ORM з автоматичним escaping**:
   ```javascript
   const products = await Product.findAll({
     where: { name: { [Op.like]: `%${q}%` } }
   });
   ```

3. **Input Validation**:
   ```javascript
   if (!/^[a-zA-Z0-9\s]+$/.test(q)) {
     return res.status(400).json({ error: 'Invalid input' });
   }
   ```

4. **WAF (Web Application Firewall)**:
   - ModSecurity, Cloudflare WAF
   - Автоматичне блокування SQLi payloads

5. **Least Privilege для DB користувача**:
   - Обмежити права: лише SELECT, без DROP/ALTER

---

## 3. Пояснення STRIDE і CWE (для 2 вразливостей)

### Вразливість №1: Broken Authorization

#### STRIDE: Elevation of Privilege (EoP)
**Пояснення**:  
Категорія "Elevation of Privilege" в STRIDE означає, що зловмисник може отримати права, які йому не належать. У нашому випадку звичайний користувач (`role: customer`) може виконувати адміністративні функції (переглядати список всіх користувачів), що є типовим прикладом ескалації привілеїв. Це порушує основний принцип безпеки — користувач повинен мати лише ті права, які необхідні для його ролі (Principle of Least Privilege).

#### CWE-285: Improper Authorization
**Пояснення**:  
CWE-285 описує випадки, коли система не виконує належну перевірку прав доступу перед наданням доступу до ресурсу. В Juice Shop API не перевіряє, чи має поточний користувач роль `admin` перед поверненням списку користувачів. Відсутність перевірки `if (req.user.role !== 'admin')` призводить до того, що будь-який автентифікований користувач може отримати конфіденційні дані.

---

### Вразливість №4: SQL Injection

#### STRIDE: Tampering
**Пояснення**:  
Категорія "Tampering" в STRIDE означає несанкціоновану зміну даних. SQL Injection дозволяє зловмиснику не лише читати дані, а й змінювати їх (через `UPDATE`, `DELETE`) або навіть знищувати (через `DROP TABLE`). Вставивши payload як `'; UPDATE users SET role='admin' WHERE email='attacker@example.com';--`, зловмисник може підвищити свої привілеї в базі даних, що є класичним прикладом Tampering.

#### CWE-89: SQL Injection
**Пояснення**:  
CWE-89 описує вразливість, коли дані, надані користувачем, використовуються для побудови SQL-запитів без належної валідації або екранування. В Juice Shop параметр `q` вставляється безпосередньо в SQL-запит за допомогою конкатенації рядків: `SELECT * FROM Products WHERE name LIKE '%${q}%'`. Якщо користувач передає `'))--`, це завершує SQL-вираз і коментує решту запиту, дозволяючи виконати довільні SQL-команди.

---

## 4. Скриншоти

### Скриншот 1: Broken Authorization
![Broken AuthZ](../lab/screenshots/04_broken_authz.png)
*Звичайний користувач отримав список всіх користувачів через `/api/Users`*

### Скриншот 2: IDOR Attack
![IDOR](../lab/screenshots/05_idor_attack.png)
*Доступ до чужого кошика через зміну ID в URL*

### Скриншот 3: SQL Injection
![SQLi](../lab/screenshots/07_sqli.png)
*SQL Injection через параметр пошуку: `?q='))--`*

---

## 5. Висновки

У ході лабораторної роботи було виявлено **4 критичні вразливості** в REST API OWASP Juice Shop:

1. **Broken Authorization** — відсутність перевірки ролі для адмін-ендпоінтів
2. **IDOR** — можливість доступу до чужих об'єктів через ID
3. **Mass Assignment** — прийняття привілейованих полів без валідації
4. **SQL Injection** — відсутність параметризованих запитів

Всі ці вразливості належать до **OWASP API Security Top 10** і мають **HIGH/CRITICAL severity**. Для їх усунення необхідно:
- Реалізувати RBAC (Role-Based Access Control)
- Перевіряти ownership об'єктів
- Використовувати whitelist для вхідних даних
- Застосовувати Prepared Statements для SQL-запитів
- Впровадити input validation на всіх рівнях

---

**Підпис**: [Ваше ім'я]  
**Дата**: 22 січня 2026
