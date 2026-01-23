# 📝 Короткий огляд лабораторної роботи
## Практична криптографія під час розробки

---

## 🎯 Про що ця робота

Аналіз і покращення конфігурації криптографії серверної частини + проєктування криптозахисту для мікросервісу.

---

## 📊 Структура

### Частина 1: Лабораторна (65 балів)
1. ✅ Проаналізувати 3 конфігураційні файли
2. ✅ Знайти мінімум 3 помилки в кожному
3. ✅ Створити власну безпечну конфігурацію

### Частина 2: Домашнє завдання (35 балів)
1. ✅ Визначити загрози (STRIDE)
2. ✅ Вибрати криптомеханізми
3. ✅ Створити YAML-конфігурацію мікросервісу

---

## ⏱️ Час виконання

- Лабораторна: 2-3 години
- Домашнє: 2-3 години
- **Всього**: 4-6 годин

---

## 📁 Що здавати

```
lab/
├── errors_table.md               ← Таблиця помилок
└── secure_crypto_config.yaml     ← Безпечна конфігурація

homework/
├── report.md                     ← Звіт
└── microservice_config.yaml      ← Конфігурація мікросервісу
```

---

## 🔑 Ключові концепції

### JWT:
- ✅ RS256/ES256 замість HS256
- ✅ Короткий час життя (15 хв)
- ✅ Refresh токени в БД

### Паролі:
- ✅ Argon2id (рекомендація OWASP 2024)
- ✅ bcrypt (cost 12+) або scrypt як альтернативи
- ❌ Ніколи MD5/SHA1/SHA256

### Шифрування:
- ✅ AES-256-GCM (authenticated encryption)
- ✅ ChaCha20-Poly1305 (для IoT/mobile)
- ❌ Ніколи DES/3DES/RC4/ECB

### TLS:
- ✅ TLS 1.3 (мінімум 1.2)
- ✅ Сильні шифри
- ✅ Валідація сертифікатів

### Ключі:
- ✅ HSM (AWS KMS, Azure Key Vault)
- ✅ Ротація кожні 90 днів
- ❌ Ніколи в git або коді

---

## 📚 Корисні ресурси

- [OWASP Crypto Storage](https://cheatsheetseries.owasp.org/cheatsheets/Cryptographic_Storage_Cheat_Sheet.html)
- [OWASP Password Storage](https://cheatsheetseries.owasp.org/cheatsheets/Password_Storage_Cheat_Sheet.html)
- [JWT Best Practices](https://datatracker.ietf.org/doc/html/rfc8725)
- [NIST Standards](https://csrc.nist.gov/projects/cryptographic-standards-and-guidelines)

---

## 🎓 Очікувані результати

Після виконання ви зможете:
1. ✅ Виявляти типові помилки в криптоконфігураціях
2. ✅ Обирати сучасні безпечні алгоритми
3. ✅ Проєктувати криптозахист з нуля
4. ✅ Застосовувати STRIDE для аналізу загроз

---

**Почніть з README.md або LAB_INSTRUCTIONS.md!**

**Удачі!** 🔐
