# Copyright (C) 2026 Lubos Dolezel
#
# InternalSwiftProtobuf.framework (private): apple/swift-protobuf (Apache-2.0) at the release of the
# src/external/swift-protobuf submodule, compiled under the module name InternalSwiftProtobuf. Xcode's tools bind the
# library's API from there. Included from the parent CMakeLists.txt when the Swift toolchain was found; PROVENANCE.md
# says what is compiled and what is changed.
#
# The submodule is never written to: BinaryDelimited.swift is copied into the build directory with the changes of
# rewrite-sources.cmake, every other file is compiled from the checkout.

set(SWIFT_PROTOBUF_SOURCE_DIR "${CMAKE_CURRENT_SOURCE_DIR}/../swift-protobuf" CACHE PATH
	"Checkout of apple/swift-protobuf (provisional pin 1.35.1, see overlays/InternalSwiftProtobuf/PROVENANCE.md)")
if (NOT EXISTS "${SWIFT_PROTOBUF_SOURCE_DIR}/Package.swift")
	message(FATAL_ERROR "SWIFT_PROTOBUF_SOURCE_DIR (${SWIFT_PROTOBUF_SOURCE_DIR}) is not a checkout: "
		"fetch the submodules (git submodule update --init) or point it at one")
endif()

set(INTERNAL_PROTOBUF_OVERLAY_DIR "${CMAKE_CURRENT_SOURCE_DIR}/overlays/InternalSwiftProtobuf")
set(INTERNAL_PROTOBUF_SOURCES_DIR "${SWIFT_PROTOBUF_SOURCE_DIR}/Sources/SwiftProtobuf")
set(INTERNAL_PROTOBUF_DELIMITED "${INTERNAL_PROTOBUF_SOURCES_DIR}/BinaryDelimited.swift")
set(INTERNAL_PROTOBUF_DELIMITED_COPY "${CMAKE_CURRENT_BINARY_DIR}/internalswiftprotobuf-src/BinaryDelimited.swift")

file(GLOB_RECURSE INTERNAL_PROTOBUF_SOURCES CONFIGURE_DEPENDS "${INTERNAL_PROTOBUF_SOURCES_DIR}/*.swift")
list(FIND INTERNAL_PROTOBUF_SOURCES "${INTERNAL_PROTOBUF_DELIMITED}" internal_protobuf_delimited_index)
if (internal_protobuf_delimited_index EQUAL -1)
	message(FATAL_ERROR "${INTERNAL_PROTOBUF_DELIMITED} is not in SWIFT_PROTOBUF_SOURCE_DIR "
		"(${SWIFT_PROTOBUF_SOURCE_DIR}): it is not a swift-protobuf checkout this overlay was made for")
endif()
list(REMOVE_ITEM INTERNAL_PROTOBUF_SOURCES "${INTERNAL_PROTOBUF_DELIMITED}")
list(APPEND INTERNAL_PROTOBUF_SOURCES "${INTERNAL_PROTOBUF_DELIMITED_COPY}")

# 11 InputStream/OutputStream names and 3 reads of streamError in BinaryDelimited.swift of 1.35.1 (the counts of
# 1.44.0 are the same).
add_custom_command(
	OUTPUT "${INTERNAL_PROTOBUF_DELIMITED_COPY}"
	COMMAND "${CMAKE_COMMAND}" -DSOURCE_FILE=${INTERNAL_PROTOBUF_DELIMITED} -DOUTPUT_FILE=${INTERNAL_PROTOBUF_DELIMITED_COPY}
		-DEXPECTED_TYPE_NAMES=11 -DEXPECTED_ERROR_READS=3
		-P "${INTERNAL_PROTOBUF_OVERLAY_DIR}/rewrite-sources.cmake"
	DEPENDS "${INTERNAL_PROTOBUF_DELIMITED}" "${INTERNAL_PROTOBUF_OVERLAY_DIR}/rewrite-sources.cmake"
	COMMENT "Rewriting BinaryDelimited.swift of swift-protobuf for the Darling Foundation"
	VERBATIM
)

# The settings of swift-protobuf's Package.swift that matter here: the package name (the library declares `package`
# API), ExistentialAny, and BinaryDelimitedStreams, the condition that compiles the InputStream/OutputStream API.
add_darling_swift_library(InternalSwiftProtobuf
	PRIVATE_FRAMEWORK
	SOURCES ${INTERNAL_PROTOBUF_SOURCES}
	MODULES os Foundation XPC CoreFoundation Dispatch ObjectiveC Darwin
	FLAGS ${overlay_shims}
		-package-name swift-protobuf -enable-experimental-feature ExistentialAny -DBinaryDelimitedStreams
	LIBRARIES Foundation)
