# 🚀 Швидкий старт: SCA-аналіз за 15 хвилин

**Для тих, хто хоче швидко запустити сканування**

---

## ⚡ Експрес-версія (15 хвилин)

### 1. Встановлення інструментів (5 хвилин)

**macOS:**
```bash
# Одна команда встановить все
brew install node osv-scanner syft grype

# Перевірка
node -v && osv-scanner --version && syft version && grype version
```

**Windows:**
```powershell
# Install Node.js з https://nodejs.org
# Install OSV-Scanner, Syft, Grype з GitHub Releases
# Додати до PATH
```

---

### 2. Створення тестового проєкту (2 хвилини)

```bash
# Клонувати готовий проєкт
cd /Users/anton/Desktop/GOITSEC/neo-secure_sdlc/sca-test

# Або створити новий
mkdir my-sca-test && cd my-sca-test
npm init -y
npm install jsonwebtoken@8.5.1 lodash@4.17.19 axios@0.21.1
```

---

### 3. Запуск сканування (3 хвилини)

```bash
# Крок 1: OSV-Scanner (1 секунда)
osv-scanner --lockfile=package-lock.json

# Результат: 9 vulnerabilities ⚠️

# Крок 2: Generate SBOM (5 секунд)
syft dir:. -o cyclonedx-json > sbom.json

# Результат: 19 packages cataloged ✅

# Крок 3: Grype scan (30 секунд)
grype sbom:sbom.json

# Результат: 9 vulnerabilities з EPSS scores 📊
```

---

### 4. Аналіз результатів (5 хвилин)

**Найважливіші знахідки:**

```bash
# 🔴 CRITICAL
axios@0.21.1 → CVE-2021-3749 (EPSS 9.3%, CVSS 7.5)
  Fix: npm install axios@0.30.0

# 🔴 HIGH  
jsonwebtoken@8.5.1 → CVE-2022-23529 (EPSS 82%, CVSS 7.6)
  Fix: npm install jsonwebtoken@9.0.0

# 🟡 HIGH
lodash@4.17.19 → CVE-2020-8203 (EPSS 0.7%, CVSS 7.4)
  Fix: npm install lodash@4.17.23
```

**Усунення:**
```bash
# Оновити всі пакети одразу
npm install axios@0.30.0 jsonwebtoken@9.0.0 lodash@4.17.23

# Перевірити повторно
osv-scanner --lockfile=package-lock.json
# Очікуване: 0 vulnerabilities ✅
```

---

## 🎯 Альтернатива: jose замість jsonwebtoken

**Чому jose краще?**

| Метрика | jsonwebtoken@8.5.1 | jose@4.15.0 |
|---------|-------------------|-------------|
| CVE | 2 | **0** ✅ |
| Dependencies | 51 | **1** ✅ |
| EPSS | 82% | **0%** ✅ |
| Scorecard | 5.8/10 | **8.8/10** ✅ |

**Встановлення:**
```bash
npm uninstall jsonwebtoken
npm install jose@4.15.0

# Перевірка
osv-scanner --lockfile=package-lock.json
# Result: 0 CVE для jose ✅
```

---

## 📊 Web-based інструменти (не потребують установки)

### 1. Socket.dev
```
URL: https://socket.dev
Пошук: jsonwebtoken@8.5.1
Результат: MODERATE RISK (eval() usage)
```

### 2. deps.dev
```
URL: https://deps.dev
Пошук: npm/jsonwebtoken/8.5.1
Результат: 8 direct + 43 transitive deps
```

### 3. OpenSSF Scorecard
```
URL: https://securityscorecards.dev/viewer
Repo: https://github.com/auth0/node-jsonwebtoken
Результат: Scorecard 5.8/10 ⚠️
```

### 4. EPSS
```
URL: https://www.first.org/epss/
CVE: CVE-2022-23529
Результат: EPSS 0.82 (82%) - HIGH RISK 🔴
```

---

## 🤖 Автоматизація: GitHub Actions

**Додайте до `.github/workflows/security.yml`:**

```yaml
name: Security Scan
on: [push, pull_request]

jobs:
  sca:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v4
      - uses: actions/setup-node@v4
        with:
          node-version: 20
      
      - run: npm ci
      
      - name: OSV Scanner
        run: |
          osv-scanner --lockfile=package-lock.json || exit 1
      
      - name: Generate SBOM
        run: |
          syft dir:. -o cyclonedx-json > sbom.json
      
      - name: Grype Scan
        run: |
          grype sbom:sbom.json --fail-on high
```

**Результат:** Автоматичне сканування при кожному commit ✅

---

## 📝 Чек-лист експрес-виконання

- [ ] Встановлено інструменти (osv-scanner, syft, grype)
- [ ] Створено тестовий проєкт з vulnerable пакетами
- [ ] Запущено OSV-Scanner (9 CVE)
- [ ] Згенеровано SBOM (19 packages)
- [ ] Запущено Grype (9 vulns з EPSS)
- [ ] Проаналізовано топ-3 критичних CVE
- [ ] Оновлено пакети (або мігровано на jose)
- [ ] Перевірено повторно (0 CVE)
- [ ] (Опціонально) Налаштовано GitHub Actions

---

## 🎓 Наступні кроки

**Для базового рівня:**
1. ✅ Виконано експрес-версію (15 хв)
2. 📖 Прочитати README.md для розуміння контексту
3. 📸 Зробити скріншоти результатів

**Для просунутого рівня:**
1. 📚 Прочитати LAB_INSTRUCTIONS.md (повні інструкції)
2. 🔬 Виконати аналіз через Socket.dev, deps.dev, Scorecard
3. 📊 Створити детальні звіти по кожному пакету

**Для експертного рівня:**
1. 🏆 Прочитати homework/COMPARISON_JSONWEBTOKEN_VS_JOSE.md
2. 🚀 Налаштувати повний CI/CD pipeline
3. 💰 Розрахувати ROI для міграції

---

## 💡 Корисні команди

```bash
# Швидка перевірка одного пакета
osv-scanner --package npm/jsonwebtoken@8.5.1

# SBOM у різних форматах
syft dir:. -o cyclonedx-json    # CycloneDX (рекомендовано)
syft dir:. -o spdx-json          # SPDX
syft dir:. -o table              # Human-readable

# Grype з різними опціями
grype sbom:sbom.json -o json                    # JSON output
grype sbom:sbom.json --fail-on critical         # Fail на CRITICAL
grype sbom:sbom.json --only-fixed               # Тільки fixable

# npm audit (вбудований)
npm audit                # Показати всі
npm audit fix            # Автоматичний fix
npm audit fix --force    # Force major updates
```

---

## 🆘 Troubleshooting

### Проблема: OSV-Scanner не знаходить package-lock.json
```bash
# Рішення
npm install  # Згенерувати package-lock.json
```

### Проблема: Grype занадто повільний
```bash
# Рішення: Update DB один раз
grype db update

# Потім використовувати cached DB
grype sbom:sbom.json --db /path/to/cached/db
```

### Проблема: Syft не знаходить packages
```bash
# Рішення: Явно вказати cataloger
syft dir:. --catalogers javascript-package
```

---

## 📞 Підтримка

**Документація:**
- OSV-Scanner: https://google.github.io/osv-scanner/
- Syft: https://github.com/anchore/syft
- Grype: https://github.com/anchore/grype

**Приклади:**
- Повні інструкції: `LAB_INSTRUCTIONS.md`
- Результати: `SCAN_RESULTS.md`
- Порівняння: `homework/COMPARISON_JSONWEBTOKEN_VS_JOSE.md`

---

**Час виконання:** 15 хвилин ⏱️  
**Рівень:** Beginner ⭐  
**Статус:** Ready to run ✅

🚀 **Готово! Запускайте сканування!** 🚀
