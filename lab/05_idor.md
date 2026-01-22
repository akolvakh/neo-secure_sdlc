# 🔓 Крок 5: IDOR Attack (Insecure Direct Object References)

## Мета
Виявити вразливість IDOR — доступ до чужих даних через зміну ID в URL

---

## 📋 Що таке IDOR?

**IDOR** (Insecure Direct Object References) — вразливість, коли застосунок дозволяє отримати доступ до об'єктів іншого користувача просто змінивши ID в URL або параметрі.

**Приклад**:
- `/basket/7` — ваш кошик
- `/basket/8` — кошик іншого користувача ❌

---

## 🚀 Виконання

### Підготовка: Створіть другого користувача

1. Повторіть **Крок 2** (реєстрація) з іншим email:

```json
{
  "email": "attacker@example.com",
  "password": "Attacker123!",
  "passwordRepeat": "Attacker123!",
  "securityQuestion": {
    "id": 2,
    "answer": "dog"
  }
}
```

2. Залогіньтесь і отримайте **новий токен**

---

### Тест IDOR

#### Запит 1: Доступ до свого кошика
```
GET http://localhost:3000/rest/basket/23
```

Headers:
```
Authorization: Bearer <токен_користувача_2>
```

**Результат**: Ви бачите свій кошик ✅

---

#### Запит 2: Доступ до чужого кошика
```
GET http://localhost:3000/rest/basket/7
```

Headers:
```
Authorization: Bearer <токен_користувача_2>
```

**Результат**: Ви бачите кошик користувача №7 ❌

---

## 🔴 Вразливість виявлена!

### Приклад відповіді:
```json
{
  "status": "success",
  "data": {
    "id": 7,
    "coupon": null,
    "Products": [
      {
        "name": "Apple Juice",
        "price": 1.99,
        "quantity": 2
      }
    ]
  }
}
```

### Проблема:
API **НЕ перевіряє**, чи належить кошик №7 поточному користувачу!

---

## 📊 Класифікація

- **STRIDE**: Information Disclosure
- **CWE**: CWE-639 (Authorization Bypass Through User-Controlled Key)
- **OWASP**: API1:2023 - Broken Object Level Authorization

---

## 🛡️ Правильна реалізація

```javascript
app.get('/rest/basket/:id', authenticate, async (req, res) => {
  const basket = await Basket.findOne({
    where: { 
      id: req.params.id,
      userId: req.user.id  // ✅ Перевірка ownership!
    }
  });
  
  if (!basket) {
    return res.status(404).json({ error: 'Not found' });
  }
  
  res.json(basket);
});
```

---

## 📸 Скриншот

Зробіть скриншот доступу до чужого кошика:
`lab/screenshots/05_idor_attack.png`

---

## ✅ Чеклист

- [ ] Створено другого користувача
- [ ] Отримано другий JWT токен
- [ ] Перевірено доступ до свого кошика
- [ ] Перевірено доступ до чужого кошика (IDOR)
- [ ] Вразливість підтверджена
- [ ] Скриншот зроблено

---

👉 **Наступний крок**: [06_mass_assignment.md](./06_mass_assignment.md)

**Статус**: 🔴 IDOR виявлено  
**Severity**: HIGH
