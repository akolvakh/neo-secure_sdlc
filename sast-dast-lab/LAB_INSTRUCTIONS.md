# 📖 Детальні інструкції: Лабораторна робота SAST/DAST

---

## 🎯 Мета

Провести повний аналіз безпеки OWASP Juice Shop, використовуючи:
- **DAST** (Dynamic Application Security Testing) — OWASP ZAP
- **SAST** (Static Application Security Testing) — Semgrep

---

## 📦 Частина 0: Підготовка середовища

### Крок 0.1: Перевірка встановленого ПЗ

**Що потрібно:**
- ✅ Docker Desktop (https://www.docker.com/products/docker-desktop/)
- ✅ OWASP ZAP (https://www.zaproxy.org/download/)
- ✅ Git (опційно, для клонування)

**Перевірка Docker:**
```bash
docker --version
# Має показати: Docker version 24.x.x або новіше
```

**Перевірка ZAP:**
- Відкрити OWASP ZAP
- Має з'явитися вікно ZAP

---

### Крок 0.2: Клонування Juice Shop

**Варіант 1: Через Git**
```bash
cd /Users/anton/Desktop/GOITSEC/sast-dast-lab
git clone https://github.com/juice-shop/juice-shop.git --depth 1
```

**Варіант 2: Завантажити ZIP**
1. Перейти на https://github.com/juice-shop/juice-shop
2. Code → Download ZIP
3. Розархівувати у папку `sast-dast-lab/juice-shop`

---

### Крок 0.3: Запуск Juice Shop у Docker

**Команда запуску:**
```bash
docker run -d -p 3000:3000 --name juice-shop bkimminich/juice-shop
```

**Пояснення параметрів:**
- `-d` — запуск у фоновому режимі (detached)
- `-p 3000:3000` — проброс порту 3000 з контейнера на хост
- `--name juice-shop` — ім'я контейнера для зручності

**Перевірка запуску:**
```bash
docker ps
# Має показати запущений контейнер juice-shop
```

**Відкрити у браузері:**
```
http://localhost:3000
```

**📸 Скріншот 1: Juice Shop працює**
- Відкрити http://localhost:3000
- Зробити скріншот головної сторінки
- Зберегти як: `lab/1_dast_zap/screenshots/00_juice_shop_homepage.png`

---

## 🔍 Частина 1: DAST з OWASP ZAP

### Крок 1.1: Запуск OWASP ZAP

1. Відкрити OWASP ZAP
2. При першому запуску обрати:
   - "No, I do not want to persist this session" (для тестування)
   - Або створити нову сесію

**📸 Скріншот 2: Початковий екран ZAP**
- Зберегти як: `lab/1_dast_zap/screenshots/01_zap_start.png`

---

### Крок 1.2: Налаштування Automated Scan

1. У ZAP натиснути **"Automated Scan"**
2. У полі URL вказати: `http://localhost:3000`
3. Залишити галочки:
   - ✅ Use traditional spider
   - ✅ Use ajax spider
   - ✅ Use active scan

**📸 Скріншот 3: Налаштування Automated Scan**
- Зберегти як: `lab/1_dast_zap/screenshots/02_zap_automated_scan_config.png`

---

### Крок 1.3: Запуск сканування

1. Натиснути **"Attack"**
2. Почекати завершення (може зайняти 10-30 хвилин)
3. Спостерігати за прогресом у вкладці "Active Scan"

**Фази сканування:**
1. **Spidering** — обхід усіх сторінок сайту
2. **Active Scanning** — тестування вразливостей
3. **Завершення** — генерація звіту

**📸 Скріншот 4: Процес сканування**
- Зробити скріншот під час сканування (прогрес)
- Зберегти як: `lab/1_dast_zap/screenshots/03_zap_scanning_progress.png`

**📸 Скріншот 5: Завершення сканування**
- Коли статус = "Complete"
- Зберегти як: `lab/1_dast_zap/screenshots/04_zap_scan_complete.png`

---

### Крок 1.4: Перегляд результатів

1. Перейти до вкладки **"Alerts"**
2. Відсортувати за **Risk** (High → Low)
3. Переглянути топ-5 критичних вразливостей

**Що шукати:**
- 🔴 **High Risk**: SQL Injection, XSS, Directory Traversal
- 🟠 **Medium Risk**: CSRF, Insecure Headers
- 🟡 **Low Risk**: Information Disclosure

**📸 Скріншот 6: Список вразливостей (Alerts)**
- Показати вкладку Alerts з High/Medium вразливостями
- Зберегти як: `lab/1_dast_zap/screenshots/05_zap_alerts_list.png`

---

### Крок 1.5: Детальний перегляд вразливості

1. Клікнути на одну з High вразливостей (наприклад, SQL Injection)
2. Переглянути:
   - **URL** — де знайдено
   - **Parameter** — який параметр вразливий
   - **Evidence** — доказ експлуатації
   - **Solution** — як виправити

**📸 Скріншот 7: Деталі вразливості (приклад: SQL Injection)**
- Зберегти як: `lab/1_dast_zap/screenshots/06_zap_vulnerability_detail_sqli.png`

**📸 Скріншот 8: Деталі вразливості (приклад: XSS)**
- Зберегти як: `lab/1_dast_zap/screenshots/07_zap_vulnerability_detail_xss.png`

---

### Крок 1.6: Генерація HTML звіту

**Через GUI:**
1. Report → Generate HTML Report
2. Обрати папку: `lab/1_dast_zap/`
3. Ім'я файлу: `zap_results.html`
4. Натиснути "Save"

**Через CLI (альтернатива):**
```bash
zap-cli report -o lab/1_dast_zap/zap_results.html -f html
```

**📸 Скріншот 9: Діалог збереження звіту**
- Зберегти як: `lab/1_dast_zap/screenshots/08_zap_report_save_dialog.png`

---

### Крок 1.7: Аналіз знайдених вразливостей

Відкрити `lab/1_dast_zap/zap_results.html` у браузері та заповнити таблицю:

| № | Назва вразливості | Risk | URL | Параметр | Рішення |
|---|-------------------|------|-----|----------|---------|
| 1 | SQL Injection | High | /rest/products/search | q | Use prepared statements |
| 2 | XSS (Reflected) | High | /search | query | Sanitize input, encode output |
| 3 | ... | ... | ... | ... | ... |

**Файл для заповнення:** `lab/1_dast_zap/vulnerabilities.md`

---

## 🔬 Частина 2: SAST з Semgrep

### Крок 2.1: Завантаження образу Semgrep

```bash
docker pull returntocorp/semgrep:latest
```

**Перевірка:**
```bash
docker images | grep semgrep
# Має показати: returntocorp/semgrep
```

---

### Крок 2.2: Запуск Semgrep на коді Juice Shop

**Команда (macOS/Linux):**
```bash
cd /Users/anton/Desktop/GOITSEC/sast-dast-lab

docker run --rm -v "$(pwd)/juice-shop":/src returntocorp/semgrep \
  semgrep --config p/owasp-top-ten /src \
  --json -o lab/2_sast_semgrep/results_semgrep.json
```

**Команда (Windows PowerShell):**
```powershell
docker run --rm -v "${PWD}/juice-shop":/src returntocorp/semgrep `
  semgrep --config p/owasp-top-ten /src `
  --json -o lab/2_sast_semgrep/results_semgrep.json
```

**Пояснення параметрів:**
- `--rm` — видалити контейнер після завершення
- `-v` — mount папки juice-shop як /src у контейнері
- `--config p/owasp-top-ten` — використати OWASP Top 10 правила
- `--json` — вихід у JSON форматі
- `-o` — зберегти результат у файл

---

### Крок 2.3: Моніторинг виконання

**Під час виконання побачите:**
```
Scanning 1234 files...
Running 89 rules...
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━ 100% 0:02:15

Findings:
  High: 5
  Medium: 12
  Low: 23
```

**📸 Скріншот 10: Термінал з виконанням Semgrep**
- Зробити скріншот виводу команди
- Зберегти як: `lab/2_sast_semgrep/screenshots/01_semgrep_execution.png`

---

### Крок 2.4: Перегляд JSON результатів

**Відкрити файл:**
```bash
cat lab/2_sast_semgrep/results_semgrep.json | jq '.results[] | select(.extra.severity == "ERROR")' | head -20
```

**Або через текстовий редактор:**
- Відкрити `lab/2_sast_semgrep/results_semgrep.json` у VSCode

**Структура JSON:**
```json
{
  "results": [
    {
      "check_id": "javascript.express.security.audit.xss.mustache.var-in-href",
      "path": "frontend/src/app/navbar/navbar.component.ts",
      "start": { "line": 42, "col": 15 },
      "end": { "line": 42, "col": 45 },
      "extra": {
        "message": "Potential XSS vulnerability...",
        "severity": "ERROR",
        "metadata": { ... }
      }
    }
  ]
}
```

**📸 Скріншот 11: JSON звіт у VSCode**
- Зберегти як: `lab/2_sast_semgrep/screenshots/02_semgrep_json_vscode.png`

---

### Крок 2.5: Генерація HTML звіту (опційно)

**За допомогою jq + HTML template:**
```bash
cat lab/2_sast_semgrep/results_semgrep.json | jq -r '.results[] | 
  "<tr><td>\(.check_id)</td><td>\(.path)</td><td>\(.extra.severity)</td></tr>"' \
  > lab/2_sast_semgrep/results_table.html
```

**Або використати Semgrep Cloud (онлайн):**
```bash
semgrep --config p/owasp-top-ten juice-shop --json | semgrep-ci
```

---

### Крок 2.6: Аналіз топ-вразливостей

**Що шукати у Semgrep результатах:**

#### 1. **SQL Injection**
```javascript
// Файл: routes/search.js
db.query("SELECT * FROM Products WHERE name LIKE '%" + req.query.q + "%'")
```

**📸 Скріншот 12: SQL Injection у коді**
- Відкрити файл `routes/search.js` у VSCode
- Показати вразливий рядок
- Зберегти як: `lab/2_sast_semgrep/screenshots/03_code_sqli.png`

---

#### 2. **Hardcoded JWT Secret**
```javascript
// Файл: lib/insecurity.js
const JWT_SECRET = 'this-is-not-a-secret';
```

**📸 Скріншот 13: Hardcoded credentials**
- Зберегти як: `lab/2_sast_semgrep/screenshots/04_code_hardcoded_secret.png`

---

#### 3. **XSS через unsafe HTML rendering**
```javascript
// Файл: frontend/src/app/search-result/search-result.component.ts
this.element.innerHTML = userInput; // Unsafe!
```

**📸 Скріншот 14: XSS вразливість**
- Зберегти як: `lab/2_sast_semgrep/screenshots/05_code_xss.png`

---

### Крок 2.7: Заповнення таблиці вразливостей

**Файл:** `lab/2_sast_semgrep/vulnerabilities.md`

| № | Назва вразливості | Severity | Файл | Рядок | Рішення |
|---|-------------------|----------|------|-------|---------|
| 1 | SQL Injection | ERROR | routes/search.js | 15 | Use parameterized queries |
| 2 | Hardcoded JWT Secret | ERROR | lib/insecurity.js | 8 | Use environment variables |
| 3 | XSS via innerHTML | WARNING | frontend/.../search-result.component.ts | 42 | Use textContent or sanitize |

---

## 📊 Частина 3: Порівняння результатів

### Крок 3.1: Заповнення порівняльної таблиці

**Файл:** `lab/3_comparison/sast_vs_dast.md`

| Критерій | SAST (Semgrep) | DAST (OWASP ZAP) |
|----------|----------------|------------------|
| **Топ-3 вразливості** | 1. Hardcoded secrets<br>2. SQL Injection (код)<br>3. XSS (unsafe HTML) | 1. SQL Injection (runtime)<br>2. XSS (reflected)<br>3. Insecure headers |
| **Цінність контексту** | ✅ Бачить вихідний код<br>✅ Data flow analysis<br>✅ Знаходить hardcoded секрети | ✅ Реальна поведінка<br>✅ Runtime вразливості<br>✅ Конфігурація сервера |
| **False Positives** | ⚠️ Може знайти тестові файли<br>⚠️ Навмисні вразливості (Juice Shop) | ⚠️ Менше FP<br>✅ Перевіряє реальну експлуатацію |
| **Швидкість** | ⚡ Швидко (2-5 хв) | 🐌 Повільно (10-30 хв) |
| **Етап SSDLC** | 🔵 Розробка (pre-commit, PR) | 🟢 Тестування (staging, pre-prod) |
| **Покриття коду** | ✅ 100% коду | ❌ Лише доступні endpoints |
| **Залежність від запущеного app** | ❌ Не потрібно | ✅ Потрібно запущений сервер |

---

### Крок 3.2: Висновок (2-3 речення)

**Що додати у файл `lab/3_comparison/sast_vs_dast.md`:**

```markdown
## Висновок

**SAST (Semgrep)** корисний для раннього виявлення проблем під час розробки, 
особливо hardcoded секретів та unsafe patterns у коді. Він швидкий і не вимагає 
запущеного застосунку, що дозволяє інтегрувати його у CI/CD на етапі pull request.

**DAST (OWASP ZAP)** незамінний для виявлення runtime вразливостей, таких як 
reflected XSS, CSRF, insecure headers, які проявляються лише під час виконання. 
Він імітує реальну атаку зловмисника і тестує конфігурацію сервера.

**Оптимальний підхід:** Використовувати обидва методи на різних етапах SSDLC — 
SAST під час розробки, DAST перед релізом.
```

---

## ✅ Чеклист перед переходом до домашнього завдання

Перевірте, що у вас є:

### DAST (ZAP):
- [ ] Запущено Juice Shop на http://localhost:3000
- [ ] Проведено Automated Scan у OWASP ZAP
- [ ] Збережено HTML звіт: `lab/1_dast_zap/zap_results.html`
- [ ] Зроблено мінімум 5 скріншотів (homepage, scan, alerts, vulnerabilities)
- [ ] Заповнено `lab/1_dast_zap/vulnerabilities.md` (топ-5 вразливостей)

### SAST (Semgrep):
- [ ] Клоновано репозиторій Juice Shop
- [ ] Запущено Semgrep з правилами OWASP Top 10
- [ ] Збережено JSON звіт: `lab/2_sast_semgrep/results_semgrep.json`
- [ ] Зроблено мінімум 4 скріншоти (terminal, JSON, код з вразливостями)
- [ ] Заповнено `lab/2_sast_semgrep/vulnerabilities.md` (топ-3 вразливості)

### Порівняння:
- [ ] Заповнено таблицю SAST vs DAST: `lab/3_comparison/sast_vs_dast.md`
- [ ] Написано висновок (2-3 речення)

---

## 🎓 Наступні кроки

Після завершення лабораторної роботи переходьте до **Домашнього завдання**, де ви:
1. Створите таблицю вразливостей з методами виявлення
2. Змоделюєте сценарій IAST або RASP
3. Оберете інструменти для різних типів застосунків

**Файл:** `homework/final_report.md`

---

**Успіхів! 🚀**
