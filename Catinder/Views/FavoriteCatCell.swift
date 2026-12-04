import UIKit
import SnapKit

final class FavoriteCatCell: UITableViewCell {
    static let reuseIdentifier = "FavoriteCatCell"

    private let catImageView: UIImageView = {
        let imageView = UIImageView()
        imageView.contentMode = .scaleAspectFit
        imageView.tintColor = .label
        imageView.isAccessibilityElement = false
        return imageView
    }()

    private let nameLabel: UILabel = {
        let label = UILabel()
        label.font = .preferredFont(forTextStyle: .headline)
        label.adjustsFontForContentSizeCategory = true
        label.numberOfLines = 0
        label.isAccessibilityElement = true
        return label
    }()

    private let breedLabel: UILabel = {
        let label = UILabel()
        label.font = .preferredFont(forTextStyle: .subheadline)
        label.textColor = .secondaryLabel
        label.adjustsFontForContentSizeCategory = true
        label.numberOfLines = 0
        label.isAccessibilityElement = false
        return label
    }()

    private let removeButton: UIButton = {
        let button = UIButton(type: .system)
        var configuration = UIButton.Configuration.tinted()
        configuration.image = UIImage(systemName: "trash")
        configuration.baseForegroundColor = .systemRed
        button.configuration = configuration
        button.isAccessibilityElement = true
        return button
    }()

    private var onRemove: (() -> Void)?

    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        selectionStyle = .none
        isAccessibilityElement = false
        contentView.isAccessibilityElement = false
        setupUI()
        removeButton.addTarget(self, action: #selector(removeTapped), for: .touchUpInside)
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) is not supported")
    }

    override func prepareForReuse() {
        super.prepareForReuse()
        onRemove = nil
        catImageView.image = nil
        nameLabel.text = nil
        nameLabel.accessibilityIdentifier = nil
        nameLabel.accessibilityLabel = nil
        nameLabel.accessibilityValue = nil
        breedLabel.text = nil
        removeButton.accessibilityIdentifier = nil
        removeButton.accessibilityLabel = nil
    }

    func configure(with cat: Cat, onRemove: @escaping () -> Void) {
        let name = cat.id.capitalized
        catImageView.image = UIImage(systemName: cat.imageName)
        nameLabel.text = name
        nameLabel.accessibilityIdentifier = "favorite.\(cat.id)"
        nameLabel.accessibilityLabel = "\(name), \(cat.breedName)"
        nameLabel.accessibilityValue = cat.id
        breedLabel.text = cat.breedName
        removeButton.accessibilityIdentifier = "favorite.remove.\(cat.id)"
        removeButton.accessibilityLabel = "Remove \(name)"
        self.onRemove = onRemove
    }

    private func setupUI() {
        let labels = UIStackView(arrangedSubviews: [nameLabel, breedLabel])
        labels.axis = .vertical
        labels.alignment = .fill
        labels.spacing = 4

        let row = UIStackView(arrangedSubviews: [catImageView, labels, removeButton])
        row.axis = .horizontal
        row.alignment = .center
        row.spacing = 12
        row.isAccessibilityElement = false
        labels.isAccessibilityElement = false
        contentView.addSubview(row)

        row.snp.makeConstraints { make in
            make.edges.equalTo(contentView).inset(UIEdgeInsets(top: 12, left: 16, bottom: 12, right: 16))
        }
        catImageView.snp.makeConstraints { make in
            make.width.height.equalTo(48)
        }
        removeButton.snp.makeConstraints { make in
            make.width.height.equalTo(44)
        }
        labels.setContentCompressionResistancePriority(.defaultLow, for: .horizontal)
        accessibilityElements = [nameLabel, removeButton]
    }

    @objc private func removeTapped() {
        let action = onRemove
        action?()
    }
}
