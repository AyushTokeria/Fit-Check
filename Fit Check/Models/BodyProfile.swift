import Foundation
import SwiftData

@Model
final class BodyProfile {
    var id: UUID
    var createdAt: Date
    var updatedAt: Date

    var region: Region
    var bodyType: BodyType
    var preferredUnits: MeasurementUnits
    var fitPreference: FitPreference
    var facePhotoID: UUID?
    var braSize: BraSize?
    var faceSource: FaceSource?
    var faceCustomisation: FaceCustomisation?
    var skinToneID: String?

    var heightCm: Double
    var weightKg: Double?
    var shouldersCm: Double?
    var chestCm: Double?
    var waistCm: Double?
    var hipsCm: Double?
    var torsoLengthCm: Double?
    var inseamCm: Double?
    var thighCm: Double?

    init(
        region: Region,
        bodyType: BodyType,
        preferredUnits: MeasurementUnits? = nil,
        fitPreference: FitPreference = .regular,
        facePhotoID: UUID? = nil,
        braSize: BraSize? = nil,
        faceSource: FaceSource? = nil,
        faceCustomisation: FaceCustomisation? = nil,
        skinToneID: String? = nil,
        heightCm: Double,
        weightKg: Double? = nil,
        shouldersCm: Double? = nil,
        chestCm: Double? = nil,
        waistCm: Double? = nil,
        hipsCm: Double? = nil,
        torsoLengthCm: Double? = nil,
        inseamCm: Double? = nil,
        thighCm: Double? = nil
    ) {
        let now = Date()
        self.id = UUID()
        self.createdAt = now
        self.updatedAt = now
        self.region = region
        self.bodyType = bodyType
        self.preferredUnits = preferredUnits ?? region.defaultUnits
        self.fitPreference = fitPreference
        self.facePhotoID = facePhotoID
        self.braSize = braSize
        self.faceSource = faceSource
        self.faceCustomisation = faceCustomisation
        self.skinToneID = skinToneID
        self.heightCm = heightCm
        self.weightKg = weightKg
        self.shouldersCm = shouldersCm
        self.chestCm = chestCm
        self.waistCm = waistCm
        self.hipsCm = hipsCm
        self.torsoLengthCm = torsoLengthCm
        self.inseamCm = inseamCm
        self.thighCm = thighCm
    }
}

extension BodyProfile {
    var typedMeasurements: [MeasurementKind: Double] {
        var values: [MeasurementKind: Double] = [:]
        for kind in MeasurementKind.bodyKinds {
            values[kind] = cm(for: kind)
        }
        return values
    }

    func setCm(_ cm: Double?, for kind: MeasurementKind) {
        switch kind {
        case .height: if let cm { heightCm = cm }
        case .shoulders: shouldersCm = cm
        case .chest: chestCm = cm
        case .waist: waistCm = cm
        case .hips: hipsCm = cm
        case .torsoLength: torsoLengthCm = cm
        case .inseam: inseamCm = cm
        case .thigh: thighCm = cm
        }
    }

    func setMeasurements(_ values: [MeasurementKind: Double]) {
        for kind in MeasurementKind.bodyKinds {
            setCm(values[kind], for: kind)
        }
        updatedAt = .now
    }

    var skinTone: SkinTone {
        SkinTone.tone(id: skinToneID) ?? .default
    }

    func updateSkinTone(_ tone: SkinTone) {
        skinToneID = tone.id
        updatedAt = .now
    }

    func updateFaceCustomisation(_ customisation: FaceCustomisation) {
        faceSource = .custom
        faceCustomisation = customisation
        facePhotoID = nil
        updatedAt = .now
    }

    func useSelfie() {
        faceSource = .selfie
        updatedAt = .now
    }

    func updateBodyType(_ type: BodyType) {
        bodyType = type
        updatedAt = .now
    }

    func updateSelfie(photoID: UUID) {
        faceSource = .selfie
        facePhotoID = photoID
        updatedAt = .now
    }

    func updateBraSize(_ size: BraSize?) {
        braSize = size
        updatedAt = .now
    }

    func updateHeight(cm: Double) {
        heightCm = cm
        updatedAt = .now
    }

    func updateWeight(kg: Double) {
        weightKg = kg
        updatedAt = .now
    }

    func cm(for kind: MeasurementKind) -> Double? {
        switch kind {
        case .height: heightCm
        case .shoulders: shouldersCm
        case .chest: chestCm
        case .waist: waistCm
        case .hips: hipsCm
        case .torsoLength: torsoLengthCm
        case .inseam: inseamCm
        case .thigh: thighCm
        }
    }

    var hasBodyMeasurements: Bool {
        [shouldersCm, chestCm, waistCm, hipsCm, torsoLengthCm, inseamCm, thighCm]
            .allSatisfy { $0 != nil }
    }

    static func sample(bodyType: BodyType = .masc, region: Region = .uk) -> BodyProfile {
        BodyProfile(
            region: region,
            bodyType: bodyType,
            braSize: bodyType == .fem ? BraSize(band: 34, cup: "C", system: region == .us ? .us : .uk) : nil,
            heightCm: 178,
            weightKg: 72,
            shouldersCm: 46,
            chestCm: 98,
            waistCm: 82,
            hipsCm: 98,
            torsoLengthCm: 50,
            inseamCm: 81,
            thighCm: 58
        )
    }
}
