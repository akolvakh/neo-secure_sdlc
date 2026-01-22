# 💉 Крок 7: SQL Injection

## Мета
Виявити SQL Injection через параметр пошуку

---

## 📋 Що таке SQL Injection?

**SQL Injection (SQLi)** — вразливість, коли зловмисник може виконати власні SQL-запити через невалідовані параметри.

---

## 🚀 Виконання

### Тест 1: Нормальний пошук

GET запит:
```
GET http://localhost:3000/rest/products/search?q=apple
```

**Результат**: Товари з "apple" в назві

---

### Тест 2: SQL Injection payload

```
GET http://localhost:3000/rest/products/search?q='))--
```

або

```
GET http://localhost:3000/rest/products/search?q=' OR '1'='1
```

---

## ✅ Результат

Якщо отримали **200 OK** і **всі товари** — SQL Injection працює!

---

## 🔴 Що сталося?

SQL запит у коді:
```sql
SELECT * FROM Products WHERE name LIKE '%${q}%'
```

З payload `'))--`:
```sql
SELECT * FROM Products WHERE name LIKE '%'))--'
```

`--` = коментар в SQL → решта запиту ігнорується

---

## 📊 Класифікація

- **STRIDE**: Tampering
- **CWE**: CWE-89 (SQL Injection)
- **OWASP**: API8:2023 - Injection

---

## 🛡️ Правильна реалізація

### 1. Prepared Statements (Параметризовані запити):
```javascript
const query = 'SELECT * FROM Products WHERE name LIKE ?';
const results = await db.query(query, [`%${q}%`]);
```

### 2. ORM (Sequelize, TypeORM):
```javascript
const products = await Product.findAll({
  where: {
    name: {
      [Op.like]: `%${q}%`
    }
  }
});
```

### 3. Input Validation:
```javascript
if (!/^[a-zA-Z0-9\s]+$/.test(q)) {
  return res.status(400).json({ error: 'Invalid search query' });
}
```

---

## 📸 Скриншот

`lab/screenshots/07_sqli.png`

---

## ✅ Підсумок лабораторної

Вразливості виявлені:
1. ✅ Broken Authorization (`/api/Users`)
2. ✅ IDOR (`/rest/basket/:id`)
3. ✅ Mass Assignment (`POST /api/Users`)
4. ✅ SQL Injection (`/rest/products/search`)

---

👉 **Наступний крок**: Домашня робота — заповнити звіт!

**Статус**: 🔴 SQLi виявлено  
**Severity**: CRITICAL
