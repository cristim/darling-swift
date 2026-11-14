// NSMenuItem.sectionHeader(title:) and sectionHeader(withTitle:) (macOS 14): a non-interactive item that titles the
// items after it.
//
// Provenance. Names: Reminders imports the first and Freeform the second as Swift symbols (rung 5, llvm-nm -u -m).
// Declarations and behaviour: Apple's public documentation lists both as static functions, each `-> NSMenuItem`,
// https://developer.apple.com/documentation/appkit/nsmenuitem/sectionheader(title:) and .../sectionheader(withtitle:)
// ("items created using this method are non-interactive and don't perform actions"). Both forward to Darling AppKit's
// own `+sectionHeaderWithTitle:`, which Darling's header marks NS_REFINED_FOR_SWIFT (GUESS below), so Swift sees it as
// `__sectionHeader(withTitle:)`. This file and the Cocotron header change must land together.
//
// NOT PROVEN: that the Swift compiler imports the refined method under that name, that this file compiles against it,
// that the symbol with the mangled name `13sectionHeader9withTitle` is emitted, and the committed libswiftAppKit.dylib
// is not rebuilt, so Freeform stays blocked until it is.
@_exported import Foundation
#if DARLING_APPKIT_CLANG_MODULE
@_exported import AppKit
#else
import _DarlingAppKitShims
#endif

// GUESS (not in the public documentation, not observed): the Objective-C `+sectionHeaderWithTitle:` is refined for
// Swift (Darling AppKit's header says NS_REFINED_FOR_SWIFT), and both public spellings are Swift functions of the
// overlay. Apple's Swift documentation lists both `sectionHeader(title:)` and `sectionHeader(withTitle:)` as static
// functions of NSMenuItem (macOS 14), and Reminders imports the first and Freeform the second as Swift symbols
// (rung 5), which an imported Objective-C method would not be. Both forward to the refined method.
extension NSMenuItem {
    /// A non-interactive item that gives context to the group of items after it.
    public static func sectionHeader(title: String) -> NSMenuItem {
        return NSMenuItem.__sectionHeader(withTitle: title)
    }

    /// The same item, under the second spelling the documentation lists.
    public static func sectionHeader(withTitle title: String) -> NSMenuItem {
        return NSMenuItem.__sectionHeader(withTitle: title)
    }
}
