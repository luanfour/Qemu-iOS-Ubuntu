import SwiftUI
import UIKit
import UniformTypeIdentifiers

/// Seletor de arquivos nativo do iOS (`UIDocumentPickerViewController`) para importar
/// ISOs do Ubuntu Server, discos QCOW2 ou pacotes `.qemuvm`.
public struct DocumentPickerView: UIViewControllerRepresentable {
    public let contentTypes: [UTType]
    public let allowsMultipleSelection: Bool
    public let onPick: ([URL]) -> Void

    public init(
        contentTypes: [UTType],
        allowsMultipleSelection: Bool = false,
        onPick: @escaping ([URL]) -> Void
    ) {
        self.contentTypes = contentTypes
        self.allowsMultipleSelection = allowsMultipleSelection
        self.onPick = onPick
    }

    public func makeUIViewController(context: Context) -> UIDocumentPickerViewController {
        let picker = UIDocumentPickerViewController(forOpeningContentTypes: contentTypes, asCopy: false)
        picker.allowsMultipleSelection = allowsMultipleSelection
        picker.delegate = context.coordinator
        return picker
    }

    public func updateUIViewController(_ uiViewController: UIDocumentPickerViewController, context: Context) {}

    public func makeCoordinator() -> Coordinator {
        Coordinator(onPick: onPick)
    }

    public final class Coordinator: NSObject, UIDocumentPickerDelegate {
        private let onPick: ([URL]) -> Void

        init(onPick: @escaping ([URL]) -> Void) {
            self.onPick = onPick
        }

        public func documentPicker(_ controller: UIDocumentPickerViewController, didPickDocumentsAt urls: [URL]) {
            // O picker é exibido dentro de um `.sheet` do SwiftUI; sem fechar
            // explicitamente, tocar em um arquivo não fecha o seletor e a
            // importação fica escondida atrás dele (parece que "não vai").
            controller.dismiss(animated: true) { [onPick] in
                onPick(urls)
            }
        }

        public func documentPickerWasCancelled(_ controller: UIDocumentPickerViewController) {
            controller.dismiss(animated: true)
        }
    }
}

public extension UTType {
    /// Tipo UTType para imagens `.iso`.
    /// Usa o identificador de sistema `public.iso-image`: `UTType(filenameExtension:)`
    /// pode gerar um tipo dinâmico que não casa com o tipo real dos arquivos `.iso`
    /// no app Arquivos, deixando a ISO não selecionável no picker.
    static var isoDiskImage: UTType {
        UTType("public.iso-image") ?? UTType(filenameExtension: "iso") ?? .data
    }

    /// Tipo UTType para pacotes `.qemuvm` (diretórios exportados).
    static var qemuVMFolder: UTType {
        .folder
    }
}

