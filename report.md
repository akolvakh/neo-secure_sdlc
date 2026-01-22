# 🔍 Звіт архітектурного рев'ю: Аналіз контрольованості та перевіряльності системи

**Дата:** 22 січня 2026  
**Проєкт:** user-api  
**Мета:** Виявлення архітектурних порушень, що унеможливлюють перевірку безпеки

---

## 📊 Чеклист архітектурних сигналів

| 🔦 Сигнал                    | Є / Немає | Коментар |
|------------------------------|------------|----------|
| OpenAPI / `response_model`   | ❌         | Відсутня схема API          |
| Типізація даних (Pydantic)   | ❌         | Параметри не валідуються    |
| Secrets через Vault / CSI    | ⚠️         | Є secretRef, але невідомо як створюється |
| CI перевірки (Trivy, Semgrep)| ❌         | Лише build, без сканування  |
| Логування дій                | ❌         | Відсутнє повністю           |
| OPA / policy-as-code         | ❌         | Немає політик               |
| Ізоляція середовища          | ❌         | Широкий доступ (0.0.0.0/0)  |
| Мінімальні привілеї (PoLP)   | ❌         | Немає securityContext       |
| SBOM / підпис образу         | ❌         | Образ не підписаний         |
| Network Policies             | ❌         | Відсутні обмеження трафіку  |

---

## 🔴 Виявлені проблеми

### 🔴 Проблема №1: Відсутність типізації та валідації вхідних даних

**Файл:** `main.py`

**Проблемний код:**
```python
@app.get("/user")
def get_user(id):
    # ❌ no typing, no response_model, no validation
    return {"id": id, "name": "Alice"}

@app.post("/login")
def login(request: Request):
    data = request.json()  # ❌ no schema, unsafe parsing
    if data["password"] == "secret":
        return {"status": "ok"}
```

**Суть проблеми:**
- Параметр `id` не типізований — можна передати будь-який тип даних
- Метод `request.json()` не валідує структуру
- Відсутні Pydantic моделі для запитів і відповідей
- Немає захисту від injection-атак через невалідовані дані

**Порушений принцип:**
- **"Fail Fast"** — система не відхиляє некоректні дані на вході
- **Невидимість** — немає сигналу про те, які дані очікуються
- **Відсутність контракту** — API не має чіткої схеми (OpenAPI неповна)

**Архітектурне виправлення:**
```python
from fastapi import FastAPI
from pydantic import BaseModel, Field, validator

app = FastAPI()

class UserResponse(BaseModel):
    id: int = Field(..., gt=0, description="User ID")
    name: str = Field(..., min_length=1, max_length=100)

class LoginRequest(BaseModel):
    username: str = Field(..., min_length=3, max_length=50)
    password: str = Field(..., min_length=8)
    
    @validator('username')
    def validate_username(cls, v):
        if not v.isalnum():
            raise ValueError('Username must be alphanumeric')
        return v

@app.get("/user", response_model=UserResponse)
def get_user(id: int):
    return {"id": id, "name": "Alice"}

@app.post("/login")
def login(request: LoginRequest):
    if request.password == "secret":  # має бути hash
        return {"status": "ok"}
    return {"status": "fail"}
```

**Посилання на патерн:** Input Validation Pattern, Contract-First API Design

---

### 🔴 Проблема №2: Відсутність security-гейтів у CI/CD pipeline

**Файл:** `ci.yml`

**Проблемний код:**
```yaml
name: CI
on: [push]

jobs:
  build:
    runs-on: ubuntu-latest
    steps:
      - name: Checkout
        uses: actions/checkout@v3

      - name: Build container
        run: docker build -t user-api .
```

**Суть проблеми:**
- **Немає сканування вразливостей** (Trivy, Grype)
- **Немає SAST-аналізу коду** (Semgrep, Bandit)
- **Немає перевірки секретів** (gitleaks, trufflehog)
- **Немає генерації SBOM** (Software Bill of Materials)
- **Немає підпису образу** (Cosign, Notary)
- Pipeline "зелений" навіть з критичними CVE

**Порушений принцип:**
- **Security Gate Pattern** — відсутні гейти безпеки
- **Shift-Left Security** — перевірки не зміщені вліво
- **Невидимість ризиків** — система не сигналізує про вразливості

**Архітектурне виправлення:**
```yaml
name: Secure CI
on: [push, pull_request]

jobs:
  security-scan:
    runs-on: ubuntu-latest
    steps:
      - name: Checkout
        uses: actions/checkout@v3

      - name: 🔍 Scan for secrets
        uses: gitleaks/gitleaks-action@v2
        
      - name: 🔍 SAST with Semgrep
        uses: returntocorp/semgrep-action@v1
        with:
          config: auto
          
      - name: Build container
        run: docker build -t user-api:${{ github.sha }} .
        
      - name: 🔍 Scan image with Trivy
        uses: aquasecurity/trivy-action@master
        with:
          image-ref: user-api:${{ github.sha }}
          severity: 'CRITICAL,HIGH'
          exit-code: '1'  # ❗ Fail pipeline on vulnerabilities
          
      - name: 📋 Generate SBOM
        uses: anchore/sbom-action@v0
        with:
          image: user-api:${{ github.sha }}
          format: cyclonedx-json
          
      - name: ✍️ Sign image with Cosign
        if: github.ref == 'refs/heads/main'
        run: |
          cosign sign --key cosign.key user-api:${{ github.sha }}
```

**Посилання на патерн:** Security Gate Pattern, Shift-Left Security, SBOM Generation

---

### 🔴 Проблема №3: Відсутність логування та аудиту дій

**Файл:** `main.py`

**Проблемний код:**
```python
@app.post("/login")
def login(request: Request):
    data = request.json()
    if data["password"] == "secret":
        return {"status": "ok"}
    return {"status": "fail"}
```

**Суть проблеми:**
- **Немає логування спроб входу** (успішних і невдалих)
- **Немає аудит-трейлу** для розслідування інцидентів
- **Немає метрик** для виявлення brute-force атак
- **Відсутність structured logging** (JSON format для аналізу)
- Неможливо відстежити, хто, коли і звідки здійснював дії

**Порушений принцип:**
- **Observability** — система "сліпа" до власних дій
- **Non-repudiation** — неможливо довести факт дії
- **Відсутність сигналів для SIEM** — немає джерела для аналізу

**Архітектурне виправлення:**
```python
import logging
from fastapi import FastAPI, Request
from pydantic import BaseModel
import structlog

# Structured logging
structlog.configure(
    processors=[
        structlog.processors.add_log_level,
        structlog.processors.TimeStamper(fmt="iso"),
        structlog.processors.JSONRenderer()
    ]
)
logger = structlog.get_logger()

app = FastAPI()

class LoginRequest(BaseModel):
    username: str
    password: str

@app.post("/login")
async def login(request: LoginRequest, req: Request):
    client_ip = req.client.host
    user_agent = req.headers.get("user-agent", "unknown")
    
    logger.info(
        "login_attempt",
        username=request.username,
        client_ip=client_ip,
        user_agent=user_agent,
        event="authentication"
    )
    
    # Перевірка (має бути через hash)
    if request.password == "secret":
        logger.info(
            "login_success",
            username=request.username,
            client_ip=client_ip,
            event="authentication"
        )
        return {"status": "ok"}
    else:
        logger.warning(
            "login_failed",
            username=request.username,
            client_ip=client_ip,
            reason="invalid_credentials",
            event="authentication"
        )
        return {"status": "fail"}
```

**Додатково:** 
- Інтеграція з ELK/Loki для централізованого логування
- Налаштування алертів на множинні невдалі спроби входу
- Додавання correlation ID для трейсингу запитів

**Посилання на патерн:** Structured Logging, Audit Trail Pattern, Observability Pattern

---

### 🔴 Проблема №4: Широкий мережевий доступ без обмежень (порушення PoLP)

**Файл:** `main.tf`

**Проблемний код:**
```terraform
resource "aws_security_group" "user_api" {
  name        = "user-api-sg"
  description = "Allow 443 from anywhere"

  ingress {
    from_port   = 443
    to_port     = 443
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]  # ❌ відкрита зона
  }
}
```

**Суть проблеми:**
- **Дозволено з'єднання з будь-якої IP-адреси** (`0.0.0.0/0`)
- Немає обмеження за джерелом трафіку
- Відсутність egress-правил (що дозволяє вихідний трафік куди завгодно)
- Немає integration з WAF/CloudFront
- Відсутність Network Policy на рівні Kubernetes

**Порушений принцип:**
- **Principle of Least Privilege (PoLP)** — надмірні привілеї мережевого доступу
- **Defense in Depth** — відсутність шарів захисту
- **Zero Trust** — система довіряє всім з'єднанням

**Архітектурне виправлення:**

**Варіант 1: Terraform - обмеження через ALB + WAF**
```terraform
# 1. WAF для фільтрації трафіку
resource "aws_wafv2_web_acl" "user_api" {
  name  = "user-api-waf"
  scope = "REGIONAL"

  default_action {
    allow {}
  }

  rule {
    name     = "RateLimitRule"
    priority = 1

    statement {
      rate_based_statement {
        limit              = 2000
        aggregate_key_type = "IP"
      }
    }

    action {
      block {}
    }

    visibility_config {
      cloudwatch_metrics_enabled = true
      metric_name                = "RateLimitRule"
      sampled_requests_enabled   = true
    }
  }
}

# 2. Security Group - доступ лише через ALB
resource "aws_security_group" "user_api" {
  name        = "user-api-sg"
  description = "Allow traffic only from ALB"

  ingress {
    from_port       = 443
    to_port         = 443
    protocol        = "tcp"
    security_groups = [aws_security_group.alb.id]  # ✅ лише від ALB
    description     = "HTTPS from ALB only"
  }

  # Egress - обмежений вихідний трафік
  egress {
    from_port   = 443
    to_port     = 443
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
    description = "HTTPS outbound"
  }

  tags = {
    Name = "user-api-restricted"
  }
}

# 3. Security Group для ALB
resource "aws_security_group" "alb" {
  name        = "user-api-alb-sg"
  description = "ALB security group with restricted access"

  ingress {
    from_port   = 443
    to_port     = 443
    protocol    = "tcp"
    # ✅ Обмеження за офісними IP або CloudFront
    cidr_blocks = [
      "10.0.0.0/8",      # внутрішня мережа
      "203.0.113.0/24"   # офісний IP
    ]
    description = "HTTPS from trusted sources"
  }
}
```

**Варіант 2: Kubernetes Network Policy**
```yaml
apiVersion: networking.k8s.io/v1
kind: NetworkPolicy
metadata:
  name: user-api-netpol
spec:
  podSelector:
    matchLabels:
      app: user-api
  policyTypes:
    - Ingress
    - Egress
  ingress:
    - from:
      - namespaceSelector:
          matchLabels:
            name: ingress-nginx
      ports:
        - protocol: TCP
          port: 8080
  egress:
    - to:
      - podSelector:
          matchLabels:
            app: database
      ports:
        - protocol: TCP
          port: 5432
```

**Посилання на патерн:** Principle of Least Privilege, Defense in Depth, Zero Trust Network

---

### 🔴 Проблема №5: Відсутність привілейованого контексту та небезпечна конфігурація контейнера

**Файл:** `deployment.yaml` + `Dockerfile`

**Проблемний код (deployment.yaml):**
```yaml
spec:
  containers:
    - name: user-api
      image: user-api:latest  # ❌ не вказана версія
      ports:
        - containerPort: 8080
      # ❌ Відсутній securityContext
```

**Проблемний код (Dockerfile):**
```dockerfile
FROM python:3.10  # ❌ повний образ, не distroless
WORKDIR /app
COPY app /app
RUN pip install fastapi uvicorn  # ❌ без pinned versions
CMD ["uvicorn", "main:app", "--host", "0.0.0.0", "--port", "8000"]
# ❌ запуск від root
```

**Суть проблеми:**
- **Контейнер виконується від root** — порушення PoLP
- **Образ використовує `latest` tag** — неможливо відстежити версію
- **Base image не мінімальний** (python:3.10 замість distroless)
- **Залежності без фіксованих версій** — ризик supply chain attack
- **Відсутній read-only root filesystem**
- **Немає drop capabilities**
- **Образ не підписаний та не має SBOM**

**Порушений принцип:**
- **Principle of Least Privilege** — надмірні привілеї процесу
- **Immutable Infrastructure** — образ може змінитися (latest)
- **Supply Chain Security** — незахищений build process

**Архітектурне виправлення:**

**Dockerfile (Multi-stage + non-root + distroless):**
```dockerfile
# Stage 1: Builder
FROM python:3.10-slim as builder

WORKDIR /app

# Встановлення залежностей з фіксованими версіями
COPY requirements.txt .
RUN pip install --no-cache-dir --user \
    fastapi==0.104.1 \
    uvicorn[standard]==0.24.0 \
    pydantic==2.5.0

# Stage 2: Runtime (distroless)
FROM gcr.io/distroless/python3-debian11

# Копіювання лише необхідного
COPY --from=builder /root/.local /root/.local
COPY --from=builder /app /app

# Non-root user
USER nonroot:nonroot

WORKDIR /app
COPY --chown=nonroot:nonroot app /app

ENV PATH=/root/.local/bin:$PATH
ENV PYTHONPATH=/app

# Health check
HEALTHCHECK --interval=30s --timeout=3s --start-period=5s --retries=3 \
  CMD ["/usr/bin/python", "-c", "import urllib.request; urllib.request.urlopen('http://localhost:8000/health')"]

CMD ["/usr/bin/python", "-m", "uvicorn", "main:app", "--host", "0.0.0.0", "--port", "8000"]
```

**requirements.txt (фіксовані версії):**
```txt
fastapi==0.104.1
uvicorn[standard]==0.24.0
pydantic==2.5.0
structlog==23.2.0
```

**deployment.yaml (з securityContext):**
```yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: user-api
spec:
  replicas: 2
  selector:
    matchLabels:
      app: user-api
  template:
    metadata:
      labels:
        app: user-api
      annotations:
        # Версія образу для відстеження
        image-version: "1.2.3"
    spec:
      # Security context на рівні Pod
      securityContext:
        runAsNonRoot: true
        runAsUser: 65532  # nonroot user
        fsGroup: 65532
        seccompProfile:
          type: RuntimeDefault
          
      containers:
        - name: user-api
          image: user-api:1.2.3  # ✅ версійний тег, не latest
          imagePullPolicy: Always
          
          ports:
            - containerPort: 8080
              protocol: TCP
              
          # Security context на рівні контейнера
          securityContext:
            allowPrivilegeEscalation: false
            readOnlyRootFilesystem: true
            runAsNonRoot: true
            runAsUser: 65532
            capabilities:
              drop:
                - ALL
                
          # Resources limits
          resources:
            limits:
              cpu: "500m"
              memory: "256Mi"
            requests:
              cpu: "100m"
              memory: "128Mi"
              
          # Probes
          livenessProbe:
            httpGet:
              path: /health
              port: 8080
            initialDelaySeconds: 10
            periodSeconds: 30
            timeoutSeconds: 5
            failureThreshold: 3
            
          readinessProbe:
            httpGet:
              path: /ready
              port: 8080
            initialDelaySeconds: 5
            periodSeconds: 10
            
          # Volume mounts для read-only filesystem
          volumeMounts:
            - name: tmp
              mountPath: /tmp
            - name: cache
              mountPath: /app/.cache
              
          envFrom:
            - secretRef:
                name: user-api-secrets
                
      volumes:
        - name: tmp
          emptyDir: {}
        - name: cache
          emptyDir: {}
```

**Посилання на патерн:** Principle of Least Privilege, Immutable Infrastructure, Container Security Best Practices

---

## 📋 Додаткові рекомендації

### 1. **Впровадження OPA (Open Policy Agent)**
```yaml
# policy/allow-only-signed-images.rego
package kubernetes.admission

deny[msg] {
    input.request.kind.kind == "Pod"
    image := input.request.object.spec.containers[_].image
    not image_is_signed(image)
    msg := sprintf("Image %v is not signed", [image])
}
```

### 2. **Runtime Security з Falco**
```yaml
# falco-rules.yaml
- rule: Unexpected outbound connection
  desc: Detect unexpected outbound connections
  condition: >
    outbound and container.name = "user-api" 
    and not fd.sip in (allowed_ips)
  output: "Unexpected connection (connection=%fd.name)"
  priority: WARNING
```

### 3. **Secrets Management через External Secrets Operator**
```yaml
apiVersion: external-secrets.io/v1beta1
kind: ExternalSecret
metadata:
  name: user-api-secrets
spec:
  secretStoreRef:
    name: vault-backend
    kind: SecretStore
  target:
    name: user-api-secrets
  data:
    - secretKey: API_KEY
      remoteRef:
        key: secret/data/user-api
        property: api_key
```

---

## 🎯 Висновки

Проаналізована архітектура має **критичні дефекти контрольованості**:

1. ❌ **Система "мовчить"** — немає сигналів про стан безпеки
2. ❌ **Гейти відсутні** — некоректні дані та вразливості проходять безперешкодно
3. ❌ **Привілеї надмірні** — порушення PoLP на всіх рівнях
4. ❌ **Аудит неможливий** — відсутнє логування та трейсинг
5. ❌ **Ізоляція слабка** — широкий мережевий доступ

### Пріоритет виправлень:
1. **CRITICAL**: CI/CD security gates (Trivy, Semgrep, gitleaks)
2. **HIGH**: SecurityContext + non-root containers
3. **HIGH**: Input validation з Pydantic
4. **MEDIUM**: Network policies + WAF
5. **MEDIUM**: Structured logging + audit trail

**Архітектура після виправлень:**
- ✅ Сигнали безпеки на кожному етапі (build → deploy → runtime)
- ✅ Автоматичне блокування небезпечних змін
- ✅ Повний аудит-трейл для розслідування
- ✅ Мінімальні привілеї на всіх рівнях
- ✅ Defense in Depth через багатошаровий захист

---

**Автор:** Security Architect  
**Статус:** Ready for Review  
**Next Steps:** Імплементація виправлень у `fix/` директорії
