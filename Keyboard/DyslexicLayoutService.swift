//
//  DyslexicLayoutService.swift
//  DyslexicKeys
//

import KeyboardKit

/// A standard layout service that guarantees an emoji key
/// in the bottom row.
///
/// KeyboardKit only adds the emoji key when no input-mode
/// switch (globe) key is needed, which hides it on every
/// real device where the globe key is mandatory. This
/// service re-inserts the emoji key right after the globe
/// key, sized like the other bottom-row system keys.
final class DyslexicLayoutService: KeyboardLayout.StandardLayoutService {

    override func keyboardLayout(
        for context: KeyboardContext
    ) -> KeyboardLayout {
        var layout = super.keyboardLayout(for: context)
        let emojiAction = KeyboardAction.keyboardType(.emojis)
        let bottomIndex = layout.itemRows.count - 1
        guard let bottomRow = layout.itemRows.row(at: bottomIndex) else { return layout }
        guard !bottomRow.contains(where: { $0.action == emojiAction }) else { return layout }
        guard let globe = bottomRow.first(where: { $0.action == .nextKeyboard }) else { return layout }
        let item = KeyboardLayout.Item(
            action: emojiAction,
            size: globe.size,
            alignment: globe.alignment,
            edgeInsets: globe.edgeInsets
        )
        layout.itemRows.insert(item, after: .nextKeyboard, inRow: bottomIndex)
        return layout
    }
}
