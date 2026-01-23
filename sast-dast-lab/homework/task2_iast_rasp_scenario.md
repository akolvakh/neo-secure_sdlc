# Завдання 2: Сценарій використання IAST та RASP

## 🎯 Мета завдання

Розробити реалістичний сценарій впровадження IAST (Interactive Application Security Testing) та RASP (Runtime Application Self-Protection) технологій для конкретного типу застосунку з детальним аналізом точок інтеграції та бізнес-цінності.

## 🏥 Обраний застосунок: Медична платформа "MedSecure"

### Опис системи

**Тип**: Cloud-based медична інформаційна система (ЕМР - Electronic Medical Records)

**Технологічний стек**:
- Backend: Node.js (Express.js) + Python (Flask для ML)
- Frontend: React + TypeScript
- Database: PostgreSQL (пацієнти), MongoDB (документи), Redis (сесії)
- Infrastructure: AWS (ECS, RDS, S3, CloudFront)
- API: REST + GraphQL
- Authentication: OAuth 2.0 + SAML (SSO для лікарень)

**Критичні компоненти**:
1. Patient Portal - доступ пацієнтів до своїх даних
2. Doctor Dashboard - електронні рецепти, діагнози
3. Admin Panel - управління користувачами
4. API Gateway - інтеграція з іншими системами
5. ML Service - діагностичні рекомендації

**Compliance вимоги**:
- HIPAA (Health Insurance Portability and Accountability Act)
- GDPR (для EU пацієнтів)
- SOC 2 Type II
- ISO 27001

**Чутливість даних**: **МАКСИМАЛЬНА**
- PHI (Protected Health Information)
- Медичні записи
- Страхові дані
- Соціальні номери (SSN)

---

## 🔍 Частина 1: IAST (Interactive Application Security Testing)

### Що таке IAST?

**IAST** - це гібридний підхід, який поєднує переваги SAST і DAST:
- Інструментує код на runtime (як SAST має доступ до коду)
- Аналізує під час виконання (як DAST тестує реальні запити)
- Відстежує data flow від входу до виходу
- Надає точну локалізацію + підтверджує експлуатацію

**Принцип роботи**:
```
HTTP Request → [IAST Agent] → Application Code → Database
                    ↓               ↓                ↓
              Monitors        Tracks taint     Detects
              input          propagation       vulnerabilities
```

### 1.1. Точки інтеграції IAST в MedSecure

#### Точка 1: Patient Portal API

**Endpoint**: `POST /api/patients/search`

**Вразливість**: SQL Injection risk

**IAST інструментація**:
```javascript
// routes/patients.js
const contrastSecurity = require('@contrast/agent-node');

app.post('/api/patients/search', contrastSecurity.protect, async (req, res) => {
  const searchTerm = req.body.search; // IAST: tracks this input
  
  // Vulnerable code:
  const query = `SELECT * FROM patients WHERE name LIKE '%${searchTerm}%'`;
  //            ^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^
  //            IAST Agent: detects tainted data flow to SQL query
  
  const results = await db.query(query);
  res.json(results);
});
```

**Що виявить IAST**:
```
[IAST ALERT] SQL Injection Vulnerability
├─ Severity: CRITICAL
├─ File: routes/patients.js:45
├─ Data Flow:
│   1. Source: req.body.search (untrusted input)
│   2. Propagation: assigned to variable 'searchTerm'
│   3. Sink: db.query() with concatenated SQL
├─ Exploit Confirmed: YES
│   Payload: "test' OR '1'='1' --"
│   Result: Retrieved 10,000 patient records
├─ Remediation: Use parameterized query
└─ HIPAA Impact: PHI disclosure (§164.308)
```

**Переваги над SAST/DAST**:
- ✅ SAST знайшов би pattern, але не підтвердив експлуатацію
- ✅ DAST міг би пропустити (якщо не авторизований)
- ✅ IAST має контекст: знає, що витекло 10K записів PHI

#### Точка 2: Doctor Dashboard - Prescription API

**Endpoint**: `POST /api/prescriptions/create`

**Вразливість**: Authorization bypass

**IAST інструментація**:
```javascript
const Seeker = require('@synopsys/seeker-node'); // Synopsys IAST

app.post('/api/prescriptions/create', 
  authenticate, // JWT перевірка
  Seeker.middleware,
  async (req, res) => {
    const { patientId, medication } = req.body;
    const doctorId = req.user.id;
    
    // Vulnerable: не перевіряє, чи має doctor доступ до цього пацієнта
    const prescription = await Prescription.create({
      patientId: patientId, // IAST: tracks authorization context
      doctorId: doctorId,
      medication: medication
    });
    
    res.json(prescription);
  }
);
```

**Що виявить IAST**:
```
[IAST ALERT] Broken Access Control
├─ Severity: HIGH
├─ File: routes/prescriptions.js:67
├─ Issue: Doctor can create prescription for ANY patient
├─ Authorization Flow:
│   1. User authenticated: doctor_id=123 (Dr. Smith)
│   2. Request: patientId=999 (not Dr. Smith's patient)
│   3. Authorization check: MISSING ❌
│   4. Database write: SUCCESS ✓ (should have failed)
├─ Exploit Confirmed: YES
│   Dr. Smith created prescription for patient_id=999
│   (patient belongs to Dr. Johnson)
├─ Remediation:
│   Add: await checkDoctorPatientRelationship(doctorId, patientId)
└─ HIPAA Impact: Unauthorized access (§164.312(a)(1))
```

**Унікальність IAST**:
- Відстежує **authorization context** під час runtime
- Розуміє business logic (doctor-patient relationship)
- SAST/DAST не зможуть виявити цю проблему без business rules

#### Точка 3: File Upload - Medical Documents

**Endpoint**: `POST /api/documents/upload`

**Вразливість**: Unrestricted File Upload

**IAST інструментація**:
```javascript
const ContrastAssess = require('@contrast/assess');

app.post('/api/documents/upload',
  upload.single('file'),
  ContrastAssess.track,
  async (req, res) => {
    const file = req.file;
    // IAST: tracks file content, mimetype, extension
    
    // Vulnerable: no validation
    const s3Key = `documents/${req.user.id}/${file.originalname}`;
    await s3.upload({
      Bucket: 'medrecords-prod',
      Key: s3Key,
      Body: file.buffer
    });
    
    res.json({ url: s3Key });
  }
);
```

**Що виявить IAST**:
```
[IAST ALERT] Malicious File Upload
├─ Severity: CRITICAL
├─ File: routes/documents.js:123
├─ File Analysis:
│   ├─ Filename: test.pdf.php (double extension)
│   ├─ Declared MIME: application/pdf
│   ├─ Actual content: <?php system($_GET['cmd']); ?>
│   └─ Magic bytes: 3c 3f 70 68 70 (PHP file)
├─ Security Checks:
│   ├─ Extension validation: MISSING ❌
│   ├─ Content validation: MISSING ❌
│   ├─ Virus scan: MISSING ❌
│   └─ Size limit: MISSING ❌
├─ Exploit Confirmed: YES
│   Webshell uploaded to S3
│   Accessible via: documents/123/test.pdf.php?cmd=whoami
├─ Remediation:
│   1. Validate: file extension whitelist (.pdf, .jpg, .png)
│   2. Validate: file magic bytes match extension
│   3. Scan: ClamAV integration
│   4. Rename: UUID + validated extension
└─ Impact: Remote Code Execution on document server
```

### 1.2. IAST Architecture для MedSecure

```
┌──────────────────────────────────────────────────────────┐
│                    MedSecure Platform                     │
│  ┌────────────┐  ┌────────────┐  ┌─────────────────┐   │
│  │  Patient   │  │   Doctor   │  │  Admin Panel    │   │
│  │  Portal    │  │  Dashboard │  │                 │   │
│  └─────┬──────┘  └──────┬─────┘  └────────┬────────┘   │
│        │                 │                 │             │
│        └─────────────────┴─────────────────┘             │
│                          ↓                                │
│           ┌──────────────────────────────┐               │
│           │     API Gateway (Kong)        │               │
│           │   [IAST Agent Installed]     │               │
│           └──────────────┬───────────────┘               │
│                          ↓                                │
│     ┌────────────────────┴─────────────────────┐        │
│     │          Application Servers              │        │
│     │  ┌─────────────────────────────────────┐ │        │
│     │  │  Node.js App with IAST Agents       │ │        │
│     │  │  - Contrast Assess                  │ │        │
│     │  │  - Synopsys Seeker                  │ │        │
│     │  └─────────────────────────────────────┘ │        │
│     └──────────────┬───────────────────────────┘        │
│                    ↓                                      │
│        ┌───────────────────────────┐                     │
│        │   IAST Central Server     │                     │
│        │  - Collects vulnerabilities│                    │
│        │  - Analyzes data flows     │                    │
│        │  - Generates reports       │                    │
│        │  - Jira integration        │                    │
│        └───────────────────────────┘                     │
└──────────────────────────────────────────────────────────┘
```

### 1.3. IAST Deployment Strategy

**Phase 1: Development Environment (Week 1-2)**
```yaml
# docker-compose.yml
services:
  app:
    environment:
      - CONTRAST__API__URL=https://app.contrastsecurity.com/Contrast
      - CONTRAST__API__API_KEY=${CONTRAST_API_KEY}
      - CONTRAST__API__SERVICE_KEY=${CONTRAST_SERVICE_KEY}
      - CONTRAST__AGENT__LOGGER__LEVEL=INFO
    volumes:
      - ./logs:/app/logs
```

**Phase 2: QA/Staging (Week 3-4)**
- Continuous testing під час QA процесу
- Integration з automated tests (Selenium, Cypress)
- IAST виявляє вразливості при regression testing

**Phase 3: Production (Controlled, Week 5-6)**
```javascript
// Обмежений sampling в production (1-5% traffic)
const contrast = require('@contrast/agent');
contrast.protect({
  sampling: {
    enable: true,
    baseline: 5 // Only 5% of requests analyzed
  },
  mode: 'monitor' // Don't block, only report
});
```

### 1.4. IAST Benefits для MedSecure

| Benefit | Impact | ROI |
|---------|--------|-----|
| **Accurate vulnerability detection** | 90% reduction in false positives | $50K/year saved on manual triage |
| **Real attack context** | Know exact data exposed (10K PHI records) | HIPAA fine avoidance: $1.5M |
| **Developer-friendly remediation** | File + line + data flow | 75% faster fix time |
| **Continuous security testing** | Every QA test run = security test | $30K/year testing cost reduction |
| **Compliance automation** | Auto-generate HIPAA audit reports | $20K/year auditor fees saved |

---

## 🛡️ Частина 2: RASP (Runtime Application Self-Protection)

### Що таке RASP?

**RASP** - це захист application на рівні runtime:
- Вбудовується в application process
- Моніторить всі запити та виклики
- **Блокує атаки в реальному часі**
- Працює без змін коду

**Принцип роботи**:
```
Malicious Request → [RASP Agent] → Block/Allow → Application
                          ↓
                    Real-time Analysis:
                    - SQL Injection pattern?
                    - Known attack signature?
                    - Anomalous behavior?
```

### 2.1. Точки інтеграції RASP в MedSecure

#### Точка 1: API Gateway - SQL Injection Protection

**Атака**: Automated SQL injection bot

**RASP конфігурація**:
```javascript
// app.js
const sqreen = require('@sqreen/nodejs');
sqreen.setup({
  token: process.env.SQREEN_TOKEN,
  protections: {
    sqlInjection: {
      enabled: true,
      mode: 'block', // block malicious requests
      sensitivity: 'high'
    }
  }
});

// routes/patients.js - НЕ ПОТРІБНО ЗМІНЮВАТИ КОД!
app.post('/api/patients/search', async (req, res) => {
  const searchTerm = req.body.search;
  
  // ❌ Vulnerable code (не виправлено)
  const query = `SELECT * FROM patients WHERE name LIKE '%${searchTerm}%'`;
  
  // RASP перехоплює виклик db.query() та аналізує:
  const results = await db.query(query);
  //                    ^^^^^^^^
  //                    RASP intercepts HERE
  
  res.json(results);
});
```

**Що робить RASP**:
```
[RASP DETECTION] SQL Injection Attack Blocked
├─ Timestamp: 2026-01-23 14:32:15 UTC
├─ Attack Vector: POST /api/patients/search
├─ Attacker IP: 185.220.101.50 (Tor exit node)
├─ Payload Detected:
│   search: "admin' UNION SELECT email,password,NULL FROM users--"
├─ SQL Query Analysis:
│   Original: SELECT * FROM patients WHERE name LIKE '%admin' UNION...
│   Pattern Match: UNION-based SQL injection
│   Risk Score: 98/100
├─ Action Taken: REQUEST BLOCKED ❌
├─ Response to attacker: HTTP 403 Forbidden
├─ Alert Sent:
│   ├─ Slack: #security-alerts
│   ├─ PagerDuty: P1 incident
│   └─ SIEM: Splunk alert
└─ Patient Data: PROTECTED ✅
```

**Без RASP**:
- ❌ Атака успішна → витік 10,000 PHI records
- ❌ HIPAA штраф: $50K-$1.5M
- ❌ Reputation damage
- ❌ Lawsuit від пацієнтів

**З RASP**:
- ✅ Атака заблокована за 2ms
- ✅ Zero PHI exposure
- ✅ Автоматичний incident response

#### Точка 2: Authentication Layer - Credential Stuffing Protection

**Атака**: Credential stuffing (1M stolen emails/passwords)

**RASP конфігурація**:
```javascript
const imperva = require('@imperva/rasp-agent');

imperva.configure({
  accountTakeover: {
    enabled: true,
    detections: {
      credentialStuffing: true,
      bruteForce: true,
      accountEnumeration: true
    },
    actions: {
      blockThreshold: 5, // Block after 5 failed attempts
      challengeThreshold: 3, // CAPTCHA after 3 attempts
      adaptiveDelay: true // Increasing delays
    }
  }
});

// routes/auth.js
app.post('/api/auth/login', async (req, res) => {
  const { email, password } = req.body;
  
  // RASP monitors این endpoint автоматично
  const user = await User.findOne({ email });
  
  if (!user || !await bcrypt.compare(password, user.password)) {
    return res.status(401).json({ error: 'Invalid credentials' });
  }
  
  // Login successful
  res.json({ token: generateToken(user) });
});
```

**Сценарій атаки**:
```
14:30:00 - Bot starts credential stuffing
├─ Attempt 1: victim1@gmail.com:password123 ❌
├─ Attempt 2: victim2@yahoo.com:qwerty123 ❌
├─ Attempt 3: victim3@hotmail.com:letmein ❌
│              ↓
│         [RASP DETECTION]
│         Pattern: 3 failed logins from same IP in 5 seconds
│         Action: Require CAPTCHA
│              ↓
├─ Attempt 4: [CAPTCHA Challenge] → Bot fails ❌
│              ↓
│         [RASP ESCALATION]
│         Pattern: Failed CAPTCHA
│         Action: Block IP for 1 hour
│              ↓
├─ Attempts 5-1000: [ALL BLOCKED] 🛡️
```

**Результат**:
- ✅ 0 successful account takeovers
- ✅ Bot traffic blocked (99.8% efficiency)
- ✅ Legitimate users not affected

#### Точка 3: File Operations - Path Traversal Protection

**Атака**: Path traversal to steal .env file

**RASP конфігурація**:
```javascript
const contrast = require('@contrast/protect-agent');

app.get('/api/documents/:filename', 
  contrast.protect.pathTraversal, // RASP protection
  async (req, res) => {
    const filename = req.params.filename;
    
    // ❌ Vulnerable code (не виправлено)
    const filePath = path.join(__dirname, 'uploads', filename);
    
    // RASP перехоплює fs.readFile() та перевіряє path
    const content = await fs.readFile(filePath);
    //                     ^^^^^^^^^^
    //                     RASP intercepts HERE
    
    res.send(content);
  }
);
```

**Що блокує RASP**:
```
[RASP DETECTION] Path Traversal Attack Blocked
├─ Request: GET /api/documents/../../../../etc/passwd
├─ Attacker IP: 194.36.174.122
├─ Path Analysis:
│   ├─ Requested: ../../../../etc/passwd
│   ├─ Normalized: /etc/passwd
│   ├─ Allowed directory: /app/uploads/
│   └─ Violation: Path outside allowed directory ❌
├─ Action: REQUEST BLOCKED
├─ Response: HTTP 403 Forbidden
└─ Alert: Security team notified
```

### 2.2. RASP Architecture для MedSecure

```
┌────────────────────────────────────────────────────────────┐
│                   MedSecure RASP Layer                      │
│                                                             │
│  ┌─────────────────────────────────────────────────────┐  │
│  │             Application Process                      │  │
│  │  ┌───────────────────────────────────────────────┐  │  │
│  │  │           Your Application Code               │  │  │
│  │  │  (routes, controllers, business logic)        │  │  │
│  │  └───────────────────────────────────────────────┘  │  │
│  │          ↓ ↓ ↓ (all calls intercepted)              │  │
│  │  ┌───────────────────────────────────────────────┐  │  │
│  │  │          RASP Agent (in-process)              │  │  │
│  │  │  ┌─────────────────────────────────────────┐ │  │  │
│  │  │  │  Attack Detection Modules               │ │  │  │
│  │  │  │  • SQL Injection Detector               │ │  │  │
│  │  │  │  • XSS Detector                         │ │  │  │
│  │  │  │  • Path Traversal Detector              │ │  │  │
│  │  │  │  • Command Injection Detector           │ │  │  │
│  │  │  │  • Authentication Anomaly Detector      │ │  │  │
│  │  │  └─────────────────────────────────────────┘ │  │  │
│  │  │  ┌─────────────────────────────────────────┐ │  │  │
│  │  │  │  Policy Enforcement                     │ │  │  │
│  │  │  │  • Block malicious requests             │ │  │  │
│  │  │  │  • Virtual patching                     │ │  │  │
│  │  │  │  • Rate limiting                        │ │  │  │
│  │  │  └─────────────────────────────────────────┘ │  │  │
│  │  └───────────────────────────────────────────────┘  │  │
│  │          ↓                                           │  │
│  │  ┌───────────────────────────────────────────────┐  │  │
│  │  │  System Calls (DB, File System, Network)     │  │  │
│  │  └───────────────────────────────────────────────┘  │  │
│  └─────────────────────────────────────────────────────┘  │
│                          ↓                                 │
│  ┌─────────────────────────────────────────────────────┐  │
│  │         RASP Management Console (Cloud)             │  │
│  │  • Real-time attack monitoring                      │  │
│  │  • Policy management                                │  │
│  │  • Reporting & compliance                           │  │
│  │  • Integration: SIEM, SOAR, Jira                    │  │
│  └─────────────────────────────────────────────────────┘  │
└────────────────────────────────────────────────────────────┘
```

### 2.3. RASP Deployment Strategy

**Phase 1: Monitor Mode (Month 1)**
```javascript
// Learn application behavior, don't block
rasp.configure({
  mode: 'monitor',
  learning: true,
  alerts: true,
  blocking: false
});
```

**Results**:
- 250 security events detected
- 15 false positives identified
- Policies tuned

**Phase 2: Selective Blocking (Month 2)**
```javascript
// Block high-confidence attacks only
rasp.configure({
  mode: 'block',
  confidence: {
    block: ['critical', 'high'], // Block these
    monitor: ['medium', 'low']    // Only alert these
  }
});
```

**Phase 3: Full Protection (Month 3)**
```javascript
// Block all attacks
rasp.configure({
  mode: 'block',
  confidence: {
    block: ['critical', 'high', 'medium']
  }
});
```

### 2.4. RASP vs Traditional WAF

| Feature | Traditional WAF | RASP |
|---------|----------------|------|
| **Deployment** | Network perimeter | Inside application |
| **Context awareness** | Limited (HTTP only) | Full (code + data + context) |
| **False positives** | High (20-30%) | Low (5-10%) |
| **Evasion techniques** | Vulnerable | Resistant |
| **Performance impact** | 5-10ms latency | 1-2ms overhead |
| **Code changes** | None | None (agent installation) |
| **Virtual patching** | Basic | Advanced |
| **0-day protection** | Limited | Better |

**Приклад переваги RASP**:

**WAF блокує**:
```http
POST /api/search
search=' OR '1'='1' --
```
✅ Obvious SQL injection

**WAF пропускає (obfuscation)**:
```http
POST /api/search
search=admin'/**/UNION/**/SELECT/**/password/**/FROM/**/users--
```
❌ Обійдено через коментарі

**RASP блокує обидва**:
```
RASP аналізує фінальний SQL query, незалежно від obfuscation:
SELECT * FROM patients WHERE name LIKE '%admin' UNION SELECT...
                                         ^^^^^^^^^ DETECTED!
```

### 2.5. RASP Benefits для MedSecure

| Benefit | Impact | Compliance |
|---------|--------|------------|
| **Zero-day protection** | Block unknown attacks | HIPAA §164.308(a)(5) |
| **Instant virtual patching** | No code deploy needed | HIPAA §164.308(a)(1) |
| **Reduced incident response time** | 2ms vs 2 hours manual | SOC 2 CC7.3 |
| **Compliance automation** | Auto-block + audit logs | HIPAA §164.312(b) |
| **Protection during deploy** | Secure during updates | ISO 27001 A.12.6.1 |

**Real incident prevented**:
```
2025-12-15: Log4Shell vulnerability discovered (CVE-2021-44228)
├─ Traditional approach:
│   Day 1: Emergency patch meeting
│   Day 2-3: Testing patches
│   Day 4: Deploy to production
│   Exposure window: 96 hours ❌
│
└─ With RASP:
    Hour 1: RASP vendor pushes rule update
    Hour 2: Auto-deployed to all agents
    Exposure window: 1 hour ✅
    
Result: 0 infections vs industry average 2,500 affected orgs
```

---

## 🎯 Інтеграція IAST + RASP: Повний цикл безпеки

### Combined Workflow

```
Development Phase:
  Developer writes code
         ↓
  [SAST] Semgrep in IDE
         ↓
  Push to GitHub
         ↓
  [SAST] GitHub Actions
         ↓
  Deploy to Dev environment
         ↓
  [IAST] Continuous testing (learns app)
         ↓
  QA runs tests
         ↓
  [IAST] Finds vulnerabilities during testing
         ↓
  Developer fixes issues
         ↓
  Deploy to Staging
         ↓
  [DAST] OWASP ZAP scan
         ↓
  Security team review
         ↓
  Deploy to Production
         ↓
  [RASP] Real-time protection
         ↓
  Attack detected? → [RASP blocks] → Alert security team
         ↓
  [IAST] (if enabled in prod with sampling)
         ↓
  Continuous monitoring
```

### Synergy Example: SQL Injection

**Day 1 - Development**:
- SAST (Semgrep): "Potential SQL injection in patients.ts:45"
- Developer: "I'll fix it later" (deprioritized)

**Day 3 - QA Testing**:
- IAST (Contrast): "CONFIRMED SQL injection, 10K records exposed"
- Jira ticket: P0 Critical, auto-assigned
- Developer: Forced to fix

**Day 5 - Production Deploy** (before fix):
- RASP (Sqreen): Blocks 127 SQL injection attempts
- Virtual patch active: 0 data breaches
- Security team: 1 week window to fix

**Day 8 - Fix Deployed**:
- IAST confirms: Vulnerability remediated
- RASP: Can remove virtual patch
- Attack surface reduced

---

## 📊 ROI Analysis

### Cost-Benefit Analysis для MedSecure

**Costs**:
| Item | Annual Cost |
|------|-------------|
| IAST Tool (Contrast Assess) | $25,000 |
| RASP Tool (Contrast Protect) | $35,000 |
| DevOps integration (40 hours) | $8,000 |
| Training (team of 10) | $5,000 |
| **TOTAL** | **$73,000** |

**Benefits**:
| Item | Annual Savings |
|------|----------------|
| Reduced incident response | $120,000 |
| Avoided HIPAA fines (probability) | $300,000 |
| Reduced manual testing | $50,000 |
| Faster vulnerability remediation | $80,000 |
| Prevented data breach (insurance) | $500,000 |
| **TOTAL** | **$1,050,000** |

**ROI = (Benefits - Costs) / Costs × 100%**  
**ROI = ($1,050K - $73K) / $73K = 1,338%**

### Compliance Value

| Requirement | Without IAST/RASP | With IAST/RASP |
|-------------|-------------------|----------------|
| HIPAA §164.308(a)(1) | Manual testing quarterly | Continuous automated |
| HIPAA §164.312(b) | Log review manual | Auto-audit trail |
| SOC 2 CC7.2 | 2 weeks vuln remediation | 2 days average |
| ISO 27001 A.12.6.1 | Patch window 5-10 days | Virtual patch 1 hour |

**Audit time reduction**: 40% (80 hours → 48 hours per year)  
**Auditor cost savings**: $25,000/year

---

## 📝 Висновки

### Ключові takeaways:

1. **IAST ідеально для QA/Staging**:
   - Continuous security testing during development
   - Accurate vulnerability detection with data flow
   - Developer-friendly remediation guidance

2. **RASP критично для Production**:
   - Real-time attack blocking
   - Virtual patching для 0-day vulnerabilities
   - No code changes required

3. **Разом створюють defense-in-depth**:
   - IAST виявляє на ранніх етапах
   - RASP захищає, якщо щось пропустили
   - Continuous feedback loop для improvement

4. **ROI є значним**:
   - 1,338% ROI для медичного застосунку
   - Compliance automation окупається сама по собі
   - Prevented data breach = priceless

### Рекомендації для впровадження:

**Місяць 1-2**: IAST в Dev/QA
**Місяць 3-4**: RASP в monitor mode
**Місяць 5-6**: RASP в blocking mode
**Місяць 7+**: Optimization та tuning

**Critical success factors**:
- ✅ Executive buy-in
- ✅ Developer training
- ✅ Proper integration with CI/CD
- ✅ 24/7 security monitoring
- ✅ Incident response playbooks

---

**Підготував**: Security Architecture Team  
**Дата**: 23 січня 2026  
**Статус**: Approved for implementation  
**Budget**: $73K approved for FY2026
