import Foundation

nonisolated public func threadLabel() -> String {
    Thread.isMainThread ? "main" : "background"
}
