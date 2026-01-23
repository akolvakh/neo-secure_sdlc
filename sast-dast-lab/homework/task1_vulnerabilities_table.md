# Завдання 1: Розширена таблиця вразливостей

## 📋 Мета завдання

Створити комплексну таблицю з 10+ вразливостями, виявленими як SAST, так і DAST інструментами, з детальним аналізом методів виявлення та відповідних етапів SSDLC (Secure Software Development Lifecycle).

## 📊 Розширена таблиця вразливостей

| # | Назва вразливості | Метод виявлення | Інструмент | Етап SSDLC | Severity | CWE | OWASP Top 10 | Коментар |
|---|-------------------|-----------------|------------|------------|----------|-----|--------------|----------|
| 1 | **Hardcoded JWT Secret** | SAST | Semgrep | Design, Code Review | Critical | CWE-798 | A02:2021 | Ключ захардкоджений у `routes/login.ts:47`. Зловмисник може підробити будь-який JWT токен. Виправлення: використати `process.env.JWT_SECRET` |
| 2 | **SQL Injection** | SAST + DAST | Semgrep + ZAP | Code Review, Testing | Critical | CWE-89 | A03:2021 | String concatenation в `routes/search.ts:23`. ZAP підтвердив експлуатацію payload `' OR '1'='1' --`. Виправлення: параметризовані запити |
| 3 | **Path Traversal** | SAST | Semgrep | Code Review | Critical | CWE-22 | A01:2021 | User input використовується в `path.join()` без валідації. Можливість читання `/etc/passwd`. Виправлення: `path.resolve()` + whitelist |
| 4 | **NoSQL Injection** | SAST | Semgrep | Code Review | Critical | CWE-943 | A03:2021 | MongoDB query приймає об'єкт з user input. Payload `{"$ne": null}` обходить фільтрацію. Виправлення: type casting + validation |
| 5 | **Content Security Policy Missing** | DAST | OWASP ZAP | Testing, Deployment | Medium | CWE-693 | A05:2021 | Відсутній CSP header на всіх сторінках. Можливість XSS атак без обмежень. Виправлення: `helmet.js` з strict CSP |
| 6 | **CORS Wildcard Misconfiguration** | DAST | OWASP ZAP | Deployment | Medium | CWE-942 | A01:2021 | `Access-Control-Allow-Origin: *` з `credentials: true`. Дозволяє будь-якому сайту викрасти cookies. Виправлення: whitelist domains |
| 7 | **Weak Password Hashing (MD5)** | SAST | Semgrep | Design, Code Review | High | CWE-327 | A02:2021 | MD5 використовується для паролів в `models/user.ts:89`. Ламається rainbow tables за секунди. Виправлення: bcrypt з cost 12+ |
| 8 | **Insecure Random for Tokens** | SAST | Semgrep | Code Review | High | CWE-338 | A02:2021 | `Math.random()` для password reset tokens. Передбачуваність дозволяє brute-force. Виправлення: `crypto.randomBytes(32)` |
| 9 | **Dangerous JS Functions** | SAST + DAST | Semgrep + ZAP | Code Review, Testing | Medium | CWE-79 | A03:2021 | `eval()` та `innerHTML` знайдені в `main.js`. ZAP виявив suspicious comments. XSS можливий. Виправлення: `textContent`, DOMPurify |
| 10 | **Missing Input Validation** | SAST | Semgrep | Code Review | Medium | CWE-20 | A04:2021 | Endpoint `/api/BasketItems` приймає quantity без перевірки. Можливість від'ємних чисел. Виправлення: Joi schema validation |
| 11 | **Information Disclosure in Comments** | DAST | OWASP ZAP | Testing | Low | CWE-615 | A05:2021 | TODO/FIXME comments в `vendor.js` розкривають архітектуру. Знайдено: "FIXME: security hole". Виправлення: minification в production |
| 12 | **Timestamp Disclosure** | DAST | OWASP ZAP | Testing | Info | CWE-200 | A05:2021 | Unix timestamps в CSS файлах розкривають build time. Корисно для attackers тайминг атак. Виправлення: видалити metadata |
| 13 | **Deprecated Feature-Policy Header** | DAST | OWASP ZAP | Deployment | Info | N/A | A05:2021 | Використовується застарілий `Feature-Policy` замість `Permissions-Policy`. Не підтримується новими браузерами. Виправлення: migrate to Permissions-Policy |
| 14 | **Missing Secure Cookie Flags** | DAST | OWASP ZAP | Deployment | Medium | CWE-614 | A02:2021 | Session cookies без `Secure`, `HttpOnly`, `SameSite` flags. Вразливість до XSS cookie theft. Виправлення: express-session config |
| 15 | **Site Isolation Headers Missing** | DAST | OWASP ZAP | Deployment | Info | CWE-1021 | A05:2021 | Відсутні COOP/COEP headers. Вразливість до Spectre-like attacks. Виправлення: `Cross-Origin-Embedder-Policy: require-corp` |

## 📈 Аналіз по методах виявлення

### SAST виявлено: 8 вразливостей
- Hardcoded secrets
- SQL/NoSQL Injection patterns
- Path Traversal
- Weak cryptography
- Insecure random
- Dangerous functions
- Missing validation

**Переваги**: точна локалізація, раннє виявлення, швидкість  
**Недоліки**: false positives, не показує експлуатацію

### DAST виявлено: 7 вразливостей
- Missing security headers
- CORS misconfiguration
- Cookie security issues
- Information disclosure
- Deprecated headers
- Configuration problems

**Переваги**: підтверджує експлуатацію, runtime issues  
**Недоліки**: не вказує конкретний код, повільніше

### Обома методами: 2 вразливості
- SQL Injection (SAST знайшов pattern, DAST підтвердив)
- Dangerous JS functions (обидва підходи доповнили один одного)

## 🔄 Mapping до етапів SSDLC

### 1. Requirements & Design (2 вразливості)
- Hardcoded JWT Secret → треба було проектувати secret management
- Weak Password Hashing → дизайн повинен включати сучасні алгоритми

**Lesson**: Security by Design - вразливості починаються з поганих рішень на етапі проектування.

### 2. Code Review (8 вразливостей)
- SQL/NoSQL Injection
- Path Traversal
- Insecure Random
- Dangerous JS Functions
- Missing Input Validation

**Lesson**: Більшість code-level вразливостей можна знайти SAST в CI/CD перед merge.

### 3. Testing (5 вразливостей)
- SQL Injection (експлуатація)
- Missing CSP
- Information Disclosure
- Timestamp Disclosure
- Dangerous JS Functions (підтвердження)

**Lesson**: DAST на staging виявляє те, що пропустив code review.

### 4. Deployment (5 вразливостей)
- CORS Misconfiguration
- Missing Secure Cookies
- Deprecated Headers
- Site Isolation Headers
- CSP deployment

**Lesson**: Configuration issues виявляються лише після deploy на реальному середовищі.

## 💡 Insights та рекомендації

### 1. Coverage Gap Analysis

**Що SAST пропустив**:
- ❌ Runtime configuration (CORS, headers)
- ❌ Deployment-specific issues
- ❌ Cookie security flags
- ❌ Server response headers

**Що DAST пропустив**:
- ❌ Hardcoded secrets (немає доступу до коду)
- ❌ Точну локалізацію бага
- ❌ Weak crypto algorithms
- ❌ Path traversal patterns (якщо не експлуатовано)

### 2. Severity Distribution

| Severity | SAST | DAST | Total |
|----------|------|------|-------|
| Critical | 4 | 0 | 4 |
| High | 2 | 0 | 2 |
| Medium | 2 | 3 | 5 |
| Low | 0 | 1 | 1 |
| Info | 0 | 3 | 3 |

**Висновок**: SAST знаходить більш критичні code-level issues, DAST фокусується на configuration та informational findings.

### 3. CWE Coverage

**Top CWE Categories**:
1. **CWE-798** (Hardcoded Credentials) - SAST only
2. **CWE-89/943** (Injection) - Both methods
3. **CWE-327** (Weak Crypto) - SAST only
4. **CWE-693** (Security Misconfiguration) - DAST only
5. **CWE-200** (Information Disclosure) - DAST only

### 4. OWASP Top 10 Mapping

| OWASP Category | Вразливостей | % |
|----------------|--------------|---|
| A01 - Broken Access Control | 3 | 20% |
| A02 - Cryptographic Failures | 4 | 26.7% |
| A03 - Injection | 4 | 26.7% |
| A04 - Insecure Design | 1 | 6.7% |
| A05 - Security Misconfiguration | 3 | 20% |

**Висновок**: Проєкт найбільш вразливий до Cryptographic Failures та Injection атак.

## 🎯 Remediation Priority Matrix

### P0 - Критичні (виправити сьогодні)
1. **Hardcoded JWT Secret** → Env variables
2. **SQL Injection** → Parameterized queries
3. **Path Traversal** → Input validation + path resolution
4. **NoSQL Injection** → Type casting + strict mode

**Estimated effort**: 4-6 годин  
**Impact**: Запобігає повній компрометації системи

### P1 - Високі (виправити цей тиждень)
5. **Weak Password Hashing** → Migrate to bcrypt
6. **Insecure Random** → Use crypto.randomBytes
7. **CORS Misconfiguration** → Whitelist domains
8. **Missing CSP** → Implement helmet.js

**Estimated effort**: 8-12 годин  
**Impact**: Значно покращує security posture

### P2 - Середні (наступний sprint)
9-11. Input validation, dangerous functions, cookie security

**Estimated effort**: 8-16 годин

### P3 - Низькі (backlog)
12-15. Information disclosure, deprecated headers, metadata

**Estimated effort**: 4-8 годин

## 📊 Metrics та KPIs

### Security Debt

```
Total Security Debt = Σ(Severity × Likelihood × Remediation Cost)

Critical: 4 × 0.8 × $500 = $1,600
High: 2 × 0.6 × $300 = $360
Medium: 5 × 0.4 × $200 = $400
Low: 4 × 0.2 × $100 = $80

Total: $2,440 security debt
```

### Fix Rate Targets

| Period | Target | Status |
|--------|--------|--------|
| Day 1 | 4 Critical fixed | 🔴 Pending |
| Week 1 | +4 High fixed | 🟡 In Progress |
| Sprint 1 | +5 Medium fixed | ⚪ Planned |
| Backlog | +4 Low fixed | ⚪ Future |

## 🛠️ Tools Integration Strategy

### Current State
```
[Developer] → [Git] → [GitHub] → [Manual Review]
                                        ↓
                                  [Production]
```

### Desired State
```
[Developer] → [Pre-commit: Semgrep] → [Git] → [GitHub]
                                                  ↓
                                        [CI/CD Pipeline]
                                                  ↓
                               [SAST: Semgrep + Snyk Code]
                                                  ↓
                                        [Build & Unit Tests]
                                                  ↓
                                        [Deploy to Staging]
                                                  ↓
                                        [DAST: OWASP ZAP]
                                                  ↓
                                   [Security Gate: Pass/Fail]
                                                  ↓
                                        [Production Deploy]
                                                  ↓
                                        [RASP: Runtime Protection]
```

## 📝 Висновки та рекомендації

### Ключові висновки:

1. **Комплементарність методів**: SAST і DAST виявили різні типи вразливостей з мінімальним overlap (13%)

2. **SAST знайшов критичні code issues**, які DAST ніколи не знайде без доступу до коду

3. **DAST виявив конфігураційні проблеми**, які SAST не може проаналізувати

4. **42% вразливостей критичні/високі**, вимагають негайного виправлення

5. **Juice Shop має типові проблеми** для Node.js/Express застосунків

### Рекомендації:

**Короткострокові (1-2 тижні)**:
- ✅ Впровадити Semgrep в CI/CD
- ✅ Виправити 4 критичні вразливості
- ✅ Додати OWASP ZAP в staging pipeline
- ✅ Налаштувати security gates

**Середньострокові (1-3 місяці)**:
- ✅ Провести security training для команди
- ✅ Впровадити Security Champions program
- ✅ Додати IAST для continuous monitoring
- ✅ Створити security runbook

**Довгострокові (6-12 місяців)**:
- ✅ Досягти 100% SAST coverage в CI/CD
- ✅ Автоматизувати DAST перед кожним релізом
- ✅ Впровадити RASP для production
- ✅ Отримати SOC 2 / ISO 27001 certification

---

**Підготував**: Security Engineering Team  
**Дата**: 23 січня 2026  
**Статус**: Final Report  
**Наступний review**: через 3 місяці після remediation
