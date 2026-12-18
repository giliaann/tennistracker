import SwiftUI

extension View {
    // Makes a segmented picker one VoiceOver item, e.g. label "Filter", value "All".
    // The option is changed by swiping up or down, like with any adjustable control.
    // The options are the cases of an enum; the rawValue is read as the value.
    func segmentedPickerAccessibility<Option>(label: String, selection: Binding<Option>) -> some View
    where Option: CaseIterable & Equatable & RawRepresentable, Option.RawValue == String {
        let options = Array(Option.allCases)

        return self
            .accessibilityElement(children: .ignore)
            .accessibilityLabel(label)
            .accessibilityValue(selection.wrappedValue.rawValue)
            .accessibilityAdjustableAction { direction in
                if let index = options.firstIndex(of: selection.wrappedValue) {
                    switch direction {
                    case .increment:
                        if index + 1 < options.count {
                            selection.wrappedValue = options[index + 1]
                        }
                    case .decrement:
                        if index > 0 {
                            selection.wrappedValue = options[index - 1]
                        }
                    @unknown default:
                        break
                    }
                }
            }
    }
}
