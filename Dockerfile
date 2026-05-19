# ========== STAGE 1: BUILD ==========
FROM maven:3.9-eclipse-temurin-21 AS builder
WORKDIR /app

# Копируем только pom.xml для кэширования зависимостей
COPY pom.xml .
RUN mvn dependency:go-offline -B

# Копируем исходный код и собираем
COPY src ./src
RUN mvn clean package -DskipTests -B

# ========== STAGE 2: RUN ==========
FROM eclipse-temurin:21-jre
WORKDIR /app

# Копируем только готовый JAR из stage 1
COPY --from=builder /app/target/*.jar app.jar

# Создаём не-привилегированного пользователя (безопасность)
RUN useradd -m -u 1010 appuser && chown -R appuser:appuser /app
USER appuser

# Экспонируем порт (замените на ваш)
EXPOSE 8080

# Запуск приложения
ENTRYPOINT ["java", "-jar", "app.jar"]