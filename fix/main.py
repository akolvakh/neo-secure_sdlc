"""
Виправлений main.py з типізацією, валідацією та логуванням
"""
from fastapi import FastAPI, HTTPException, Request, status
from pydantic import BaseModel, Field, validator
import structlog
from typing import Optional
import hashlib

# Structured logging configuration
structlog.configure(
    processors=[
        structlog.processors.add_log_level,
        structlog.processors.TimeStamper(fmt="iso"),
        structlog.processors.JSONRenderer()
    ]
)
logger = structlog.get_logger()

app = FastAPI(
    title="User API",
    description="Secure User API with validation and logging",
    version="1.0.0",
    docs_url="/api/docs",
    redoc_url="/api/redoc"
)

# Pydantic models для типізації та валідації
class UserResponse(BaseModel):
    """Response model for user data"""
    id: int = Field(..., gt=0, description="User ID must be positive")
    name: str = Field(..., min_length=1, max_length=100, description="User name")
    
    class Config:
        json_schema_extra = {
            "example": {
                "id": 1,
                "name": "Alice"
            }
        }

class LoginRequest(BaseModel):
    """Request model for login"""
    username: str = Field(..., min_length=3, max_length=50, description="Username")
    password: str = Field(..., min_length=8, description="Password (min 8 characters)")
    
    @validator('username')
    def validate_username(cls, v):
        """Validate username is alphanumeric"""
        if not v.replace('_', '').replace('-', '').isalnum():
            raise ValueError('Username must be alphanumeric (with optional _ or -)')
        return v.lower()
    
    class Config:
        json_schema_extra = {
            "example": {
                "username": "alice",
                "password": "SecurePass123!"
            }
        }

class LoginResponse(BaseModel):
    """Response model for login"""
    status: str = Field(..., description="Login status")
    message: Optional[str] = Field(None, description="Additional message")

class HealthResponse(BaseModel):
    """Health check response"""
    status: str
    version: str

# Endpoints
@app.get("/health", response_model=HealthResponse, tags=["Health"])
async def health_check():
    """Health check endpoint"""
    return HealthResponse(status="healthy", version="1.0.0")

@app.get("/ready", response_model=HealthResponse, tags=["Health"])
async def readiness_check():
    """Readiness check endpoint"""
    return HealthResponse(status="ready", version="1.0.0")

@app.get("/user", response_model=UserResponse, tags=["Users"])
async def get_user(
    id: int = Field(..., gt=0, description="User ID"),
    request: Request = None
):
    """
    Get user by ID with validation and logging
    
    - **id**: User ID (must be positive integer)
    """
    client_ip = request.client.host if request else "unknown"
    
    logger.info(
        "user_request",
        user_id=id,
        client_ip=client_ip,
        event="user_fetch"
    )
    
    # Validate user exists (mock logic)
    if id > 1000:
        logger.warning(
            "user_not_found",
            user_id=id,
            client_ip=client_ip,
            event="user_fetch"
        )
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail=f"User with id {id} not found"
        )
    
    return UserResponse(id=id, name="Alice")

@app.post("/login", response_model=LoginResponse, tags=["Auth"])
async def login(login_data: LoginRequest, request: Request):
    """
    User login with validation, logging and security
    
    - **username**: Username (3-50 chars, alphanumeric)
    - **password**: Password (min 8 chars)
    """
    client_ip = request.client.host
    user_agent = request.headers.get("user-agent", "unknown")
    
    logger.info(
        "login_attempt",
        username=login_data.username,
        client_ip=client_ip,
        user_agent=user_agent,
        event="authentication"
    )
    
    # В реальному застосунку: перевірка hash паролю з DB
    # password_hash = hashlib.sha256(login_data.password.encode()).hexdigest()
    # DEMO: простий check (має бути заміненою на bcrypt/argon2)
    if login_data.password == "SecurePass123!":
        logger.info(
            "login_success",
            username=login_data.username,
            client_ip=client_ip,
            event="authentication"
        )
        return LoginResponse(
            status="success",
            message="Login successful"
        )
    else:
        logger.warning(
            "login_failed",
            username=login_data.username,
            client_ip=client_ip,
            reason="invalid_credentials",
            event="authentication"
        )
        # Delay для захисту від brute-force (має бути rate limiting)
        raise HTTPException(
            status_code=status.HTTP_401_UNAUTHORIZED,
            detail="Invalid credentials"
        )

# Error handlers
@app.exception_handler(Exception)
async def global_exception_handler(request: Request, exc: Exception):
    """Global exception handler with logging"""
    logger.error(
        "unhandled_exception",
        error=str(exc),
        path=request.url.path,
        event="error"
    )
    return {
        "status": "error",
        "message": "Internal server error"
    }
