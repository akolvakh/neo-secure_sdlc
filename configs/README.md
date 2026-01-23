# 🔍 Вразливі конфігурації для аналізу

Ця папка містить **три навмисно невірні** конфігурації криптографії. Ваша мета — знайти помилки, пояснити їхню небезпеку та запропонувати виправлення.

---

## 📂 Файли

### 1. `crypto_config_weak.yaml` — Слабкі алгоритми
**Складність**: 🟢 Легка  
**Тема**: Застарілі та слабкі криптографічні алгоритми

**Що шукати:**
- MD5, SHA1, DES, 3DES, RC4
- ECB mode замість GCM
- Слабкі паролі
- Старі версії TLS

**Підказка**: Перевірте, чи використовуються алгоритми зі списку OWASP Top 10 2024.

---

### 2. `crypto_config_legacy.yaml` — Застарілі практики
**Складність**: 🟡 Середня  
**Тема**: Легасі-підходи, що були безпечними 10 років тому

**Що шукати:**
- Короткі RSA ключі (< 2048 біт)
- Старі bcrypt/scrypt налаштування
- Self-signed сертифікати у продакшені
- Секрети в логах

**Підказка**: Ці помилки не завжди очевидні — треба знати сучасні стандарти NIST/OWASP.

---

### 3. `crypto_config_mixed.yaml` — Змішана конфігурація
**Складність**: 🔴 Висока  
**Тема**: Комбінація різних типів помилок

**Що шукати:**
- Некоректні JWT налаштування (`alg: none`, слабкі секрети)
- Проблеми з ротацією ключів
- Небезпечні RNG (Math.random())
- Відсутність rate limiting

**Підказка**: Деякі помилки — тонкі (наприклад, bcrypt cost=4 замість 12+).

---

## 🎯 Як працювати з файлами

### Крок 1: Відкрийте файл
```bash
cat configs/crypto_config_weak.yaml
```

### Крок 2: Аналізуйте кожну секцію
- JWT
- Passwords
- Encryption
- TLS
- Key Management
- Logging
- Session Management

### Крок 3: Фіксуйте помилки
Використовуйте таблицю `lab/errors_table.md`:

| Помилка | Чому це помилка | Як виправити |
|---------|-----------------|--------------|
| `alg: MD5` | MD5 зламаний з 2004, колізії за секунди | `alg: Argon2id` |

### Крок 4: Порівняйте з прикладом
Файл `lab/secure_crypto_config.yaml` показує **правильні** налаштування для порівняння.

---

## 📊 Статистика помилок

| Файл | Мінімум помилок | Бонус за знайдені додаткові |
|------|-----------------|------------------------------|
| crypto_config_weak.yaml | 3 | +5 балів за кожну додаткову |
| crypto_config_legacy.yaml | 3 | +5 балів за кожну додаткову |
| crypto_config_mixed.yaml | 3 | +5 балів за кожну додаткову |

**Всього**: мінімум 9 помилок, максимум ~27.

---

## 🛠️ Інструменти для перевірки

### Online валідатори:
- **YAML синтаксис**: [yamllint.com](http://www.yamllint.com/)
- **JWT декодування**: [jwt.io](https://jwt.io)
- **Crypto аналіз**: [CyberChef](https://gchq.github.io/CyberChef/)

### Командний рядок:
```bash
# Перевірка YAML синтаксису
yamllint crypto_config_weak.yaml

# Пошук небезпечних слів
grep -E "(MD5|SHA1|DES|RC4)" crypto_config_*.yaml

# Виведення в читаному форматі
cat crypto_config_weak.yaml | less
```

---

## ⚠️ Важливо!

### ❌ НЕ МОЖНА:
- Використовувати ці конфігурації в реальних проєктах
- Копіювати налаштування без розуміння
- Здавати роботу, просто виправивши YAML (треба пояснення!)

### ✅ МОЖНА:
- Експериментувати з параметрами локально
- Гуглити незрозумілі терміни
- Запитувати викладача про нюанси
- Використовувати документацію з `docs/`

---

## 📚 Корисні ресурси

1. **OWASP Cryptographic Storage Cheat Sheet**  
   https://cheatsheetseries.owasp.org/cheatsheets/Cryptographic_Storage_Cheat_Sheet.html

2. **NIST Guidelines on Cryptography**  
   https://csrc.nist.gov/projects/cryptographic-standards-and-guidelines

3. **JWT Best Practices**  
   https://tools.ietf.org/html/rfc8725

4. **Argon2 vs bcrypt vs scrypt**  
   https://cheatsheetseries.owasp.org/cheatsheets/Password_Storage_Cheat_Sheet.html

---

## 💡 Підказки по категоріям

### JWT:
- `alg: none` — дозволяє підробку токенів
- `HS256` + слабкий секрет — брутфорситься за хвилини
- Надто довгі `exp` (lifetime) — ризик викрадення

### Passwords:
- MD5/SHA1/SHA256 — НЕ для паролів!
- bcrypt cost < 10 — швидко брутфорситься
- Відсутність salt — rainbow table attacks

### Encryption:
- ECB mode — видно паттерни у даних
- Короткі ключі (< 128 біт AES) — квантові комп'ютери
- Hardcoded ключі в коді — витік через Git

### TLS:
- TLS 1.0/1.1 — deprecated з 2020
- Слабкі cipher suites (RC4, 3DES)
- Self-signed certificates у prod

---

**Успіхів у пошуку! 🔐**
