import kotlinx.kover.gradle.plugin.dsl.CoverageUnit

plugins {
    alias(libs.plugins.kotlin.jvm)
    alias(libs.plugins.kotlin.spring)
    alias(libs.plugins.spring.boot)
    alias(libs.plugins.ktlint)
    alias(libs.plugins.detekt)
    alias(libs.plugins.kover)
}

group = "app.matcha"
version = "0.1.0"

repositories {
    mavenCentral()
}

java {
    toolchain {
        languageVersion = JavaLanguageVersion.of(25)
    }
}

ktlint {
    version.set(
        libs.versions.ktlint.cli
            .get(),
    )
}

detekt {
    buildUponDefaultConfig = true
    allRules = true
    parallel = true
    config.setFrom(rootDir.resolve("config/detekt/detekt.yml"))
}

kotlin {
    compilerOptions {
        allWarningsAsErrors = true
        extraWarnings = true
        progressiveMode = true
        freeCompilerArgs.add("-Xjsr305=strict")
    }
}

// NOTE: patched versions of transitive dependencies with known vulnerabilities (osv-scanner in CI).
// They apply to every configuration, the lint tools' too. Drop an entry once its parent ships the fix.
val patchedVersions =
    mapOf(
        "at.yawk.lz4:lz4-java" to "1.11.4",
        "org.xerial.snappy:snappy-java" to "1.1.10.9",
        "com.fasterxml.jackson.core:jackson-core" to "2.22.3",
        "com.fasterxml.jackson.core:jackson-databind" to "2.22.3",
        "ch.qos.logback:logback-core" to "1.5.34",
        "ch.qos.logback:logback-classic" to "1.5.34",
        "io.opentelemetry:opentelemetry-api" to "1.67.0",
        "io.opentelemetry:opentelemetry-context" to "1.67.0",
    )

configurations.configureEach {
    resolutionStrategy.eachDependency {
        val module = "${requested.group}:${requested.name}"
        when {
            // org.lz4 stopped releasing; its fixes ship as the drop-in at.yawk.lz4 fork.
            module == "org.lz4:lz4-java" -> {
                useTarget("at.yawk.lz4:lz4-java:${patchedVersions.getValue("at.yawk.lz4:lz4-java")}")
                because("org.lz4:lz4-java has unfixed vulnerabilities")
            }

            module == "com.google.guava:guava" -> {
                val flavor = requested.version.orEmpty().substringAfterLast('-', "jre")
                useVersion("33.7.2-$flavor")
                because("GHSA-xxph-c9ww-hj94")
            }

            module in patchedVersions -> {
                useVersion(patchedVersions.getValue(module))
                because("known vulnerabilities in older versions")
            }
        }
    }
}

dependencies {
    implementation(platform(org.springframework.boot.gradle.plugin.SpringBootPlugin.BOM_COORDINATES))
    implementation(platform(libs.spring.modulith.bom))
    testImplementation(platform(org.springframework.boot.gradle.plugin.SpringBootPlugin.BOM_COORDINATES))
    testImplementation(platform(libs.spring.modulith.bom))

    implementation("org.springframework.boot:spring-boot-starter-webmvc")
    implementation("org.springframework.boot:spring-boot-starter-validation")
    implementation("org.springframework.boot:spring-boot-starter-restclient")
    implementation("org.springframework.boot:spring-boot-starter-actuator")
    implementation("org.springframework.boot:spring-boot-starter-security")
    implementation("org.springframework.boot:spring-boot-starter-oauth2-resource-server")
    implementation("org.springframework.boot:spring-boot-starter-jdbc")
    implementation("org.springframework.boot:spring-boot-starter-flyway")
    implementation("org.springframework.boot:spring-boot-starter-kafka")
    implementation("org.flywaydb:flyway-database-postgresql")
    implementation("org.springframework.modulith:spring-modulith-starter-core")
    implementation("org.springframework.modulith:spring-modulith-starter-jdbc")
    implementation("org.springframework.modulith:spring-modulith-events-kafka")
    implementation("tools.jackson.module:jackson-module-kotlin")
    implementation("tools.jackson.dataformat:jackson-dataformat-csv")
    implementation("tools.jackson.dataformat:jackson-dataformat-yaml")
    implementation("org.jetbrains.kotlin:kotlin-reflect")
    runtimeOnly("org.postgresql:postgresql")
    runtimeOnly("io.micrometer:micrometer-registry-prometheus")
    runtimeOnly("org.springframework.modulith:spring-modulith-actuator")

    testImplementation("org.springframework.boot:spring-boot-starter-webmvc-test")
    testImplementation("org.springframework.boot:spring-boot-starter-security-test")
    testImplementation("org.springframework.boot:spring-boot-testcontainers")
    testImplementation("org.springframework.modulith:spring-modulith-starter-test")
    testImplementation("org.testcontainers:testcontainers-junit-jupiter")
    testImplementation("org.testcontainers:testcontainers-postgresql")
    testImplementation("org.testcontainers:testcontainers-kafka")
    testImplementation("org.jetbrains.kotlin:kotlin-test-junit5")
    testImplementation(libs.openapi.request.validator.mockmvc)
    testImplementation(libs.json.schema.validator)
    testImplementation("com.fasterxml.jackson.dataformat:jackson-dataformat-yaml")
    testImplementation("com.nimbusds:nimbus-jose-jwt")
    testRuntimeOnly("org.junit.platform:junit-platform-launcher")
}

tasks.withType<Test> {
    useJUnitPlatform()
    systemProperty("matcha.contracts.dir", rootDir.resolve("../contracts").canonicalPath)
    inputs.dir(rootDir.resolve("../contracts")).withPropertyName("contracts").withPathSensitivity(PathSensitivity.RELATIVE)
}

tasks.bootJar {
    archiveFileName = "matcha.jar"
}

tasks.jar {
    enabled = false
}

// The floors are the coverage measured when the gate was added, rounded down: raise them as tests are added,
// never lower them.
kover {
    reports {
        verify {
            rule {
                bound {
                    coverageUnits = CoverageUnit.LINE
                    minValue = 95
                }
                bound {
                    coverageUnits = CoverageUnit.BRANCH
                    minValue = 73
                }
            }
        }
    }
}

// The plain detekt task has no type resolution, so rules that need types (UnsafeCallOnNullableType,
// UnsafeCast, IgnoredReturnValue and others) only run in detektMain and detektTest.
tasks.check {
    dependsOn(tasks.named("detektMain"), tasks.named("detektTest"), tasks.named("koverVerify"))
}

// detekt gives detektTest the plain main jar as the friend path that may see main's internals, but this build
// only makes the boot jar, so detektTest gets the main class folders instead.
tasks.named<dev.detekt.gradle.Detekt>("detektTest") {
    friendPaths.setFrom(sourceSets.main.map { it.output.classesDirs })
}
