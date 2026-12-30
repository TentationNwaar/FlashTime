//
//  MemoryDetailView.swift
//  FlashTime
//

import SwiftUI
import UIKit

/// Affichage plein écran des souvenirs du jour.
///
/// - balayage horizontal : souvenir suivant / précédent ;
/// - balayage vers le bas : fermeture ;
/// - pincement ou double toucher : zoom sur la photo ;
/// - toucher : masque ou réaffiche les commandes ;
/// - barre inférieure : partager, favori, masquer du widget, ouvrir Photos,
///   supprimer.
struct MemoryDetailView: View {

    /// Liste reçue à l'ouverture ; voir `memories` pour celle affichée.
    private let allMemories: [MemoryPhoto]
    let isHidden: (MemoryPhoto) -> Bool
    let onToggleHidden: (MemoryPhoto) -> Void
    /// Prévient l'écran appelant qu'un favori a changé.
    let onFavoritesChanged: () -> Void

    /// Commandes toujours claires : la vue est sur fond noir, quel que soit
    /// le thème de l'app.
    static let light = Color(red: 0.949, green: 0.941, blue: 0.925)

    @Environment(\.dismiss) private var dismiss
    @Environment(\.openURL) private var openURL
    @ObservedObject private var premium = PremiumStore.shared
    @State private var favoriteIDs = FavoritePhotos.identifiers
    @State private var showPremium = false
    @State private var currentID: String
    @State private var showsChrome = true
    @State private var dragOffset: CGFloat = 0
    /// Images déjà chargées, pour le partage de la photo courante.
    @State private var images: [String: UIImage] = [:]
    /// Force le rafraîchissement de l'état « masqué » après un changement.
    @State private var hiddenToggleCount = 0
    /// Vrai pendant un zoom : le glissement vers le bas sert alors à se
    /// déplacer dans la photo, plus à fermer.
    @State private var isZoomed = false
    /// Photos supprimées depuis cette vue, retirées du défilement.
    @State private var deletedIDs: Set<String> = []
    @State private var isDeleting = false
    @State private var deletionFailed = false

    private var memories: [MemoryPhoto] {
        allMemories.filter { !deletedIDs.contains($0.id) }
    }

    init(
        memories: [MemoryPhoto],
        startID: String,
        isHidden: @escaping (MemoryPhoto) -> Bool,
        onToggleHidden: @escaping (MemoryPhoto) -> Void,
        onFavoritesChanged: @escaping () -> Void = {}
    ) {
        self.allMemories = memories
        self.isHidden = isHidden
        self.onToggleHidden = onToggleHidden
        self.onFavoritesChanged = onFavoritesChanged
        _currentID = State(initialValue: startID)
    }

    private var current: MemoryPhoto? {
        memories.first { $0.id == currentID }
    }

    private var currentIndex: Int {
        memories.firstIndex { $0.id == currentID } ?? 0
    }

    var body: some View {
        ZStack {
            Color.black
                .opacity(1 - min(abs(dragOffset) / 600, 0.6))
                .ignoresSafeArea()

            TabView(selection: $currentID) {
                ForEach(memories) { memory in
                    DetailPage(
                        memory: memory,
                        isActive: memory.id == currentID,
                        onLoad: { image in images[memory.id] = image },
                        onZoomChange: { zoomed in isZoomed = zoomed },
                        onTap: toggleChrome
                    )
                    .tag(memory.id)
                }
            }
            .tabViewStyle(.page(indexDisplayMode: .never))
            .ignoresSafeArea()
            .offset(y: dragOffset)
            .simultaneousGesture(dismissGesture)
            .onChange(of: currentID) { _, _ in isZoomed = false }

            if showsChrome {
                chrome
                    .transition(.opacity)
            }
        }
        .statusBarHidden(!showsChrome)
        .sheet(isPresented: $showPremium) { PremiumView() }
        .alert(L10n.deleteFailed, isPresented: $deletionFailed) {
            Button(L10n.close, role: .cancel) {}
        }
        .sensoryFeedback(.selection, trigger: hiddenToggleCount)
    }

    private func toggleChrome() {
        withAnimation(.easeOut(duration: 0.2)) { showsChrome.toggle() }
    }

    // MARK: - Commandes

    private var chrome: some View {
        VStack(spacing: 0) {
            HStack {
                if memories.count > 1 {
                    Text("\(currentIndex + 1)/\(memories.count)")
                        .font(FT.Typography.body(12).monospacedDigit())
                        .tracking(1)
                        .foregroundStyle(Self.light.opacity(0.75))
                        .padding(.horizontal, 10)
                        .frame(height: 40)
                        .background(.black.opacity(0.25))
                }
                Spacer()
                iconButton("xmark", label: L10n.close) { dismiss() }
            }
            .padding(.horizontal, 20)
            .padding(.top, 12)

            Spacer()

            if let current {
                caption(for: current)
                    .padding(.bottom, 18)

                actions(for: current)
                    .padding(.bottom, 28)
            }
        }
        .offset(y: dragOffset)
    }

    private func caption(for memory: MemoryPhoto) -> some View {
        VStack(spacing: 5) {
            Text(memory.title)
                .font(FT.Typography.screenTitle(16))
                .tracking(FT.Metric.titleTracking)
                .foregroundStyle(Self.light)

            Text(memory.subtitle)
                .font(FT.Typography.body(12))
                .foregroundStyle(Self.light.opacity(0.6))
        }
        .padding(.vertical, 14)
        .padding(.horizontal, 34)
        .background(.black.opacity(0.35))
        .overlay {
            Rectangle()
                .stroke(Self.light.opacity(0.25), lineWidth: FT.Metric.hairline)
        }
        .accessibilityElement(children: .combine)
    }

    private func actions(for memory: MemoryPhoto) -> some View {
        // Lecture de hiddenToggleCount : la vue se recalcule après un changement.
        let hidden = hiddenToggleCount >= 0 && isHidden(memory)

        return HStack(spacing: 12) {
            if let image = images[memory.id] {
                let shared = Image(uiImage: image)
                ShareLink(
                    item: shared,
                    preview: SharePreview(memory.title, image: shared)
                ) {
                    iconLabel("square.and.arrow.up")
                }
                // Sans style explicite, iOS ajoute un fond arrondi au ShareLink.
                .buttonStyle(.plain)
                .accessibilityLabel(L10n.share)
            } else {
                iconLabel("square.and.arrow.up")
                    .opacity(0.35)
                    .accessibilityHidden(true)
            }

            let favorite = favoriteIDs.contains(memory.id)
            iconButton(
                favorite ? "heart.fill" : "heart",
                label: favorite ? L10n.removeFavorite : L10n.addFavorite,
                highlighted: favorite
            ) {
                guard premium.isPremium else {
                    showPremium = true
                    return
                }
                FavoritePhotos.toggle(memory.id)
                favoriteIDs = FavoritePhotos.identifiers
                hiddenToggleCount += 1
                onFavoritesChanged()
            }

            iconButton(
                hidden ? "eye.slash" : "eye",
                label: hidden ? L10n.showInWidget : L10n.hideFromWidget,
                highlighted: hidden
            ) {
                onToggleHidden(memory)
                hiddenToggleCount += 1
            }

            // Ouvre l'app Photos. iOS ne permet pas à une autre app d'y ouvrir
            // une photo précise : l'app s'ouvre sur sa photothèque.
            iconButton("photo.on.rectangle", label: L10n.openInPhotos) {
                if let url = URL(string: "photos-redirect://") {
                    openURL(url)
                }
            }

            // Pas de confirmation maison : iOS affiche toujours la sienne.
            iconButton("trash", label: L10n.deletePhoto) {
                Task { await delete(memory) }
            }
            .disabled(isDeleting)
        }
    }

    private func delete(_ memory: MemoryPhoto) async {
        guard !isDeleting else { return }
        isDeleting = true
        defer { isDeleting = false }

        switch await PhotoLibrary.delete(id: memory.id) {
        case .cancelled:
            return
        case .failed:
            deletionFailed = true
        case .deleted:
            favoriteIDs = FavoritePhotos.identifiers
            onFavoritesChanged()
            let list = memories
            guard let index = list.firstIndex(where: { $0.id == memory.id }), list.count > 1 else {
                dismiss()
                return
            }
            // On passe à la suivante (ou à la précédente en fin de liste).
            let next = index + 1 < list.count ? list[index + 1] : list[index - 1]
            images[memory.id] = nil
            currentID = next.id
            deletedIDs.insert(memory.id)
        }
    }

    private func iconButton(
        _ symbol: String,
        label: String,
        highlighted: Bool = false,
        action: @escaping () -> Void
    ) -> some View {
        Button(action: action) {
            iconLabel(symbol, highlighted: highlighted)
        }
        .buttonStyle(.plain)
        .accessibilityLabel(label)
    }

    private func iconLabel(_ symbol: String, highlighted: Bool = false) -> some View {
        Image(systemName: symbol)
            .font(.system(size: 15, weight: .light))
            .foregroundStyle(highlighted ? FT.Palette.accent : Self.light)
            .frame(width: 44, height: 44)
            .background(.black.opacity(0.25))
            .overlay {
                Rectangle()
                    .stroke(Self.light.opacity(0.35), lineWidth: FT.Metric.hairline)
            }
    }

    // MARK: - Fermeture par balayage

    private var dismissGesture: some Gesture {
        DragGesture(minimumDistance: 24)
            .onChanged { value in
                // Photo zoomée : le geste sert à se déplacer dans l'image.
                guard !isZoomed else { return }
                // On ne réagit qu'aux gestes nettement verticaux, pour ne pas
                // gêner le défilement horizontal entre les photos.
                let t = value.translation
                guard abs(t.height) > abs(t.width) * 1.4, t.height > 0 else { return }
                dragOffset = t.height
            }
            .onEnded { value in
                guard !isZoomed else { return }
                if dragOffset > 140 || value.predictedEndTranslation.height > 400 {
                    dismiss()
                } else {
                    withAnimation(.spring(duration: 0.3)) { dragOffset = 0 }
                }
            }
    }
}

// MARK: - Page

/// Une photo, chargée à la demande quand la page devient visible.
private struct DetailPage: View {

    let memory: MemoryPhoto
    /// Page affichée à l'écran : seule celle-ci lit sa vidéo.
    let isActive: Bool
    let onLoad: (UIImage) -> Void
    let onZoomChange: (Bool) -> Void
    let onTap: () -> Void

    @State private var image: UIImage?

    var body: some View {
        ZStack {
            Color.clear

            if memory.kind == .video, PremiumAccess.isUnlocked {
                MemoryVideoView(memory: memory, isActive: isActive)
            } else if memory.kind == .livePhoto, PremiumAccess.isUnlocked {
                // L'image fixe s'affiche d'abord ; la Live Photo la remplace dès
                // qu'elle est chargée (appui long pour la lire).
                ZStack {
                    if let image {
                        Image(uiImage: image).resizable().scaledToFit()
                    }
                    MemoryLivePhotoView(memory: memory)
                }
                .contentShape(Rectangle())
                .onTapGesture(perform: onTap)
            } else if let image {
                ZoomableImageView(image: image, onZoomChange: onZoomChange, onSingleTap: onTap)
                    .ignoresSafeArea()
                    .transition(.opacity)
            } else {
                ProgressView()
                    .tint(MemoryDetailView.light.opacity(0.6))
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                    .contentShape(Rectangle())
                    .onTapGesture(perform: onTap)
            }
        }
        .accessibilityElement()
        .accessibilityLabel("\(memory.title), \(memory.subtitle)")
        .accessibilityAddTraits(.isImage)
        .task(id: memory.id) {
            guard image == nil, memory.kind != .video else { return }
            // Taille généreuse : PhotoKit renvoie au plus la taille réelle de la
            // photo, donc on ne gaspille rien sur les images plus petites.
            // Elle garde aussi la photo nette quand on zoome.
            let target = CGSize(width: 3000, height: 3000)
            let data = await MemoriesFetcher.imageData(
                for: memory.id,
                targetSize: target,
                cropping: .fit,
                compression: 0.9
            )
            guard let data, let loaded = UIImage(data: data) else { return }
            withAnimation(.easeOut(duration: 0.3)) { image = loaded }
            onLoad(loaded)
        }
    }
}

// MARK: - Zoom

/// Photo zoomable : pincement (jusqu'à 4×), double toucher pour zoomer sur un
/// point ou revenir à la taille normale, déplacement dans la photo zoomée.
/// S'appuie sur `UIScrollView`, qui gère ces gestes nativement ; à la taille
/// normale, le balayage horizontal reste libre pour passer à la photo suivante.
private struct ZoomableImageView: UIViewRepresentable {

    let image: UIImage
    let onZoomChange: (Bool) -> Void
    let onSingleTap: () -> Void

    func makeUIView(context: Context) -> ZoomScrollView {
        let view = ZoomScrollView()
        view.delegate = context.coordinator
        view.image = image

        let doubleTap = UITapGestureRecognizer(
            target: context.coordinator,
            action: #selector(Coordinator.handleDoubleTap(_:))
        )
        doubleTap.numberOfTapsRequired = 2
        let singleTap = UITapGestureRecognizer(
            target: context.coordinator,
            action: #selector(Coordinator.handleSingleTap(_:))
        )
        // Le toucher simple attend d'être sûr que ce n'est pas un double toucher.
        singleTap.require(toFail: doubleTap)
        view.addGestureRecognizer(doubleTap)
        view.addGestureRecognizer(singleTap)
        return view
    }

    func updateUIView(_ view: ZoomScrollView, context: Context) {
        context.coordinator.parent = self
        if view.image !== image {
            view.image = image
        }
    }

    func makeCoordinator() -> Coordinator { Coordinator(parent: self) }

    final class Coordinator: NSObject, UIScrollViewDelegate {
        var parent: ZoomableImageView
        private var wasZoomed = false

        init(parent: ZoomableImageView) {
            self.parent = parent
        }

        func viewForZooming(in scrollView: UIScrollView) -> UIView? {
            (scrollView as? ZoomScrollView)?.imageView
        }

        func scrollViewDidZoom(_ scrollView: UIScrollView) {
            (scrollView as? ZoomScrollView)?.centerContent()
            let zoomed = scrollView.zoomScale > scrollView.minimumZoomScale + 0.01
            if zoomed != wasZoomed {
                wasZoomed = zoomed
                parent.onZoomChange(zoomed)
            }
        }

        @objc func handleDoubleTap(_ gesture: UITapGestureRecognizer) {
            guard let view = gesture.view as? ZoomScrollView else { return }
            if view.zoomScale > view.minimumZoomScale + 0.01 {
                view.setZoomScale(view.minimumZoomScale, animated: true)
            } else {
                // Zoom 2,5× centré sur le point touché.
                let point = gesture.location(in: view.imageView)
                let scale: CGFloat = 2.5
                let size = CGSize(width: view.bounds.width / scale, height: view.bounds.height / scale)
                let rect = CGRect(
                    x: point.x - size.width / 2,
                    y: point.y - size.height / 2,
                    width: size.width,
                    height: size.height
                )
                view.zoom(to: rect, animated: true)
            }
        }

        @objc func handleSingleTap(_ gesture: UITapGestureRecognizer) {
            parent.onSingleTap()
        }
    }
}

/// Vue de défilement qui contient la photo, ajustée à l'écran puis centrée.
private final class ZoomScrollView: UIScrollView {

    let imageView = UIImageView()
    private var fittedForSize: CGSize = .zero

    var image: UIImage? {
        get { imageView.image }
        set {
            imageView.image = newValue
            fittedForSize = .zero
            setZoomScale(minimumZoomScale, animated: false)
            setNeedsLayout()
        }
    }

    override init(frame: CGRect) {
        super.init(frame: frame)
        minimumZoomScale = 1
        maximumZoomScale = 4
        bouncesZoom = true
        alwaysBounceVertical = false
        alwaysBounceHorizontal = false
        showsVerticalScrollIndicator = false
        showsHorizontalScrollIndicator = false
        contentInsetAdjustmentBehavior = .never
        decelerationRate = .fast
        backgroundColor = .clear
        imageView.contentMode = .scaleAspectFit
        imageView.isUserInteractionEnabled = true
        addSubview(imageView)
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) n'est pas utilisé")
    }

    override func layoutSubviews() {
        super.layoutSubviews()
        // On ne recalcule l'ajustement qu'à la taille normale, et seulement
        // si l'écran a changé (rotation) : jamais pendant un zoom.
        guard zoomScale <= minimumZoomScale + 0.001,
              bounds.size != fittedForSize,
              bounds.width > 0, bounds.height > 0,
              let image = imageView.image,
              image.size.width > 0, image.size.height > 0 else { return }

        let ratio = min(bounds.width / image.size.width, bounds.height / image.size.height)
        let fitted = CGSize(width: image.size.width * ratio, height: image.size.height * ratio)
        imageView.frame = CGRect(origin: .zero, size: fitted)
        contentSize = fitted
        fittedForSize = bounds.size
        centerContent()
    }

    /// Centre la photo quand elle est plus petite que l'écran.
    func centerContent() {
        let horizontal = max(0, (bounds.width - contentSize.width) / 2)
        let vertical = max(0, (bounds.height - contentSize.height) / 2)
        contentInset = UIEdgeInsets(top: vertical, left: horizontal, bottom: vertical, right: horizontal)
    }
}
