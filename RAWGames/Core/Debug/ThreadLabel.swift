import Foundation

nonisolated func threadLabel() -> String {
    Thread.isMainThread ? "main" : "background"
}