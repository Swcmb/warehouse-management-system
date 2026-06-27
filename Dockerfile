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

# 第二阶段：运行应用
FROM eclipse-temurin:8-jdk

# 设置工作目录
WORKDIR /app

# 从构建阶段复制生成的JAR文件
COPY --from=builder /build/target/warehouse-0.0.1-SNAPSHOT.jar app.jar

# 暴露应用端口
EXPOSE 8888

# 启动Spring Boot应用
ENTRYPOINT ["java", "-jar", "app.jar"]