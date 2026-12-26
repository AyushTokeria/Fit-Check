import SwiftUI
import UIKit

extension Image {
    init?(imageData: Data) {
        guard let image = UIImage(data: imageData) else { return nil }
        self.init(uiImage: image)
    }
}
