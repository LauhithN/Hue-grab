import Foundation
import simd
import UIKit

actor ColorExtractionService {
    func extractPalette(from image: UIImage) async throws -> [PaletteColor] {
        try await Task.detached(priority: .userInitiated) {
            guard let cgImage = image.preparedCGImage else {
                throw ExtractionError.invalidSource
            }

            let samples = Self.sampledVectors(from: cgImage)
            guard !samples.isEmpty else {
                throw ExtractionError.noPixels
            }

            let clustered = Self.clusterColors(from: samples, targetCount: AppConstants.Palette.colorCount)
            return Self.sortedDisplayPalette(clustered)
        }.value
    }
}

private extension ColorExtractionService {
    struct SampleVector {
        let color: SIMD3<Double>
        let weight: Double
    }

    struct Cluster {
        let centroid: SIMD3<Double>
        let score: Double
    }

    static func sampledVectors(from cgImage: CGImage) -> [SampleVector] {
        let width = cgImage.width
        let height = cgImage.height
        let bytesPerPixel = 4
        let bytesPerRow = width * bytesPerPixel
        var rawPixels = [UInt8](repeating: 0, count: height * bytesPerRow)

        guard
            let context = CGContext(
                data: &rawPixels,
                width: width,
                height: height,
                bitsPerComponent: 8,
                bytesPerRow: bytesPerRow,
                space: CGColorSpaceCreateDeviceRGB(),
                bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue
            )
        else {
            return []
        }

        context.draw(cgImage, in: CGRect(x: 0, y: 0, width: width, height: height))

        let strideValue = max(1, Int(sqrt(Double(width * height) / 1800.0)))
        var vectors: [SampleVector] = []
        vectors.reserveCapacity(max(800, (width / strideValue) * (height / strideValue)))

        for y in stride(from: 0, to: height, by: strideValue) {
            for x in stride(from: 0, to: width, by: strideValue) {
                let index = (y * bytesPerRow) + (x * bytesPerPixel)
                let alpha = Double(rawPixels[index + 3]) / 255.0
                guard alpha > 0.72 else { continue }

                let red = Double(rawPixels[index]) / 255.0
                let green = Double(rawPixels[index + 1]) / 255.0
                let blue = Double(rawPixels[index + 2]) / 255.0
                let vector = SIMD3(red, green, blue)

                let maxComponent = max(red, max(green, blue))
                let minComponent = min(red, min(green, blue))
                let saturation = maxComponent == 0 ? 0 : (maxComponent - minComponent) / maxComponent
                let luminance = (0.2126 * red) + (0.7152 * green) + (0.0722 * blue)
                let weight = 1.0 + (saturation * 0.65) + (abs(luminance - 0.5) * 0.18)

                vectors.append(SampleVector(color: vector, weight: weight))
            }
        }

        return vectors
    }

    static func clusterColors(from samples: [SampleVector], targetCount: Int) -> [PaletteColor] {
        let clusterCount = max(targetCount + 2, 7)
        var centroids = seededCentroids(from: samples, count: clusterCount)

        for _ in 0..<9 {
            var sums = Array(repeating: SIMD3<Double>(repeating: 0), count: centroids.count)
            var weights = Array(repeating: 0.0, count: centroids.count)

            for sample in samples {
                let nearestIndex = nearestCentroidIndex(for: sample.color, centroids: centroids)
                sums[nearestIndex] += sample.color * sample.weight
                weights[nearestIndex] += sample.weight
            }

            for index in centroids.indices where weights[index] > 0 {
                centroids[index] = sums[index] / weights[index]
            }
        }

        var clusters: [Cluster] = []
        for centroid in centroids {
            let score = samples.reduce(into: 0.0) { partialResult, sample in
                let distance = simd_distance(sample.color, centroid)
                if distance < 0.18 {
                    partialResult += sample.weight * (1.0 - distance)
                }
            }

            let uiColor = UIColor(
                red: centroid.x,
                green: centroid.y,
                blue: centroid.z,
                alpha: 1
            )
            let saturation = uiColor.hsbComponents.saturation
            let weightedScore = score * (0.95 + (saturation * 0.24))
            clusters.append(Cluster(centroid: centroid, score: weightedScore))
        }

        clusters.sort { $0.score > $1.score }

        var palette: [PaletteColor] = []
        for cluster in clusters {
            let candidate = PaletteColor(
                red: cluster.centroid.x,
                green: cluster.centroid.y,
                blue: cluster.centroid.z
            )

            guard isDistinct(candidate, comparedTo: palette) else { continue }
            palette.append(candidate)

            if palette.count == targetCount {
                return palette
            }
        }

        let histogramCandidates = histogramFallbacks(from: samples)
        for candidate in histogramCandidates where palette.count < targetCount {
            guard isDistinct(candidate, comparedTo: palette) else { continue }
            palette.append(candidate)
        }

        if palette.count < targetCount {
            palette = expandedPalette(from: palette, targetCount: targetCount)
        }

        if palette.count < targetCount {
            let defaults: [PaletteColor] = [
                PaletteColor(red: 0.91, green: 0.42, blue: 0.49),
                PaletteColor(red: 0.95, green: 0.72, blue: 0.37),
                PaletteColor(red: 0.25, green: 0.63, blue: 0.81),
                PaletteColor(red: 0.19, green: 0.74, blue: 0.58),
                PaletteColor(red: 0.17, green: 0.18, blue: 0.24)
            ]

            for candidate in defaults where palette.count < targetCount {
                guard isDistinct(candidate, comparedTo: palette) else { continue }
                palette.append(candidate)
            }
        }

        return Array(palette.prefix(targetCount))
    }

    static func sortedDisplayPalette(_ colors: [PaletteColor]) -> [PaletteColor] {
        let chromatic = colors
            .filter { $0.saturation > 0.12 }
            .sorted { lhs, rhs in
                if abs(lhs.hue - rhs.hue) > 0.02 {
                    return lhs.hue < rhs.hue
                }
                return lhs.luminance > rhs.luminance
            }

        let neutrals = colors
            .filter { $0.saturation <= 0.12 }
            .sorted { $0.luminance > $1.luminance }

        let combined = chromatic + neutrals
        return combined.isEmpty ? colors : combined
    }

    static func seededCentroids(from samples: [SampleVector], count: Int) -> [SIMD3<Double>] {
        let sorted = samples.sorted { $0.weight > $1.weight }
        guard let first = sorted.first?.color else { return [] }

        var centroids = [first]
        while centroids.count < count {
            let next = sorted.max { lhs, rhs in
                candidateScore(lhs.color, centroids: centroids, weight: lhs.weight) <
                candidateScore(rhs.color, centroids: centroids, weight: rhs.weight)
            }

            guard let nextColor = next?.color else { break }
            centroids.append(nextColor)
        }

        return centroids
    }

    static func candidateScore(_ color: SIMD3<Double>, centroids: [SIMD3<Double>], weight: Double) -> Double {
        let distance = centroids.map { simd_distance(color, $0) }.min() ?? 0
        return distance * weight
    }

    static func nearestCentroidIndex(for color: SIMD3<Double>, centroids: [SIMD3<Double>]) -> Int {
        centroids.enumerated()
            .min(by: { simd_distance(color, $0.element) < simd_distance(color, $1.element) })?
            .offset ?? 0
    }

    static func histogramFallbacks(from samples: [SampleVector]) -> [PaletteColor] {
        var buckets: [Int: (sum: SIMD3<Double>, weight: Double)] = [:]

        for sample in samples {
            let quantizedRed = Int(sample.color.x * 11.0)
            let quantizedGreen = Int(sample.color.y * 11.0)
            let quantizedBlue = Int(sample.color.z * 11.0)
            let key = (quantizedRed << 8) | (quantizedGreen << 4) | quantizedBlue

            var bucket = buckets[key] ?? (SIMD3<Double>(repeating: 0), 0)
            bucket.sum += sample.color * sample.weight
            bucket.weight += sample.weight
            buckets[key] = bucket
        }

        return buckets.values
            .sorted { $0.weight > $1.weight }
            .map { bucket in
                let value = bucket.sum / bucket.weight
                return PaletteColor(red: value.x, green: value.y, blue: value.z)
            }
    }

    static func expandedPalette(from colors: [PaletteColor], targetCount: Int) -> [PaletteColor] {
        guard let anchor = colors.first else { return colors }

        var palette = colors
        let brightnessDeltas = [-0.22, 0.18, -0.1, 0.28, 0.1]

        for delta in brightnessDeltas where palette.count < targetCount {
            let candidate = anchor.adjustedBrightness(delta)
            guard isDistinct(candidate, comparedTo: palette) else { continue }
            palette.append(candidate)
        }

        for existing in colors where palette.count < targetCount {
            let candidates = [existing.adjustedBrightness(-0.18), existing.adjustedBrightness(0.14)]
            for candidate in candidates where palette.count < targetCount {
                guard isDistinct(candidate, comparedTo: palette) else { continue }
                palette.append(candidate)
            }
        }

        return palette
    }

    static func isDistinct(_ candidate: PaletteColor, comparedTo colors: [PaletteColor]) -> Bool {
        colors.allSatisfy { existing in
            candidate.distance(to: existing) > AppConstants.Palette.minimumDistance
        }
    }

    enum ExtractionError: LocalizedError {
        case invalidSource
        case noPixels
    }
}

private extension UIImage {
    var preparedCGImage: CGImage? {
        if let cgImage { return cgImage }

        let renderer = UIGraphicsImageRenderer(size: size)
        let renderedImage = renderer.image { _ in
            draw(in: CGRect(origin: .zero, size: size))
        }
        return renderedImage.cgImage
    }
}
