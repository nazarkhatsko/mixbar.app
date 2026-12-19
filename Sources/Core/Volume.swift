import Foundation

/// The volume of one app: 0 (silent) … 1 (unchanged) … 1.5 (boosted).
public enum Volume {
    public static let range: ClosedRange<Float> = 0...1.5
    public static let unity: Float = 1

    public static func clamp(_ volume: Float) -> Float {
        min(max(volume, range.lowerBound), range.upperBound)
    }

    /// The gain applied to the app's samples.
    public static func gain(volume: Float, muted: Bool) -> Float {
        muted ? 0 : clamp(volume)
    }

    /// Whether the app's audio has to go through MixBar. At 100% and unmuted it keeps its normal path,
    /// so apps nobody touched are never affected.
    public static func needsProcessing(volume: Float, muted: Bool) -> Bool {
        muted || abs(clamp(volume) - unity) > 0.001
    }

    /// "75" for 0.75.
    public static func percent(_ volume: Float) -> Int {
        Int((clamp(volume) * 100).rounded())
    }
}
