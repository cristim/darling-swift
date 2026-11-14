// Declarations the CoreGraphics Swift overlay needs, written for Darling from the CoreGraphics API documentation.
// The functions are exported by Darling's CoreGraphics.framework.
//
// CGContextRef is NOT redeclared here. It comes from <CoreGraphics/CGContext.h>, which the overlay now imports as a
// Clang module. Redeclaring it collided at the C level ("typedef redefinition with different types, 'struct CGContext *'
// vs 'struct O2Context *'") because Darling's header uses an O2 struct tag.
//
// That tag is invisible to Swift: the Clang importer names an imported typedef by the typedef's own name, not by its
// underlying struct tag, so both spellings mangle byte-identically as `So12CGContextRefa`. Measured, not assumed.
#ifndef DARLING_COREGRAPHICS_SHIMS_H
#define DARLING_COREGRAPHICS_SHIMS_H

#include <CoreGraphics/CGContext.h>
#include <CoreGraphics/CGGeometry.h>
#include <CoreGraphics/CGPath.h>
#include <CoreFoundation/CFArray.h>

void CGContextAddLineToPoint(CGContextRef context, CGFloat x, CGFloat y);
void CGContextAddArc(CGContextRef context, CGFloat x, CGFloat y, CGFloat radius, CGFloat startAngle, CGFloat endAngle,
                     bool clockwise);

// The path boolean operations (macOS 13). Prototypes are guesses: see CoreGraphics/CGPathBoolean.m in darling-cocotron.
CGPathRef CGPathCreateCopyByUnioningPath(CGPathRef path, CGPathRef maskPath, bool evenOddFillRule);
CGPathRef CGPathCreateCopyByIntersectingPath(CGPathRef path, CGPathRef maskPath, bool evenOddFillRule);
CGPathRef CGPathCreateCopyBySubtractingPath(CGPathRef path, CGPathRef maskPath, bool evenOddFillRule);
CGPathRef CGPathCreateCopyBySymmetricallyDifferencingPath(CGPathRef path, CGPathRef maskPath, bool evenOddFillRule);
CGPathRef CGPathCreateCopyByNormalizing(CGPathRef path, bool evenOddFillRule);
CGPathRef CGPathCreateLineSubtractingPath(CGPathRef path, CGPathRef maskPath, bool evenOddFillRule);
CGPathRef CGPathCreateLineIntersectingPath(CGPathRef path, CGPathRef maskPath, bool evenOddFillRule);
CFArrayRef CGPathCreateSeparateComponents(CGPathRef path, bool evenOddFillRule);
bool CGPathIntersectsPath(CGPathRef path1, CGPathRef path2, bool evenOddFillRule);

#endif
