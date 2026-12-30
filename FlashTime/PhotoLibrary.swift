//
//  PhotoLibrary.swift
//  FlashTime
//
//  Les deux interactions avec la photothèque propres à l'app (jamais au
//  widget) : supprimer une photo et être prévenu quand la bibliothèque change.
//

import Foundation
internal import Photos

/// `nonisolated` : PhotoKit exécute ses blocs hors du thread principal.
nonisolated enum PhotoLibrary {

    enum DeletionResult: Sendable {
        case deleted
        /// L'utilisateur a refusé dans la confirmation d'iOS.
        case cancelled
        case failed
    }

    /// Demande à iOS de supprimer la photo. Le système affiche toujours sa
    /// propre confirmation, puis place la photo dans « Suppressions récentes ».
    static func delete(id: String) async -> DeletionResult {
        let assets = PHAsset.fetchAssets(withLocalIdentifiers: [id], options: nil)
        // Déjà supprimée depuis l'app Photos : rien à faire.
        guard assets.count > 0 else { return .deleted }
        do {
            try await PHPhotoLibrary.shared().performChanges {
                let targets = PHAsset.fetchAssets(withLocalIdentifiers: [id], options: nil)
                PHAssetChangeRequest.deleteAssets(targets)
            }
        } catch {
            return (error as? PHPhotosError)?.code == .userCancelled ? .cancelled : .failed
        }
        HiddenPhotos.setHidden(false, for: [id])
        if FavoritePhotos.identifiers.contains(id) {
            FavoritePhotos.toggle(id)
        }
        return .deleted
    }
}

/// Signale les changements de la photothèque (suppression, ajout, synchro
/// iCloud). S'enregistre à la création : à n'instancier qu'une fois l'accès
/// accordé, sinon iOS afficherait sa demande d'autorisation trop tôt.
nonisolated final class PhotoLibraryObserver: NSObject, PHPhotoLibraryChangeObserver, Sendable {

    private let onChange: @Sendable () -> Void

    init(onChange: @escaping @Sendable () -> Void) {
        self.onChange = onChange
        super.init()
        PHPhotoLibrary.shared().register(self)
    }

    deinit {
        PHPhotoLibrary.shared().unregisterChangeObserver(self)
    }

    func photoLibraryDidChange(_ changeInstance: PHChange) {
        onChange()
    }
}
