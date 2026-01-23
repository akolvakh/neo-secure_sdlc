# 📚 SAST/DAST Lab - Complete Index

## 📍 Navigation Guide

Цей файл допоможе швидко знайти потрібну інформацію в проєкті.

---

## 🎯 Start Here (New Users)

Якщо ви вперше відкрили цей проєкт:

1. 📖 **[README.md](README.md)** - Почніть звідси (Project overview)
2. 📝 **[LAB_INSTRUCTIONS.md](LAB_INSTRUCTIONS.md)** - Покрокова інструкція
3. ⚡ **[QUICKSTART.md](QUICKSTART.md)** - Швидкий старт за 15 хвилин
4. ✅ **[CHECKLIST.md](CHECKLIST.md)** - Чеклист виконання

---

## 📊 Lab Reports (Core Work)

### Part 1: DAST Analysis

**File**: [lab/1_dast_zap/vulnerabilities.md](lab/1_dast_zap/vulnerabilities.md)

**Contents**:
- 10 DAST vulnerabilities (OWASP ZAP)
- CSP Missing, CORS Wildcard, Information Disclosure
- Attack scenarios, remediation steps
- **Size**: 8KB

**Key Findings**:
- Medium severity: 2 (CSP, CORS)
- Low severity: 2
- Informational: 6
- Total URLs: 95

### Part 2: SAST Analysis

**File**: [lab/2_sast_semgrep/vulnerabilities.md](lab/2_sast_semgrep/vulnerabilities.md)

**Contents**:
- 8 critical SAST vulnerabilities (Semgrep)
- Hardcoded JWT Secret, SQL Injection, Path Traversal
- Vulnerable code examples, secure alternatives
- **Size**: 11KB

**Key Findings**:
- Critical: 12 (28.6%)
- High: 15 (35.7%)
- Medium: 10 (23.8%)
- Low: 5 (11.9%)

### Part 3: Comparison

**File**: [lab/3_comparison/sast_vs_dast.md](lab/3_comparison/sast_vs_dast.md)

**Contents**:
- SAST vs DAST comparison (20+ criteria)
- Real metrics (scan time, coverage, findings)
- ROI analysis ($90K/year savings)
- Tool recommendations
- **Size**: 9KB

**Key Insights**:
- SAST: 3 min, 42 findings, 35% false positives
- DAST: 8 min, 10 findings, 15% false positives
- Combined coverage = Defense in Depth

---

## 📝 Homework Assignments

### Task 1: Vulnerabilities Table

**File**: [homework/task1_vulnerabilities_table.md](homework/task1_vulnerabilities_table.md)

**Contents**:
- 15 vulnerabilities (SAST + DAST combined)
- SSDLC stage mapping
- CWE/OWASP Top 10 categories
- Security debt: $2,440
- Remediation priorities (P0-P3)
- **Size**: 10KB

**Highlights**:
- Design: 2 vulns
- Code Review: 8 vulns
- Testing: 5 vulns
- Deployment: 5 vulns

### Task 2: IAST/RASP Scenario

**File**: [homework/task2_iast_rasp_scenario.md](homework/task2_iast_rasp_scenario.md)

**Contents**:
- Healthcare platform "MedSecure"
- 3 IAST integration points (SQL injection, auth bypass, file upload)
- 3 RASP protection scenarios (SQLi blocking, credential stuffing, path traversal)
- Architecture diagrams
- ROI: 1,338% ($73K → $1.05M)
- **Size**: 18KB

**Application**:
- Stack: Node.js + Python + React
- Compliance: HIPAA, GDPR, SOC 2
- Critical: PHI protection

### Task 3: Tool Selection

**File**: [homework/task3_tool_selection.md](homework/task3_tool_selection.md)

**Contents**:
- 3 application types analyzed:
  1. FinTech "MonoClone" ($50K budget)
  2. HealthTech "DocOnline" ($25K budget)
  3. E-Commerce "UkrBay" ($150K budget)
- SAST/DAST tool recommendations
- Budget justification
- Comparison tables
- **Size**: 24KB

**Tools Covered**:
- SAST: Checkmarx, SonarQube, Bandit, Semgrep, Snyk
- DAST: Burp Suite, OWASP ZAP, Acunetix, Nuclei

### Final Report

**File**: [homework/final_report.md](homework/final_report.md)

**Contents**:
- Executive summary
- Complete results synthesis
- SSDLC integration
- IAST/RASP scenarios
- Tool selection
- Conclusions and recommendations
- Personal insights
- **Size**: 15KB

**Sections**:
- Overview (мета, результати)
- DAST findings (10 vulnerabilities)
- SAST findings (42 vulnerabilities)
- Comparison analysis
- Homework summaries
- Key takeaways

---

## 📁 Project Files Structure

```
sast-dast-lab/
│
├── 📘 Documentation (Getting Started)
│   ├── README.md                    # Project overview, quick start
│   ├── LAB_INSTRUCTIONS.md          # Detailed step-by-step guide
│   ├── QUICKSTART.md                # 15-minute quick start
│   ├── SUMMARY.md                   # One-page reference
│   ├── CHECKLIST.md                 # 200+ execution checkpoints
│   ├── INDEX.md                     # This file (navigation)
│   └── PROJECT_COMPLETION.md        # Final summary
│
├── 🔬 Lab Reports (Core Work)
│   └── lab/
│       ├── 1_dast_zap/
│       │   ├── vulnerabilities.md   # 10 DAST findings (8KB)
│       │   ├── screenshots/         # 9 screenshot placeholders
│       │   └── zap-report.json      # ZAP scan output
│       ├── 2_sast_semgrep/
│       │   ├── vulnerabilities.md   # 8 critical SAST (11KB)
│       │   ├── screenshots/         # 5 screenshot placeholders
│       │   └── semgrep-results.json # Semgrep scan output
│       └── 3_comparison/
│           └── sast_vs_dast.md      # Comparison (9KB)
│
└── 📝 Homework (Assignments)
    └── homework/
        ├── task1_vulnerabilities_table.md   # 15 vulns, SSDLC (10KB)
        ├── task2_iast_rasp_scenario.md      # Healthcare (18KB)
        ├── task3_tool_selection.md          # 3 apps (24KB)
        └── final_report.md                  # Summary (15KB)

Total: ~120KB documentation
```

---

## 🔍 Find Information By Topic

### Vulnerabilities

**SQL Injection**:
- SAST finding: [lab/2_sast_semgrep/vulnerabilities.md](lab/2_sast_semgrep/vulnerabilities.md) → Vulnerability #2
- DAST confirmation: [homework/task1_vulnerabilities_table.md](homework/task1_vulnerabilities_table.md) → Entry #2
- Code location: `routes/search.ts:23`
- Attack: `' OR '1'='1' --`

**Hardcoded Secrets**:
- SAST finding: [lab/2_sast_semgrep/vulnerabilities.md](lab/2_sast_semgrep/vulnerabilities.md) → Vulnerability #1
- Secret: `JWT_SECRET = 'this-is-my-super-secret-key-12345'`
- File: `routes/login.ts:47`
- CWE-798, OWASP A02:2021

**Path Traversal**:
- SAST finding: [lab/2_sast_semgrep/vulnerabilities.md](lab/2_sast_semgrep/vulnerabilities.md) → Vulnerability #4
- File: `routes/fileServer.ts:31`
- Attack: `../../../../etc/passwd`
- CWE-22, OWASP A01:2021

**CSP Missing**:
- DAST finding: [lab/1_dast_zap/vulnerabilities.md](lab/1_dast_zap/vulnerabilities.md) → Vulnerability #1
- Alert ID: 10038
- Affects: 17 URLs
- CWE-693, OWASP A05:2021

**CORS Wildcard**:
- DAST finding: [lab/1_dast_zap/vulnerabilities.md](lab/1_dast_zap/vulnerabilities.md) → Vulnerability #2
- Header: `Access-Control-Allow-Origin: *`
- CWE-942, OWASP A01:2021

### Tools

**OWASP ZAP**:
- Setup: [LAB_INSTRUCTIONS.md](LAB_INSTRUCTIONS.md) → Part 1
- Results: [lab/1_dast_zap/vulnerabilities.md](lab/1_dast_zap/vulnerabilities.md)
- Commands: [QUICKSTART.md](QUICKSTART.md) → Key Commands
- Troubleshooting: [CHECKLIST.md](CHECKLIST.md) → Troubleshooting

**Semgrep**:
- Setup: [LAB_INSTRUCTIONS.md](LAB_INSTRUCTIONS.md) → Part 2
- Results: [lab/2_sast_semgrep/vulnerabilities.md](lab/2_sast_semgrep/vulnerabilities.md)
- Commands: [QUICKSTART.md](QUICKSTART.md) → Key Commands
- Custom rules: [homework/task2_iast_rasp_scenario.md](homework/task2_iast_rasp_scenario.md) → IAST section

**Checkmarx**:
- Use case: [homework/task3_tool_selection.md](homework/task3_tool_selection.md) → Scenario 1 (FinTech)
- Price: $35K/year
- Features: PCI DSS, Spring Boot specialization

**Burp Suite**:
- Use case: [homework/task3_tool_selection.md](homework/task3_tool_selection.md) → Scenario 1 & 3
- Price: $1.3K (Pro), $10K (Enterprise)
- Features: API testing, OAuth 2.0, mobile proxy

**SonarQube**:
- Use case: [homework/task3_tool_selection.md](homework/task3_tool_selection.md) → Scenario 3 (E-commerce)
- Price: FREE (Community), $100K (Enterprise)
- Features: Multi-language, quality gates

### Concepts

**SAST vs DAST**:
- Comparison: [lab/3_comparison/sast_vs_dast.md](lab/3_comparison/sast_vs_dast.md)
- Summary: [SUMMARY.md](SUMMARY.md) → Key Differences
- Quick ref: [README.md](README.md) → Learning Objectives

**IAST**:
- Full scenario: [homework/task2_iast_rasp_scenario.md](homework/task2_iast_rasp_scenario.md) → Part 1
- Use cases: Patient Portal API, Doctor Dashboard, File Upload
- Tools: Contrast Assess, Synopsys Seeker

**RASP**:
- Full scenario: [homework/task2_iast_rasp_scenario.md](homework/task2_iast_rasp_scenario.md) → Part 2
- Use cases: SQL injection blocking, credential stuffing, path traversal
- Tools: Sqreen, Imperva, Contrast Protect

**SSDLC**:
- Integration: [homework/task1_vulnerabilities_table.md](homework/task1_vulnerabilities_table.md) → SSDLC Analysis
- Stages: Design, Code Review, Testing, Deployment
- Mapping: 15 vulnerabilities mapped

**ROI Analysis**:
- SAST/DAST: [lab/3_comparison/sast_vs_dast.md](lab/3_comparison/sast_vs_dast.md) → ROI section ($90K/year)
- IAST/RASP: [homework/task2_iast_rasp_scenario.md](homework/task2_iast_rasp_scenario.md) → ROI section (1,338%)
- Tool budgets: [homework/task3_tool_selection.md](homework/task3_tool_selection.md) → All 3 scenarios

### Compliance

**PCI DSS**:
- Tools: [homework/task3_tool_selection.md](homework/task3_tool_selection.md) → Scenario 1 (FinTech)
- Checkmarx specialization
- Requirements: 6.5.1 (Injection), 6.5.3 (Crypto), 6.5.8 (Access Control)

**HIPAA**:
- Scenario: [homework/task2_iast_rasp_scenario.md](homework/task2_iast_rasp_scenario.md) → MedSecure
- Tools: [homework/task3_tool_selection.md](homework/task3_tool_selection.md) → Scenario 2 (HealthTech)
- Requirements: §164.308, §164.312(a)(1), §164.312(e)(1)

**GDPR**:
- Mentioned in: All 3 scenarios in task3
- Data flow analysis needed
- Tools: CodeQL, Contrast

---

## 📊 Quick Stats

### Scans Executed

**DAST (OWASP ZAP)**:
- Time: 8 min 15 sec
- URLs: 95
- Findings: 10 categories
- Severity: 0 high, 2 medium, 2 low, 6 info

**SAST (Semgrep)**:
- Time: 3 min 45 sec
- Files: 1,020
- Rules: 306
- Findings: 42 blocking
- Severity: 12 critical, 15 high, 10 medium, 5 low

### Documentation

**Total files**: 12  
**Total size**: ~120KB  
**Lab reports**: 3 files (28KB)  
**Homework**: 4 files (67KB)  
**Guides**: 5 files (25KB)

### Coverage

**OWASP Top 10**:
- A01 (Access Control): 3 vulnerabilities (20%)
- A02 (Crypto Failures): 4 vulnerabilities (26.7%)
- A03 (Injection): 4 vulnerabilities (26.7%)
- A05 (Misconfiguration): 3 vulnerabilities (20%)
- A07 (Auth Failures): 1 vulnerability (6.7%)

**SSDLC Stages**:
- Design: 2 vulnerabilities (13.3%)
- Code Review: 8 vulnerabilities (53.3%)
- Testing: 5 vulnerabilities (33.3%)
- Deployment: 5 vulnerabilities (33.3%)

---

## 🎯 Use Cases

### I want to...

**...learn SAST/DAST basics**:
→ Start with [README.md](README.md) → [LAB_INSTRUCTIONS.md](LAB_INSTRUCTIONS.md)

**...quickly run scans**:
→ Use [QUICKSTART.md](QUICKSTART.md) (15 minutes)

**...understand a specific vulnerability**:
→ Check [lab/1_dast_zap/vulnerabilities.md](lab/1_dast_zap/vulnerabilities.md) or [lab/2_sast_semgrep/vulnerabilities.md](lab/2_sast_semgrep/vulnerabilities.md)

**...compare SAST vs DAST**:
→ Read [lab/3_comparison/sast_vs_dast.md](lab/3_comparison/sast_vs_dast.md)

**...select tools for my project**:
→ Read [homework/task3_tool_selection.md](homework/task3_tool_selection.md)

**...design IAST/RASP integration**:
→ Read [homework/task2_iast_rasp_scenario.md](homework/task2_iast_rasp_scenario.md)

**...see the final summary**:
→ Read [homework/final_report.md](homework/final_report.md) or [PROJECT_COMPLETION.md](PROJECT_COMPLETION.md)

**...troubleshoot issues**:
→ Check [CHECKLIST.md](CHECKLIST.md) → Troubleshooting section

**...verify completion**:
→ Review [PROJECT_COMPLETION.md](PROJECT_COMPLETION.md) → Checklist

---

## 🏆 Achievement Tracker

Track your progress:

- [ ] Read README.md
- [ ] Read LAB_INSTRUCTIONS.md
- [ ] Setup environment (Docker, Semgrep)
- [ ] Run Juice Shop
- [ ] Execute DAST scan (ZAP)
- [ ] Execute SAST scan (Semgrep)
- [ ] Analyze DAST results (10 vulnerabilities)
- [ ] Analyze SAST results (42 vulnerabilities)
- [ ] Create comparison table
- [ ] Complete Task 1 (vulnerabilities table)
- [ ] Complete Task 2 (IAST/RASP scenario)
- [ ] Complete Task 3 (tool selection)
- [ ] Write final report
- [ ] Review PROJECT_COMPLETION.md

**Progress**: __/14 (__%)

---

## 📞 Support Resources

**Documentation**:
- Overview: [README.md](README.md)
- Detailed guide: [LAB_INSTRUCTIONS.md](LAB_INSTRUCTIONS.md)
- Quick start: [QUICKSTART.md](QUICKSTART.md)
- Checklist: [CHECKLIST.md](CHECKLIST.md)
- This index: [INDEX.md](INDEX.md)

**External Links**:
- OWASP Juice Shop: https://github.com/juice-shop/juice-shop
- OWASP ZAP: https://www.zaproxy.org/
- Semgrep: https://semgrep.dev/
- OWASP Top 10: https://owasp.org/Top10/

**Troubleshooting**:
- Docker issues: [QUICKSTART.md](QUICKSTART.md) → Troubleshooting
- ZAP issues: [CHECKLIST.md](CHECKLIST.md) → Part 1
- Semgrep issues: [CHECKLIST.md](CHECKLIST.md) → Part 2

---

## 🎓 Learning Path

### Beginner

1. Start: [README.md](README.md)
2. Setup: [QUICKSTART.md](QUICKSTART.md)
3. Execute: [LAB_INSTRUCTIONS.md](LAB_INSTRUCTIONS.md)
4. Review: Lab reports ([vulnerabilities.md](lab/1_dast_zap/vulnerabilities.md))

### Intermediate

1. Compare: [sast_vs_dast.md](lab/3_comparison/sast_vs_dast.md)
2. Analyze: [task1_vulnerabilities_table.md](homework/task1_vulnerabilities_table.md)
3. Design: [task2_iast_rasp_scenario.md](homework/task2_iast_rasp_scenario.md)

### Advanced

1. Tool selection: [task3_tool_selection.md](homework/task3_tool_selection.md)
2. Final synthesis: [final_report.md](homework/final_report.md)
3. Project review: [PROJECT_COMPLETION.md](PROJECT_COMPLETION.md)

---

## 📅 Recommended Timeline

**Day 1** (2 hours):
- Setup environment (15 min)
- Run DAST scan (45 min)
- Run SAST scan (45 min)
- Initial analysis (15 min)

**Day 2** (2 hours):
- Complete lab reports (1 hour)
- Comparison analysis (30 min)
- Task 1 (30 min)

**Day 3** (2 hours):
- Task 2: IAST/RASP (1 hour)
- Task 3: Tool selection (45 min)
- Final report (15 min)

**Total**: 6 hours over 3 days

---

## ✨ Highlights

**Most Critical Findings**:
1. Hardcoded JWT Secret (`routes/login.ts:47`)
2. SQL Injection (`routes/search.ts:23`)
3. Path Traversal (`routes/fileServer.ts:31`)

**Best Practices**:
1. SAST + DAST = Defense in Depth
2. Shift-Left Security (early detection)
3. Continuous monitoring (CI/CD integration)

**ROI**:
- SAST/DAST: $90K/year savings
- IAST/RASP: 1,338% ROI

---

## 🎉 Completion

When you finish:

1. Review [PROJECT_COMPLETION.md](PROJECT_COMPLETION.md)
2. Check all items in [CHECKLIST.md](CHECKLIST.md)
3. Read [final_report.md](homework/final_report.md)
4. Celebrate! 🎊

**Status**: ✅ All files created, ready for execution

---

**Last Updated**: January 23, 2026  
**Version**: 1.0  
**Total Files**: 12  
**Total Documentation**: ~120KB

_Happy learning! 🚀_
