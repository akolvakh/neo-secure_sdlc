# STRIDE Threat Model

## Що таке STRIDE?

**STRIDE** — це методологія моделювання загроз, розроблена Microsoft для систематичного виявлення загроз безпеці в системах.

---

## Категорії STRIDE

### S - Spoofing (Підміна ідентичності)
**Опис**: Зловмисник видає себе за іншу особу або систему

**Приклади**:
- Використання викраденого JWT токена
- Session hijacking
- Man-in-the-Middle (MITM)

**Захист**:
- Сильна автентифікація (MFA)
- Token rotation
- HTTPS/TLS

---

### T - Tampering (Підміна даних)
**Опис**: Несанкціонована зміна даних

**Приклади**:
- **SQL Injection** — зміна даних в БД
- Зміна параметрів у request
- Модифікація cookies

**Захист**:
- Input validation
- Prepared statements
- Digital signatures
- Integrity checks

---

### R - Repudiation (Відмова від дій)
**Опис**: Користувач може заперечити виконання дії

**Приклади**:
- Відсутність логування
- Немає audit trail
- Анонімні транзакції без підтвердження

**Захист**:
- Comprehensive logging
- Digital signatures
- Non-repudiation protocols

---

### I - Information Disclosure (Розкриття інформації)
**Опис**: Неавторизований доступ до конфіденційних даних

**Приклади**:
- **IDOR** — доступ до чужих даних
- Directory listing
- Verbose error messages
- JWT з чутливими даними

**Захист**:
- Access control
- Encryption
- Minimize data exposure
- Sanitize error messages

---

### D - Denial of Service (Відмова в обслуговуванні)
**Опис**: Атака, яка робить систему недоступною

**Приклади**:
- DDoS
- Resource exhaustion
- Slowloris attack
- Regex DoS (ReDoS)

**Захист**:
- Rate limiting
- WAF
- Load balancing
- CDN

---

### E - Elevation of Privilege (Ескалація привілеїв)
**Опис**: Отримання прав вищого рівня

**Приклади**:
- **Broken Authorization** — customer → admin
- **Mass Assignment** — встановлення `role: admin`
- Privilege escalation через IDOR
- Bypass access control

**Захист**:
- RBAC (Role-Based Access Control)
- Principle of Least Privilege
- Authorization checks
- Input whitelisting

---

## Застосування STRIDE до Juice Shop

| Вразливість | STRIDE Category | Пояснення |
|-------------|-----------------|-----------|
| Broken AuthZ | Elevation of Privilege | Customer отримує admin права |
| IDOR | Information Disclosure | Доступ до чужих даних |
| Mass Assignment | Elevation of Privilege | Встановлення `role: admin` |
| SQL Injection | Tampering | Зміна/видалення даних в БД |

---

## Як використовувати STRIDE?

### 1. Визначте компоненти системи
- API endpoints
- Database
- Authentication service
- External integrations

### 2. Для кожного компонента запитайте:
- **S**: Чи можна підмінити ідентичність?
- **T**: Чи можна змінити дані?
- **R**: Чи можна заперечити дію?
- **I**: Чи можна отримати конфіденційні дані?
- **D**: Чи можна зробити сервіс недоступним?
- **E**: Чи можна отримати вищі привілеї?

### 3. Документуйте загрози

### 4. Визначте пріоритети (severity)

### 5. Реалізуйте захист

---

## Корисні посилання

- [Microsoft STRIDE](https://docs.microsoft.com/en-us/azure/security/develop/threat-modeling-tool-threats)
- [OWASP Threat Modeling](https://owasp.org/www-community/Threat_Modeling)
- [STRIDE vs DREAD](https://en.wikipedia.org/wiki/STRIDE_(security))
