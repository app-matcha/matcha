package app.matcha.platform.cli

import org.springframework.boot.ApplicationRunner

/**
 * A job the app runs once at startup when its property is set, such as an import. When one is present, `main` closes
 * the app after startup instead of serving requests, and a command that fails makes startup, and so the process, fail.
 */
interface OneOffCommand : ApplicationRunner
