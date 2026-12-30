//
//  MemoriesFetcher.swift
//  FlashTime — code partagé entre l'app et le widget
//
//  Cœur de l'app : retrouve dans la photothèque les photos prises le même
//  jour/mois qu'aujourd'hui, les années précédentes.
//

internal import Photos
import UIKit

nonisolated enum MemoriesFetcher {

    // MARK: - Recherche des souvenirs

    /// Retourne les photos prises le même jour et le même mois que `reference`,
    /// une année antérieure. Ne charge aucune image : uniquement des métadonnées,
    /// donc peu coûteux en mémoire (utilisable depuis l'extension widget).
    ///
    /// - Parameters:
    ///   - reference: la date « aujourd'hui » (injectable pour les tests).
    ///   - settings: fenêtre d'années et filtres.
    /// - Returns: souvenirs triés du plus ancien au plus récent.
    static func todaysMemories(
        reference: Date = Date(),
        settings: MemorySettings = .load(),
        includeVideos: Bool = false,
        calendar: Calendar = .current
    ) -> [MemoryPhoto] {

        let today = calendar.dateComponents([.year, .month, .day], from: reference)
        guard let currentYear = today.year,
              let month = today.month,
              let day = today.day else { return [] }

        // Une plage [00:00, 24:00[ par année ciblée.
        var ranges: [(year: Int, start: Date, end: Date)] = []
        let lowerBound = max(1, settings.minYearsBack)
        let upperBound = max(lowerBound, settings.maxYearsBack)

        for delta in lowerBound...upperBound {
            var components = DateComponents()
            components.year = currentYear - delta
            components.month = month
            components.day = day
            components.hour = 0

            guard let candidate = calendar.date(from: components) else { continue }
            // Le calendrier est « lenient » : un 29 février inexistant devient le
            // 1er mars. On écarte ces dates pour ne pas fausser le libellé.
            let check = calendar.dateComponents([.month, .day], from: candidate)
            guard check.month == month, check.day == day else { continue }

            let start = calendar.startOfDay(for: candidate)
            guard let end = calendar.date(byAdding: .day, value: 1, to: start) else { continue }
            ranges.append((currentYear - delta, start, end))
        }

        guard !ranges.isEmpty else { return [] }

        let predicates = ranges.map {
            NSPredicate(
                format: "creationDate >= %@ AND creationDate < %@",
                $0.start as NSDate,
                $0.end as NSDate
            )
        }

        let options = PHFetchOptions()
        options.predicate = NSCompoundPredicate(orPredicateWithSubpredicates: predicates)
        options.sortDescriptors = [NSSortDescriptor(key: "creationDate", ascending: true)]
        // Uniquement la photothèque : les albums partagés et les photos synchronisées
        // depuis un ordinateur sont introuvables ou non supprimables dans Photos.
        options.includeAssetSourceTypes = [.typeUserLibrary]

        // Vidéos : uniquement dans l'app, avec le premium.
        let result = includeVideos
            ? PHAsset.fetchAssets(with: options)
            : PHAsset.fetchAssets(with: .image, options: options)

        var memories: [MemoryPhoto] = []
        memories.reserveCapacity(result.count)

        result.enumerateObjects { asset, _, _ in
            guard let created = asset.creationDate,
                  asset.mediaType == .image || asset.mediaType == .video else { return }

            if settings.excludeScreenshots,
               asset.mediaSubtypes.contains(.photoScreenshot) { return }

            let assetYear = calendar.component(.year, from: created)
            let yearsAgo = currentYear - assetYear
            guard yearsAgo >= 1 else { return }

            memories.append(memory(from: asset, created: created, yearsAgo: yearsAgo))
        }

        return memories
    }

    private static func memory(from asset: PHAsset, created: Date, yearsAgo: Int) -> MemoryPhoto {
        let kind: MemoryPhoto.Kind
        if asset.mediaType == .video {
            kind = .video
        } else if asset.mediaSubtypes.contains(.photoLive) {
            kind = .livePhoto
        } else {
            kind = .photo
        }
        return MemoryPhoto(
            id: asset.localIdentifier,
            creationDate: created,
            yearsAgo: yearsAgo,
            kind: kind,
            duration: asset.duration
        )
    }

    // MARK: - Favoris

    /// Recharge les souvenirs favoris, toutes dates confondues, du plus récent
    /// au plus ancien. Les photos supprimées ou hors photothèque sont ignorées.
    static func favoriteMemories(
        ids: Set<String>,
        reference: Date = Date(),
        calendar: Calendar = .current
    ) -> [MemoryPhoto] {
        guard !ids.isEmpty else { return [] }
        let options = PHFetchOptions()
        options.sortDescriptors = [NSSortDescriptor(key: "creationDate", ascending: false)]
        let result = PHAsset.fetchAssets(withLocalIdentifiers: Array(ids), options: options)
        let currentYear = calendar.component(.year, from: reference)

        var memories: [MemoryPhoto] = []
        result.enumerateObjects { asset, _, _ in
            // La recherche par identifiant peut renvoyer un ancien favori issu d'un
            // album partagé : on le filtre sur la source de la photo elle-même.
            guard asset.sourceType.contains(.typeUserLibrary),
                  let created = asset.creationDate else { return }
            let yearsAgo = max(1, currentYear - calendar.component(.year, from: created))
            memories.append(memory(from: asset, created: created, yearsAgo: yearsAgo))
        }
        return memories
    }

    // MARK: - Dernier souvenir avant la date

    /// Quand un jour ne contient aucun souvenir : remonte jour après jour
    /// jusqu'au plus récent qui en contient, et renvoie ce jour avec ses
    /// souvenirs. `excluding` retire des photos (celles masquées du widget).
    /// Chaque essai ne lit que des métadonnées ; à exécuter hors du thread
    /// principal dans l'app.
    static func latestMemories(
        before reference: Date,
        settings: MemorySettings = .load(),
        includeVideos: Bool = false,
        excluding excluded: Set<String> = [],
        maxDays: Int = 366,
        calendar: Calendar = .current
    ) -> (day: Date, memories: [MemoryPhoto])? {
        // Photothèque vide (ou sélection limitée vide) : inutile de chercher.
        let probe = PHFetchOptions()
        probe.fetchLimit = 1
        guard PHAsset.fetchAssets(with: .image, options: probe).count > 0 else { return nil }

        for offset in 1...max(1, maxDays) {
            guard let day = calendar.date(byAdding: .day, value: -offset, to: reference) else { continue }
            let found = todaysMemories(
                reference: day,
                settings: settings,
                includeVideos: includeVideos,
                calendar: calendar
            ).filter { !excluded.contains($0.id) }
            if !found.isEmpty {
                return (day, found)
            }
        }
        return nil
    }

    // MARK: - Jour le plus proche

    /// Cherche, en s'éloignant alternativement vers l'avant et vers l'arrière,
    /// le jour le plus proche de `reference` qui contient au moins un souvenir.
    /// Chaque essai ne lit que des métadonnées ; l'appel reste néanmoins à
    /// exécuter hors du thread principal.
    static func nearestDayWithMemories(
        from reference: Date,
        settings: MemorySettings,
        maxOffset: Int = 120,
        calendar: Calendar = .current
    ) -> Date? {
        // Photothèque vide (ou sélection limitée vide) : inutile de chercher.
        let probe = PHFetchOptions()
        probe.fetchLimit = 1
        guard PHAsset.fetchAssets(with: .image, options: probe).count > 0 else { return nil }

        for offset in 1...max(1, maxOffset) {
            for sign in [1, -1] {
                guard let day = calendar.date(byAdding: .day, value: offset * sign, to: reference) else {
                    continue
                }
                if !todaysMemories(reference: day, settings: settings, calendar: calendar).isEmpty {
                    return day
                }
            }
        }
        return nil
    }

    // MARK: - Chargement d'image

    /// Cadrage demandé. Ce type maison évite d'exposer `PHImageContentMode` aux
    /// couches d'interface, qui n'ont alors pas à importer PhotoKit.
    enum Cropping {
        /// Remplit la zone, quitte à rogner les bords.
        case fill
        /// Conserve la photo entière.
        case fit

        fileprivate var contentMode: PHImageContentMode {
            switch self {
            case .fill: return .aspectFill
            case .fit: return .aspectFit
            }
        }
    }

    /// Charge une image redimensionnée pour l'affichage, encodée en JPEG.
    ///
    /// On renvoie du `Data` plutôt qu'une `UIImage` : c'est ce qui transite dans
    /// les entrées de timeline WidgetKit, qui sont sérialisées, et cela garde
    /// l'empreinte mémoire de l'extension (limitée à ~30 Mo) sous contrôle.
    static func imageData(
        for assetID: String,
        targetSize: CGSize,
        cropping: Cropping = .fill,
        compression: CGFloat = 0.85
    ) async -> Data? {

        let fetch = PHAsset.fetchAssets(withLocalIdentifiers: [assetID], options: nil)
        guard let asset = fetch.firstObject else { return nil }
        return await imageData(
            for: asset,
            targetSize: targetSize,
            cropping: cropping,
            compression: compression
        )
    }

    static func imageData(
        for asset: PHAsset,
        targetSize: CGSize,
        cropping: Cropping = .fill,
        compression: CGFloat = 0.85
    ) async -> Data? {

        let options = PHImageRequestOptions()
        options.deliveryMode = .highQualityFormat
        options.resizeMode = .exact
        options.isNetworkAccessAllowed = true   // photos stockées dans iCloud
        options.isSynchronous = false

        let image: UIImage? = await withCheckedContinuation { continuation in
            var resumed = false
            PHImageManager.default().requestImage(
                for: asset,
                targetSize: targetSize,
                contentMode: cropping.contentMode,
                options: options
            ) { image, info in
                // Le handler peut être appelé deux fois (version dégradée puis
                // finale) : on ne reprend la continuation qu'une seule fois.
                let degraded = (info?[PHImageResultIsDegradedKey] as? Bool) ?? false
                guard !degraded, !resumed else { return }
                resumed = true
                continuation.resume(returning: image)
            }
        }

        guard let image else { return nil }
        return autoreleasepool { image.jpegData(compressionQuality: compression) }
    }
}
