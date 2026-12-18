FROM eclipse-temurin:25-jdk@sha256:a3004be8af9de358fb952d3535a3c3475d16d32430b9dff29f91a6fb8f9c8677 AS build
WORKDIR /src
COPY gradlew settings.gradle.kts build.gradle.kts ./
COPY gradle gradle
# NOTE: the wrapper jar is the first code from the repo that runs, so it must be the jar that
# gradle/actions/wrapper-validation accepted in CI. The wrapper then checks the Gradle download
# against distributionSha256Sum. A wrapper upgrade changes both: update this checksum in the same
# pull request, and CI checks the new jar against Gradle's published checksums.
RUN echo "7d3a4ac4de1c32b59bc6a4eb8ecb8e612ccd0cf1ae1e99f66902da64df296172  gradle/wrapper/gradle-wrapper.jar" | sha256sum --check --strict \
 && grep -Eq '^distributionSha256Sum=[0-9a-f]{64}$' gradle/wrapper/gradle-wrapper.properties
RUN --mount=type=cache,target=/root/.gradle ./gradlew --no-daemon -q dependencies > /dev/null
COPY src src
RUN --mount=type=cache,target=/root/.gradle ./gradlew --no-daemon -q bootJar \
 && java -Djarmode=tools -jar build/libs/matcha.jar extract --layers --launcher --destination /app

FROM eclipse-temurin:25-jre@sha256:daac5882d913911e9e6a8636545b89fa774963a97a2f18f57825d288246ff15a
# NOTE: the newest base image still ships OS packages with fixed CVEs, so the image takes the
# Ubuntu security updates at build time. Pebble (a service manager the JVM never uses) is
# removed because its Go runtime has known vulnerabilities.
RUN apt-get update \
 && apt-get upgrade -y --no-install-recommends \
 && rm -rf /var/lib/apt/lists/* /usr/bin/pebble \
 && useradd --system --uid 10001 matcha
WORKDIR /app
COPY --from=build /app/dependencies/ ./
COPY --from=build /app/spring-boot-loader/ ./
COPY --from=build /app/snapshot-dependencies/ ./
COPY --from=build /app/application/ ./
USER matcha
ENV JAVA_TOOL_OPTIONS="-XX:MaxRAMPercentage=70 -XX:+ExitOnOutOfMemoryError"
EXPOSE 3000 8081
ENTRYPOINT ["java", "org.springframework.boot.loader.launch.JarLauncher"]
