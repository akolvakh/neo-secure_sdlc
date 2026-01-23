# 🔐 Лабораторна робота: SAST/DAST аналіз OWASP Juice Shop

**Мета:** Навчитися проводити статичний (SAST) та динамічний (DAST) аналіз безпеки вебзастосунків.

---

## 📋 Зміст

- [Підготовка середовища](#підготовка-середовища)
- [Частина 1: DAST з OWASP ZAP](#частина-1-dast-з-owasp-zap)
- [Частина 2: SAST з Semgrep](#частина-2-sast-з-semgrep)
- [Частина 3: Порівняння результатів](#частина-3-порівняння-результатів)
- [Структура проєкту](#структура-проєкту)

---

## 🎯 Що ви навчитесь:

✅ Запускати DAST-сканування за допомогою **OWASP ZAP**  
✅ Проводити SAST-аналіз за допомогою **Semgrep**  
✅ Порівнювати результати обох підходів  
✅ Розуміти сильні та слабкі сторони SAST vs DAST  

---

## 🛠️ Підготовка середовища

### Крок 1: Клонування Juice Shop

```bash
# Варіант 1: Git clone
git clone https://github.com/juice-shop/juice-shop.git --depth 1
cd juice-shop

# Варіант 2: Завантажити ZIP
# https://github.com/juice-shop/juice-shop/archive/refs/heads/master.zip
```

### Крок 2: Запуск Juice Shop у Docker

**Через командний рядок:**
```bash
docker run -d -p 3000:3000 bkimminich/juice-shop
```

**Або через Docker Desktop:**
1. Відкрити Docker Desktop
2. Перейти до Images → Search → `bkimminich/juice-shop`
3. Run з параметрами: Port `3000:3000`

**Перевірка:**
- Відкрити браузер: http://localhost:3000
- Має з'явитися сторінка Juice Shop

---

## 📊 Структура проєкту

```
sast-dast-lab/
├── README.md                        ← Ви тут
├── LAB_INSTRUCTIONS.md              ← Детальні інструкції
├── SUMMARY.md                       ← Короткий огляд
├── CHECKLIST.md                     ← Чеклист виконання
│
├── lab/                             ← Результати лабораторної
│   ├── 1_dast_zap/
│   │   ├── screenshots/             ← Скріншоти ZAP
│   │   ├── zap_results.html         ← HTML звіт ZAP
│   │   └── vulnerabilities.md       ← Опис вразливостей
│   │
│   ├── 2_sast_semgrep/
│   │   ├── screenshots/             ← Скріншоти Semgrep
│   │   ├── results_semgrep.json     ← JSON звіт Semgrep
│   │   └── vulnerabilities.md       ← Опис вразливостей
│   │
│   └── 3_comparison/
│       └── sast_vs_dast.md          ← Порівняльна таблиця
│
├── homework/                        ← Домашнє завдання
│   ├── task1_vulnerabilities_table.md
│   ├── task2_iast_rasp_scenario.md
│   ├── task3_tool_selection.md
│   └── final_report.md              ← Підсумковий звіт
│
└── juice-shop/                      ← Клонований репозиторій
    └── (код Juice Shop)
```

---

## 🚀 Швидкий старт

### 1. Запустити Juice Shop
```bash
docker run -d -p 3000:3000 bkimminich/juice-shop
```

### 2. Запустити DAST (ZAP)
- Відкрити OWASP ZAP
- Automated Scan → URL: `http://localhost:3000`
- Attack → Зберегти звіт

### 3. Запустити SAST (Semgrep)
```bash
cd juice-shop
docker run --rm -v "$(pwd)":/src returntocorp/semgrep \
  semgrep --config p/owasp-top-ten /src --json -o ../results_semgrep.json
```

### 4. Заповнити звіти
- `lab/1_dast_zap/vulnerabilities.md`
- `lab/2_sast_semgrep/vulnerabilities.md`
- `lab/3_comparison/sast_vs_dast.md`

---

## 📚 Додаткові ресурси

- **OWASP Juice Shop:** https://owasp.org/www-project-juice-shop/
- **OWASP ZAP:** https://www.zaproxy.org/
- **Semgrep:** https://semgrep.dev/
- **OWASP Top 10:** https://owasp.org/Top10/

---

## ✅ Критерії оцінювання (100 балів)

| Критерій | Балів |
|----------|-------|
| DAST-аналіз (ZAP) | 20 |
| SAST-аналіз (Semgrep) | 20 |
| Порівняння SAST vs DAST | 10 |
| Завдання 1: Таблиця вразливостей | 20 |
| Завдання 2: IAST/RASP сценарій | 10 |
| Завдання 3: Вибір інструментів | 10 |
| Оформлення та висновки | 10 |
| **РАЗОМ** | **100** |

---

**Успіхів у виконанні!** 🎓
