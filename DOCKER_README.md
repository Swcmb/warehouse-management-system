# 仓库管理系统Docker部署指南

## 概述

本文档提供仓库管理系统的Docker容器化部署指南，包括环境准备、部署步骤、配置说明和故障排除。

## 环境要求

### 系统要求
- **操作系统**：Windows 10/11、macOS 10.15+、Linux（Ubuntu 18.04+、CentOS 7+）
- **Docker版本**：Docker Engine 20.10+
- **Docker Compose版本**：Docker Compose 2.0+
- **内存**：至少4GB可用内存
- **磁盘空间**：至少10GB可用空间

### 网络要求
- 端口3306（MySQL）未被占用
- 端口8888（应用）未被占用
- 能够访问Docker Hub拉取镜像

## 快速部署

### 1. 克隆项目
```bash
git clone <项目仓库地址>
cd warehouse
```

### 2. 构建Maven项目
```bash
# 跳过测试，加快构建速度
mvn clean package -DskipTests
```

### 3. 启动Docker服务
```bash
# 构建并启动所有服务
docker-compose up -d

# 查看服务状态
docker-compose ps
```

### 4. 访问应用
- **应用地址**：http://localhost:8888
- **默认管理员账号**：admin
- **默认密码**：123456

## 详细部署步骤

### 步骤1：环境准备

#### Windows用户
1. 安装Docker Desktop for Windows
2. 确保Docker Desktop正在运行
3. 打开PowerShell或命令提示符

#### macOS用户
1. 安装Docker Desktop for Mac
2. 确保Docker Desktop正在运行
3. 打开终端

#### Linux用户
1. 安装Docker Engine
```bash
# Ubuntu/Debian
sudo apt-get update
sudo apt-get install docker.io docker-compose

# CentOS/RHEL
sudo yum install docker docker-compose
```

2. 启动Docker服务
```bash
sudo systemctl start docker
sudo systemctl enable docker
```

3. 将当前用户添加到docker组（可选）
```bash
sudo usermod -aG docker $USER
# 重新登录以生效
```

### 步骤2：项目构建

#### 检查Maven环境
```bash
mvn --version
```

#### 构建项目
```bash
# 清理并打包
mvn clean package -DskipTests

# 验证JAR文件生成
ls -la target/warehouse-0.0.1-SNAPSHOT.jar
```

### 步骤3：Docker部署

#### 构建镜像
```bash
# 使用docker-compose构建镜像
docker-compose build

# 或者单独构建应用镜像
docker build -t warehouse-app .
```

#### 启动服务
```bash
# 启动所有服务（后台运行）
docker-compose up -d

# 查看启动日志
docker-compose logs -f

# 查看特定服务日志
docker-compose logs -f app
docker-compose logs -f mysql
```

#### 验证服务状态
```bash
# 查看容器状态
docker-compose ps

# 预期输出：
# NAME                COMMAND                  SERVICE             STATUS              PORTS
# warehouse-app       "java -jar app.jar"      app                 running             0.0.0.0:8888->8888/tcp
# warehouse-mysql     "docker-entrypoint.s…"   mysql               running (healthy)   0.0.0.0:3306->3306/tcp
```

### 步骤4：应用验证

#### 访问应用
1. 打开浏览器，访问：http://localhost:8888
2. 使用默认账号登录：
   - 用户名：admin
   - 密码：123456

#### 功能验证
1. **用户管理**：创建、编辑、删除用户
2. **商品管理**：添加、修改、查询商品
3. **进货管理**：记录商品进货信息
4. **销售管理**：记录商品销售信息
5. **库存查询**：查看商品库存状态

#### 数据库验证
```bash
# 进入MySQL容器
docker exec -it warehouse-mysql bash

# 登录MySQL
mysql -u root -p123456

# 查看数据库
SHOW DATABASES;

# 使用warehouse数据库
USE warehouse;

# 查看表
SHOW TABLES;

# 退出
exit
```

## 配置说明

### 环境变量配置

#### 应用环境变量
在`docker-compose.yml`中配置以下环境变量：

```yaml
environment:
  SPRING_DATASOURCE_URL: jdbc:mysql://mysql:3306/warehouse?useUnicode=true&characterEncoding=utf8&useSSL=false&serverTimezone=UTC
  SPRING_DATASOURCE_USERNAME: root
  SPRING_DATASOURCE_PASSWORD: 123456
```

#### MySQL环境变量
```yaml
environment:
  MYSQL_ROOT_PASSWORD: 123456      # root用户密码
  MYSQL_DATABASE: warehouse         # 自动创建的数据库
  MYSQL_CHARSET: utf8mb4           # 字符集
  MYSQL_COLLATION: utf8mb4_unicode_ci  # 排序规则
```

### 端口配置

#### 修改应用端口
在`docker-compose.yml`中修改：
```yaml
ports:
  - "8080:8888"  # 将宿主机8080端口映射到容器8888端口
```

#### 修改MySQL端口
```yaml
ports:
  - "3307:3306"  # 将宿主机3307端口映射到容器3306端口
```

### 数据持久化

#### MySQL数据卷
```yaml
volumes:
  - mysql-data:/var/lib/mysql        # 数据文件
  - ./warehouse.sql:/docker-entrypoint-initdb.d/init.sql  # 初始化脚本
```

#### 自定义数据目录
```yaml
volumes:
  - /host/mysql/data:/var/lib/mysql  # 使用宿主机目录
```

## 常见问题排查

### 1. 端口冲突

#### 问题描述
```
Error: Port 3306 is already allocated
```

#### 解决方案
```bash
# 查看端口占用
netstat -ano | findstr :3306  # Windows
lsof -i :3306                 # macOS/Linux

# 修改docker-compose.yml中的端口映射
ports:
  - "3307:3306"
```

### 2. MySQL启动失败

#### 问题描述
```
MySQL init process failed
```

#### 解决方案
```bash
# 查看MySQL日志
docker-compose logs mysql

# 常见原因：
# 1. SQL脚本语法错误
# 2. 内存不足
# 3. 数据卷权限问题

# 清理数据卷重新初始化
docker-compose down -v
docker-compose up -d
```

### 3. 应用连接数据库失败

#### 问题描述
```
Communications link failure
```

#### 解决方案
```bash
# 检查MySQL健康状态
docker-compose ps

# 等待MySQL完全启动（健康检查通过）
# 通常需要30秒到1分钟

# 检查网络连接
docker exec - warehouse-app ping mysql
```

### 4. 内存不足

#### 问题描述
```
Container killed due to memory limit
```

#### 解决方案
```bash
# 增加Docker内存限制
# Windows/macOS: Docker Desktop -> Settings -> Resources -> Memory

# 或者在docker-compose.yml中限制应用内存
services:
  app:
    deploy:
      resources:
        limits:
          memory: 512M
```

### 5. 镜像拉取失败

#### 问题描述
```
Error response from daemon: pull access denied
```

#### 解决方案
```bash
# 检查网络连接
ping hub.docker.com

# 使用国内镜像源（可选）
# 编辑Docker配置文件
# Windows: C:\Users\<用户名>\.docker\daemon.json
# macOS/Linux: ~/.docker/daemon.json

{
  "registry-mirrors": [
    "https://mirror.ccs.tencentyun.com",
    "https://docker.mirrors.ustc.edu.cn"
  ]
}

# 重启Docker服务
```

## 维护操作

### 查看日志
```bash
# 查看所有服务日志
docker-compose logs

# 实时查看日志
docker-compose logs -f

# 查看最近100行日志
docker-compose logs --tail=100
```

### 停止服务
```bash
# 停止所有服务
docker-compose down

# 停止并删除数据卷（会丢失数据）
docker-compose down -v

# 停止并删除镜像
docker-compose down --rmi all
```

### 重启服务
```bash
# 重启所有服务
docker-compose restart

# 重启特定服务
docker-compose restart app
docker-compose restart mysql
```

### 备份数据
```bash
# 备份MySQL数据
docker exec warehouse-mysql mysqldump -u root -p123456 warehouse > backup_$(date +%Y%m%d_%H%M%S).sql

# 备份数据卷
docker run --rm -v warehouse_mysql-data:/data -v $(pwd):/backup alpine tar czf /backup/mysql-data-backup.tar.gz -C /data .
```

### 恢复数据
```bash
# 恢复SQL备份
docker exec -i warehouse-mysql mysql -u root -p123456 warehouse < backup.sql

# 恢复数据卷
docker run --rm -v warehouse_mysql-data:/data -v $(pwd):/backup alpine sh -c "cd /data && tar xzf /backup/mysql-data-backup.tar.gz"
```

## 生产环境建议

### 1. 安全配置
- 修改默认密码
- 使用强密码策略
- 限制数据库访问IP
- 启用SSL连接

### 2. 性能优化
- 调整JVM参数
- 优化MySQL配置
- 配置连接池参数
- 启用缓存

### 3. 监控配置
- 配置日志收集
- 设置健康检查
- 监控资源使用
- 配置告警

### 4. 备份策略
- 定期备份数据库
- 备份应用配置
- 测试恢复流程
- 异地备份

## 联系支持

如遇到问题，请提供以下信息：
1. 操作系统版本
2. Docker版本
3. 错误日志
4. 复现步骤

---

**最后更新**：2024年
**版本**：1.0