# 第一阶段：使用Maven和Java 8构建项目
FROM maven:3.6-jdk-8 AS builder

# 设置工作目录
WORKDIR /build

# 复制pom.xml文件并下载依赖（利用Docker缓存层）
COPY pom.xml .
RUN mvn dependency:go-offline -B

# 复制源代码
COPY src ./src

# 构建项目，跳过测试
RUN mvn clean package -DskipTests -B

# 运行阶段（使用同一基础镜像，避免镜像源拉取问题）
FROM maven:3.6-jdk-8

WORKDIR /app

COPY --from=builder /build/target/warehouse-0.0.1-SNAPSHOT.jar app.jar

EXPOSE 8888

ENTRYPOINT ["java", "-jar", "app.jar"]