# 用户认证API文档

## 概述
这是一个基于Rails的用户认证API系统，提供用户注册、登录、登出、忘记密码和重置密码功能。

## 基础URL
```
http://localhost:3000/api
```

## 认证方式
除了注册和登录端点外，其他端点需要在请求头中包含认证token：
```
Authorization: Bearer <your_token>
```

## API端点

### 1. 用户注册
**POST** `/api/signup`

#### 请求参数
```json
{
  "user": {
    "name": "张三",
    "email": "zhangsan@example.com",
    "password": "password123",
    "password_confirmation": "password123"
  }
}
```

#### 成功响应 (201)
```json
{
  "success": true,
  "message": "用户注册成功",
  "data": {
    "user": {
      "id": 1,
      "name": "张三",
      "email": "zhangsan@example.com",
      "activated": true,
      "admin": false,
      "created_at": "2025-10-26T10:00:00.000Z",
      "updated_at": "2025-10-26T10:00:00.000Z"
    },
    "session": {
      "token": "abc123...",
      "expires_at": "2025-11-25T10:00:00.000Z"
    }
  }
}
```

#### 错误响应 (422)
```json
{
  "success": false,
  "message": "注册失败",
  "errors": ["邮箱已被使用", "密码长度至少6位"]
}
```

---

### 2. 用户登录
**POST** `/api/signin`

#### 请求参数
```json
{
  "email": "zhangsan@example.com",
  "password": "password123"
}
```

#### 成功响应 (200)
```json
{
  "success": true,
  "message": "登录成功",
  "data": {
    "user": {
      "id": 1,
      "name": "张三",
      "email": "zhangsan@example.com",
      "activated": true,
      "admin": false,
      "created_at": "2025-10-26T10:00:00.000Z",
      "updated_at": "2025-10-26T10:00:00.000Z"
    },
    "session": {
      "token": "abc123...",
      "expires_at": "2025-11-25T10:00:00.000Z"
    }
  }
}
```

#### 错误响应 (401)
```json
{
  "success": false,
  "message": "邮箱或密码错误"
}
```

---

### 3. 用户登出
**DELETE** `/api/logout`

#### 请求头
```
Authorization: Bearer <your_token>
```

#### 成功响应 (200)
```json
{
  "success": true,
  "message": "登出成功"
}
```

#### 错误响应 (401)
```json
{
  "success": false,
  "message": "无效或过期的token"
}
```

---

### 4. 忘记密码
**POST** `/api/forget_password`

#### 请求参数
```json
{
  "email": "zhangsan@example.com"
}
```

#### 成功响应 (200)
```json
{
  "success": true,
  "message": "重置密码邮件已发送",
  "data": {
    "reset_token": "reset_token_here"
  }
}
```

#### 错误响应 (404)
```json
{
  "success": false,
  "message": "邮箱不存在"
}
```

---

### 5. 重置密码
**POST** `/api/reset_password`

#### 请求参数
```json
{
  "reset_token": "reset_token_here",
  "password": "newpassword123",
  "password_confirmation": "newpassword123"
}
```

#### 成功响应 (200)
```json
{
  "success": true,
  "message": "密码重置成功"
}
```

#### 错误响应 (400)
```json
{
  "success": false,
  "message": "无效或过期的重置token"
}
```

---

### 6. 获取用户信息
**GET** `/api/profile`

#### 请求头
```
Authorization: Bearer <your_token>
```

#### 成功响应 (200)
```json
{
  "success": true,
  "data": {
    "user": {
      "id": 1,
      "name": "张三",
      "email": "zhangsan@example.com",
      "activated": true,
      "admin": false,
      "created_at": "2025-10-26T10:00:00.000Z",
      "updated_at": "2025-10-26T10:00:00.000Z"
    }
  }
}
```

## 数据模型

### User模型
- `id`: 用户ID
- `name`: 用户姓名
- `email`: 邮箱地址（唯一）
- `password_digest`: 加密后的密码
- `activated`: 是否激活
- `activated_at`: 激活时间
- `admin`: 是否为管理员
- `created_at`: 创建时间
- `updated_at`: 更新时间

### Session模型
- `id`: 会话ID
- `user_id`: 用户ID
- `token`: 会话token（唯一）
- `expires_at`: 过期时间
- `ip_address`: IP地址
- `user_agent`: 用户代理
- `created_at`: 创建时间
- `updated_at`: 更新时间

## 安全特性
1. 密码使用bcrypt加密
2. 会话token自动生成且唯一
3. 会话30天后自动过期
4. 密码重置token1小时后过期
5. 重置密码后清除所有现有会话
6. 邮箱地址自动转换为小写

## 使用示例

### 使用curl测试API

#### 1. 注册用户
```bash
curl -X POST http://localhost:3000/api/signup \
  -H "Content-Type: application/json" \
  -d '{
    "user": {
      "name": "张三",
      "email": "zhangsan@example.com",
      "password": "password123",
      "password_confirmation": "password123"
    }
  }'
```

#### 2. 登录
```bash
curl -X POST http://localhost:3000/api/signin \
  -H "Content-Type: application/json" \
  -d '{
    "email": "zhangsan@example.com",
    "password": "password123"
  }'
```

#### 3. 获取用户信息
```bash
curl -X GET http://localhost:3000/api/profile \
  -H "Authorization: Bearer YOUR_TOKEN_HERE"
```

#### 4. 登出
```bash
curl -X DELETE http://localhost:3000/api/logout \
  -H "Authorization: Bearer YOUR_TOKEN_HERE"
```
