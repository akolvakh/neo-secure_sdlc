# Швидкий огляд: SAST і DAST аналіз

## 📌 Суть лабораторної

Ви вивчите два ключові підходи до пошуку вразливостей у застосунках:
- **DAST** (Dynamic Application Security Testing) – тестування працюючого додатку
- **SAST** (Static Application Security Testing) – аналіз вихідного коду

## 🎯 Що ви дізнаєтесь

### Практична частина
1. Запуск OWASP Juice Shop у Docker
2. Автоматичне сканування з OWASP ZAP
3. Аналіз коду з Semgrep
4. Порівняння результатів DAST vs SAST

### Теоретична частина
- SAST: статичний аналіз коду (до запуску)
- DAST: динамічне тестування (під час роботи)
- IAST: інтерактивне тестування (вбудовані агенти)
- RASP: захист під час виконання (Runtime Application Self-Protection)

## ⏱️ Час виконання

- **Лабораторна робота**: 1.5-2 години
- **Домашнє завдання**: 1-1.5 години
- **Разом**: ~3-3.5 години

## 🔧 Потрібні інструменти

```bash
# Необхідне ПЗ
✓ Docker Desktop
✓ Git
✓ OWASP ZAP (GUI)
✓ Браузер (Chrome/Firefox)
```

## 📊 Результати роботи

### DAST (OWASP ZAP)
- Автоматичне сканування: **95 URL**
- Знайдено: **10 категорій попереджень**
- Приклади: відсутність CSP, Cross-Domain Misconfiguration, незахищені cookies

### SAST (Semgrep)
- Проскановано файлів: **1020**
- Застосовано правил: **306**
- Знайдено вразливостей: **42 blocking**
- Мови: TypeScript (471 файлів), JSON (103), YAML (87), HTML (76)

## 🏆 Оцінювання

**Максимум: 100 балів**

| Частина | Бали |
|---------|------|
| Лабораторна (DAST) | 30 |
| Лабораторна (SAST) | 30 |
| Порівняльна таблиця | 10 |
| Домашнє завдання | 30 |

## 📖 Структура проєкту

```
sast-dast-lab/
├── README.md                    # Огляд проєкту
├── LAB_INSTRUCTIONS.md          # Детальні інструкції
├── SUMMARY.md                   # Цей файл
├── CHECKLIST.md                 # Чек-лист для перевірки
├── lab/
│   ├── 1_dast_zap/              # Результати DAST
│   │   ├── screenshots/         # Скріншоти ZAP
│   │   └── vulnerabilities.md   # Таблиця знахідок
│   ├── 2_sast_semgrep/          # Результати SAST
│   │   ├── screenshots/         # Скріншоти Semgrep
│   │   ├── semgrep-results.json # JSON звіт
│   │   └── vulnerabilities.md   # Таблиця знахідок
│   └── 3_comparison/            # Порівняння методів
│       └── sast_vs_dast.md      # Порівняльна таблиця
└── homework/                    # Домашні завдання
    ├── task1_vulnerabilities_table.md
    ├── task2_iast_rasp_scenario.md
    ├── task3_tool_selection.md
    └── final_report.md
```

## 💡 Ключові висновки

### DAST переваги
- ✅ Знаходить реальні вразливості у працюючому додатку
- ✅ Не потребує доступу до коду
- ✅ Імітує реальні атаки
- ❌ Не показує, де саме у коді проблема
- ❌ Потребує запущений додаток

### SAST переваги
- ✅ Знаходить проблеми на ранніх етапах
- ✅ Вказує точне місце у коді
- ✅ Швидше за DAST
- ❌ Багато false positives
- ❌ Не знаходить конфігураційні проблеми

### Висновок
**Використовуйте обидва методи** для комплексної безпеки:
- SAST на етапі розробки (CI/CD)
- DAST перед деплоєм у production
- IAST для continuous monitoring
- RASP для runtime protection

## 🚀 Швидкий старт

```bash
# 1. Клонувати репозиторій
cd ~/Desktop/GOITSEC
git clone <repo-url> sast-dast-lab
cd sast-dast-lab

# 2. Запустити Juice Shop
docker run -d -p 3000:3000 bkimminich/juice-shop

# 3. Відкрити ZAP та почати сканування
# http://localhost:3000

# 4. Запустити Semgrep
git clone https://github.com/juice-shop/juice-shop.git
docker run --rm -v "$(pwd)/juice-shop:/src" \
  semgrep/semgrep semgrep scan --config=auto /src
```

## 📚 Додаткові ресурси

- [OWASP ZAP Documentation](https://www.zaproxy.org/docs/)
- [Semgrep Rules](https://semgrep.dev/r)
- [OWASP Juice Shop GitHub](https://github.com/juice-shop/juice-shop)
- [OWASP Top 10](https://owasp.org/www-project-top-ten/)
- [SAST vs DAST Guide](https://owasp.org/www-community/Source_Code_Analysis_Tools)

## ❓ Часті питання

**Q: Чому ZAP показує 10 категорій, а не конкретні вразливості?**  
A: ZAP в baseline режимі робить швидке сканування. Для повного аналізу потрібен full scan.

**Q: Чому Semgrep знайшов 42 вразливості, а не більше?**  
A: Semgrep використовує лише open-source правила. Pro версія знаходить більше.

**Q: Чи потрібен доступ до інтернету?**  
A: Так, для завантаження Docker образів та правил Semgrep.

**Q: Скільки займає місця на диску?**  
A: ~2-3 GB (Docker images + Juice Shop code)

---

**Автор**: Кафедра кібербезпеки  
**Версія**: 1.0  
**Дата**: 2024

**Питання?** Створіть issue у репозиторії або зверніться до викладача.
