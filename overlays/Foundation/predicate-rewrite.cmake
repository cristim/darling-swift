# Copyright (C) 2026 Lubos Dolezel
#
# Copies FoundationEssentials/Predicate/NSPredicateConversion.swift (NSPredicate.init?(Predicate) and
# NSExpression.init?(Expression)) with the Apple-private parts rewritten. Run by the top-level CMakeLists.txt:
#
#   cmake -DSOURCE_DIR=<Sources directory of the swift-foundation checkout> -DOUTPUT_DIR=<directory for the copy>
#         -P predicate-rewrite.cmake
#
# Provenance: apple/swift-foundation at swift-6.3.3-RELEASE, Apache License v2.0 with Runtime Library Exception
# (overlays/Foundation/NOTICE-swift-foundation.txt). The file is reused through this build-time rewrite and its licence
# header is kept. Only upstream's public source and Darling's own NSExpression were used; no Apple binary, disassembly
# or private header was read.
#
# Every rule asserts its exact match count and stops the build with FATAL_ERROR otherwise, so another swift-foundation
# tag cannot be rewritten silently:
#   1. `#if FOUNDATION_FRAMEWORK` and `#if canImport(Foundation_Private.NSExpression)` (one each) become `#if true`; the
#      two `#endif` lines stay balanced.
#   2. `internal import Foundation_Private.NSExpression` becomes the Darling shim module (it declares
#      +[NSExpression expressionForSymbolicString:], see overlays/shims/FoundationOverlayShims.h);
#      `internal import Foundation_Private.NSPredicate` is dropped.
#   3. `NSKeyPathExpression(operand:andKeyPath:)` and `NSExpression._newKeyPathExpression(for:)` are Apple-private. A key
#      path applied to an expression that is neither the evaluated object nor a plain key path is built as the public
#      function expression `valueForKeyPath:` on that operand.
#   4. The four `ConvertibleExpression` extensions whose types are not compiled here are removed, so the conversion
#      returns nil for those expressions: PredicateEvaluate and StringCaseInsensitiveCompare (their types sit under
#      `#if FOUNDATION_FRAMEWORK` in Expressions/PredicateEvaluation.swift and StringComparison.swift), and
#      StringLocalizedCompare and StringLocalizedStandardContains (FoundationInternationalization/Predicate/
#      LocalizedString.swift is not in overlays/swift-foundation-sources.cmake). Each block is found by its header and
#      must have the pinned number of lines.

set(rel "FoundationEssentials/Predicate/NSPredicateConversion.swift")
if (NOT EXISTS "${SOURCE_DIR}/${rel}")
	message(FATAL_ERROR "${SOURCE_DIR}/${rel} does not exist: is SOURCE_DIR the Sources directory of a "
		"swift-foundation checkout at swift-6.3.3-RELEASE?")
endif()
file(READ "${SOURCE_DIR}/${rel}" content)

function(count_occurrences text needle result)
	string(REPLACE "${needle}" "" stripped "${text}")
	string(LENGTH "${text}" before)
	string(LENGTH "${stripped}" after)
	string(LENGTH "${needle}" needle_length)
	math(EXPR occurrences "(${before} - ${after}) / ${needle_length}")
	set(${result} ${occurrences} PARENT_SCOPE)
endfunction()

# Replaces `from` by `to` and requires exactly `expected` occurrences.
function(rewrite_exactly expected from to)
	count_occurrences("${content}" "${from}" found)
	if (NOT found EQUAL expected)
		message(FATAL_ERROR "${rel}: expected ${expected} occurrence(s) of `${from}`, found ${found}. Is the checkout "
			"swift-6.3.3-RELEASE? The rules in overlays/Foundation/predicate-rewrite.cmake need review.")
	endif()
	string(REPLACE "${from}" "${to}" content "${content}")
	set(content "${content}" PARENT_SCOPE)
endfunction()

# Rule 1.
rewrite_exactly(1 "\n#if FOUNDATION_FRAMEWORK\n" "\n#if true\n")
rewrite_exactly(1 "\n#if canImport(Foundation_Private.NSExpression)\n" "\n#if true\n")

# Rule 2.
rewrite_exactly(1 "\ninternal import Foundation_Private.NSExpression\n" "\ninternal import _SwiftFoundationOverlayShims\n")
rewrite_exactly(1 "\ninternal import Foundation_Private.NSPredicate\n" "\n")

# Rule 3.
rewrite_exactly(1
	"return NSKeyPathExpression(operand: self, andKeyPath: NSExpression._newKeyPathExpression(for: keyPath))"
	"return NSExpression(forFunction: self, selectorName: \"valueForKeyPath:\", arguments: [NSExpression(forConstantValue: keyPath)])")

# Rule 4: header, then the number of lines up to and including the closing brace.
set(dropped
	"PredicateEvaluate|11"
	"StringCaseInsensitiveCompare|5"
	"StringLocalizedCompare|5"
	"StringLocalizedStandardContains|5")
foreach(entry IN LISTS dropped)
	string(REPLACE "|" ";" parts "${entry}")
	list(GET parts 0 type)
	list(GET parts 1 lines)
	set(header "\nextension PredicateExpressions.${type} : ConvertibleExpression {\n")
	count_occurrences("${content}" "${header}" found)
	if (NOT found EQUAL 1)
		message(FATAL_ERROR "${rel}: expected the `${type}` conversion once, found ${found}. The rules in "
			"overlays/Foundation/predicate-rewrite.cmake need review.")
	endif()
	string(FIND "${content}" "${header}" start)
	math(EXPR body_start "${start} + 1")
	string(SUBSTRING "${content}" ${body_start} -1 tail)
	string(FIND "${tail}" "\n}\n" close)
	if (close EQUAL -1)
		message(FATAL_ERROR "${rel}: no closing brace after the `${type}` conversion.")
	endif()
	math(EXPR block_length "${close} + 3")
	string(SUBSTRING "${tail}" 0 ${block_length} block)
	count_occurrences("${block}" "\n" newlines)
	if (NOT newlines EQUAL lines)
		message(FATAL_ERROR "${rel}: the `${type}` conversion has ${newlines} lines, expected ${lines}.")
	endif()
	# The block ends in "}\n" and is followed by one blank line: remove both.
	math(EXPR rest_start "${block_length} + 1")
	string(SUBSTRING "${tail}" ${rest_start} -1 rest)
	string(SUBSTRING "${content}" 0 ${body_start} before)
	set(content "${before}${rest}")
endforeach()

get_filename_component(name "${rel}" NAME)
file(WRITE "${OUTPUT_DIR}/${name}" "${content}")
