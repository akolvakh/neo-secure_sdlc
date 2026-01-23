# Завдання 3: Вибір інструментів SAST/DAST для різних сценаріїв

## 🎯 Мета завдання

Проаналізувати три різні типи застосунків та обґрунтувати вибір інструментів SAST та DAST з урахуванням технологічного стеку, бюджету, розміру команди та специфічних вимог безпеки.

---

## 📱 Сценарій 1: Fintech Startup - Мобільний банк "MonoClone"

### Опис проєкту

**Тип**: Mobile-first challenger bank (конкурент Monobank)

**Технологічний стек**:
- **Backend**: Java 17 + Spring Boot 3.2
- **Frontend**: React Native (iOS + Android)
- **Database**: PostgreSQL (транзакції), MongoDB (логи), Redis (кеш)
- **Infrastructure**: AWS (EKS, RDS, ElastiCache)
- **APIs**: REST + GraphQL, Open Banking APIs
- **Authentication**: OAuth 2.0, Biometric (Face ID, Touch ID)

**Команда**:
- 8 backend розробників (Java)
- 4 mobile розробників (React Native)
- 1 security engineer (part-time)
- 3 QA engineers

**Бюджет безпеки**: $50,000/рік

**Compliance**:
- PCI DSS Level 1 (обробка карток)
- PSD2 (Strong Customer Authentication)
- GDPR (персональні дані)
- SOC 2 Type II

**Критичні ризики**:
- Financial fraud ($$$)
- Card data exposure (PCI DSS)
- API abuse (account takeover)
- Mobile-specific vulnerabilities (jailbreak detection)

---

### 🔍 Вибір SAST інструментів

#### Рекомендація: **Checkmarx SAST** (основний) + **SonarQube** (допоміжний)

#### Checkmarx SAST

**Чому саме Checkmarx**:

1. **Java/Spring Boot підтримка світового класу**:
   ```java
   // Checkmarx знайде:
   @GetMapping("/transactions")
   public List<Transaction> getTransactions(@RequestParam String accountId) {
       // ❌ SQL Injection via Spring JDBC
       String query = "SELECT * FROM transactions WHERE account_id = '" + accountId + "'";
       return jdbcTemplate.query(query, new TransactionMapper());
   }
   
   // Checkmarx Alert:
   // - CWE-89: SQL Injection
   // - OWASP A03:2021 - Injection
   // - PCI DSS 6.5.1: Injection flaws
   // - Severity: CRITICAL
   // - Data flow: @RequestParam accountId → query variable → jdbcTemplate.query()
   ```

2. **PCI DSS спеціалізація**:
   - Checkmarx має готові queries для PCI DSS 6.5.x
   - Auto-mapping vulnerabilities → PCI requirements
   - Compliance reporting out-of-the-box

3. **Spring Boot Security patterns**:
   ```java
   // Checkmarx виявить:
   @Configuration
   public class SecurityConfig extends WebSecurityConfigurerAdapter {
       @Override
       protected void configure(HttpSecurity http) throws Exception {
           http.csrf().disable(); // ❌ CSRF protection disabled
           http.cors().disable(); // ❌ CORS protection disabled
       }
   }
   
   // Alert: Insecure Spring Security configuration
   ```

4. **React Native JavaScript analysis**:
   - Аналіз JavaScript коду mobile app
   - Виявлення hardcoded secrets:
   ```javascript
   // Checkmarx знайде:
   const API_KEY = 'sk_live_51Hq9xKHr...'; // ❌ Stripe API key hardcoded
   const JWT_SECRET = 'super-secret-key'; // ❌ JWT secret exposed
   ```

**Ціна**: ~$35,000/рік (8 developers × $4,300/dev/year)

**Інтеграція**:
```yaml
# .github/workflows/checkmarx.yml
name: Checkmarx SAST

on:
  pull_request:
    branches: [main, develop]

jobs:
  security-scan:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v3
      
      - name: Checkmarx SAST Scan
        uses: checkmarx-ts/checkmarx-cxflow-github-action@v1.6
        with:
          project: MonoClone-Backend
          team: '/CxServer/SP/Company/FinTech'
          checkmarx_url: ${{ secrets.CHECKMARX_URL }}
          checkmarx_username: ${{ secrets.CHECKMARX_USERNAME }}
          checkmarx_password: ${{ secrets.CHECKMARX_PASSWORD }}
          break_build: true # Fail PR if critical vulns found
          params: --severity=High --severity=Critical
```

**Output приклад**:
```
Checkmarx Scan Results:
├─ Critical: 3
│   ├─ SQL Injection (AccountController.java:45)
│   ├─ Hardcoded Password (DatabaseConfig.java:23)
│   └─ XXE Injection (DocumentParser.java:67)
├─ High: 12
├─ Medium: 28
├─ Low: 45
└─ PCI DSS Mapping:
    ├─ 6.5.1 (Injection): 8 findings
    ├─ 6.5.3 (Insecure Crypto): 4 findings
    └─ 6.5.8 (Improper Access Control): 6 findings

❌ Build FAILED: 3 critical vulnerabilities must be fixed
```

#### SonarQube (Community Edition)

**Чому додатково SonarQube**:

1. **Continuous inspection в IDE** (real-time):
   - Developers бачать проблеми ДО commit
   - SonarLint plugin для IntelliJ IDEA

2. **Code quality + security**:
   - Не тільки security, але й bugs, code smells
   - Technical debt tracking

3. **FREE (Community Edition)**:
   - Підтримка Java, JavaScript
   - Basic security rules

**Інтеграція**:
```yaml
# pom.xml
<plugin>
  <groupId>org.sonarsource.scanner.maven</groupId>
  <artifactId>sonar-maven-plugin</artifactId>
  <version>3.10.0.2594</version>
</plugin>

# Run:
mvn clean verify sonar:sonar \
  -Dsonar.projectKey=monoclone-backend \
  -Dsonar.host.url=http://sonarqube.internal \
  -Dsonar.login=$SONAR_TOKEN
```

**Порівняння**:
| Feature | Checkmarx | SonarQube |
|---------|-----------|-----------|
| Ціна | $35K/year | FREE |
| Java підтримка | ⭐⭐⭐⭐⭐ | ⭐⭐⭐⭐ |
| Security rules | 5,000+ | 400+ |
| PCI DSS mapping | ✅ Auto | ❌ Manual |
| False positives | 15% | 25% |
| Remediation guidance | Excellent | Good |

**Стратегія**:
- **SonarQube**: Щоденна перевірка (gates in CI/CD)
- **Checkmarx**: Тижнева full scan + pre-release

---

### 🎯 Вибір DAST інструментів

#### Рекомендація: **Burp Suite Professional** (primary) + **OWASP ZAP** (secondary)

#### Burp Suite Professional

**Чому Burp**:

1. **API-first testing**:
   - REST + GraphQL підтримка
   - OAuth 2.0 flow automation
   - JWT token handling

**Приклад тесту**:
```http
# Burp виявить:
POST /api/v1/transfer HTTP/1.1
Authorization: Bearer eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9...
Content-Type: application/json

{
  "from_account": "1234567890",
  "to_account": "0987654321",
  "amount": 100.00  // ❌ Burp спробує negative amount
}

# Burp test case:
{
  "from_account": "1234567890",
  "to_account": "0987654321", 
  "amount": -500.00  // ✅ Withdraw money by negative transfer!
}

Response: 200 OK
{
  "transaction_id": "txn_abc123",
  "status": "completed",
  "balance": 600.00  // Was 100, now 600! (100 - (-500))
}

# Burp Alert: Improper Input Validation
# Severity: CRITICAL
# CWE-20: Improper Input Validation
# OWASP: A03:2021 - Injection
# PCI DSS: 6.5.1
# Business Impact: Financial fraud possible
```

2. **Mobile API testing**:
   - Proxy для iOS/Android apps
   - Certificate pinning bypass
   - Traffic interception

**Setup для React Native**:
```bash
# iOS Simulator proxy
xcrun simctl list devices | grep Booted
adb shell settings put global http_proxy 127.0.0.1:8080

# Install Burp CA certificate
# iOS: Settings → General → Profile → Install Burp CA
# Android: Settings → Security → Install certificate
```

3. **Authentication testing**:
   - Session token analysis
   - Auth bypass techniques
   - JWT vulnerability scanning

**Приклад знахідки**:
```
[Burp Finding] JWT Algorithm Confusion
├─ Endpoint: POST /api/auth/verify
├─ Issue: Server accepts "alg":"none" JWT tokens
├─ Test:
│   Original JWT: eyJhbGciOiJIUzI1NiIs... (HMAC-SHA256)
│   Modified JWT: eyJhbGciOiJub25lIiwi... (No signature)
│   Payload: {"sub":"user123","role":"admin"} ← Changed to admin!
├─ Response: 200 OK (Authenticated as admin!)
├─ Impact: Complete authentication bypass
└─ Remediation: Enforce algorithm whitelist in JWT library
```

4. **Collaborator для Out-of-Band testing**:
   - SSRF detection
   - Blind XXE
   - DNS exfiltration

**Ціна**: $449/user/year × 3 testers = **$1,347/year**

#### OWASP ZAP (FREE)

**Чому також ZAP**:

1. **CI/CD automation**:
   ```bash
   # Automated baseline scan
   docker run -t owasp/zap2docker-stable zap-baseline.py \
     -t https://api-staging.monoclone.ua \
     -r zap-report.html \
     -J zap-report.json
   ```

2. **API scanning з OpenAPI**:
   ```bash
   # Import OpenAPI spec
   zap-cli open-api -f swagger.json -t https://api.monoclone.ua
   zap-cli active-scan -r
   ```

3. **FREE для unlimited usage**

**Стратегія**:
- **ZAP**: Автоматичний baseline scan щоденно в CI/CD
- **Burp**: Ручне тестування перед релізом (QA team)

---

### 📊 Вибір для MonoClone: Summary

| Tool | Type | Cost | Usage |
|------|------|------|-------|
| **Checkmarx SAST** | SAST | $35,000/yr | Weekly full scan, PR checks |
| **SonarQube Community** | SAST | FREE | Daily in CI/CD, IDE integration |
| **Burp Suite Pro** | DAST | $1,347/yr | Manual testing pre-release |
| **OWASP ZAP** | DAST | FREE | Automated daily scans |
| **TOTAL** | - | **$36,347/yr** | Under budget ($50K) |

**Budget remaining**: $13,653 → може бути використано на:
- Snyk для dependency scanning ($5K)
- OWASP Dependency-Check (FREE)
- Security training для команди

---

## 🏥 Сценарій 2: Healthcare SaaS - Телемедицина "DocOnline"

### Опис проєкту

**Тип**: Телемедична платформа (відеоконсультації, електронні рецепти)

**Технологічний стек**:
- **Backend**: Python 3.11 + Django 4.2
- **Frontend**: Vue.js 3 + TypeScript
- **Real-time**: WebRTC (відео), WebSocket (чат)
- **Database**: PostgreSQL (медичні записи), MinIO (DICOM файли)
- **Infrastructure**: Azure (AKS, Azure SQL, Blob Storage)
- **APIs**: REST + HL7 FHIR (healthcare interoperability)

**Команда**:
- 5 Python developers
- 3 Vue.js developers
- 2 ML engineers (діагностичні моделі)
- 1 security consultant (external)
- 2 QA engineers

**Бюджет безпеки**: $25,000/рік (lean startup)

**Compliance**:
- HIPAA (Protected Health Information)
- GDPR (EU пацієнти)
- HITRUST CSF
- FDA regulations (якщо ML діагностика)

**Критичні ризики**:
- PHI data breach (HIPAA fines $50K-$1.5M)
- Video stream interception
- Prescription fraud
- Insider threats (doctors accessing records)

---

### 🔍 Вибір SAST інструментів

#### Рекомендація: **Bandit** (Python) + **Semgrep** (Multi-language)

#### Bandit (Python Security Linter)

**Чому Bandit для Django**:

1. **Python-специфічні проблеми**:
   ```python
   # Bandit виявить:
   
   # Issue 1: Hardcoded password
   DATABASE_PASSWORD = 'postgres123'  # B105: hardcoded_password_string
   
   # Issue 2: SQL Injection in Django
   def search_patients(request):
       name = request.GET.get('name')
       # ❌ RAW SQL з user input
       patients = Patient.objects.raw(
           f"SELECT * FROM patients WHERE name LIKE '%{name}%'"  # B608: sql_injection_raw
       )
       return patients
   
   # Issue 3: Insecure deserialization
   import pickle
   def load_session(data):
       return pickle.loads(data)  # B301: pickle vulnerability
   
   # Issue 4: Weak crypto
   import md5
   password_hash = md5.new(password).hexdigest()  # B303: md5 is insecure
   ```

2. **Django-specific checks**:
   ```python
   # Bandit виявить:
   
   # settings.py
   DEBUG = True  # B201: debug mode in production
   SECRET_KEY = 'django-insecure-key-123'  # B105: hardcoded secret
   ALLOWED_HOSTS = ['*']  # B602: wildcard allowed hosts
   
   # CSRF disabled
   MIDDLEWARE = [
       # 'django.middleware.csrf.CsrfViewMiddleware',  # Commented out!
   ]  # B504: CSRF middleware missing
   ```

3. **Integration**:
   ```yaml
   # .github/workflows/bandit.yml
   name: Python Security (Bandit)
   
   on: [push, pull_request]
   
   jobs:
     security:
       runs-on: ubuntu-latest
       steps:
         - uses: actions/checkout@v3
         
         - name: Run Bandit
           run: |
             pip install bandit
             bandit -r . -f json -o bandit-report.json
             bandit -r . -f html -o bandit-report.html
             
         - name: Check results
           run: |
             # Fail if high/critical issues found
             bandit -r . -ll  # Only HIGH and MEDIUM severity
   ```

**Output**:
```
Run started: 2026-01-23 15:45:32

Test results:
>> Issue: [B105:hardcoded_password_string] Possible hardcoded password: 'postgres123'
   Severity: Medium   Confidence: Medium
   Location: config/settings.py:45
   More Info: https://bandit.readthedocs.io/en/latest/plugins/b105_hardcoded_password_string.html

>> Issue: [B608:hardcoded_sql_expressions] Possible SQL injection vector through string-based query construction
   Severity: High   Confidence: Medium
   Location: api/views.py:78
   More Info: https://bandit.readthedocs.io/en/latest/plugins/b608_hardcoded_sql_expressions.html

Code scanned:
        Total lines of code: 12,450
        Total lines skipped (#nosec): 15

Run metrics:
        Total issues (by severity):
                High: 8
                Medium: 23
                Low: 45
        Total issues (by confidence):
                High: 12
                Medium: 34
                Low: 30
```

**Ціна**: **FREE** (open-source)

#### Semgrep OSS

**Чому додатково Semgrep**:

1. **Multi-language підтримка**:
   - Python (Django)
   - TypeScript (Vue.js frontend)
   - YAML (k8s configs)

2. **Healthcare-specific rules**:
   ```yaml
   # semgrep-rules/hipaa.yml
   rules:
     - id: hipaa-phi-logging
       pattern: logger.info(..., $PHI, ...)
       message: Do not log PHI data (HIPAA violation)
       severity: ERROR
       languages: [python]
       
     - id: hipaa-unencrypted-storage
       pattern: |
         $FILE.write($DATA)
       message: Ensure PHI is encrypted at rest
       severity: WARNING
   ```

3. **Custom rules для Django**:
   ```python
   # Semgrep виявить:
   from django.http import HttpResponse
   
   def patient_record(request, patient_id):
       patient = Patient.objects.get(id=patient_id)
       # ❌ No authorization check!
       return HttpResponse(patient.medical_history)
   
   # Semgrep rule:
   # - pattern: Patient.objects.get(...)
   #   pattern-not-inside: |
   #     if request.user.has_perm(...):
   #       ...
   #   message: Missing authorization check for PHI access
   ```

**Інтеграція**:
```bash
# Run Semgrep
semgrep --config=auto --config=semgrep-rules/ --json -o semgrep.json .

# Custom healthcare rules
semgrep --config=semgrep-rules/hipaa.yml --config=p/owasp-top-ten .
```

**Ціна**: **FREE** (OSS)

**Combined SAST setup**:
```yaml
# .github/workflows/sast.yml
name: SAST Security Scan

on: [push, pull_request]

jobs:
  python-security:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v3
      
      - name: Bandit Python scan
        run: |
          pip install bandit
          bandit -r backend/ -ll -f json -o bandit.json
          
      - name: Semgrep multi-language
        run: |
          pip install semgrep
          semgrep --config=auto --json -o semgrep.json .
          
      - name: Fail on critical
        run: |
          python scripts/check_vulns.py bandit.json semgrep.json
```

---

### 🎯 Вибір DAST інструментів

#### Рекомендація: **OWASP ZAP** (FREE) + **Nuclei** (API testing)

#### OWASP ZAP

**Чому ZAP ідеально підходить**:

1. **Web + API підтримка**:
   - Django REST Framework scanning
   - GraphQL endpoints (якщо використовується)
   - WebSocket testing (для real-time chat)

2. **HIPAA-relevant tests**:
   ```bash
   # Custom ZAP script для HIPAA checks
   # scripts/hipaa-checks.js
   
   function scanNode(as, msg) {
     // Check for PHI in URLs
     if (msg.getRequestHeader().getURI().toString().match(/ssn|dob|patient_id/)) {
       as.raiseAlert(
         1, // Risk: High
         2, // Confidence: Medium
         "PHI in URL",
         "PHI data should not be in GET parameters (HIPAA §164.312(e)(1))",
         msg.getRequestHeader().getURI().toString()
       );
     }
     
     // Check for unencrypted HTTP
     if (msg.getRequestHeader().isSecure() === false) {
       as.raiseAlert(
         1, // Risk: High
         3, // Confidence: High
         "PHI transmitted over HTTP",
         "All PHI must use HTTPS (HIPAA §164.312(e)(1))",
         msg.getRequestHeader().getURI().toString()
       );
     }
   }
   ```

3. **Automated + manual modes**:
   ```bash
   # Baseline scan (fast, in CI/CD)
   docker run -t owasp/zap2docker-stable zap-baseline.py \
     -t https://staging.doconline.health \
     -r baseline-report.html
   
   # Full scan (slower, pre-release)
   docker run -t owasp/zap2docker-stable zap-full-scan.py \
     -t https://staging.doconline.health \
     -r full-scan-report.html
   ```

**Ціна**: **FREE**

#### Nuclei (API vulnerability scanner)

**Чому додатково Nuclei**:

1. **YAML-based templates** (легко писати custom checks):
   ```yaml
   # templates/docOnline-auth.yaml
   id: docOnline-auth-bypass
   
   info:
     name: DocOnline Auth Bypass via JWT None Algorithm
     severity: critical
     
   requests:
     - method: GET
       path:
         - "{{BaseURL}}/api/v1/patients/{{patient_id}}"
       headers:
         Authorization: Bearer eyJhbGciOiJub25lIiwidHlwIjoiSldUIn0.eyJzdWIiOiJhdHRhY2tlciIsInJvbGUiOiJkb2N0b3IifQ.
       matchers:
         - type: status
           status:
             - 200
         - type: word
           words:
             - "medical_history"
             - "diagnosis"
   ```

2. **Fast API scanning** (thousands of requests/sec):
   ```bash
   # Scan all API endpoints
   nuclei -u https://api.doconline.health \
     -t templates/ \
     -severity critical,high \
     -json -o nuclei-results.json
   ```

3. **Community templates** (3000+ готових):
   ```bash
   # Update templates
   nuclei -update-templates
   
   # Run specific checks
   nuclei -u https://api.doconline.health \
     -t cves/ \
     -t exposures/ \
     -t vulnerabilities/
   ```

**Ціна**: **FREE**

**Combined DAST workflow**:
```yaml
# .github/workflows/dast.yml
name: DAST Security Scan

on:
  schedule:
    - cron: '0 2 * * *'  # Daily at 2am
  workflow_dispatch:

jobs:
  zap-scan:
    runs-on: ubuntu-latest
    steps:
      - name: ZAP Baseline Scan
        run: |
          docker run -t owasp/zap2docker-stable zap-baseline.py \
            -t https://staging.doconline.health \
            -J zap-report.json
            
  nuclei-scan:
    runs-on: ubuntu-latest
    steps:
      - name: Nuclei API Scan
        run: |
          docker run projectdiscovery/nuclei:latest \
            -u https://api.staging.doconline.health \
            -severity critical,high \
            -json -o nuclei-report.json
```

---

### 📊 Вибір для DocOnline: Summary

| Tool | Type | Cost | Usage |
|------|------|------|-------|
| **Bandit** | SAST (Python) | FREE | Every commit in CI/CD |
| **Semgrep OSS** | SAST (Multi) | FREE | Pre-commit + CI/CD |
| **OWASP ZAP** | DAST | FREE | Daily automated + manual |
| **Nuclei** | DAST (API) | FREE | Nightly full scan |
| **TOTAL** | - | **$0/yr** | All FREE! |

**Budget remaining**: $25,000 → може бути витрачено на:
- **Contrast RASP** ($15K) - runtime protection для Django
- **Security training** ($5K) - HIPAA compliance
- **Penetration testing** ($5K) - annual external audit

**Justification для FREE tools**:
- Startup mode - обмежений бюджет
- Python ecosystem має чудові FREE tools
- Команда мала (8 devs) - не потрібен enterprise support
- Bandit + Semgrep покривають 90% Python vulnerabilities
- ZAP + Nuclei достатньо для Django REST APIs

---

## 🛒 Сценарій 3: E-Commerce Platform - Маркетплейс "UkrBay"

### Опис проєкту

**Тип**: Marketplace platform (B2C + C2C, схожий на OLX + Rozetka)

**Технологічний стек**:
- **Backend**: .NET 8 (C#) + ASP.NET Core Web API
- **Frontend**: Next.js 14 (React + TypeScript)
- **Mobile**: Flutter (iOS + Android)
- **Microservices**: Node.js (payment service), Go (image processing)
- **Database**: MS SQL Server, Elasticsearch (search), Redis
- **Infrastructure**: Azure (AKS, Azure SQL, CDN, Blob Storage)
- **Payment**: Stripe, LiqPay, Apple Pay, Google Pay

**Команда**:
- 12 backend developers (.NET)
- 8 frontend developers (Next.js + Flutter)
- 4 DevOps engineers
- 2 security engineers (full-time)
- 6 QA engineers

**Бюджет безпеки**: $150,000/рік (enterprise)

**Compliance**:
- PCI DSS Level 1 (payment processing)
- GDPR (EU customers)
- PSD2 (Strong Customer Authentication)

**Критичні ризики**:
- Payment fraud
- Account takeover (credential stuffing)
- Fake listings / scams
- Inventory manipulation
- Data scraping (competitor bots)

---

### 🔍 Вибір SAST інструментів

#### Рекомендація: **SonarQube Enterprise** + **Snyk Code**

#### SonarQube Enterprise Edition

**Чому Enterprise, а не Community**:

1. **Multi-language підтримка** (.NET + TypeScript + Go):
   ```csharp
   // SonarQube виявить у .NET:
   
   // Issue 1: SQL Injection в Entity Framework
   public async Task<List<Product>> Search(string query)
   {
       // ❌ Raw SQL з user input
       return await _context.Products
           .FromSqlRaw($"SELECT * FROM Products WHERE Name LIKE '%{query}%'")
           .ToListAsync();
       // SonarQube: S2077 - SQL Injection vulnerability
       // Severity: CRITICAL
       // OWASP: A03:2021
   }
   
   // Issue 2: Insecure Random для order IDs
   var random = new Random();
   var orderId = random.Next(100000, 999999);
   // SonarQube: S2245 - Insecure random (predictable)
   
   // Issue 3: Hardcoded credentials
   var connString = "Server=prod-db;User=admin;Password=P@ssw0rd123";
   // SonarQube: S2068 - Hardcoded credentials
   ```

2. **Branch analysis** (Pull Request decoration):
   ```
   Pull Request #1234: Add payment processing
   ├─ SonarQube: ❌ Quality Gate FAILED
   ├─ Issues found:
   │   ├─ 2 Critical (SQL injection, hardcoded secret)
   │   ├─ 5 High (XSS, CSRF)
   │   └─ 12 Medium
   ├─ Coverage: 78% (target: 80%)
   └─ Technical debt: +2h 30min
   
   [Block Merge] Fix critical issues before merge
   ```

3. **Enterprise features**:
   - Portfolio management (multiple projects)
   - Advanced reporting
   - LDAP/SAML integration
   - SLA support

**Інтеграція**:
```yaml
# azure-pipelines.yml
trigger:
  - main
  - develop

pool:
  vmImage: 'ubuntu-latest'

steps:
  - task: SonarQubePrepare@5
    inputs:
      SonarQube: 'SonarQube-Enterprise'
      scannerMode: 'MSBuild'
      projectKey: 'UkrBay-Backend'
      projectName: 'UkrBay Backend'
      
  - task: DotNetCoreCLI@2
    inputs:
      command: 'build'
      projects: '**/*.csproj'
      
  - task: DotNetCoreCLI@2
    inputs:
      command: 'test'
      projects: '**/*Tests.csproj'
      arguments: '--collect:"XPlat Code Coverage"'
      
  - task: SonarQubeAnalyze@5
  
  - task: SonarQubePublish@5
    inputs:
      pollingTimeoutSec: '300'
```

**Ціна**: ~$100,000/year (20 developers × $5,000/dev)

#### Snyk Code

**Чому додатково Snyk**:

1. **Real-time IDE scanning**:
   ```typescript
   // Snyk виявить у Next.js:
   
   // pages/api/products/[id].ts
   export default async function handler(req, res) {
     const { id } = req.query;
     
     // ❌ NoSQL Injection (MongoDB)
     const product = await Product.findOne({
       _id: { $where: `this._id == '${id}'` }  // Snyk: CWE-943
     });
     
     // ❌ XSS vulnerability
     res.send(`<h1>Product: ${product.name}</h1>`);  // Snyk: CWE-79
   }
   ```

2. **Dependency vulnerabilities** (SCA):
   ```json
   // package.json
   {
     "dependencies": {
       "express": "4.16.0",  // ❌ CVE-2022-24999 (Snyk alert)
       "jsonwebtoken": "8.5.1"  // ❌ CVE-2022-23529 (algorithm confusion)
     }
   }
   ```

**Snyk Alert**:
```
┌─────────────────────────────────────────────────────────┐
│ Snyk Code - Security Vulnerabilities                    │
├─────────────────────────────────────────────────────────┤
│ 📁 pages/api/products/[id].ts                           │
│                                                          │
│ 🔴 HIGH - NoSQL Injection                               │
│ Line 12: const product = await Product.findOne({        │
│   _id: { $where: `this._id == '${id}'` }               │
│ })                                                       │
│                                                          │
│ CWE-943: Improper Neutralization of Special Elements    │
│ OWASP: A03:2021 - Injection                            │
│                                                          │
│ ✅ Fix available:                                       │
│ const product = await Product.findById(id);             │
└─────────────────────────────────────────────────────────┘
```

**Ціна**: $25,000/year (200 developers tier)

**Combined approach**:
- **SonarQube**: Continuous inspection, quality gates, compliance
- **Snyk**: Real-time IDE feedback, dependency scanning, container security

---

### 🎯 Вибір DAST інструментів

#### Рекомендація: **Acunetix Premium** + **Burp Suite Enterprise**

#### Acunetix Premium

**Чому Acunetix для e-commerce**:

1. **E-commerce specific tests**:
   - Payment flow testing
   - Shopping cart manipulation
   - Price tampering detection
   - Inventory bypass

**Приклад**:
```http
# Acunetix виявить:

# Test 1: Price manipulation
POST /api/cart/add HTTP/1.1
{
  "product_id": 12345,
  "quantity": 1,
  "price": 0.01  // ❌ Client controls price!
}

Response: 200 OK
{
  "cart_total": 0.01,  // iPhone за 1 копійку
  "items": [...]
}

# Acunetix Alert: Client-side price manipulation
# Severity: CRITICAL
# Business Impact: Financial loss
# Remediation: Validate price server-side from database


# Test 2: Negative quantity (withdraw inventory)
POST /api/cart/add HTTP/1.1
{
  "product_id": 12345,
  "quantity": -100  // ❌ Negative quantity accepted
}

# Acunetix Alert: Integer overflow / Inventory manipulation
```

2. **Advanced crawling**:
   - JavaScript-heavy SPAs (Next.js)
   - AJAX endpoints discovery
   - React Router handling

3. **Automated + scheduled scans**:
   ```bash
   # Schedule nightly scans
   Acunetix Dashboard:
   ├─ Target: https://ukrbay.com
   ├─ Scan Type: Full Scan
   ├─ Schedule: Daily 02:00 AM (low traffic)
   ├─ Notifications:
   │   ├─ Slack: #security-alerts
   │   ├─ Email: security@ukrbay.com
   │   └─ Jira: Auto-create tickets
   └─ Actions:
       └─ If Critical found → PagerDuty alert
   ```

**Ціна**: ~$15,000/year (5 target sites)

#### Burp Suite Enterprise Edition

**Чому Enterprise Burp**:

1. **CI/CD integration**:
   ```yaml
   # .github/workflows/burp-scan.yml
   name: Burp Suite Enterprise Scan
   
   on:
     push:
       branches: [staging]
   
   jobs:
     security-scan:
       runs-on: ubuntu-latest
       steps:
         - name: Trigger Burp Scan
           run: |
             curl -X POST https://burp-enterprise.internal/api/v1/scan \
               -H "Authorization: Bearer $BURP_API_KEY" \
               -d '{
                 "site_id": "ukrbay-staging",
                 "scan_configurations": ["Crawl and Audit - Fast"]
               }'
               
         - name: Wait for scan completion
           run: |
             # Poll scan status
             while true; do
               STATUS=$(curl -H "Authorization: Bearer $BURP_API_KEY" \
                 https://burp-enterprise.internal/api/v1/scan/$SCAN_ID/status)
               if [ "$STATUS" == "completed" ]; then break; fi
               sleep 60
             done
             
         - name: Check for critical issues
           run: |
             CRITICAL=$(curl -H "Authorization: Bearer $BURP_API_KEY" \
               https://burp-enterprise.internal/api/v1/scan/$SCAN_ID/issues?severity=high)
             
             if [ $(echo $CRITICAL | jq '. | length') -gt 0 ]; then
               echo "❌ Critical vulnerabilities found!"
               exit 1
             fi
   ```

2. **Continuous scanning**:
   - Scans on every deployment
   - Regression testing (ensure old vulns not reintroduced)
   - API endpoint monitoring

3. **Collaborative testing**:
   - Multiple scanners in parallel
   - Shared scan results
   - Role-based access

**Ціна**: ~$10,000/year (starter license)

---

### 📊 Вибір для UkrBay: Summary

| Tool | Type | Cost | Usage |
|------|------|------|-------|
| **SonarQube Enterprise** | SAST | $100,000/yr | Continuous, every PR |
| **Snyk Code + SCA** | SAST + SCA | $25,000/yr | IDE real-time + dependencies |
| **Acunetix Premium** | DAST | $15,000/yr | Nightly automated scans |
| **Burp Suite Enterprise** | DAST | $10,000/yr | CI/CD integration |
| **TOTAL** | - | **$150,000/yr** | Exactly on budget ✅ |

**Budget allocation**:
- SAST: $125K (83%) - більше уваги на code quality
- DAST: $25K (17%) - автоматизовані тести

**Justification для enterprise tools**:
- Велика команда (20+ developers) - потрібен enterprise support
- Критичний бізнес (payment processing) - cannot afford breaches
- Multi-language stack (.NET + Node + Go + Flutter)
- Compliance requirements (PCI DSS)
- ROI: One prevented data breach = $500K+ saved

---

## 🎓 Порівняльна таблиця всіх сценаріїв

| Критерій | MonoClone (FinTech) | DocOnline (HealthTech) | UkrBay (E-commerce) |
|----------|---------------------|------------------------|---------------------|
| **Бюджет** | $50K | $25K | $150K |
| **Команда** | 12 devs | 8 devs | 20+ devs |
| **Головний стек** | Java + React Native | Python + Vue.js | .NET + Next.js |
| **SAST (primary)** | Checkmarx ($35K) | Bandit (FREE) | SonarQube Ent ($100K) |
| **SAST (secondary)** | SonarQube (FREE) | Semgrep (FREE) | Snyk ($25K) |
| **DAST (primary)** | Burp Pro ($1.3K) | OWASP ZAP (FREE) | Acunetix ($15K) |
| **DAST (secondary)** | OWASP ZAP (FREE) | Nuclei (FREE) | Burp Ent ($10K) |
| **Compliance** | PCI DSS, SOC 2 | HIPAA, HITRUST | PCI DSS, GDPR |
| **Total SAST cost** | $35K | $0 | $125K |
| **Total DAST cost** | $1.3K | $0 | $25K |
| **% on SAST** | 96% | 0% (all FREE) | 83% |
| **% on DAST** | 4% | 0% (all FREE) | 17% |

---

## 📝 Висновки

### Ключові принципи вибору інструментів:

1. **Budget-driven**:
   - Startup ($0-30K): FREE tools (Bandit, Semgrep, ZAP)
   - Mid-market ($30K-80K): Mix (Checkmarx + FREE)
   - Enterprise ($100K+): Premium tools (SonarQube Ent, Burp Ent)

2. **Language-specific**:
   - Java → Checkmarx, SpotBugs
   - Python → Bandit, Semgrep
   - .NET → SonarQube, Fortify
   - JavaScript → ESLint security, Snyk

3. **Team size**:
   - Small (1-10): FREE tools достатньо
   - Medium (10-50): Managed services (Snyk, Checkmarx)
   - Large (50+): Enterprise з support

4. **Compliance-driven**:
   - PCI DSS → Checkmarx (має готові queries)
   - HIPAA → Custom rules (Semgrep)
   - GDPR → Data flow analysis (Contrast, CodeQL)

5. **Risk-based**:
   - Financial loss risk → Invest more (FinTech 96% SAST)
   - Regulatory fines → SAST focus (detect early)
   - Reputation damage → DAST focus (pre-production)

### Best practices:

✅ **DO**:
- Start з FREE tools (validate ROI)
- Integrate в CI/CD (automated)
- Train developers (reduce false positives)
- Combine SAST + DAST (defense-in-depth)

❌ **DON'T**:
- Buy expensive tools без POC
- Ignore false positives (налаштовуйте)
- Rely тільки на tools (потрібні також ручні перевірки)
- Forget SCA (dependencies = 70% vulns)

---

**Дата**: 23 січня 2026  
**Автор**: Security Engineering Team  
**Статус**: Approved
