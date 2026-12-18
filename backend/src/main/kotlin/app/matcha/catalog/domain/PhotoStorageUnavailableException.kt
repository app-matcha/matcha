package app.matcha.catalog.domain

/** Photo storage is not set up on this server, so no photo can be stored. */
class PhotoStorageUnavailableException : RuntimeException("Photo storage is not set up on this server")
