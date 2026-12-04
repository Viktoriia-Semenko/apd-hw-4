import UIKit
import SnapKit

final class DiscoveryViewController: UIViewController {
    private(set) var state: DiscoveryState = .loading
    private let loader: DiscoveryLoader
    private let favoritesStore: FavoritesStore
    private let automaticallyLoads: Bool

    init(
        service: any CatService,
        favoritesStore: FavoritesStore,
        automaticallyLoads: Bool = true
    ) {
        self.loader = DiscoveryLoader(service: service)
        self.favoritesStore = favoritesStore
        self.automaticallyLoads = automaticallyLoads
        super.init(nibName: nil, bundle: nil)
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) is not supported")
    }

    private let scrollView = UIScrollView()
    private let stackView: UIStackView = {
        let stack = UIStackView()
        stack.axis = .vertical
        stack.alignment = .fill
        stack.spacing = 16
        return stack
    }()

    private let titleLabel: UILabel = {
        let label = UILabel()
        label.text = "Discovery"
        label.font = .preferredFont(forTextStyle: .largeTitle)
        label.textColor = .label
        label.numberOfLines = 0
        label.adjustsFontForContentSizeCategory = true
        label.accessibilityTraits.insert(.header)
        return label
    }()

    private let loadingIndicator: UIActivityIndicatorView = {
        let indicator = UIActivityIndicatorView(style: .large)
        indicator.hidesWhenStopped = true
        indicator.isAccessibilityElement = true
        indicator.accessibilityIdentifier = "cat.loading"
        indicator.accessibilityLabel = "Loading cat"
        return indicator
    }()

    private let catImageView: UIImageView = {
        let imageView = UIImageView()
        imageView.contentMode = .scaleAspectFit
        imageView.tintColor = .label
        imageView.isAccessibilityElement = true
        imageView.accessibilityIdentifier = "cat.image"
        imageView.accessibilityLabel = "Cat image"
        imageView.accessibilityTraits = .image
        return imageView
    }()

    private let nameLabel: UILabel = {
        let label = UILabel()
        label.font = .preferredFont(forTextStyle: .title1)
        label.textColor = .label
        label.textAlignment = .center
        label.numberOfLines = 0
        label.adjustsFontForContentSizeCategory = true
        label.accessibilityIdentifier = "cat.name"
        label.isAccessibilityElement = true
        return label
    }()

    private let breedLabel: UILabel = {
        let label = UILabel()
        label.font = .preferredFont(forTextStyle: .body)
        label.textColor = .secondaryLabel
        label.textAlignment = .center
        label.numberOfLines = 0
        label.adjustsFontForContentSizeCategory = true
        return label
    }()

    private let errorLabel: UILabel = {
        let label = UILabel()
        label.text = "Unable to load a cat. Please try again."
        label.font = .preferredFont(forTextStyle: .body)
        label.textColor = .label
        label.textAlignment = .center
        label.numberOfLines = 0
        label.adjustsFontForContentSizeCategory = true
        label.isAccessibilityElement = true
        label.accessibilityIdentifier = "cat.error"
        return label
    }()

    private let nextButton: UIButton = {
        let button = UIButton(type: .system)
        var configuration = UIButton.Configuration.filled()
        configuration.title = "Next"
        button.configuration = configuration
        button.accessibilityIdentifier = "cat.next"
        return button
    }()

    private let favoriteButton: UIButton = {
        let button = UIButton(type: .system)
        var configuration = UIButton.Configuration.tinted()
        configuration.title = "Favorite"
        configuration.image = UIImage(systemName: "heart")
        configuration.imagePadding = 8
        button.configuration = configuration
        button.accessibilityIdentifier = "cat.favorite"
        return button
    }()

    private let retryButton: UIButton = {
        let button = UIButton(type: .system)
        var configuration = UIButton.Configuration.filled()
        configuration.title = "Retry"
        button.configuration = configuration
        button.accessibilityIdentifier = "cat.retry"
        return button
    }()

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .systemBackground
        setupUI()
        render(state)
        setupActions()
        if automaticallyLoads {
            requestCat()
        }
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        updateFavoriteAppearance()
    }

    private func setupActions() {
        nextButton.addAction(UIAction { [weak self] _ in
            guard let self, case .loaded = self.state else { return }
            self.requestCat()
        }, for: .touchUpInside)

        favoriteButton.addAction(UIAction { [weak self] _ in
            guard let self, case .loaded(let cat) = self.state else { return }
            self.favoritesStore.add(cat)
            self.updateFavoriteAppearance()
        }, for: .touchUpInside)

        retryButton.addAction(UIAction { [weak self] _ in
            guard let self, case .error = self.state else { return }
            self.requestCat()
        }, for: .touchUpInside)
    }

    private func requestCat() {
        loader.request { [weak self] state in
            self?.render(state)
        }
    }

    private func setupUI() {
        view.addSubview(scrollView)
        scrollView.addSubview(stackView)

        let components: [UIView] = [
            titleLabel,
            loadingIndicator,
            catImageView,
            nameLabel,
            breedLabel,
            errorLabel,
            nextButton,
            favoriteButton,
            retryButton
        ]

        components.forEach { stackView.addArrangedSubview($0) }

        scrollView.snp.makeConstraints { make in
            make.edges.equalTo(view.safeAreaLayoutGuide)
        }

        stackView.snp.makeConstraints { make in
            make.edges.equalTo(scrollView.contentLayoutGuide).inset(24)
            make.width.equalTo(scrollView.frameLayoutGuide).offset(-48)
        }

        catImageView.snp.makeConstraints { make in
            make.height.equalTo(180).priority(999)
        }

        [nextButton, favoriteButton, retryButton].forEach { button in
            button.snp.makeConstraints { make in
                make.height.greaterThanOrEqualTo(44).priority(999)
            }
        }
    }

    func render(_ state: DiscoveryState) {
        self.state = state
        guard isViewLoaded else { return }

        loadingIndicator.stopAnimating()
        loadingIndicator.isHidden = true
        catImageView.isHidden = true
        catImageView.image = nil
        nameLabel.isHidden = true
        nameLabel.text = nil
        nameLabel.accessibilityValue = nil
        breedLabel.isHidden = true
        breedLabel.text = nil
        errorLabel.isHidden = true
        setAction(nextButton, available: false)
        setAction(favoriteButton, available: false)
        setAction(retryButton, available: false)

        switch state {
        case .loading:
            loadingIndicator.isHidden = false
            loadingIndicator.startAnimating()
        case .loaded(let cat):
            catImageView.image = UIImage(systemName: cat.imageName)
            catImageView.isHidden = false
            nameLabel.text = cat.id.capitalized
            nameLabel.accessibilityValue = cat.id
            nameLabel.isHidden = false
            breedLabel.text = cat.breedName
            breedLabel.isHidden = false
            setAction(nextButton, available: true)
            setAction(favoriteButton, available: true)
        case .error:
            errorLabel.isHidden = false
            setAction(retryButton, available: true)
        }
        updateFavoriteAppearance()
    }

    private func updateFavoriteAppearance() {
        guard case .loaded(let cat) = state else { return }
        let isFavorite = favoritesStore.cats.contains { $0.id == cat.id }
        var configuration = favoriteButton.configuration
        configuration?.title = isFavorite ? "Favorited" : "Favorite"
        configuration?.image = UIImage(systemName: isFavorite ? "heart.fill" : "heart")
        configuration?.baseForegroundColor = isFavorite ? .systemRed : .systemBlue
        favoriteButton.configuration = configuration
        favoriteButton.accessibilityLabel = isFavorite ? "Favorited" : "Favorite"
        favoriteButton.accessibilityValue = isFavorite ? "Saved" : "Not saved"
    }

    private func setAction(_ button: UIButton, available: Bool) {
        button.isEnabled = available
        button.isHidden = !available
    }
}
