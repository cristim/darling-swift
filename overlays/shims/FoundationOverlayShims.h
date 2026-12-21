// Copyright (C) 2026 Lubos Dolezel
//
// Declarations that the Foundation overlay needs from Darling's own Objective-C Foundation and that its public headers do
// not carry. Used by the rewritten NSPredicateConversion.swift (overlays/Foundation/predicate-rewrite.cmake).

#ifndef DARLING_FOUNDATION_OVERLAY_SHIMS_H
#define DARLING_FOUNDATION_OVERLAY_SHIMS_H

#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

// NOT public Apple API. +[NSExpression expressionForSymbolicString:] is a Darling-implemented method (darling-foundation
// src/NSExpression.m): it builds the symbolic expressions FIRST, LAST, SIZE and so on. Apple's NSExpression.h does not
// declare it. Declared here only so that the Swift conversion of Predicate can call it as
// NSExpression(forSymbolicString:); nothing outside the overlay should rely on it.
@interface NSExpression (DarlingOverlaySymbolicString)
+ (nullable instancetype)expressionForSymbolicString:(NSString *)string;
@end

NS_ASSUME_NONNULL_END

#endif // DARLING_FOUNDATION_OVERLAY_SHIMS_H
