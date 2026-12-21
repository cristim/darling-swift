# Copyright (C) 2026 Lubos Dolezel
#
# SwiftASN1Internal.framework (private): apple/swift-asn1 (Apache-2.0) at the release of the src/external/swift-asn1
# submodule, compiled under the module name SwiftASN1Internal. Included from the parent CMakeLists.txt when the Swift
# toolchain was found; PROVENANCE.md says what is compiled and what is changed.
#
# The submodule is never written to: the Swift files are copied into the build directory with `@inlinable` and
# `@usableFromInline` removed (rewrite-sources.cmake).

set(SWIFT_ASN1_SOURCE_DIR "${CMAKE_CURRENT_SOURCE_DIR}/../swift-asn1" CACHE PATH
	"Checkout of apple/swift-asn1 (provisional pin 1.8.1, see overlays/SwiftASN1Internal/PROVENANCE.md)")
if (NOT EXISTS "${SWIFT_ASN1_SOURCE_DIR}/Package.swift")
	message(FATAL_ERROR "SWIFT_ASN1_SOURCE_DIR (${SWIFT_ASN1_SOURCE_DIR}) is not a checkout: "
		"fetch the submodules (git submodule update --init) or point it at one")
endif()

# The release the build is made for: the counts of rewrite-sources.cmake and the version symbols follow it.
set(SWIFT_ASN1_RELEASE "1.8.1")
set(SWIFT_ASN1_RELEASE_NUMBER "1.8")
set(SWIFT_ASN1_EXPECTED_INLINABLE 284)
set(SWIFT_ASN1_EXPECTED_USABLE_FROM_INLINE 40)

set(SWIFT_ASN1_OVERLAY_DIR "${CMAKE_CURRENT_SOURCE_DIR}/overlays/SwiftASN1Internal")
set(SWIFT_ASN1_SOURCES_DIR "${SWIFT_ASN1_SOURCE_DIR}/Sources/SwiftASN1")
set(SWIFT_ASN1_SOURCE_COPY "${CMAKE_CURRENT_BINARY_DIR}/swiftasn1internal-src")
set(SWIFT_ASN1_SOURCE_LIST "${CMAKE_CURRENT_BINARY_DIR}/swiftasn1internal-src.txt")

file(GLOB_RECURSE swift_asn1_originals CONFIGURE_DEPENDS RELATIVE "${SWIFT_ASN1_SOURCES_DIR}" "${SWIFT_ASN1_SOURCES_DIR}/*.swift")
if (NOT swift_asn1_originals)
	message(FATAL_ERROR "${SWIFT_ASN1_SOURCES_DIR} has no Swift sources: SWIFT_ASN1_SOURCE_DIR is not a swift-asn1 checkout")
endif()
list(SORT swift_asn1_originals)
set(SWIFT_ASN1_ORIGINAL_PATHS)
set(SWIFT_ASN1_COPY_PATHS)
foreach(rel IN LISTS swift_asn1_originals)
	list(APPEND SWIFT_ASN1_ORIGINAL_PATHS "${SWIFT_ASN1_SOURCES_DIR}/${rel}")
	list(APPEND SWIFT_ASN1_COPY_PATHS "${SWIFT_ASN1_SOURCE_COPY}/${rel}")
endforeach()
list(JOIN swift_asn1_originals "\n" swift_asn1_list_content)
file(GENERATE OUTPUT "${SWIFT_ASN1_SOURCE_LIST}" CONTENT "${swift_asn1_list_content}\n")
add_custom_command(
	OUTPUT ${SWIFT_ASN1_COPY_PATHS}
	COMMAND "${CMAKE_COMMAND}" -DSOURCE_DIR=${SWIFT_ASN1_SOURCES_DIR} -DOUTPUT_DIR=${SWIFT_ASN1_SOURCE_COPY}
		-DFILE_LIST=${SWIFT_ASN1_SOURCE_LIST}
		-DEXPECTED_INLINABLE=${SWIFT_ASN1_EXPECTED_INLINABLE}
		-DEXPECTED_USABLE_FROM_INLINE=${SWIFT_ASN1_EXPECTED_USABLE_FROM_INLINE}
		-P "${SWIFT_ASN1_OVERLAY_DIR}/rewrite-sources.cmake"
	DEPENDS ${SWIFT_ASN1_ORIGINAL_PATHS} "${SWIFT_ASN1_SOURCE_LIST}" "${SWIFT_ASN1_OVERLAY_DIR}/rewrite-sources.cmake"
	COMMENT "Rewriting the swift-asn1 sources into the module SwiftASN1Internal"
	VERBATIM
)

# -package-name: the library declares `package` API. The two version symbols come from version.c.
add_darling_swift_library(SwiftASN1Internal
	PRIVATE_FRAMEWORK
	SOURCES ${SWIFT_ASN1_COPY_PATHS}
	MODULES Foundation
	FLAGS ${overlay_shims} -package-name swift-asn1
	NATIVE_SOURCES "${SWIFT_ASN1_OVERLAY_DIR}/version.c"
	NATIVE_FLAGS -DSWIFTASN1INTERNAL_VERSION_NUMBER=${SWIFT_ASN1_RELEASE_NUMBER}
		-DSWIFTASN1INTERNAL_VERSION_STRING=${SWIFT_ASN1_RELEASE}
	LIBRARIES Foundation)
