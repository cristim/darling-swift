# Copyright (C) 2026 Lubos Dolezel
#
# Copies Sources/SwiftProtobuf/BinaryDelimited.swift of the swift-protobuf checkout with the two changes that let it
# compile against the Darling Foundation (see PROVENANCE.md). Run by internalswiftprotobuf.cmake as a build step:
#
#   cmake -DSOURCE_FILE=<BinaryDelimited.swift of the checkout> -DOUTPUT_FILE=<the copy>
#         -DEXPECTED_TYPE_NAMES=<n> -DEXPECTED_ERROR_READS=<n> -P rewrite-sources.cmake
#
# 1. `InputStream` and `OutputStream` become `NSInputStream` and `NSOutputStream`: the Foundation overlay has no
#    InputStream/OutputStream aliases. Only whole identifiers are renamed.
# 2. `if let streamError = stream.streamError {` becomes `... stream.streamError() {`: streamError is a method
#    of the stream classes in that Foundation, not a property.
#
# The numbers of changes are checked against the tag the build was made for. Any other count stops the build before the
# copy is written.

foreach(var SOURCE_FILE OUTPUT_FILE EXPECTED_TYPE_NAMES EXPECTED_ERROR_READS)
	if (NOT DEFINED ${var})
		message(FATAL_ERROR "rewrite-sources.cmake: ${var} is not set")
	endif()
endforeach()
if (NOT EXISTS "${SOURCE_FILE}")
	message(FATAL_ERROR "rewrite-sources.cmake: ${SOURCE_FILE} does not exist")
endif()

file(READ "${SOURCE_FILE}" content)

set(type_regex "(^|[^A-Za-z0-9_])(In|Out)putStream([^A-Za-z0-9_]|$)")
set(error_read "if let streamError = stream.streamError {")

# Neighbouring names can share their delimiter ("InputStream InputStream"), so the count and the rewrite repeat until
# no whole identifier is left.
set(type_names 0)
while (TRUE)
	string(REGEX MATCHALL "${type_regex}" found "${content}")
	list(LENGTH found remaining)
	if (remaining EQUAL 0)
		break()
	endif()
	math(EXPR type_names "${type_names} + ${remaining}")
	string(REGEX REPLACE "${type_regex}" "\\1NS\\2putStream\\3" content "${content}")
endwhile()
if (NOT type_names EQUAL EXPECTED_TYPE_NAMES)
	message(FATAL_ERROR "${SOURCE_FILE}: found ${type_names} uses of InputStream or OutputStream, expected "
		"${EXPECTED_TYPE_NAMES}. Is the checkout the tag the rule was made for? Rule 1 of "
		"overlays/InternalSwiftProtobuf/rewrite-sources.cmake needs review.")
endif()

string(LENGTH "${content}" length_before)
string(REPLACE "${error_read}" "" stripped "${content}")
string(LENGTH "${stripped}" length_after)
string(LENGTH "${error_read}" error_read_length)
math(EXPR error_reads "(${length_before} - ${length_after}) / ${error_read_length}")
if (NOT error_reads EQUAL EXPECTED_ERROR_READS)
	message(FATAL_ERROR "${SOURCE_FILE}: found ${error_reads} reads of stream.streamError, expected "
		"${EXPECTED_ERROR_READS}. Rule 2 of overlays/InternalSwiftProtobuf/rewrite-sources.cmake needs review.")
endif()
string(REPLACE "${error_read}" "if let streamError = stream.streamError() {" content "${content}")

get_filename_component(dir "${OUTPUT_FILE}" DIRECTORY)
file(MAKE_DIRECTORY "${dir}")
file(WRITE "${OUTPUT_FILE}" "${content}")
message(STATUS "InternalSwiftProtobuf: ${type_names} stream type names and ${error_reads} streamError reads rewritten")
