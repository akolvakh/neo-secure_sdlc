# 🐳 Крок 1: Підготовка середовища

## Мета
Запустити OWASP Juice Shop локально за допомогою Docker

---

## 📋 Передумови

### Перевірка Docker
```bash
docker --version
```

Якщо Docker не встановлено:
- **Windows/Mac**: https://www.docker.com/products/docker-desktop
- **Linux**: `sudo apt install docker.io` (Ubuntu/Debian)

---

## 🚀 Запуск Juice Shop

### Варіант 1: Через командний рядок

#### Windows (PowerShell/CMD як адміністратор):
```powershell
docker run -d -p 3000:3000 bkimminich/juice-shop
```

#### macOS/Linux (Terminal):
```bash
docker run -d -p 3000:3000 bkimminich/juice-shop
```

### Варіант 2: Через Docker Desktop

1. Відкрийте Docker Desktop
2. Перейдіть у розділ **Images**
3. У пошуку введіть: `bkimminich/juice-shop`
4. Натисніть **Pull**
5. Після завантаження натисніть **Run**
6. У налаштуваннях контейнера:
   - **Container name**: `juice-shop`
   - **Ports**: `3000:3000`
7. Натисніть **Run**

---

## ✅ Перевірка

### 1. Перевірка статусу контейнера
```bash
docker ps
```

Ви повинні побачити:
```
CONTAINER ID   IMAGE                     STATUS          PORTS
abc123def456   bkimminich/juice-shop    Up 10 seconds   0.0.0.0:3000->3000/tcp
```

### 2. Відкрийте браузер
```
http://localhost:3000
```

### 3. Що ви повинні побачити:
- 🎨 Яскравий інтерфейс магазину соків
- 🍎 Список товарів
- 🔍 Пошукову панель
- 👤 Кнопки "Login" і "Register"

---

## 📸 Скриншот для звіту

**Завдання**: Зробіть скриншот головної сторінки Juice Shop

Збережіть як: `lab/screenshots/01_juice_shop_homepage.png`

---

## 🔧 Корисні команди Docker

### Зупинити контейнер
```bash
docker stop $(docker ps -q --filter ancestor=bkimminich/juice-shop)
```

### Видалити контейнер
```bash
docker rm -f $(docker ps -aq --filter ancestor=bkimminich/juice-shop)
```

### Переглянути логи
```bash
docker logs -f $(docker ps -q --filter ancestor=bkimminich/juice-shop)
```

### Перезапустити
```bash
docker restart $(docker ps -q --filter ancestor=bkimminich/juice-shop)
```

---

## 🛠️ Встановлення Postman

### Windows/Mac:
1. Завантажте з: https://www.postman.com/downloads/
2. Встановіть як звичайну програму
3. Створіть безкоштовний акаунт (опційно)

### Linux:
```bash
# Snap (Ubuntu/Debian)
sudo snap install postman

# або через wget
wget https://dl.pstmn.io/download/latest/linux64 -O postman.tar.gz
sudo tar -xzf postman.tar.gz -C /opt
sudo ln -s /opt/Postman/Postman /usr/bin/postman
```

---

## ✅ Чеклист готовності

- [ ] Docker встановлено і працює
- [ ] Juice Shop контейнер запущено
- [ ] http://localhost:3000 відкривається у браузері
- [ ] Головна сторінка Juice Shop відображається коректно
- [ ] Postman встановлено
- [ ] Скриншот головної сторінки зроблено

---

## ❗ Поширені проблеми

### Проблема: "Port 3000 is already in use"
**Рішення**: Використайте інший порт
```bash
docker run -d -p 3001:3000 bkimminich/juice-shop
# Тоді відкривайте: http://localhost:3001
```

### Проблема: "Cannot connect to Docker daemon"
**Рішення**: Запустіть Docker Desktop або Docker service
```bash
# Linux
sudo systemctl start docker
```

### Проблема: Сторінка не завантажується
**Рішення**: Почекайте 30-60 секунд після запуску контейнера

---

## 🎯 Наступний крок

Коли Juice Shop працює і Postman встановлено, переходьте до:

👉 **[02_registration.md](./02_registration.md)** — Реєстрація через API

---

**Статус**: ✅ Підготовка завершена  
**Час виконання**: ~5-10 хвилин
