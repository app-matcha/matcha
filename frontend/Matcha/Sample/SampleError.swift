//
//  SampleError.swift
//  Matcha
//

#if DEBUG
    nonisolated enum SampleError: Error {
        case unavailable
        case notFound
    }
#endif
