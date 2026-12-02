# Stage 1: Build with Gradle and JDK 17
FROM gradle:8.10.2-jdk17-alpine AS build
WORKDIR /src
COPY build.gradle settings.gradle ./
COPY gradle ./gradle
COPY src ./src
RUN gradle bootJar --no-daemon

# Stage 2: Runtime with JRE 17 only
FROM eclipse-temurin:17-jre-alpine
WORKDIR /app

RUN addgroup -g 1001 -S appgroup && adduser -u 1001 -S appuser -G appgroup

COPY --from=build --chown=1001:1001 /src/build/libs/shoplite.jar /app/shoplite.jar

ARG APP_VERSION=dev
ENV APP_VERSION=${APP_VERSION}

USER 1001
EXPOSE 8080
ENTRYPOINT ["java", "-jar", "/app/shoplite.jar"]

