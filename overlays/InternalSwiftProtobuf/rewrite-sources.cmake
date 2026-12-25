# Copyright (C) 2026 Lubos Dolezel
#
# Copies Sources/SwiftProtobuf/BinaryDelimited.swift of the swift-protobuf checkout with the change that lets it
# compile against the Darling Foundation (see PROVENANCE.md). Run by internalswiftprotobuf.cmake as a build step:
#
#   cmake -DSOURCE_FILE=<BinaryDelimited.swift of the checkout> -DOUTPUT_FILE=<the copy>
#         -DEXPECTED_ERROR_READS=<n> -P rewrite-sources.cmake
#
# `if let streamError = stream.streamError {` becomes `... stream.streamError() {`: streamError is a method
# of the stream classes in that Foundation, not a property.
#
# The number of changes is checked against the tag the build was made for. Any other count stops the build before the
# copy is written.

foreach(var SOURCE_FILE OUTPUT_FILE EXPECTED_ERROR_READS)
	if (NOT DEFINED ${var})
		message(FATAL_ERROR "rewrite-sources.cmake: ${var} is not set")
	endif()
endforeach()
if (NOT EXISTS "${SOURCE_FILE}")
	message(FATAL_ERROR "rewrite-sources.cmake: ${SOURCE_FILE} does not exist")
endif()

file(READ "${SOURCE_FILE}" content)

set(error_read "if let streamError = stream.streamError {")

string(LENGTH "${content}" length_before)
string(REPLACE "${error_read}" "" stripped "${content}")
string(LENGTH "${stripped}" length_after)
string(LENGTH "${error_read}" error_read_length)
math(EXPR error_reads "(${length_before} - ${length_after}) / ${error_read_length}")
if (NOT error_reads EQUAL EXPECTED_ERROR_READS)
	message(FATAL_ERROR "${SOURCE_FILE}: found ${error_reads} reads of stream.streamError, expected "
		"${EXPECTED_ERROR_READS}. The rule of overlays/InternalSwiftProtobuf/rewrite-sources.cmake needs review.")
endif()
string(REPLACE "${error_read}" "if let streamError = stream.streamError() {" content "${content}")

get_filename_component(dir "${OUTPUT_FILE}" DIRECTORY)
file(MAKE_DIRECTORY "${dir}")
file(WRITE "${OUTPUT_FILE}" "${content}")
message(STATUS "InternalSwiftProtobuf: ${error_reads} streamError reads rewritten")
