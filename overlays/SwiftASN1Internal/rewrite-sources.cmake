# Copyright (C) 2026 Lubos Dolezel
#
# Copies the Swift sources of swift-asn1's SwiftASN1 module with `@inlinable` and `@usableFromInline` removed. Run by
# swiftasn1internal.cmake as a build step:
#
#   cmake -DSOURCE_DIR=<Sources/SwiftASN1 of the swift-asn1 checkout> -DOUTPUT_DIR=<directory for the copies>
#         -DFILE_LIST=<file with one path relative to SOURCE_DIR per line>
#         -DEXPECTED_INLINABLE=<n> -DEXPECTED_USABLE_FROM_INLINE=<n> -P rewrite-sources.cmake
#
# The framework is built with library evolution, where the original library keeps these bodies and types in the
# framework instead of emitting them into clients, and exports their symbols. The module has no `@frozen` type, so
# nothing else depends on the attributes; an `@frozen` in a source stops the build. The numbers of attributes are
# checked against the tag the build was made for: a count that differs (a bump that adds code) stops the build before
# any file is written.

foreach(var SOURCE_DIR OUTPUT_DIR FILE_LIST EXPECTED_INLINABLE EXPECTED_USABLE_FROM_INLINE)
	if (NOT DEFINED ${var})
		message(FATAL_ERROR "rewrite-sources.cmake: ${var} is not set")
	endif()
endforeach()

# The number of times `needle` occurs in `text`, without regular expressions.
function(_count_occurrences text needle out)
	string(LENGTH "${needle}" needle_length)
	string(LENGTH "${text}" length_before)
	string(REPLACE "${needle}" "" stripped "${text}")
	string(LENGTH "${stripped}" length_after)
	math(EXPR occurrences "(${length_before} - ${length_after}) / ${needle_length}")
	set(${out} ${occurrences} PARENT_SCOPE)
endfunction()

file(STRINGS "${FILE_LIST}" files)
if (NOT files)
	message(FATAL_ERROR "rewrite-sources.cmake: ${FILE_LIST} lists no files")
endif()

set(inlinable 0)
set(usable_from_inline 0)
foreach(rel IN LISTS files)
	if (NOT EXISTS "${SOURCE_DIR}/${rel}")
		message(FATAL_ERROR "${SOURCE_DIR}/${rel} does not exist")
	endif()
	file(READ "${SOURCE_DIR}/${rel}" content)
	_count_occurrences("${content}" "@frozen" frozen)
	if (NOT frozen EQUAL 0)
		message(FATAL_ERROR "${rel}: ${frozen} uses of @frozen; overlays/SwiftASN1Internal/rewrite-sources.cmake "
			"assumes none. The rule needs review.")
	endif()
	_count_occurrences("${content}" "@inlinable" file_inlinable)
	_count_occurrences("${content}" "@usableFromInline" file_usable)
	math(EXPR inlinable "${inlinable} + ${file_inlinable}")
	math(EXPR usable_from_inline "${usable_from_inline} + ${file_usable}")
endforeach()
if (NOT inlinable EQUAL EXPECTED_INLINABLE OR NOT usable_from_inline EQUAL EXPECTED_USABLE_FROM_INLINE)
	message(FATAL_ERROR "found ${inlinable} @inlinable and ${usable_from_inline} @usableFromInline in ${SOURCE_DIR}; "
		"expected ${EXPECTED_INLINABLE} and ${EXPECTED_USABLE_FROM_INLINE}. Is the checkout the tag the build was "
		"made for? The rule in overlays/SwiftASN1Internal/rewrite-sources.cmake needs review.")
endif()

foreach(rel IN LISTS files)
	file(READ "${SOURCE_DIR}/${rel}" content)
	string(REPLACE "@inlinable" "" content "${content}")
	string(REPLACE "@usableFromInline" "" content "${content}")
	get_filename_component(dir "${OUTPUT_DIR}/${rel}" DIRECTORY)
	file(MAKE_DIRECTORY "${dir}")
	file(WRITE "${OUTPUT_DIR}/${rel}" "${content}")
endforeach()
message(STATUS "SwiftASN1Internal: ${inlinable} @inlinable and ${usable_from_inline} @usableFromInline removed")
