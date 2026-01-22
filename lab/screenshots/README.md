# 📸 Скриншоти лабораторної роботи

## Інструкція з створення скриншотів

### Що потрібно захопити:

---

## 1. Налаштування (01_juice_shop_homepage.png)
- Головна сторінка Juice Shop
- URL має бути видимим: `localhost:3000`
- Товари відображаються

---

## 2. Реєстрація (02_registration_request.png + 02_registration_response.png)
**Скриншот 1**: Postman з запитом
- URL: `POST /api/Users`
- Headers: `Content-Type: application/json`
- Body з JSON (email, password, securityQuestion)

**Скриншот 2**: Відповідь
- Status: 201 Created
- Body з `"status": "success"`
- User ID видимий

---

## 3. JWT Аналіз (03_login_response.png + 03_jwt_decoded.png)
**Скриншот 1**: Postman login
- URL: `POST /rest/user/login`
- Відповідь з `"token": "eyJ..."`

**Скриншот 2**: jwt.io
- Decoded Header
- Decoded Payload (email, role, exp)
- Signature verified

---

## 4. Broken Authorization (04_broken_authz.png)
- URL: `GET /api/Users`
- Headers з Authorization Bearer
- Відповідь зі списком ВСІХ користувачів
- Видно різні emails та roles

---

## 5. IDOR Attack (05_idor_attack.png)
- URL: `GET /rest/basket/7` (чужий ID)
- Headers з вашим токеном
- Відповідь з чужим кошиком
- Видно товари іншого користувача

---

## 6. Mass Assignment (06_mass_assignment.png)
- URL: `POST /api/Users`
- Body з полем `"role": "admin"`
- Відповідь з успішною реєстрацією
- `"role": "admin"` у відповіді

---

## 7. SQL Injection (07_sqli.png)
- URL: `GET /rest/products/search?q='))--`
- Відповідь зі ВСІМА товарами (не тільки пошуковими)
- Status: 200 OK

---

## Формат скриншотів:

- **Формат**: PNG або JPG
- **Розмір**: Не більше 2 MB
- **Якість**: Текст має бути читабельним
- **Вміст**: Postman вікно повністю (URL + Headers + Body + Response)

---

## Як зробити скриншот:

### Windows:
- **Весь екран**: `Win + PrtScr`
- **Область**: `Win + Shift + S`

### macOS:
- **Весь екран**: `Cmd + Shift + 3`
- **Область**: `Cmd + Shift + 4`

### Linux:
- **Gnome**: `PrtScr` або `Shift + PrtScr`
- **KDE**: `Spectacle`

---

## Перевірка якості:

- [ ] URL видимий
- [ ] Headers видимі
- [ ] Request Body (якщо є) видимий
- [ ] Response Body видимий
- [ ] Status Code видимий
- [ ] Текст читабельний
- [ ] Скриншот не обрізаний

---

## Назви файлів (як у цій папці):

```
01_juice_shop_homepage.png
02_registration_request.png
02_registration_response.png
03_login_response.png
03_jwt_decoded.png
04_broken_authz.png
05_idor_attack.png
06_mass_assignment.png
07_sqli.png
```

---

**Важливо**: Збережіть ВСІ скриншоти — вони потрібні для звіту!
