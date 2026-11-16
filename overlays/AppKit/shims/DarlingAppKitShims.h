// Declarations the AppKit Swift overlay needs, written for Darling from AppKit's public API documentation. The overlay
// imports this only when the SDK has no AppKit Clang module; with one it re-exports that instead. The functions are
// exported by Darling's AppKit.framework.
#ifndef DARLING_APPKIT_SHIMS_H
#define DARLING_APPKIT_SHIMS_H

#import <Foundation/Foundation.h>

// Where the SDK has AppKit's headers (without a module map), use them: cocotron declares every one of these six
// itself (NSGraphics.h, NSCell.h, AppKit.h), so redeclaring them is an ODR clash on the classes
// and an ambiguity on the enum and the functions, not a duplicate definition.
#if __has_include(<AppKit/AppKit.h>)
#import <AppKit/AppKit.h>
#else
// A named enum (like NS_ENUM) is imported as a nominal type and mangled `So22NSCompositingOperationV`, matching the
// symbols apps built against the macOS SDK import. An anonymous `typedef enum { } X` would mangle as a typealias.
typedef enum NSCompositingOperation : NSUInteger {
	NSCompositingOperationClear = 0,
	NSCompositingOperationCopy = 1,
	NSCompositingOperationSourceOver = 2,
} NSCompositingOperation;

// Named for the same reason as NSCompositingOperation: a named enum imports as the nominal Clang
// type `So12NSBezelStyleV`, which is what macOS 26 apps import for the glass button styles. The
// values mirror Darling's own header (NSButtonCell.h), plus NSBezelStyleGlass, which is new in the
// macOS 26 SDK.
typedef enum NSBezelStyle : NSUInteger {
	NSRoundedBezelStyle = 1,
	NSRegularSquareBezelStyle = 2,
	NSThickSquareBezelStyle = 3,
	NSThickerSquareBezelStyle = 4,
	NSDisclosureBezelStyle = 5,
	NSShadowlessSquareBezelStyle = 6,
	NSCircularBezelStyle = 7,
	NSTexturedSquareBezelStyle = 8,
	NSHelpButtonBezelStyle = 9,
	NSSmallSquareBezelStyle = 10,
	NSTexturedRoundedBezelStyle = 11,
	NSRoundRectBezelStyle = 12,
	NSRecessedBezelStyle = 13,
	NSRoundedDisclosureBezelStyle = 14,
	NSInlineBezelStyle = 15,
	NSBezelStyleGlass = 16,

	// Names used by the macOS 10.14+ SDK.
	NSBezelStyleRounded = NSRoundedBezelStyle,
	NSBezelStyleRegularSquare = NSRegularSquareBezelStyle,
	NSBezelStyleDisclosure = NSDisclosureBezelStyle,
	NSBezelStyleShadowlessSquare = NSShadowlessSquareBezelStyle,
	NSBezelStyleCircular = NSCircularBezelStyle,
	NSBezelStyleTexturedSquare = NSTexturedSquareBezelStyle,
	NSBezelStyleHelpButton = NSHelpButtonBezelStyle,
	NSBezelStyleSmallSquare = NSSmallSquareBezelStyle,
	NSBezelStyleTexturedRounded = NSTexturedRoundedBezelStyle,
	NSBezelStyleRoundRect = NSRoundRectBezelStyle,
	NSBezelStyleRecessed = NSRecessedBezelStyle,
	NSBezelStyleRoundedDisclosure = NSRoundedDisclosureBezelStyle,
	NSBezelStyleInline = NSInlineBezelStyle,
} NSBezelStyle;

@interface NSSound : NSObject
@end

// Darling's +sectionHeaderWithTitle: is NS_REFINED_FOR_SWIFT (GUESS, see MenuItem+AppKit.swift): Swift sees it as
// __sectionHeader(withTitle:), so the overlay can define both public spellings.
@interface NSApplication : NSObject
@end
@interface NSMenuItem : NSObject
+ (NSMenuItem *)sectionHeaderWithTitle:(NSString *)title NS_REFINED_FOR_SWIFT;
@property (readonly, getter=isEnabled) BOOL enabled;
@property (copy, readonly) NSString *title;
@end

@interface NSImage : NSObject
+ (nullable instancetype)imageNamed:(NSString *)name;
@end

@interface NSColor : NSObject
+ (NSColor *)colorWithRed:(CGFloat)red green:(CGFloat)green blue:(CGFloat)blue alpha:(CGFloat)alpha;
@end

@interface NSEvent : NSObject
@property (nullable, readonly, copy) NSString *charactersIgnoringModifiers;
@end
// NSToolbarItem.VisibilityPriority is imported by Swift as a RawRepresentable struct (NS_TYPED_EXTENSIBLE_ENUM) that
// mangles as `So31NSToolbarItemVisibilityPrioritya`, the name the macOS 26 apps' conformance import uses. The four
// constants' VALUES are a GUESS taken from Darling's own NSToolbarItem.h (the public documentation names them but gives no
// numbers; NEEDS-REAL-MAC); nothing outside this shim and the test depends on them. NSLayoutConstraint.Priority needs no
// declaration here: Darling's Foundation headers declare it (NSLayoutConstraint.h).
@interface NSToolbarItem : NSObject
@end
typedef NSInteger NSToolbarItemVisibilityPriority NS_TYPED_EXTENSIBLE_ENUM NS_SWIFT_NAME(NSToolbarItem.VisibilityPriority);
static const NSToolbarItemVisibilityPriority NSToolbarItemVisibilityPriorityStandard NS_SWIFT_NAME(NSToolbarItem.VisibilityPriority.standard) = 0;
static const NSToolbarItemVisibilityPriority NSToolbarItemVisibilityPriorityLow NS_SWIFT_NAME(NSToolbarItem.VisibilityPriority.low) = -1000;
static const NSToolbarItemVisibilityPriority NSToolbarItemVisibilityPriorityHigh NS_SWIFT_NAME(NSToolbarItem.VisibilityPriority.high) = 1000;
static const NSToolbarItemVisibilityPriority NSToolbarItemVisibilityPriorityUser NS_SWIFT_NAME(NSToolbarItem.VisibilityPriority.user) = 2000;

// Classes the suggestions API names. Only their identity matters to Swift.
@interface NSResponder : NSObject
- (void)invalidateRestorableState;
@end
@interface NSView : NSResponder
@property BOOL needsLayout;
@property BOOL needsDisplay;
@property BOOL needsUpdateConstraints;
- (void)invalidateIntrinsicContentSize;
@end
@interface NSControl : NSView
@property (copy) NSString *stringValue;
@end
@interface NSTextField : NSControl
@end
// The classes the diffable data sources name. Only identity and the few members used matter to Swift; dataSource and
// delegate are untyped, as Darling's NSCollectionView and NSTableView declare them.
@protocol NSCollectionViewElement <NSObject>
@end
@interface NSViewController : NSResponder
@property (strong) NSView *view;
@end
@interface NSCollectionViewItem : NSViewController
@end
@interface NSCollectionViewLayout : NSObject
@end
@interface NSCollectionViewFlowLayout : NSCollectionViewLayout
@end
@interface NSCollectionView : NSView
@property (nullable, assign) id dataSource;
@property (nullable, strong) NSCollectionViewLayout *collectionViewLayout;
- (void)reloadData;
@end
@interface NSTableColumn : NSObject
@end
@interface NSTableView : NSControl
@property (nullable, assign) id dataSource;
@property (nullable, assign) id delegate;
- (void)reloadData;
@end

@interface NSMenu : NSObject
@end

// Declared flat: the overlay needs only these members, not NSButton, NSControl or NSView.
@interface NSPopUpButton : NSObject
- (instancetype)initWithFrame:(NSRect)frameRect pullsDown:(BOOL)flag;
@property (readonly) BOOL pullsDown;
@property (copy) NSString *title;
@property (nullable, strong) NSImage *image;
@property (nullable, strong) NSMenu *menu;
@end

@interface NSFont : NSObject <NSCopying, NSSecureCoding>
@end

@interface NSParagraphStyle : NSObject <NSCopying, NSSecureCoding>
@end

void NSRectFillUsingOperation(NSRect rect, NSCompositingOperation operation);
void NSFrameRectWithWidthUsingOperation(NSRect rect, CGFloat frameWidth, NSCompositingOperation operation);
void NSBeep(void);
int NSApplicationMain(int argc, const char *argv[]);
#endif

#endif
