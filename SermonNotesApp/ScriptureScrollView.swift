import SwiftUI
import UIKit

#if os(iOS)
// MARK: - Scripture Scroll View (SwiftUI Wrapper)
struct ScriptureScrollView: View {
    let scripture: InspiringScripture
    @State private var isExpanded = false

    var body: some View {
        ScriptureScrollViewRepresentable(scripture: scripture, isExpanded: $isExpanded)
            .frame(height: 120) // Peek height
    }
}

// MARK: - UIViewRepresentable for UIScrollView
struct ScriptureScrollViewRepresentable: UIViewRepresentable {
    let scripture: InspiringScripture
    @Binding var isExpanded: Bool

    func makeUIView(context: Context) -> UIView {
        let containerView = UIView()
        containerView.backgroundColor = .clear

        // Create scroll view
        let scrollView = UIScrollView()
        scrollView.translatesAutoresizingMaskIntoConstraints = false
        scrollView.backgroundColor = UIColor.systemBackground.withAlphaComponent(0.95)
        scrollView.layer.cornerRadius = 16
        scrollView.layer.maskedCorners = [.layerMinXMinYCorner, .layerMaxXMinYCorner]
        scrollView.layer.shadowColor = UIColor.black.cgColor
        scrollView.layer.shadowOpacity = 0.1
        scrollView.layer.shadowOffset = CGSize(width: 0, height: -2)
        scrollView.layer.shadowRadius = 8
        scrollView.showsVerticalScrollIndicator = false
        scrollView.bounces = true
        scrollView.alwaysBounceVertical = true
        scrollView.delegate = context.coordinator

        // Create content stack
        let stackView = UIStackView()
        stackView.translatesAutoresizingMaskIntoConstraints = false
        stackView.axis = .vertical
        stackView.spacing = 12
        stackView.alignment = .center
        stackView.layoutMargins = UIEdgeInsets(top: 20, left: 24, bottom: 20, right: 24)
        stackView.isLayoutMarginsRelativeArrangement = true

        // Add drag indicator
        let dragIndicator = UIView()
        dragIndicator.translatesAutoresizingMaskIntoConstraints = false
        dragIndicator.backgroundColor = UIColor.systemGray3
        dragIndicator.layer.cornerRadius = 2.5
        stackView.addArrangedSubview(dragIndicator)

        NSLayoutConstraint.activate([
            dragIndicator.widthAnchor.constraint(equalToConstant: 40),
            dragIndicator.heightAnchor.constraint(equalToConstant: 5)
        ])

        // Add scripture reference label
        let referenceLabel = UILabel()
        referenceLabel.text = scripture.reference
        referenceLabel.font = UIFont.systemFont(ofSize: 16, weight: .semibold)
        referenceLabel.textColor = UIColor(red: 0.5, green: 0.5, blue: 0.5, alpha: 1.0)
        referenceLabel.textAlignment = .center
        referenceLabel.numberOfLines = 1
        stackView.addArrangedSubview(referenceLabel)

        // Add scripture text label
        let textLabel = UILabel()
        textLabel.text = scripture.text
        textLabel.font = UIFont.systemFont(ofSize: 15, weight: .regular)
        textLabel.textColor = UIColor(red: 0.4, green: 0.4, blue: 0.4, alpha: 1.0)
        textLabel.textAlignment = .center
        textLabel.numberOfLines = 0
        textLabel.lineBreakMode = .byWordWrapping
        stackView.addArrangedSubview(textLabel)

        scrollView.addSubview(stackView)
        containerView.addSubview(scrollView)

        // Layout constraints
        NSLayoutConstraint.activate([
            scrollView.leadingAnchor.constraint(equalTo: containerView.leadingAnchor),
            scrollView.trailingAnchor.constraint(equalTo: containerView.trailingAnchor),
            scrollView.topAnchor.constraint(equalTo: containerView.topAnchor),
            scrollView.bottomAnchor.constraint(equalTo: containerView.bottomAnchor),

            stackView.topAnchor.constraint(equalTo: scrollView.topAnchor),
            stackView.leadingAnchor.constraint(equalTo: scrollView.leadingAnchor),
            stackView.trailingAnchor.constraint(equalTo: scrollView.trailingAnchor),
            stackView.bottomAnchor.constraint(equalTo: scrollView.bottomAnchor),
            stackView.widthAnchor.constraint(equalTo: scrollView.widthAnchor)
        ])

        // Store references in coordinator
        context.coordinator.scrollView = scrollView
        context.coordinator.stackView = stackView

        return containerView
    }

    func updateUIView(_ uiView: UIView, context: Context) {
        // No updates needed
    }

    func makeCoordinator() -> Coordinator {
        Coordinator(isExpanded: $isExpanded)
    }

    class Coordinator: NSObject, UIScrollViewDelegate {
        @Binding var isExpanded: Bool
        weak var scrollView: UIScrollView?
        weak var stackView: UIStackView?

        init(isExpanded: Binding<Bool>) {
            self._isExpanded = isExpanded
        }

        func scrollViewDidScroll(_ scrollView: UIScrollView) {
            // Track if user is scrolling up (expanding)
            if scrollView.contentOffset.y < 0 {
                isExpanded = true
            }
        }

        func scrollViewDidEndDragging(_ scrollView: UIScrollView, willDecelerate decelerate: Bool) {
            // Snap back to original position when user releases
            snapBack(scrollView: scrollView, animated: true)
        }

        func scrollViewDidEndDecelerating(_ scrollView: UIScrollView) {
            // Also snap back after deceleration
            snapBack(scrollView: scrollView, animated: true)
        }

        private func snapBack(scrollView: UIScrollView, animated: Bool) {
            // Animate back to top (hiding the content again)
            UIView.animate(withDuration: animated ? 0.3 : 0.0, delay: 0, usingSpringWithDamping: 0.8, initialSpringVelocity: 0.5, options: .curveEaseInOut) {
                scrollView.contentOffset = .zero
            } completion: { _ in
                self.isExpanded = false
            }
        }
    }
}

#else
// MARK: - macOS Fallback
struct ScriptureScrollView: View {
    let scripture: InspiringScripture

    var body: some View {
        VStack(spacing: 12) {
            Rectangle()
                .fill(Color.gray.opacity(0.3))
                .frame(width: 40, height: 5)
                .cornerRadius(2.5)

            Text(scripture.reference)
                .font(.system(size: 16, weight: .semibold))
                .foregroundColor(Color(hex: "808080"))

            Text(scripture.text)
                .font(.system(size: 15))
                .foregroundColor(Color(hex: "666666"))
                .multilineTextAlignment(.center)
                .padding(.horizontal, 24)
        }
        .padding(.vertical, 20)
        .frame(maxWidth: .infinity)
        .frame(height: 120)
        .background(Color(NSColor.windowBackgroundColor).opacity(0.95))
        .cornerRadius(16)
        .shadow(color: Color.black.opacity(0.1), radius: 8, x: 0, y: -2)
    }
}
#endif
