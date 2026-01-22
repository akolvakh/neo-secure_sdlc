# CWE - Common Weakness Enumeration

## Що таке CWE?

**CWE** (Common Weakness Enumeration) — це спільнота-розроблений список типових слабких місць програмного забезпечення і апаратури.

Підтримується: MITRE Corporation  
Веб-сайт: https://cwe.mitre.org/

---

## CWE для виявлених вразливостей

### CWE-285: Improper Authorization

**Опис**: Програма не виконує або неправильно виконує перевірку прав доступу

**Приклад у Juice Shop**:
```javascript
// ❌ Неправильно
app.get('/api/Users', authenticate, (req, res) => {
  return res.json(allUsers); // Немає перевірки ролі!
});

// ✅ Правильно
app.get('/api/Users', authenticate, (req, res) => {
  if (req.user.role !== 'admin') {
    return res.status(403).json({ error: 'Forbidden' });
  }
  return res.json(allUsers);
});
```

**Severity**: HIGH  
**CAPEC**: CAPEC-1, CAPEC-122

---

### CWE-639: Authorization Bypass Through User-Controlled Key

**Опис**: Система використовує user-controlled ID без перевірки ownership

**Приклад у Juice Shop**:
```javascript
// ❌ Неправильно
app.get('/rest/basket/:id', authenticate, (req, res) => {
  const basket = await Basket.findById(req.params.id);
  return res.json(basket); // Не перевіряє userId!
});

// ✅ Правильно
app.get('/rest/basket/:id', authenticate, (req, res) => {
  const basket = await Basket.findOne({
    where: { 
      id: req.params.id,
      userId: req.user.id  // Перевірка власника
    }
  });
  if (!basket) return res.status(404).json({ error: 'Not found' });
  return res.json(basket);
});
```

**Severity**: MEDIUM  
**Related**: IDOR (Insecure Direct Object References)

---

### CWE-915: Improperly Controlled Modification of Dynamically-Determined Object Attributes

**Опис**: Програма приймає всі user-controlled attributes без whitelist

**Приклад у Juice Shop**:
```javascript
// ❌ Неправильно
app.post('/api/Users', (req, res) => {
  const user = await User.create(req.body); // Приймає ВСІ поля!
  return res.json(user);
});

// ✅ Правильно
app.post('/api/Users', (req, res) => {
  const allowedFields = ['email', 'password', 'securityQuestion'];
  const userData = _.pick(req.body, allowedFields);
  userData.role = 'customer'; // Роль завжди customer
  const user = await User.create(userData);
  return res.json(user);
});
```

**Severity**: CRITICAL  
**Related**: Mass Assignment, Parameter Pollution

---

### CWE-89: SQL Injection

**Опис**: Небезпечна конкатенація user input в SQL-запити

**Приклад у Juice Shop**:
```javascript
// ❌ Неправильно
app.get('/rest/products/search', (req, res) => {
  const q = req.query.q;
  const query = `SELECT * FROM Products WHERE name LIKE '%${q}%'`;
  const results = await db.query(query); // Небезпечно!
  return res.json(results);
});

// ✅ Правильно - Prepared Statement
app.get('/rest/products/search', (req, res) => {
  const q = req.query.q;
  const query = 'SELECT * FROM Products WHERE name LIKE ?';
  const results = await db.query(query, [`%${q}%`]);
  return res.json(results);
});

// ✅ Правильно - ORM
app.get('/rest/products/search', (req, res) => {
  const q = req.query.q;
  const results = await Product.findAll({
    where: { name: { [Op.like]: `%${q}%` } }
  });
  return res.json(results);
});
```

**Severity**: CRITICAL  
**CAPEC**: CAPEC-66

---

## Інші важливі CWE

### CWE-20: Improper Input Validation
Відсутність або неадекватна валідація вхідних даних

### CWE-79: Cross-Site Scripting (XSS)
Вставка недовіреного коду в веб-сторінку

### CWE-200: Exposure of Sensitive Information
Розкриття чутливої інформації неавторизованим акторам

### CWE-287: Improper Authentication
Слабка або відсутня автентифікація

### CWE-352: Cross-Site Request Forgery (CSRF)
Примушення виконати небажані дії від імені автентифікованого користувача

### CWE-502: Deserialization of Untrusted Data
Десеріалізація недовірених даних

---

## CWE Top 25 (2023)

1. **CWE-89**: SQL Injection
2. **CWE-79**: Cross-site Scripting
3. **CWE-787**: Out-of-bounds Write
4. **CWE-20**: Improper Input Validation
5. **CWE-125**: Out-of-bounds Read
6. **CWE-78**: OS Command Injection
7. **CWE-416**: Use After Free
8. **CWE-22**: Path Traversal
9. **CWE-352**: CSRF
10. **CWE-434**: Unrestricted Upload

---

## Як використовувати CWE?

### 1. Ідентифікація вразливості
Визначте тип проблеми

### 2. Пошук CWE
Знайдіть відповідний CWE ID на cwe.mitre.org

### 3. Вивчіть деталі
- Опис
- Приклади коду
- Consequences
- Mitigations

### 4. Документуйте
Використовуйте CWE ID у звітах

### 5. Виправлення
Застосуйте рекомендовані mitigations

---

## Корисні посилання

- [CWE Official Site](https://cwe.mitre.org/)
- [CWE Top 25](https://cwe.mitre.org/top25/)
- [CAPEC (Attack Patterns)](https://capec.mitre.org/)
- [CVE (Vulnerabilities)](https://cve.mitre.org/)
