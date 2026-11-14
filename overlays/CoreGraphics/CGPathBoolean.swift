// CGPathFillRule and the CGPath boolean operations union(_:using:), intersection(_:using:) and
// subtracting(_:using:), whose Swift declarations Apple documents
// (developer.apple.com/documentation/coregraphics/cgpath/union(_:using:) and its two siblings:
// `func union(_ other: CGPath, using rule: CGPathFillRule = .winding) -> CGPath`).
//
// CGPathFillRule is the declaration in swiftlang/swift release/5.4, stdlib/public/Darwin/CoreGraphics/CoreGraphics.swift
// (`public enum CGPathFillRule: Int { case winding; case evenOdd }`; Copyright (c) 2014 - 2017 Apple Inc. and the
// Swift project authors; Apache License v2.0 with Runtime Library Exception), without its documentation comments.
// A real Mac confirms the raw type and values: Int, winding 0, evenOdd 1 (probe symbols_b_probe1.txt lines 15-16).
//
// Podcasts imports union, intersection and subtracting. They and the rest of the iOS 16 / macOS 13 operations call the
// C functions of Darling's CoreGraphics (CGPathCreateCopyByUnioningPath and its siblings, declared in CGPath.h, which the
// shims header includes). Apple documents these operations only as Swift methods of CGPath; the C names and the structure of the
// results are Darling's own guess (see CoreGraphics/CGPathBoolean.m in darling-cocotron). A NULL result (a path with a
// NaN or infinite coordinate, or one too complex for the fixed limits) traps with a message, because the Swift methods
// return a non-optional path; CoreGraphics prints the cause on standard error first.

public enum CGPathFillRule : Int {
  case winding = 0
  case evenOdd = 1
}

extension CGPath {
  private func darlingBoolean(
    _ name: String, _ result: CGPath?
  ) -> CGPath {
    guard let result = result else {
      fatalError("CGPath.\(name): the operation failed (CoreGraphics printed the cause on standard error)")
    }
    return result
  }

  public func union(_ other: CGPath, using rule: CGPathFillRule = .winding) -> CGPath {
    return darlingBoolean("union(_:using:)", CGPathCreateCopyByUnioningPath(self, other, rule == .evenOdd))
  }

  public func intersection(_ other: CGPath, using rule: CGPathFillRule = .winding) -> CGPath {
    return darlingBoolean("intersection(_:using:)", CGPathCreateCopyByIntersectingPath(self, other, rule == .evenOdd))
  }

  public func subtracting(_ other: CGPath, using rule: CGPathFillRule = .winding) -> CGPath {
    return darlingBoolean("subtracting(_:using:)", CGPathCreateCopyBySubtractingPath(self, other, rule == .evenOdd))
  }

  public func symmetricDifference(_ other: CGPath, using rule: CGPathFillRule = .winding) -> CGPath {
    return darlingBoolean(
      "symmetricDifference(_:using:)", CGPathCreateCopyBySymmetricallyDifferencingPath(self, other, rule == .evenOdd))
  }

  public func normalized(using rule: CGPathFillRule = .winding) -> CGPath {
    return darlingBoolean("normalized(using:)", CGPathCreateCopyByNormalizing(self, rule == .evenOdd))
  }

  public func lineSubtracting(_ other: CGPath, using rule: CGPathFillRule = .winding) -> CGPath {
    return darlingBoolean("lineSubtracting(_:using:)", CGPathCreateLineSubtractingPath(self, other, rule == .evenOdd))
  }

  public func lineIntersection(_ other: CGPath, using rule: CGPathFillRule = .winding) -> CGPath {
    return darlingBoolean("lineIntersection(_:using:)", CGPathCreateLineIntersectingPath(self, other, rule == .evenOdd))
  }

  public func componentsSeparated(using rule: CGPathFillRule = .winding) -> [CGPath] {
    guard let array = CGPathCreateSeparateComponents(self, rule == .evenOdd) else {
      fatalError("CGPath.componentsSeparated(using:): the operation failed (CoreGraphics printed the cause on standard error)")
    }
    var components: [CGPath] = []
    for index in 0..<CFArrayGetCount(array) {
      components.append(Unmanaged<CGPath>.fromOpaque(CFArrayGetValueAtIndex(array, index)).takeUnretainedValue())
    }
    return components
  }

  public func intersects(_ other: CGPath, using rule: CGPathFillRule = .winding) -> Bool {
    return CGPathIntersectsPath(self, other, rule == .evenOdd)
  }
}
