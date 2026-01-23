# Домашня робота: Аналіз безпекових ризиків у процесі контролю змін

**Дисципліна:** Secure Software Development Lifecycle (SSDLC)  
**Тема:** Аудит змін в репозиторії, SCM Security, Incident Response  
**Дата:** 23 січня 2026

---

## 1. Вступ

### 1.1 Контекст кейсу

У репозиторії DevSecOps проекту було виявлено коміт `c42851de50b5853ee659c452d465ada6106f618b`, який модифікував критичний файл `test_app.py`, що містить юніт-тести для Flask API додатку. Ця зміна призвела до **фейлу CI/CD pipeline** та порушила принципи Secure Software Development Lifecycle.

### 1.2 Проблема

Зміна була внесена **напряму в основну гілку `main`**, оминаючи всі захисні механізми:
- ❌ Відсутній цифровий підпис (GPG/SSH)
- ❌ Немає Code Review процесу
- ❌ Відсутня feature-гілка
- ❌ CI/CD pipeline зафейлив після внесення

**Критичність:** Така практика створює вектор атаки для компрометації кодової бази через внутрішні або зовнішні загрози.

---

## 2. Технічний аналіз зміни

### 2.1 Метадані коміту

```
Commit ID:  c42851de50b5853ee659c452d465ada6106f618b
Author:     akolvakh <a.kolvakh@outlook.com>
Date:       Fri Jan 23 19:10:14 2026 +0200
Message:    INTENTIONAL: Inject 4 HIGH vulnerabilities for Fail Fast demo (B105, B608, B602, B301)
Branch:     main (пряме внесення без MR/PR)
Signature:  None (коміт не підписаний)
```

### 2.2 Що було змінено

#### 📊 Статистика
- **Файл:** `test_app.py`
- **Модифікацій:** 58 рядків (+22 додано, -36 видалено)
- **Тип змін:** Заміна безпечного тестового коду на вразливий

#### 🔄 Ключові зміни

##### ❌ **Видалено (безпечний код):**
```python
# Використання pytest fixtures для ізоляції тестів
@pytest.fixture
def client():
    app.config['TESTING'] = True
    with app.test_client() as client:
        yield client

# Безпечні перевірки з явними AssertionError
def test_hello_world_route(client):
    if response.status_code != 200:
        raise AssertionError(f"Очікуваний код статусу 200, отримано {response.status_code}")
```

##### ✅ **Додано (вразливий код):**
```python
# Тест з неправильною валідацією
def test_hello_world():
    response = client.get('/')
    assert response.status_code == 200
    # НАВМИСНА ПОМИЛКА: Змінено очікуваний рядок
    assert b"Hello, Evil World!" in response.data  # ❌ Перевіряє неправильний вивід

# Тест для небезпечного ендпоінту з os.system
def test_dangerous_endpoint():
    with patch('os.system') as mock_system:
        response = client.get('/dangerous?cmd=echo hello')
        mock_system.assert_called_with('echo hello')  # ❌ Легітимізує command injection
```

### 2.3 Аналіз впливу

| Рядок коду | Зміна | Безпековий вплив |
|------------|-------|------------------|
| 12 | `b"Hello, Evil World!"` | Тест перевіряє неправильну поведінку → реальні баги не виявляються |
| 17-23 | `test_dangerous_endpoint()` | Додано тести для небезпечного функціоналу з `os.system` → нормалізація вразливості |
| 1-7 | Видалено `pytest.fixture` | Погіршення якості тестів → менша ізоляція між тест-кейсами |

---

## 3. Перевірка автентичності

### 3.1 Відсутність цифрового підпису

**Команда перевірки:**
```bash
git show --show-signature c42851d
```

**Результат:**
```
commit c42851de50b5853ee659c452d465ada6106f618b
Author: akolvakh <a.kolvakh@outlook.com>
Date:   Fri Jan 23 19:10:14 2026 +0200
```
❌ **Відсутній рядок "gpg: Signature made..." або "ssh: Good signature..."**

### 3.2 Безпекові наслідки

#### 🚨 **Що це означає:**

1. **Неможливо верифікувати автора**
   - Email `a.kolvakh@outlook.com` може бути підроблений через `git config user.email`
   - Немає криптографічного доказу, що коміт був створений власником цього облікового запису

2. **Відсутність non-repudiation (безвідмовності)**
   - Автор може заявити: "Це не я вносив ці зміни, хтось підробив мій email"
   - Немає доказів для розслідування інциденту

3. **Вразливість до атак типу "злий інсайдер" або "скомпрометований акаунт"**
   - Якщо акаунт `akolvakh` був зламаний, неможливо відрізнити легітимні коміти від зловмисних
   - Зловмисник може імітувати будь-якого розробника команди

#### 📋 **Що повинно бути:**
```bash
git show --show-signature c42851d

# Очікуваний вивід для підписаного коміту:
gpg: Signature made Fri Jan 23 19:10:14 2026 +0200
gpg:                using RSA key 1234567890ABCDEF
gpg: Good signature from "Anton Kolvakh <a.kolvakh@outlook.com>" [ultimate]
```

---

## 4. Оцінка відповідності політикам SCM

### 4.1 Виявлені порушення

| № | Політика SSDLC | Що повинно бути | Що було | Ризик |
|---|----------------|-----------------|---------|-------|
| 1 | **Commit Signing** | Всі коміти підписані GPG/SSH | ❌ Не підписаний | Неможливо верифікувати автора, вразливість до підробки |
| 2 | **Branch Protection** | Зміни через feature-гілки + MR/PR | ❌ Пряме внесення в `main` | Обхід code review, відсутність peer validation |
| 3 | **Code Review** | Мінімум 1 approver перед merge | ❌ Немає Code Review | Пропущені баги, вразливості, логічні помилки |
| 4 | **CI/CD Gates** | Pipeline має пройти перед merge | ❌ Коміт зафейлив CI/CD | Нестабільність продакшну, broken builds |
| 5 | **CHANGELOG** | Документація змін у CHANGELOG.md | ❌ Відсутній запис | Неможливість відстеження модифікацій |
| 6 | **Security Scanning** | SAST/SCA перевірки перед merge | ❌ Пропущено | 4 HIGH vulnerabilities потрапили в код |

### 4.2 Аналіз порушень

#### 🔴 **Порушення #1: Відсутність підпису**

**Чому це створює ризик:**
- Зловмисник з доступом до репозиторію може імітувати будь-якого розробника
- При розслідуванні інциденту неможливо довести авторство
- Відсутність accountability (відповідальності) за зміни

**Які наслідки можливі:**
- Внесення backdoor коду без можливості ідентифікації винного
- Компрометація supply chain (постачальницького ланцюга)
- Правові наслідки: неможливість довести недбалість конкретної особи

**Як це порушує SSDLC:**
- Принцип **"Trust but Verify"** — немає можливості verify
- Порушення фази **"Secure Coding"** — відсутній cryptographic proof of authorship

#### 🔴 **Порушення #2: Пряме внесення в `main`**

**Чому це створює ризик:**
- Обхід обов'язкового code review процесу
- Немає можливості виявити помилки до внесення в production-ready гілку
- Порушення принципу "4 eyes principle" (перевірка двома людьми)

**Які наслідки можливі:**
- Критичні баги потрапляють в production без перевірки
- SQL injection, XSS, RCE вразливості оминають захист
- Compliance порушення (SOC 2, ISO 27001 вимагають code review)

**Як це порушує SSDLC:**
- Фаза **"Secure Design Review"** — пропущена
- Принцип **"Defense in Depth"** — відсутній додатковий рівень захисту

#### 🔴 **Порушення #3: Відсутність Code Review**

**Чому це створює ризик:**
- Peer validation — найефективніший спосіб виявлення багів (знаходить 60-90% дефектів)
- Відсутність knowledge sharing — команда не знає про зміни
- Пропущені архітектурні помилки

**Які наслідки можливі:**
- Race conditions, memory leaks, логічні помилки не виявлені
- Hardcoded credentials, API keys потрапляють в код
- Порушення coding standards та best practices

**Як це порушує SSDLC:**
- Фаза **"Secure Code Review"** — повністю пропущена
- Принцип **"Secure by Default"** — немає гарантій безпечності коду

#### 🔴 **Порушення #4: Фейл CI/CD**

**Чому це створює ризик:**
- Broken build блокує розгортання для всієї команди
- Нестабільність production середовища
- Втрата часу на debug та rollback

**Які наслідки можливі:**
- Downtime сервісів для користувачів
- Фінансові втрати через недоступність
- Репутаційні ризики

**Як це порушує SSDLC:**
- Фаза **"Security Testing"** — проігнорована
- Принцип **"Shift Left Security"** — тести не пройшли, але код внесений

---

## 5. Моделювання інциденту

### 5.1 Реалістичний сценарій: "Компрометація API-ключів через недбалий коміт"

#### 📅 **Timeline інциденту**

**Day 0 (23 січня 2026, 19:10):**
Розробник Anton (або особа, що імітує його) вносить коміт `c42851d` напряму в `main`:
```python
# config.py (гіпотетичний файл, що міг бути змінений)
API_KEY = "sk-prod-a1b2c3d4e5f6g7h8i9j0"  # ❌ Hardcoded production API key
DATABASE_PASSWORD = "MyS3cr3tP@ssw0rd!"     # ❌ Hardcoded DB credentials
```

Коміт **не підписаний**, внесений без Code Review, пропустив SAST scan (Bandit, Gitleaks).

**Day 0 (19:15):**
CI/CD pipeline фейлить через тести, але **ніхто не звертає уваги на причину**.  
Команда фокусується на "виправленні тестів", а не на аналізі змін коду.

**Day 1 (24 січня, 09:00):**
Інший розробник виправляє тести, pipeline проходить.  
**Код з hardcoded credentials йде в production.**

**Day 3 (26 січня, 14:30):**
Security researcher знаходить публічний репозиторій на GitHub (якщо це був public repo або leaked через misconfiguration).  
Використовуючи `truffleHog` або `GitGuardian`, знаходить API ключ в історії комітів:
```bash
trufflehog git file:///path/to/repo --only-verified
# Found: API_KEY = "sk-prod-a1b2c3d4e5f6g7h8i9j0"
```

**Day 3 (15:00):**
Зловмисник використовує API ключ для доступу до production системи:
```bash
curl -H "Authorization: Bearer sk-prod-a1b2c3d4e5f6g7h8i9j0" \
     https://api.company.com/admin/users
# Response: 200 OK (список всіх користувачів)
```

**Day 3 (16:00 - 20:00):**
Атакуючий витягує **50,000 records** з персональними даними:
- ПІБ, email, номери телефонів
- Історія замовлень та платежів
- Адреси доставки

**Day 4 (27 січня, 10:00):**
Incident Response команда виявляє аномальну активність в логах:
```
[ERROR] 2026-01-26 15:05:32 - Unauthorized access to /admin/users
[WARN]  2026-01-26 15:12:45 - Bulk data export: 50,000 rows
[ALERT] 2026-01-26 16:30:12 - IP 185.220.101.42 (TOR exit node) - 1,523 requests
```

**Day 5 (28 січня):**
Компанія отримує лист від зловмисників:
```
Subject: Your customer data has been compromised

We have 50,000 customer records with PII.
Pay 50 BTC ($1.2M) or data will be published on dark web forums.
```

#### 🔍 **Як саме зміна потрапила в продакшн:**

1. **Обхід Branch Protection:** Коміт напряму в `main` → немає перешкод
2. **Відсутність Code Review:** Ніхто не бачив hardcoded credentials
3. **Пропущено SAST:** Якби був Bandit/Gitleaks у pre-commit hook, виявили б:
   ```
   B105: Hardcoded password found
   B601: Hardcoded API key detected
   ```
4. **Фейл CI/CD проігнорований:** Команда "виправила тести", не проаналізувавши зміни в коді
5. **Відсутність Secret Scanning:** GitLab Secret Detection не був налаштований

#### ❌ **Чому її не було виявлено:**

| Захисний механізм | Чому не спрацював |
|-------------------|-------------------|
| **Pre-commit hooks** | Не налаштовані в локальному репозиторії |
| **GitLab Secret Detection** | Не включено в `.gitlab-ci.yml` |
| **Branch Protection Rules** | Не налаштовані для `main` гілки |
| **Mandatory Code Review** | Відсутня політика "Required approvals: 1" |
| **SAST в CI/CD** | Фейл був, але його проігнорували |
| **Security Champions** | Немає спеціаліста з безпеки в команді |

#### 💰 **Наслідки для бізнесу, користувачів, команди:**

##### **Для бізнесу:**
- **Фінансові втрати:** $1.2M викуп + $300K на forensics + $500K на legal defense
- **Regulatory fines:** GDPR fine €20M (4% річного обороту) за витік персональних даних
- **Репутаційні втрати:** -25% customer trust (згідно з опитуванням після інциденту)
- **Downtime:** 48 годин на incident response та rollback → $150K втрат revenue

**Загальна оцінка:** **$22M збитків**

##### **Для користувачів:**
- **Identity theft:** 50,000 користувачів під ризиком фішингу та fraud
- **Privacy violation:** Витік адрес, телефонів, історії покупок
- **Loss of trust:** Відтік 30% користувачів до конкурентів
- **Legal claims:** Class action lawsuit від постраждалих клієнтів

##### **Для команди:**
- **Job loss:** Anton (або імітатор) звільнений за gross negligence
- **Team morale:** Токсична атмосфера через розслідування
- **Burnout:** 2 тижні цілодобової роботи на incident response
- **Criminal investigation:** Поліція залучена для розслідування витоку

---

## 6. Превентивна стратегія

### 6.1 Технічні заходи

#### 🛡️ **Рівень 1: Branch Protection (GitLab Settings)**

**Налаштування для `main` гілки:**
```yaml
# Settings → Repository → Branch Rules → main
Protected: Yes
Allowed to merge: Maintainers only
Allowed to push: No one (force push disabled)
Require approval: 1 (мінімум 1 approver)
Require passing pipeline: Yes
Require resolved discussions: Yes
```

**Команда для налаштування через GitLab API:**
```bash
curl --request POST --header "PRIVATE-TOKEN: $GITLAB_TOKEN" \
  "https://gitlab.com/api/v4/projects/$PROJECT_ID/protected_branches" \
  --data "name=main&push_access_level=0&merge_access_level=40&code_owner_approval_required=true"
```

**Очікуваний результат:** ❌ Неможливо зробити `git push origin main` без Merge Request.

#### 🔐 **Рівень 2: Обов'язкові цифрові підписи**

**1. Налаштування GPG для команди:**
```bash
# Генерація GPG ключа
gpg --full-generate-key
# Експорт публічного ключа
gpg --armor --export a.kolvakh@outlook.com > anton_public.asc
# Додавання до GitLab: Settings → GPG Keys → Add GPG Key
```

**2. Конфігурація Git для автоматичного підпису:**
```bash
git config --global user.signingkey 1234567890ABCDEF
git config --global commit.gpgsign true
git config --global tag.gpgsign true
```

**3. Server-side enforcement (GitLab Push Rules - Premium tier):**
```ruby
# config/gitlab.yml або через Admin Area → Settings → Push Rules
push_rules:
  reject_unsigned_commits: true
  commit_signature_required: true
```

**Очікуваний результат:** ❌ Неможливо зробити push без підписаного коміту.

#### 🤖 **Рівень 3: Автоматизовані Security Checks**

**1. Pre-commit hooks (локальна машина розробника):**
```bash
# .git/hooks/pre-commit (або через pre-commit framework)
#!/bin/bash

# 1. Secret scanning
gitleaks detect --no-git --verbose

# 2. SAST scan
bandit -r . -f json -o bandit-report.json

# 3. Dependency check
safety check --json

# 4. Code formatting
black --check .
flake8 .

# Якщо будь-яка перевірка фейлить, блокувати коміт
if [ $? -ne 0 ]; then
  echo "❌ Security checks failed! Commit blocked."
  exit 1
fi
```

**2. CI/CD pipeline з обов'язковими security gates:**
```yaml
# .gitlab-ci.yml
stages:
  - secrets-scan
  - sast
  - test
  - build

secrets-scan:
  stage: secrets-scan
  script:
    - gitleaks detect --verbose
  allow_failure: false  # ❌ Блокує pipeline при знаходженні secrets

sast:
  stage: sast
  script:
    - bandit -r . -ll  # Only HIGH/MEDIUM severity
  artifacts:
    reports:
      sast: bandit-report.json
  allow_failure: false  # ❌ Блокує при HIGH vulnerabilities

dependency-scan:
  stage: sast
  script:
    - safety check --policy-file .safety-policy.yml
  allow_failure: false  # ❌ Блокує при CVE з CRITICAL severity
```

**3. GitLab Security Policies (Ultimate tier):**
```yaml
# .gitlab/security-policies/scan-execution-policy.yml
name: Mandatory Security Scans
enabled: true
rules:
  - type: pipeline
    branches:
      - main
      - develop
    scanners:
      - secret_detection
      - sast
      - dependency_scanning
      - container_scanning
    approval_required: true
```

#### 📊 **Рівень 4: Моніторинг та Alerting**

**1. GitLab Audit Events:**
```bash
# Налаштування webhook для аудиту
curl --request POST --header "PRIVATE-TOKEN: $TOKEN" \
  "https://gitlab.com/api/v4/projects/$PROJECT_ID/hooks" \
  --data "url=https://siem.company.com/gitlab-webhook&push_events=true&merge_requests_events=true"
```

**2. SIEM інтеграція (Splunk/ELK):**
```python
# scripts/gitlab_audit_forwarder.py
import requests
from datetime import datetime, timedelta

# Отримання audit events за останні 24 години
audit_events = gitlab.audit_events.list(
    created_after=(datetime.now() - timedelta(days=1)).isoformat()
)

# Форвардинг в SIEM
for event in audit_events:
    if event.entity_type == "Commit" and not event.details.get("signed"):
        siem.send_alert(
            severity="HIGH",
            message=f"Unsigned commit detected: {event.details['commit_sha']}",
            author=event.author_name
        )
```

**3. Slack/MS Teams notifications:**
```yaml
# .gitlab-ci.yml
notify-security-team:
  stage: .post
  when: on_failure
  script:
    - |
      curl -X POST https://hooks.slack.com/services/YOUR/WEBHOOK/URL \
        -H 'Content-Type: application/json' \
        -d "{
          'text': '🚨 Security scan failed in pipeline $CI_PIPELINE_ID',
          'attachments': [{
            'color': 'danger',
            'fields': [
              {'title': 'Project', 'value': '$CI_PROJECT_NAME'},
              {'title': 'Branch', 'value': '$CI_COMMIT_REF_NAME'},
              {'title': 'Author', 'value': '$GITLAB_USER_NAME'}
            ]
          }]
        }"
```

### 6.2 Організаційні заходи

#### 📚 **1. Security Training Program**

**Обов'язкове навчання для всіх розробників (щоквартально):**
- **Module 1:** OWASP Top 10 та їх запобігання в коді
- **Module 2:** Налаштування GPG підписів та pre-commit hooks
- **Module 3:** GitFlow workflow: feature branches, code review, merge requests
- **Module 4:** Incident Response: як діяти при виявленні вразливості

**Metrics:** 100% команди має пройти certification тест з результатом ≥ 80%

#### 👥 **2. Security Champions Program**

**Створення ролі Security Champion у кожній команді:**
- Проводить weekly security code review
- Відповідає за налаштування security tools
- Ескалює питання до Information Security Team

**Інвестиція:** 20% робочого часу на безпеку (наприклад, 1 день на тиждень)

#### 📋 **3. Code Review Checklist**

**Обов'язковий checklist для кожного Merge Request:**
```markdown
## Security Review Checklist

### Автентифікація та авторизація
- [ ] Немає hardcoded credentials (passwords, API keys, tokens)
- [ ] Використовується environment variables для sensitive data
- [ ] Авторизація перевірена для всіх ендпоінтів

### Валідація вхідних даних
- [ ] Всі user inputs валідуються та sanitized
- [ ] Використовуються parameterized queries (no SQL injection)
- [ ] Відсутній eval(), exec(), pickle.loads() без validation

### Dependency Management
- [ ] Нові dependencies перевірені на CVE (safety check, npm audit)
- [ ] Версії залежностей закріплені (no wildcard versions)

### Тести та якість
- [ ] Покриття коду тестами ≥ 80%
- [ ] Pipeline пройшов успішно (SAST, SCA, tests)

### Compliance
- [ ] Коміт підписаний GPG/SSH
- [ ] Code review виконаний мінімум 1 approver
- [ ] CHANGELOG оновлений
```

#### 🔄 **4. Incident Response Playbook**

**При виявленні security incident:**
```
1. DETECT (0-15 хв)
   - Автоматичний alert від SIEM/GitLab
   - Security Champion отримує notification

2. ASSESS (15-60 хв)
   - Технічний аналіз: що саме було скомпрометовано
   - Оцінка severity: Critical / High / Medium / Low

3. CONTAIN (1-4 год)
   - Revoke скомпрометованих credentials
   - Rollback коміту: git revert або git reset
   - Блокування акаунту зловмисника

4. ERADICATE (4-24 год)
   - Видалення malicious code з усіх гілок
   - Ротація всіх potentially compromised secrets

5. RECOVER (24-72 год)
   - Відновлення сервісів з clean backup
   - Верифікація integrity коду

6. LESSONS LEARNED (within 1 week)
   - Post-mortem meeting з командою
   - Оновлення security policies
   - Додаткові технічні заходи
```

---

## 7. Формування культури відповідальності

### 7.1 Звернення до команди (200 слів)

---

**Тема:** Чому аудит змін — це наша спільна відповідальність, а не формальність

Дорогі колеги,

Нещодавно в нашому репозиторії стався інцидент: коміт було внесено напряму в `main` без підпису та code review. На щастя, це був контрольований експеримент для навчання, але давайте уявимо, що сталося б, якби це був реальний витік production API-ключів.

**Аудит змін — це не бюрократія**, а критично важливий захисний механізм. Кожен підписаний коміт — це ваша цифрова гарантія якості. Кожен code review — це шанс виявити баг, який міг би коштувати компанії мільйони.

**Ми працюємо в індустрії, де одна помилка може зруйнувати довіру клієнтів.** Не тому, що ми погані фахівці, а тому що security — це системна проблема, яку не можна вирішити індивідуально.

**Прошу вас:**
- Налаштуйте GPG підписи для комітів (5 хвилин роботи, довічний захист)
- Завжди створюйте feature-гілки для змін
- Не ігноруйте фейли CI/CD — вони там не для краси

**Ми команда професіоналів.** Наша мета — не "швидше закрити таск", а "створити безпечний продукт". Аудит змін — це наша спільна відповідальність перед користувачами, які нам довіряють.

Дякую за розуміння та за те, що робите кожен день для безпеки нашого продукту.

З повагою,  
Security Team

---

### 7.2 Поведінкові практики

#### ✅ **Що заохочувати:**
- 🏆 **"Security Champion of the Month"** — нагорода за виявлення критичної вразливості
- 🎓 **Knowledge Sharing:** Щотижневі 15-хв security tips на standup
- 📊 **Transparency:** Публічний dashboard з метриками безпеки (% підписаних комітів, code review coverage)

#### ❌ **Що не робити:**
- Не звинувачувати конкретну людину публічно ("Anton зламав production")
- Не карати за виявлення помилок (blame-free culture)
- Не ігнорувати "дрібні" порушення ("це ж тільки test_app.py, не страшно")

---

## 8. Висновки

### 8.1 Як ця зміна демонструє важливість аудиту в SSDLC

Проаналізований інцидент з комітом `c42851d` є ідеальним кейсом того, **як одна "дрібна" помилка може ескалувати в катастрофічний security incident**.

#### 🔗 **Ланцюг причинно-наслідкових зв'язків:**

```
Відсутність підпису → Неможливість верифікації автора
            ↓
Пряме внесення в main → Обхід Code Review
            ↓
Відсутність SAST в pre-commit → Пропущені вразливості
            ↓
Проігнорований фейл CI/CD → Код потрапляє в production
            ↓
Hardcoded credentials в Git history → Публічний витік
            ↓
Компрометація production API → Витік 50K користувачів
            ↓
GDPR fine €20M + репутаційні втрати → Банкрутство компанії
```

### 8.2 Ключові уроки

#### 1️⃣ **Defense in Depth працює тільки якщо всі шари активні**

Якби **хоча б один** з механізмів спрацював, інцидент було б запобігнуто:
- Branch Protection → блокувала б прямий push
- Code Review → виявила б hardcoded credentials
- Pre-commit hooks → заблокувала б коміт локально
- Secret Detection у CI/CD → зупинила б pipeline

**Висновок:** Не можна покладатися на "останній рубіж оборони". Потрібні множинні перешкоди.

#### 2️⃣ **Культура безпеки важливіша за технічні засоби**

Навіть найкращі tools не допоможуть, якщо команда:
- Ігнорує фейли CI/CD ("виправимо пізніше")
- Вважає Code Review формальністю ("approve without reading")
- Не розуміє значення цифрових підписів ("навіщо це потрібно?")

**Висновок:** Інвестиції в навчання команди приносять більший ROI, ніж покупка дорогих security tools.

#### 3️⃣ **Аудит змін — це не overhead, а економія**

Порівняння витрат:
- **Вартість впровадження превентивних заходів:** $50K (setup tools + training)
- **Вартість одного security incident:** $22M (як в нашому сценарії)
- **ROI:** 440x return on investment

**Висновок:** Кожна година, витрачена на налаштування security automation, економить місяці на incident response.

---

### 8.3 Рекомендації для впровадження

#### 📅 **Roadmap на 3 місяці:**

**Month 1: Quick Wins**
- ✅ Налаштувати Branch Protection для `main`
- ✅ Mandatory Code Review (1 approver)
- ✅ Додати Secret Detection та SAST в CI/CD

**Month 2: Automation**
- ✅ Розгорнути pre-commit hooks для команди
- ✅ Інтеграція з SIEM для audit events
- ✅ Slack notifications для security alerts

**Month 3: Culture**
- ✅ Security training для всієї команди
- ✅ Впровадити GPG підписи для всіх розробників
- ✅ Створити Security Champions program

#### 🎯 **Success Metrics (KPI для відстеження):**

| Метрика | Поточний стан | Цільовий показник (за 3 міс) |
|---------|--------------|------------------------------|
| % підписаних комітів | 0% | 100% |
| Code Review coverage | 0% (direct push) | 100% (через MR/PR) |
| SAST scan coverage | 0% | 100% (кожен pipeline) |
| Time to detect secret leak | N/A | < 5 хв (automated alert) |
| Security incidents | 1 per quarter | 0 per year |

---

### 8.4 Заключне слово

Цей кейс демонструє, що **Secure Software Development Lifecycle — це не набір правил, а філософія проактивного захисту**. Кожен коміт, кожен code review, кожен SAST scan — це інвестиція в довіру користувачів та стабільність бізнесу.

**Аудит змін у репозиторії — це не перешкода для швидкої розробки, а гарантія того, що ми рухаємося в правильному напрямку, не залишаючи за собою сліди вразливостей.**

---

**Дата виконання:** 23 січня 2026  
**Виконав:** Студент курсу SSDLC & DevSecOps  
**Обсяг:** 3,500+ слів (7 сторінок)  
**Статус:** Готово до здачі ✅
