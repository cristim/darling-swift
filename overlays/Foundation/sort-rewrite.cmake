# Copyright (C) 2026 Lubos Dolezel
#
# Copies the two swift-foundation files that define SortDescriptor and String.StandardComparator with each
# `#if FOUNDATION_FRAMEWORK` turned into `#if true`. Run by the top-level CMakeLists.txt as a build step:
#
#   cmake -DSOURCE_DIR=<Sources directory of the swift-foundation checkout> -DOUTPUT_DIR=<directory for the copies>
#         -P sort-rewrite.cmake
#
# Provenance: apple/swift-foundation at swift-6.3.3-RELEASE, Apache License v2.0 with Runtime Library Exception,
# copyright The Swift Project authors (overlays/Foundation/NOTICE-swift-foundation.txt). The files are reused through
# this build-time rewrite and their licence headers are kept. Only upstream's public source was used; no Apple binary,
# disassembly or private header was read.
#
# swift-foundation puts the NSObject-based API of SortDescriptor (the `KeyPath` initializers that need Objective-C key
# paths, and the bridge to NSSortDescriptor) and String.StandardComparator.localized/.localizedStandard under
# `#if FOUNDATION_FRAMEWORK`, the build of Apple's own Foundation. Darling's Foundation has the public API those
# regions call (NSSortDescriptor, NSString's comparators, `KeyPath._kvcKeyPathString`), so the regions are compiled in.
# Compiling with -DFOUNDATION_FRAMEWORK instead would switch on every other region of every file as well.
#
# SortDescriptor.init?(_: NSSortDescriptor, comparing:) reads `key`, `selector` and `ascending` of the NSSortDescriptor.
# Darling's NSSortDescriptor.h declares them as methods (`- (NSString *)key;`), where Apple's header has readonly
# properties, so Swift sees `() -> String?` and the file does not compile. Each of the three reads is called as a method;
# each text must occur exactly once. When the header declares properties the three rules must go (the file then
# fails to compile with "cannot call value of non-function type").
#
# The counts are pinned for swift-6.3.3-RELEASE: another tag, or another form of the test, stops the build here.
# Guards that are not alone on their line (`#if FOUNDATION_FRAMEWORK || ...`, `#if !FOUNDATION_FRAMEWORK`) are not
# rewritten, and a changed total makes the check below fail.

set(files
	"FoundationInternationalization/String/SortDescriptor.swift"
	"FoundationInternationalization/String/String+SortComparator.swift")
set(expected_guards 16 8)

set(method_reads
	"guard let keyString = descriptor.key else|guard let keyString = descriptor.key() else"
	"guard let selector = descriptor.selector else|guard let selector = descriptor.selector() else"
	"self.order = descriptor.ascending ?|self.order = descriptor.ascending() ?")
set(method_reads_file "FoundationInternationalization/String/SortDescriptor.swift")

set(guard_regex "(^|\n)([ \t]*)#if FOUNDATION_FRAMEWORK[ \t]*(\n|$)")

foreach(rel expected IN ZIP_LISTS files expected_guards)
	if (NOT EXISTS "${SOURCE_DIR}/${rel}")
		message(FATAL_ERROR "${SOURCE_DIR}/${rel} does not exist: is SOURCE_DIR the Sources directory of a "
			"swift-foundation checkout at swift-6.3.3-RELEASE?")
	endif()
	file(READ "${SOURCE_DIR}/${rel}" content)
	string(REGEX MATCHALL "${guard_regex}" found "${content}")
	list(LENGTH found guards)
	if (NOT guards EQUAL expected)
		message(FATAL_ERROR "${rel}: found ${guards} `#if FOUNDATION_FRAMEWORK` lines, expected ${expected}. Is the "
			"checkout swift-6.3.3-RELEASE? The rule in overlays/Foundation/sort-rewrite.cmake needs review.")
	endif()
	string(REGEX REPLACE "${guard_regex}" "\\1\\2#if true\\3" content "${content}")
	if (rel STREQUAL method_reads_file)
		foreach(read IN LISTS method_reads)
			string(REPLACE "|" ";" pair "${read}")
			list(GET pair 0 from)
			list(GET pair 1 to)
			string(REPLACE "${from}" "" stripped "${content}")
			string(LENGTH "${content}" before)
			string(LENGTH "${stripped}" after)
			string(LENGTH "${from}" from_length)
			math(EXPR occurrences "(${before} - ${after}) / ${from_length}")
			if (NOT occurrences EQUAL 1)
				message(FATAL_ERROR "${rel}: expected `${from}` once, found ${occurrences} times. Is the checkout "
					"swift-6.3.3-RELEASE? The rule in overlays/Foundation/sort-rewrite.cmake needs review.")
			endif()
			string(REPLACE "${from}" "${to}" content "${content}")
		endforeach()
	endif()
	get_filename_component(name "${rel}" NAME)
	file(WRITE "${OUTPUT_DIR}/${name}" "${content}")
endforeach()
