# 📸 Чеклист скриншотів для лабораторної роботи Lab-7

## Мета
Зібрати візуальні докази порушень політик безпеки в репозиторії GitLab для звіту.

---

## ✅ Обов'язкові скриншоти (CRITICAL)

### 1. GitLab Repository Overview
**Де:** GitLab → Project → Repository → Files  
**Що захопити:**
- URL репозиторію (щоб показати, що це ваш проект)
- Список файлів в репозиторії
- Наявність `test_app.py`

**Файл:** `01-repo-overview.png`  
**Статус:** ⬜ Не виконано

---

### 2. Commit History
**Де:** GitLab → Project → Repository → Commits  
**Що захопити:**
- Список комітів
- Коміт `c42851d` з повідомленням "INTENTIONAL: Inject 4 HIGH vulnerabilities..."
- Дата, автор (akolvakh)

**Файл:** `02-commit-history.png`  
**Статус:** ⬜ Не виконано

---

### 3. Commit Details - Metadata
**Де:** GitLab → Repository → Commits → [Click on c42851d]  
**Що захопити:**
- Commit SHA
- Автор та email
- Дата коміту
- Commit message
- **ВАЖЛИВО:** Відсутність значка "Verified" (немає підпису GPG/SSH)

**Файл:** `03-commit-metadata-unsigned.png`  
**Статус:** ⬜ Не виконано

---

### 4. Commit Diff - test_app.py Changes
**Де:** GitLab → Commits → c42851d → Changes tab  
**Що захопити:**
- Side-by-side diff (або inline diff)
- Видалені рядки (червоні) з безпечним кодом
- Додані рядки (зелені) з вразливим кодом
- Рядок 12: `b"Hello, Evil World!"`
- Функція `test_dangerous_endpoint()`

**Файл:** `04-commit-diff-test-app.png`  
**Статус:** ⬜ Не виконано

---

### 5. Branch Protection Settings (or lack thereof)
**Де:** GitLab → Settings → Repository → Branch Rules  
**Що захопити:**
- Список захищених гілок
- **ВАЖЛИВО:** Якщо `main` НЕ захищена, показати порожній список або відсутність правил
- Або показати, що правила є **зараз** (після того як ви їх налаштували), але їх не було **на момент коміту**

**Файл:** `05-branch-protection-missing.png`  
**Статус:** ⬜ Не виконано

---

### 6. Merge Request Absence
**Де:** GitLab → Merge Requests → Merged/Closed  
**Що захопити:**
- Відсутність MR, пов'язаного з комітом `c42851d`
- Фільтр по даті (23 січня 2026)
- **ВАЖЛИВО:** Показати, що для цього коміту НЕ було створено Merge Request

**Альтернатива:** Перевірити через:  
GitLab → Repository → Commits → c42851d → Related Merge Requests (має бути порожнім)

**Файл:** `06-no-merge-request.png`  
**Статус:** ⬜ Не виконано

---

### 7. CI/CD Pipeline Failure
**Де:** GitLab → CI/CD → Pipelines  
**Що захопити:**
- Список pipelines
- Pipeline, що зафейлив після коміту `c42851d`
- Червоний статус "failed"
- Duration, автор

**Файл:** `07-pipeline-failed.png`  
**Статус:** ⬜ Не виконано

---

### 8. Pipeline Stages Failed
**Де:** GitLab → CI/CD → Pipelines → [Click on failed pipeline]  
**Що захопити:**
- Детальний view pipeline stages
- Які саме stages зафейлили (наприклад, `test` або `sast`)
- Логи помилок

**Файл:** `08-pipeline-stages-failed.png`  
**Статус:** ⬜ Не виконано

---

### 9. SAST Security Report (if available)
**Де:** GitLab → Security & Compliance → Vulnerability Report  
**Що захопити:**
- Список вразливостей, виявлених SAST
- B105, B608, B602, B301 (якщо Bandit був запущений)
- Severity: HIGH

**Файл:** `09-sast-vulnerabilities.png`  
**Статус:** ⬜ Не виконано

---

### 10. Git Log - Terminal Screenshot
**Де:** Terminal (локальна машина)  
**Що виконати:**
```bash
cd /Users/anton/Desktop/GOITSEC/lab-7
git log --oneline --graph --all --decorate
git show --show-signature c42851d | head -20
```

**Що захопити:**
- Історію комітів з термінала
- Відсутність рядка "gpg: Good signature" (доказ непідписаного коміту)

**Файл:** `10-terminal-git-log-unsigned.png`  
**Статус:** ⬜ Не виконано

---

## 🔶 Рекомендовані скриншоти (IMPORTANT)

### 11. Repository Settings - General
**Де:** GitLab → Settings → General  
**Що захопити:**
- Visibility level (Private/Internal/Public)
- Project description

**Файл:** `11-repo-settings.png`  
**Статус:** ⬜ Не виконано

---

### 12. Security & Compliance Settings
**Де:** GitLab → Settings → Security & Compliance  
**Що захопити:**
- Увімкнені/вимкнені security scanners (Secret Detection, SAST, Dependency Scanning)

**Файл:** `12-security-settings.png`  
**Статус:** ⬜ Не виконано

---

### 13. Audit Events (Premium/Ultimate tier)
**Де:** GitLab → Security & Compliance → Audit Events  
**Що захопити:**
- Журнал подій (push events, коміти без підпису)

**Файл:** `13-audit-events.png`  
**Статус:** ⬜ Не виконано

---

### 14. GPG Keys Settings (порожній список)
**Де:** GitLab → User Settings → GPG Keys  
**Що захопити:**
- Відсутність доданих GPG ключів (якщо ви їх ще не налаштували)

**Файл:** `14-gpg-keys-empty.png`  
**Статус:** ⬜ Не виконано

---

### 15. Local Git Config - Signing Disabled
**Де:** Terminal  
**Що виконати:**
```bash
git config --global --list | grep gpg
git config --local --list | grep gpg
```

**Що захопити:**
- Відсутність `commit.gpgsign=true` (доказ, що підписи не були налаштовані)

**Файл:** `15-git-config-no-signing.png`  
**Статус:** ⬜ Не виконано

---

## 📚 Опціональні скриншоти (OPTIONAL)

### 16. Code Review Guidelines (якщо є)
**Де:** GitLab → Settings → Merge Requests  
**Файл:** `16-code-review-guidelines.png`

---

### 17. CHANGELOG.md (відсутність запису)
**Де:** GitLab → Repository → Files → CHANGELOG.md  
**Файл:** `17-missing-changelog.png`

---

### 18. Slack/Email Notifications (якщо налаштовані)
**Файл:** `18-notifications.png`

---

## 📊 Зведена таблиця

| # | Скриншот | Пріоритет | Статус |
|---|----------|-----------|--------|
| 1 | Repository Overview | 🔥 CRITICAL | ⬜ |
| 2 | Commit History | 🔥 CRITICAL | ⬜ |
| 3 | Commit Metadata (Unsigned) | 🔥 CRITICAL | ⬜ |
| 4 | Commit Diff test_app.py | 🔥 CRITICAL | ⬜ |
| 5 | Branch Protection Missing | 🔥 CRITICAL | ⬜ |
| 6 | No Merge Request | 🔥 CRITICAL | ⬜ |
| 7 | Pipeline Failed | 🔥 CRITICAL | ⬜ |
| 8 | Pipeline Stages Failed | 🔥 CRITICAL | ⬜ |
| 9 | SAST Vulnerabilities | 🔥 CRITICAL | ⬜ |
| 10 | Terminal Git Log Unsigned | 🔥 CRITICAL | ⬜ |
| 11 | Repo Settings | 🔶 IMPORTANT | ⬜ |
| 12 | Security Settings | 🔶 IMPORTANT | ⬜ |
| 13 | Audit Events | 🔶 IMPORTANT | ⬜ |
| 14 | GPG Keys Empty | 🔶 IMPORTANT | ⬜ |
| 15 | Git Config No Signing | 🔶 IMPORTANT | ⬜ |
| 16 | Code Review Guidelines | ⚪ OPTIONAL | ⬜ |
| 17 | Missing CHANGELOG | ⚪ OPTIONAL | ⬜ |
| 18 | Notifications | ⚪ OPTIONAL | ⬜ |

---

## 🎯 Мінімальна вимога для 100/100 балів

**Потрібно:** 10 CRITICAL скриншотів (№1-10)  
**Рекомендовано:** + 5 IMPORTANT скриншотів (№11-15) для повноти звіту  
**Бонус:** + 3 OPTIONAL скриншотів (№16-18) для extra points

---

## 📝 Інструкція з використання

### Крок 1: Відкрийте GitLab
Перейдіть у ваш проект **lab-7** на GitLab.

### Крок 2: Створіть папку для скриншотів
```bash
mkdir -p /Users/anton/Desktop/GOITSEC/lab-7/screenshots
```

### Крок 3: Робіть скриншоти по черзі
Використовуйте:
- **macOS:** `Cmd + Shift + 4` (area screenshot) або `Cmd + Shift + 3` (full screen)
- Зберігайте у папку `screenshots/` з назвами `01-repo-overview.png`, `02-commit-history.png`, etc.

### Крок 4: Після кожного скриншоту відмічайте в цьому файлі
Змініть `⬜ Не виконано` на `✅ Готово #1` тощо.

### Крок 5: Вставте скриншоти у звіт
У файлах `LAB_REPORT.md` та `HOMEWORK_SECURITY_AUDIT.md` додайте посилання:
```markdown
![Screenshot 1: Repository Overview](screenshots/01-repo-overview.png)
```

---

**Успіхів у виконанні! 🚀**
