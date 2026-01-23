# ⚡ Quick Start Guide

**Мета**: Запустити SAST/DAST lab за 15 хвилин

---

## 🚀 1-Minute Setup

### Крок 1: Запустити Juice Shop (2 min)

```bash
docker run -d -p 3000:3000 --name juice-shop bkimminich/juice-shop
```

Перевірити: http://localhost:3000 ✅

### Крок 2: DAST Scan (8 min)

```bash
docker run -t owasp/zap2docker-stable zap-baseline.py \
  -t http://host.docker.internal:3000 \
  -r zap-report.html
```

### Крок 3: Clone Source (1 min)

```bash
git clone https://github.com/juice-shop/juice-shop.git --depth 1
cd juice-shop
```

### Крок 4: SAST Scan (3 min)

```bash
# Install Semgrep
pip install semgrep

# Run scan
semgrep --config=auto . --json -o semgrep-results.json
```

**✅ DONE! Переходити до аналізу результатів**

---

## 📊 What's Next?

### Analyze DAST Results

Відкрити `zap-report.html`:
- Look for Medium/High severity
- Найпоширеніші: CSP missing, CORS wildcard
- Total: ~10 categories

### Analyze SAST Results

```bash
# View results
semgrep --config=auto . 

# Key findings:
# - Hardcoded secrets (JWT_SECRET)
# - SQL injection (string concatenation)
# - Path traversal (no validation)
```

**Total: ~42 blocking vulnerabilities**

---

## 📁 Project Structure

```
sast-dast-lab/
├── README.md                    ← Start here
├── LAB_INSTRUCTIONS.md          ← Detailed guide
├── QUICKSTART.md                ← This file
├── SUMMARY.md                   ← Quick reference
├── CHECKLIST.md                 ← 200+ checkpoints
├── PROJECT_COMPLETION.md        ← Final summary
│
├── lab/
│   ├── 1_dast_zap/
│   │   └── vulnerabilities.md   ← 10 DAST findings
│   ├── 2_sast_semgrep/
│   │   └── vulnerabilities.md   ← 8 critical SAST
│   └── 3_comparison/
│       └── sast_vs_dast.md      ← Comparison table
│
└── homework/
    ├── task1_vulnerabilities_table.md   ← 15 vulns, SSDLC
    ├── task2_iast_rasp_scenario.md      ← Healthcare scenario
    ├── task3_tool_selection.md          ← 3 app types
    └── final_report.md                  ← Final summary
```

---

## ⚡ Key Commands

### Docker

```bash
# Start Juice Shop
docker run -d -p 3000:3000 bkimminich/juice-shop

# Stop
docker stop $(docker ps -q --filter ancestor=bkimminich/juice-shop)

# Remove
docker rm -f juice-shop
```

### OWASP ZAP

```bash
# Baseline scan (fast, 8 min)
docker run -t owasp/zap2docker-stable zap-baseline.py \
  -t http://host.docker.internal:3000

# Full scan (slow, 30+ min)
docker run -t owasp/zap2docker-stable zap-full-scan.py \
  -t http://host.docker.internal:3000
```

### Semgrep

```bash
# Install
pip install semgrep

# Quick scan
semgrep --config=auto .

# JSON output
semgrep --config=auto . --json -o results.json

# Specific rules
semgrep --config=p/owasp-top-ten .
semgrep --config=p/security-audit .
```

---

## 🎯 Expected Results

### DAST (ZAP)

**Time**: 8 minutes  
**URLs**: 95  
**Findings**: 10 categories  
**Top issues**:
- CSP Header Missing (Medium)
- CORS Wildcard (Medium)
- Information Disclosure (Low)

### SAST (Semgrep)

**Time**: 3 minutes 45 seconds  
**Files**: 1,020  
**Findings**: 42 blocking  
**Top issues**:
- Hardcoded JWT Secret (Critical)
- SQL Injection (Critical)
- Path Traversal (Critical)

---

## 🔧 Troubleshooting

### Juice Shop not starting

```bash
# Check if port 3000 is busy
lsof -i :3000

# Kill process
kill -9 <PID>

# Or use different port
docker run -d -p 3001:3000 bkimminich/juice-shop
```

### ZAP can't reach Juice Shop

**Error**: `Failed to connect to http://localhost:3000`

**Fix**: Use `host.docker.internal` instead of `localhost`:
```bash
docker run -t owasp/zap2docker-stable zap-baseline.py \
  -t http://host.docker.internal:3000
```

### Semgrep too slow

**Problem**: Scanning 1,020 files takes too long

**Fix**: Scan specific directories:
```bash
# Only routes (critical files)
semgrep --config=auto routes/

# Only JavaScript
semgrep --config=auto --include='*.js' .
```

### Too many false positives

**Problem**: Semgrep reports 42 issues, many seem false

**Fix**: Filter by severity:
```bash
# Only critical + high
semgrep --config=auto . --severity=ERROR --severity=WARNING
```

---

## 📚 Reading Order

**Новачкам** (перший раз):
1. README.md (overview)
2. LAB_INSTRUCTIONS.md (step-by-step)
3. CHECKLIST.md (checklist)
4. Run lab (execute scans)
5. Read lab reports (vulnerabilities.md files)

**Досвідченим** (вже знайомі з SAST/DAST):
1. QUICKSTART.md (this file)
2. Run scans (4 commands above)
3. Jump to homework (task1-3)
4. Read final_report.md

**Викладачам**:
1. PROJECT_COMPLETION.md (overview)
2. Grading rubric (100 points)
3. Check homework files (task1-3)

---

## ⏱️ Time Estimates

| Task | Time |
|------|------|
| **Setup** | 15 min |
| - Docker install + Juice Shop | 5 min |
| - Semgrep install | 2 min |
| - Clone repo | 1 min |
| **Lab Execution** | 2 hours |
| - DAST scan + analysis | 45 min |
| - SAST scan + analysis | 45 min |
| - Comparison | 30 min |
| **Homework** | 2 hours |
| - Task 1 (vulnerabilities table) | 30 min |
| - Task 2 (IAST/RASP scenario) | 45 min |
| - Task 3 (tool selection) | 30 min |
| - Final report | 15 min |
| **TOTAL** | **~4 hours** |

---

## 🎓 Learning Objectives

After completing this lab, you will:

✅ Understand SAST vs DAST differences  
✅ Know how to run OWASP ZAP and Semgrep  
✅ Identify real vulnerabilities (SQLi, XSS, hardcoded secrets)  
✅ Map vulnerabilities to OWASP Top 10  
✅ Calculate security ROI  
✅ Select tools based on budget/team/stack  
✅ Design IAST/RASP integration  

---

## 🏆 Success Criteria

### Minimum (60%)

- [x] DAST scan executed
- [x] SAST scan executed  
- [x] Basic report written

### Good (80%)

- [x] Vulnerabilities documented
- [x] SAST vs DAST comparison
- [x] Homework task 1 completed

### Excellent (100%)

- [x] All 15 vulnerabilities analyzed
- [x] IAST/RASP scenario detailed
- [x] Tool selection justified
- [x] Final report comprehensive

---

## 📞 Need Help?

**Documentation**:
- `README.md` - Project overview
- `LAB_INSTRUCTIONS.md` - Detailed steps
- `CHECKLIST.md` - Troubleshooting

**Common Issues**:
- Port 3000 busy → Use 3001
- ZAP can't connect → Use host.docker.internal
- Semgrep too slow → Scan specific directories
- False positives → Filter by severity

**External Resources**:
- OWASP Juice Shop: https://github.com/juice-shop/juice-shop
- OWASP ZAP: https://www.zaproxy.org/docs/
- Semgrep: https://semgrep.dev/docs/

---

## ✨ Quick Wins

**5 Minutes**:
- Run Juice Shop in Docker ✅
- Open http://localhost:3000 ✅
- Explore application ✅

**15 Minutes**:
- Run ZAP baseline scan ✅
- Find CSP missing ✅
- Find CORS wildcard ✅

**30 Minutes**:
- Run Semgrep scan ✅
- Find hardcoded JWT secret ✅
- Find SQL injection ✅

**1 Hour**:
- Analyze all findings ✅
- Create vulnerability table ✅
- Calculate security debt ✅

---

## 🎉 Ready to Start?

```bash
# 1. Start Juice Shop
docker run -d -p 3000:3000 bkimminich/juice-shop

# 2. Run DAST
docker run -t owasp/zap2docker-stable zap-baseline.py \
  -t http://host.docker.internal:3000

# 3. Clone source
git clone https://github.com/juice-shop/juice-shop.git --depth 1

# 4. Run SAST
cd juice-shop
pip install semgrep
semgrep --config=auto . --json -o results.json

# 5. Analyze results
cat results.json | jq '.results[] | select(.extra.severity=="ERROR")'
```

**✅ Lab started! Good luck!**

---

**Estimated completion time**: 4 hours  
**Difficulty**: Intermediate  
**Prerequisites**: Docker, Python, basic security knowledge

_Happy hacking! (Ethically, of course 😊)_
