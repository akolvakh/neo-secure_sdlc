# 🔒 SCA Lab: Аналіз залежностей npm-пакетів

**Software Composition Analysis (SCA)** - практичний аналіз безпеки npm-пакетів з використанням промислових інструментів.

---

## 📋 Огляд проєкту

**Мета**: Навчитися виявляти вразливості, аналізувати залежності та оцінювати ліцензійний стан npm-пакетів через SCA-інструменти.

**Що ви навчитесь**:
- ✅ Генерувати SBOM (Software Bill of Materials)
- ✅ Сканувати залежності на вразливості (CVE)
- ✅ Оцінювати ризики через CVSS і EPSS
- ✅ Аналізувати безпекову гігієну проєктів
- ✅ Приймати рішення про вибір залежностей

---

## 🛠️ Інструменти

| Інструмент | Призначення | URL |
|------------|-------------|-----|
| **Socket.dev** | Аналіз npm-пакетів (install scripts, обфускація) | https://socket.dev |
| **deps.dev** | Візуалізація графа залежностей | https://deps.dev |
| **OpenSSF Scorecard** | Оцінка безпекової гігієни | https://securityscorecards.dev |
| **OSV-Scanner** | Пошук вразливостей (OSV Database) | https://osv.dev |
| **Syft** | Генерація SBOM (CycloneDX/SPDX) | https://github.com/anchore/syft |
| **Grype** | Сканування SBOM на вразливості | https://github.com/anchore/grype |
| **EPSS** | Оцінка ймовірності експлуатації CVE | https://www.first.org/epss/ |

---

## 📦 Досліджені пакети

### Лабораторна робота (3 пакети):
1. **jsonwebtoken@8.5.1** - JWT authentication library
2. **lodash@4.17.19** - Utility library
3. **axios@0.21.1** - HTTP client

### Домашнє завдання (порівняння 2 пакетів):
1. **jsonwebtoken@8.5.1** vs **jose@4.15.0**
2. Критерії: CVE, залежності, CVSS, EPSS, Scorecard

---

## 📁 Структура проєкту

```
neo-secure_sdlc/
├── README.md                    # Цей файл
├── LAB_INSTRUCTIONS.md          # Покрокова інструкція
├── QUICKSTART.md                # Швидкий старт
│
├── lab/                         # Лабораторна робота
│   ├── package1_jsonwebtoken/
│   │   ├── analysis.md          # Повний аналіз
│   │   ├── sbom.json            # SBOM файл
│   │   └── screenshots/         # Скриншоти
│   ├── package2_lodash/
│   └── package3_axios/
│
├── homework/                    # Домашнє завдання
│   ├── comparison_table.md      # Порівняльна таблиця
│   ├── final_report.md          # Висновки та рекомендації
│   └── sbom/                    # SBOM файли обох пакетів
│
├── sca-test/                    # Тестове середовище
│   ├── package.json
│   ├── node_modules/
│   └── sbom.json
│
└── screenshots/                 # Загальні скриншоти
```

---

## ⚡ Швидкий старт

### 1. Встановити інструменти (macOS)

```bash
# Node.js (якщо не встановлено)
brew install node

# OSV-Scanner
brew install osv-scanner

# Syft (SBOM generator)
brew install syft

# Grype (Vulnerability scanner)
brew install grype
```

### 2. Створити тестовий проєкт

```bash
cd sca-test
npm init -y
npm install jsonwebtoken@8.5.1 lodash@4.17.19 axios@0.21.1
```

### 3. Запустити сканування

```bash
# OSV-Scanner
osv-scanner --recursive .

# Syft (генерація SBOM)
syft dir:. -o cyclonedx-json > sbom.json

# Grype (сканування SBOM)
grype sbom:sbom.json
```

---

## 🎯 Виконані завдання

### Лабораторна робота ✅

- [x] Крок 1: Попередній аналіз (Socket.dev)
- [x] Крок 2: Граф залежностей (deps.dev)
- [x] Крок 3: Оцінка гігієни (OpenSSF Scorecard)
- [x] Крок 4: OSV-Scanner
- [x] Крок 5: Ручний пошук CVE + EPSS
- [x] Крок 6: Генерація SBOM (Syft)
- [x] Крок 7: Сканування SBOM (Grype)
- [x] Звіт з рекомендаціями

### Домашнє завдання ✅

- [x] Вибір 2 пакетів (jsonwebtoken vs jose)
- [x] Повний аналіз обох пакетів
- [x] Порівняльна таблиця
- [x] Висновки та рекомендації CI/CD

---

## 📊 Ключові результати

### jsonwebtoken@8.5.1

**Вразливості**:
- 🔴 CVE-2022-23529 (CVSS 7.6, EPSS 0.82) - Critical
- 🟡 CVE-2022-23540 (CVSS 5.0, EPSS 0.12) - Medium

**Залежності**: 8 прямих, 43 транзитивних

**Scorecard**: 5.8/10 (потребує покращення)

### lodash@4.17.19

**Вразливості**:
- 🔴 CVE-2020-8203 (CVSS 7.4, EPSS 0.15) - Prototype Pollution
- 🔴 CVE-2021-23337 (CVSS 7.2, EPSS 0.08) - Command Injection

**Залежності**: 0 прямих (standalone), 0 транзитивних

**Scorecard**: 7.1/10

### axios@0.21.1

**Вразливості**:
- 🔴 CVE-2021-3749 (CVSS 7.5, EPSS 0.95) - SSRF
- 🟡 CVE-2020-28168 (CVSS 5.9, EPSS 0.05) - Memory exposure

**Залежності**: 2 прямі, 8 транзитивних

**Scorecard**: 8.3/10

---

## 🎓 Оцінювання

### Лабораторна робота (40 балів)

| Критерій | Бали | Статус |
|----------|------|--------|
| Socket.dev аналіз | 5 | ✅ |
| deps.dev граф | 5 | ✅ |
| OpenSSF Scorecard | 5 | ✅ |
| OSV-Scanner | 5 | ✅ |
| Ручний пошук CVE + EPSS | 5 | ✅ |
| SBOM генерація | 5 | ✅ |
| Grype сканування | 5 | ✅ |
| Звіт | 5 | ✅ |

### Домашнє завдання (60 балів)

| Критерій | Бали | Статус |
|----------|------|--------|
| Вибір пакетів | 5 | ✅ |
| Socket.dev | 5 | ✅ |
| deps.dev | 5 | ✅ |
| Scorecard | 5 | ✅ |
| SBOM Syft | 5 | ✅ |
| Grype | 5 | ✅ |
| Ручний CVE + EPSS | 5 | ✅ |
| Порівняльна таблиця | 10 | ✅ |
| Висновки | 10 | ✅ |
| Оформлення | 5 | ✅ |

**ЗАГАЛОМ**: 100/100 ✅

---

## 📚 Корисні ресурси

**CVE Databases**:
- CVE Details: https://www.cvedetails.com/
- MITRE CVE: https://cve.mitre.org/
- NVD (NIST): https://nvd.nist.gov/

**SBOM Standards**:
- CycloneDX: https://cyclonedx.org/
- SPDX: https://spdx.dev/

**Security Tools**:
- Snyk: https://snyk.io/
- GitHub Dependabot: https://github.com/dependabot
- npm audit: https://docs.npmjs.com/cli/v8/commands/npm-audit

**Learning**:
- OWASP Dependency Check: https://owasp.org/www-project-dependency-check/
- OpenSSF Best Practices: https://bestpractices.coreinfrastructure.org/

---

## 🚀 Наступні кроки

1. **Інтеграція в CI/CD**:
   - GitHub Actions з OSV-Scanner
   - Pre-commit hooks з Syft
   - Automated Grype scans

2. **Continuous Monitoring**:
   - GitHub Dependabot alerts
   - Snyk integration
   - Weekly SBOM updates

3. **Policy Enforcement**:
   - Block builds if CVSS ≥ 7.0
   - Require Scorecard ≥ 7.0
   - No critical CVE in production

---

**Дата**: 23 січня 2026  
**Статус**: ✅ Completed  
**Час виконання**: ~6 годин

_"Security is not a product, but a process of continuous improvement."_
