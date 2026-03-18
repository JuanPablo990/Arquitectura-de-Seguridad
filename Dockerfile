# ── Stage 1: Build ──────────────────────────────────────────────────
FROM maven:3.9-eclipse-temurin-17 AS build
WORKDIR /app
COPY pom.xml .
RUN mvn dependency:go-offline -q
COPY src ./src
RUN mvn clean package -DskipTests -q

# ── Stage 2: Run ────────────────────────────────────────────────────
FROM eclipse-temurin:17-jre
WORKDIR /app

# Copy the fat JAR from the build stage
COPY --from=build /app/target/secureweb-1.0-SNAPSHOT.jar app.jar

# Copy the keystore into the image
COPY src/main/resources/keystore/ecikeystore.p12 /app/keystore/ecikeystore.p12

# Expose HTTPS port
EXPOSE 5000

# Run (env vars injected by docker-compose)
ENTRYPOINT ["java", "-jar", "app.jar"]
