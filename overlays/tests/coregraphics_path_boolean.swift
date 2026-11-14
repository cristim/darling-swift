// CGPathFillRule and the CGPath boolean operations through the CoreGraphics overlay, which calls Darling's C functions.
// Two 4 by 4 squares offset by 2: the union covers 28, the overlap 4. Results are checked by sampling
// CGPathContainsPoint, so they hold whatever the path structure of a result is. NOT RUN when written: the overlay
// build needs the darling-cocotron change that adds the C functions (see the PR body).
import CoreGraphics
import Darwin

var failures = 0
func check(_ condition: Bool, _ label: String) {
    print(condition ? "ok:" : "FAIL:", label)
    if !condition { failures += 1 }
}

func square(_ x: CGFloat, _ y: CGFloat, _ side: CGFloat) -> CGPath {
    let path = CGMutablePath()!
    CGPathAddRect(path, nil, CGRect(x: x, y: y, width: side, height: side))
    return path
}

func covers(_ path: CGPath, _ x: CGFloat, _ y: CGFloat) -> Bool {
    return CGPathContainsPoint(path, nil, CGPoint(x: x, y: y), false)
}

// The raw type and values, observed on a real Mac (probe symbols_b_probe1.txt lines 15-16).
check(CGPathFillRule.winding.rawValue == 0 && CGPathFillRule.evenOdd.rawValue == 1, "raw values are 0 and 1")
check(CGPathFillRule.RawValue.self == Int.self, "the raw type is Int")
check(MemoryLayout<CGPathFillRule>.size == 1, "a two-case enum is one byte")
check(CGPathFillRule(rawValue: 1) == .evenOdd && CGPathFillRule(rawValue: 0) == .winding && CGPathFillRule(rawValue: 2) == nil,
      "RawRepresentable round trip")

let a = square(0, 0, 4), b = square(2, 2, 4)
let union = a.union(b), intersection = a.intersection(b, using: .evenOdd)
let difference = a.subtracting(b), exclusive = a.symmetricDifference(b)
// sample points: only in a, in both, only in b, outside
let onlyA = (CGFloat(1), CGFloat(1)), both = (CGFloat(3), CGFloat(3)), onlyB = (CGFloat(5), CGFloat(5)), outside = (CGFloat(7), CGFloat(7))
check(covers(union, onlyA.0, onlyA.1) && covers(union, both.0, both.1) && covers(union, onlyB.0, onlyB.1) && !covers(union, outside.0, outside.1),
      "union covers a or b")
check(!covers(intersection, onlyA.0, onlyA.1) && covers(intersection, both.0, both.1) && !covers(intersection, onlyB.0, onlyB.1),
      "intersection covers a and b")
check(covers(difference, onlyA.0, onlyA.1) && !covers(difference, both.0, both.1) && !covers(difference, onlyB.0, onlyB.1),
      "subtracting covers a but not b")
check(covers(exclusive, onlyA.0, onlyA.1) && !covers(exclusive, both.0, both.1) && covers(exclusive, onlyB.0, onlyB.1),
      "symmetricDifference covers exactly one of them")
check(a.intersects(b) && !a.intersects(square(100, 100, 1)), "intersects")

let nested = CGMutablePath()!
CGPathAddRect(nested, nil, CGRect(x: 0, y: 0, width: 10, height: 10))
CGPathAddRect(nested, nil, CGRect(x: 3, y: 3, width: 4, height: 4))
check(covers(nested.normalized(), 5, 5) && !covers(nested.normalized(using: .evenOdd), 5, 5), "normalized follows the fill rule")
check(nested.componentsSeparated(using: .evenOdd).count == 1, "a frame with a hole is one component")

let line = CGMutablePath()!
CGPathMoveToPoint(line, nil, -2, 1)
CGPathAddLineToPoint(line, nil, 10, 1)
let mask = square(2, 0, 4)
let inside = line.lineIntersection(mask), rest = line.lineSubtracting(mask)
let insideBounds = CGPathGetBoundingBox(inside), restBounds = CGPathGetBoundingBox(rest)
check(insideBounds.minX == 2 && insideBounds.maxX == 6, "lineIntersection keeps the part inside the mask")
check(restBounds.minX == -2 && restBounds.maxX == 10, "lineSubtracting keeps the parts outside the mask")

print(failures == 0 ? "ALL PASS" : "\(failures) FAILED")
exit(failures == 0 ? 0 : 1)
