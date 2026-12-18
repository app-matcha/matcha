// Used by CI only: records every resolved dependency in backend/gradle.lockfile, which osv-scanner
// reads. It locks nothing in the build; the lockfile is written on the runner and thrown away.
allprojects {
    dependencyLocking {
        lockAllConfigurations()
    }
}
