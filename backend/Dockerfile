# Build
FROM eclipse-temurin:25-jdk AS build
WORKDIR /src
COPY gradlew settings.gradle.kts build.gradle.kts ./
COPY gradle gradle
RUN ./gradlew --no-daemon -q dependencies > /dev/null
COPY src src
RUN ./gradlew --no-daemon -q bootJar \
 && java -Djarmode=tools -jar build/libs/matcha.jar extract --layers --launcher --destination /app

# Run
FROM eclipse-temurin:25-jre
RUN useradd --system --uid 10001 matcha
WORKDIR /app
COPY --from=build /app/dependencies/ ./
COPY --from=build /app/spring-boot-loader/ ./
COPY --from=build /app/snapshot-dependencies/ ./
COPY --from=build /app/application/ ./
USER matcha
# Container memory limits are set in Compose (ADR-0006); the heap follows them.
ENV JAVA_TOOL_OPTIONS="-XX:MaxRAMPercentage=70 -XX:+ExitOnOutOfMemoryError"
EXPOSE 3000 8081
ENTRYPOINT ["java", "org.springframework.boot.loader.launch.JarLauncher"]
