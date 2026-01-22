# 🔐 Лабораторна робота: Аналіз вразливостей REST API (OWASP Juice Shop)

## 🎯 Мета роботи

Навчитися виявляти, аналізувати та виправляти типові вразливості REST API:
- 🔓 **IDOR** (Insecure Direct Object References)
- 🚫 **Broken Authorization** (Function Level)
- 💉 **SQL Injection**
- 🎭 **Mass Assignment**

---

## 📁 Структура проєкту

```
neo-secure_sdlc/
├── README.md                    # Цей файл
├── LAB_INSTRUCTIONS.md          # Покрокова інструкція
├── HOMEWORK.md                  # Завдання домашньої роботи
│
├── lab/                         # Лабораторна робота
│   ├── 01_setup.md             # Підготовка середовища
│   ├── 02_registration.md      # Реєстрація через API
│   ├── 03_jwt_analysis.md      # Аналіз JWT токенів
│   ├── 04_broken_authz.md      # Broken Authorization
│   ├── 05_idor.md              # IDOR атака
│   ├── 06_mass_assignment.md   # Mass Assignment
│   ├── 07_sqli.md              # SQL Injection
│   └── screenshots/            # Скриншоти
│
├── homework/                    # Домашня робота
│   ├── report.md               # Звіт з аналізом
│   ├── vulnerability_table.md  # Таблиця вразливостей
│   └── remediation.md          # Заходи захисту
│
├── postman/                     # Postman колекція
│   └── JuiceShop_API.postman_collection.json
│
└── docs/                        # Додаткова документація
    ├── STRIDE.md               # Класифікація STRIDE
    ├── CWE.md                  # Опис CWE
    └── JWT_BASICS.md           # Основи JWT
```

---

## 🚀 Швидкий старт

### 1. Запуск Juice Shop
```bash
docker run -d -p 3000:3000 bkimminich/juice-shop
```

### 2. Перевірка
Відкрийте: http://localhost:3000

### 3. Встановіть Postman
Завантажте з: https://www.postman.com/downloads/

### 4. Виконайте лабораторну
Слідуйте інструкціям у папці `lab/`

### 5. Виконайте домашню роботу
Заповніть звіти у папці `homework/`

---

## 📊 Критерії оцінювання

| Критерій | Балів | Опис |
|----------|-------|------|
| Таблиця вразливостей | 30 | 4+ приклади з коректними STRIDE/CWE |
| Аналіз вразливостей | 40 | По 10 балів за кожну (опис→небезпека→захист) |
| Пояснення STRIDE/CWE | 20 | Для 2 вразливостей |
| Скриншоти | 10 | Мінімум 3 інформативні |
| **ВСЬОГО** | **100** | |

---

## 🛠️ Необхідні інструменти

| Інструмент | Призначення | Посилання |
|------------|-------------|-----------|
| Docker | Запуск Juice Shop | https://docker.com |
| Postman | Тестування API | https://postman.com |
| jwt.io | Аналіз JWT | https://jwt.io |
| Браузер | Веб-інтерфейс | - |

---

## 📖 Порядок виконання

### Частина 1: Лабораторна робота (на занятті)
1. ✅ Запустити Juice Shop
2. ✅ Зареєструвати користувача через API
3. ✅ Отримати JWT токен
4. ✅ Виявити Broken Authorization
5. ✅ Провести IDOR атаку
6. ✅ Протестувати Mass Assignment
7. ✅ Знайти SQL Injection

### Частина 2: Домашня робота
1. 📝 Заповнити таблицю вразливостей
2. 🔍 Проаналізувати кожну вразливість
3. 🛡️ Запропонувати заходи захисту
4. 📊 Пояснити STRIDE і CWE
5. 📸 Додати скриншоти

---

## 🔴 Виявлені вразливості

### 1. Broken Function Level Authorization
- **Ендпоінт**: `GET /api/Users`
- **Проблема**: Звичайний користувач може отримати список всіх користувачів
- **STRIDE**: Elevation of Privilege
- **CWE**: CWE-285

### 2. IDOR (Insecure Direct Object References)
- **Ендпоінт**: `GET /rest/basket/:id`
- **Проблема**: Доступ до чужих кошиків
- **STRIDE**: Information Disclosure
- **CWE**: CWE-639

### 3. Mass Assignment
- **Ендпоінт**: `POST /api/Users`
- **Проблема**: Можливість призначити собі admin роль
- **STRIDE**: Elevation of Privilege
- **CWE**: CWE-915

### 4. SQL Injection
- **Ендпоінт**: `GET /rest/products/search?q=`
- **Проблема**: Ін'єкція через параметр пошуку
- **STRIDE**: Tampering
- **CWE**: CWE-89

---

## 📚 Корисні посилання

- [OWASP API Security Top 10](https://owasp.org/www-project-api-security/)
- [OWASP Juice Shop Docs](https://pwning.owasp-juice.shop/)
- [JWT Introduction](https://jwt.io/introduction)
- [STRIDE Threat Modeling](https://docs.microsoft.com/en-us/azure/security/develop/threat-modeling-tool-threats)
- [CWE Common Weakness Enumeration](https://cwe.mitre.org/)

---

## ✅ Чеклист виконання

### Лабораторна робота:
- [ ] Docker запущено
- [ ] Juice Shop доступний на localhost:3000
- [ ] Користувач зареєстрований через API
- [ ] JWT токен отриманий і проаналізований
- [ ] Broken AuthZ виявлено
- [ ] IDOR протестовано
- [ ] Mass Assignment працює
- [ ] SQL Injection знайдено
- [ ] Скриншоти зроблені

### Домашня робота:
- [ ] Таблиця заповнена (4+ вразливості)
- [ ] Кожна вразливість проаналізована
- [ ] STRIDE/CWE пояснено (для 2 вразливостей)
- [ ] Заходи захисту запропоновані
- [ ] Скриншоти додані (3+)
- [ ] Звіт структурований

---

## 🎓 Статус

- **Дата створення**: 22 січня 2026
- **Статус**: 📝 Готово до виконання
- **Очікувана оцінка**: 100/100

---

## 📞 Підтримка

Якщо виникають питання:
1. Перевірте `LAB_INSTRUCTIONS.md`
2. Перегляньте `docs/` для теорії
3. Зверніться до викладача

**Успіхів у виконанні!** 🚀
