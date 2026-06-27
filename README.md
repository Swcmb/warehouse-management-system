# 仓库管理系统（Warehouse Management System）

一个基于 Spring Boot 的轻量级仓库管理系统，提供完整的商品进销存管理和系统管理功能。

## 功能特性

### 业务管理

- **商品管理**：商品信息的增删改查，支持图片上传
- **客户管理**：客户资料维护与查询
- **供应商管理**：供应商信息管理
- **进货管理**：商品入库记录与库存更新
- **出货管理**：商品出库记录与库存扣减
- **销售管理**：销售记录跟踪
- **销售退货**：退货处理与库存回退
- **首页统计**：业务数据汇总展示

### 系统管理

- **用户管理**：用户账号的增删改查
- **角色管理**：角色定义与权限分配
- **部门管理**：组织架构树形管理
- **菜单管理**：动态菜单配置
- **权限管理**：基于角色的细粒度权限控制
- **公告管理**：系统公告发布
- **日志管理**：操作日志记录与查询
- **登录认证**：账号密码登录 + 验证码

## 技术栈

| 类别 | 技术 |
|:---|:---|
| 后端框架 | Spring Boot 2.2.1 |
| Java 版本 | Java 8 |
| ORM | MyBatis Plus 3.2.0 |
| 权限认证 | Apache Shiro 1.4.0 |
| 数据库连接池 | Druid |
| 模板引擎 | Thymeleaf |
| API 文档 | Swagger2 |
| 数据库 | MySQL 5.7+ |
| 前端框架 | Layui |
| 工具库 | Lombok、Hutool、FastJSON |

## 快速开始

### 方式一：本地运行

**环境要求：** JDK 8+、Maven 3.5+、MySQL 5.7+

```bash
# 1. 创建数据库并导入初始化脚本
mysql -u root -p -e "CREATE DATABASE warehouse DEFAULT CHARACTER SET utf8mb4;"
mysql -u root -p warehouse < warehouse.sql

# 2. 构建项目
mvn clean package -DskipTests

# 3. 启动应用
java -jar target/warehouse-0.0.1-SNAPSHOT.jar
```

应用启动后访问：http://localhost:8888

### 方式二：Docker 部署

**环境要求：** Docker 20.10+、Docker Compose 2.0+

```bash
# 一键启动（MySQL + 应用）
docker-compose up -d

# 查看服务状态
docker-compose ps
```

应用启动后访问：http://localhost:8888

> Docker 部署详细说明请参考 [DOCKER_README.md](./DOCKER_README.md)

## 默认账号

| 字段 | 值 |
|:---|:---|
| 用户名 | `admin` |
| 密码 | `123456` |

## 项目结构

```
warehouse-system/
├── Dockerfile              # Docker 多阶段构建文件
├── docker-compose.yml      # Docker Compose 编排配置
├── warehouse.sql           # 数据库初始化脚本
├── pom.xml                 # Maven 项目配置
└── src/main/
    ├── java/com/yeqifu/
    │   ├── WarehouseApplication.java   # 启动类
    │   ├── bus/                        # 业务模块
    │   │   ├── controller/             # 业务控制器（商品/客户/供应商/进销存）
    │   │   ├── entity/                 # 业务实体
    │   │   ├── mapper/                 # 数据访问层
    │   │   ├── service/                # 业务逻辑层
    │   │   └── vo/                     # 视图对象
    │   └── sys/                        # 系统模块
    │       ├── common/                 # 公共工具类
    │       ├── config/                 # 配置类（Shiro/Swagger/MyBatis Plus）
    │       ├── controller/             # 系统控制器（用户/角色/权限/菜单）
    │       ├── entity/                 # 系统实体
    │       ├── mapper/                 # 系统数据访问层
    │       ├── realm/                  # Shiro 认证 Realm
    │       ├── service/                # 系统业务逻辑层
    │       └── vo/                     # 系统视图对象
    └── resources/
        ├── application.yml             # 应用配置
        ├── mapper/                     # MyBatis XML 映射文件
        ├── templates/                  # Thymeleaf 页面模板
        └── static/resources/           # Layui 前端框架及静态资源
```

## 环境变量

部署时可通过环境变量覆盖数据库连接配置：

| 环境变量 | 默认值 | 说明 |
|:---|:---|:---|
| `SPRING_DATASOURCE_URL` | `jdbc:mysql://localhost:3306/warehouse?...` | 数据库连接 URL |
| `SPRING_DATASOURCE_USERNAME` | `root` | 数据库用户名 |
| `SPRING_DATASOURCE_PASSWORD` | `123456` | 数据库密码 |
