# Warehouse System - 项目开发指南

## 项目概述

仓库管理系统（Warehouse Management System），基于 Spring Boot 2.2.1 构建的 Web 应用，提供商品、客户、供应商、进销存等完整的仓库业务管理功能，以及用户、角色、权限等系统管理功能。

## 技术栈

| 类别 | 技术 | 版本 |
|:---|:---|:---|
| 后端框架 | Spring Boot | 2.2.1 |
| Java 版本 | Java | 8 |
| ORM | MyBatis Plus | 3.2.0 |
| 权限认证 | Apache Shiro | 1.4.0 |
| 数据库连接池 | Druid | - |
| 模板引擎 | Thymeleaf | - |
| API 文档 | Swagger2 | - |
| 数据库 | MySQL | 5.7+ |
| 工具库 | Lombok、Hutool、FastJSON | - |
| 前端框架 | Layui | - |

## 项目结构

```
src/main/java/com/yeqifu/
├── WarehouseApplication.java          # 启动类
├── bus/                               # 业务模块
│   ├── cache/                         # BusinessCacheAspect 业务缓存切面
│   ├── controller/                    # 8 个业务控制器
│   │   ├── BusinessController         # 首页统计
│   │   ├── CustomerController         # 客户管理
│   │   ├── GoodsController            # 商品管理
│   │   ├── InportController           # 进货管理
│   │   ├── OutportController          # 出货管理
│   │   ├── ProviderController         # 供应商管理
│   │   ├── SalesController            # 销售管理
│   │   └── SalesbackController        # 销售退货
│   ├── entity/                        # 7 个业务实体类
│   ├── mapper/                        # 7 个 Mapper 接口
│   ├── service/                       # 7 个 Service 接口 + 实现
│   └── vo/                            # 7 个视图对象
├── sys/                               # 系统模块
│   ├── cache/                         # CacheAspect 系统缓存切面
│   ├── common/                        # 公共类
│   │   ├── ActiverUser                # 活动用户
│   │   ├── AppFileUtils               # 文件工具
│   │   ├── Constast                   # 常量定义
│   │   ├── DataGridView               # 数据表格返回封装
│   │   ├── ResultObj                  # 统一返回对象
│   │   ├── PinyinUtils                # 拼音工具
│   │   ├── TreeNode / TreeNodeBuilder # 树形结构
│   │   └── WebUtils                   # Web 工具
│   ├── config/                        # 配置类
│   │   ├── MybatisPlusConfig          # MP 分页插件
│   │   ├── ShiroAutoConfiguration     # Shiro 自动配置
│   │   └── Swagger2AutoConfiguration  # Swagger 配置
│   ├── controller/                    # 8 个系统控制器
│   │   ├── LoginController            # 登录（含验证码）
│   │   ├── UserController             # 用户管理
│   │   ├── RoleController             # 角色管理
│   │   ├── DeptController             # 部门管理
│   │   ├── MenuController             # 菜单管理
│   │   ├── PermissionController       # 权限管理
│   │   ├── NoticeController           # 公告管理
│   │   └── LoginfoController          # 日志管理
│   ├── entity/                        # 6 个系统实体
│   ├── mapper/                        # 6 个系统 Mapper
│   ├── realm/                         # UserRealm（Shiro Realm）
│   ├── service/                       # 6 个系统 Service
│   └── vo/                            # 6 个系统 Vo
```

## 资源文件

| 路径 | 说明 |
|:---|:---|
| `src/main/resources/application.yml` | 主配置文件：数据源、Thymeleaf、MyBatis Plus、Shiro |
| `src/main/resources/templates/system/` | 系统模块 Thymeleaf 模板 |
| `src/main/resources/templates/business/` | 业务模块 Thymeleaf 模板 |
| `src/main/resources/static/resources/` | Layui 前端框架及静态资源 |
| `src/main/resources/mapper/` | MyBatis XML 映射文件 |
| `warehouse.sql` | 数据库初始化脚本 |

## 构建与运行

### 本地构建

```bash
# 构建 JAR 包（跳过测试）
mvn clean package -DskipTests

# 运行应用（默认端口 8888）
java -jar target/warehouse-0.0.1-SNAPSHOT.jar
```

### Docker 部署

```bash
# 构建并启动全部服务（MySQL + App）
docker-compose up -d

# 查看服务状态
docker-compose ps

# 查看日志
docker-compose logs -f

# 停止服务
docker-compose down
```

## 环境变量

数据源配置可通过环境变量覆盖：

| 环境变量 | 默认值 | 说明 |
|:---|:---|:---|
| `SPRING_DATASOURCE_URL` | `jdbc:mysql://localhost:3306/warehouse?...` | 数据库连接 URL |
| `SPRING_DATASOURCE_USERNAME` | `root` | 数据库用户名 |
| `SPRING_DATASOURCE_PASSWORD` | `123456` | 数据库密码 |

## 开发规范

- **Java 版本**：Java 8 语法，不使用 Java 8 以上特性
- **包名**：`com.yeqifu`
- **分层架构**：`controller` -> `service` -> `mapper` -> `entity / vo`
- **权限控制**：通过 Shiro 注解和配置实现路由级权限
- **数据访问**：MyBatis Plus 实现基础 CRUD，复杂查询使用 XML 映射
- **返回封装**：`DataGridView` 用于分页表格数据，`ResultObj` 用于操作结果
- **缓存**：`BusinessCacheAspect`（业务缓存）和 `CacheAspect`（系统缓存）通过 AOP 切面实现
- **代码生成工具**：Lombok 注解简化实体类（`@Data`、`@EqualsAndHashCode` 等）
- **文件上传**：通过 `AppFileUtils` 工具类统一处理
