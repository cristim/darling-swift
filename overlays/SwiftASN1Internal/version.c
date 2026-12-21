// Copyright (C) 2026 Lubos Dolezel
//
// The two version symbols that a framework build exports next to its Swift symbols. The values are those of the
// swift-asn1 release that the framework is compiled from (swiftasn1internal.cmake defines them); the values of the
// original library are not known (PROVENANCE.md, "Probe data needed").

#ifndef SWIFTASN1INTERNAL_VERSION_NUMBER
#error "SWIFTASN1INTERNAL_VERSION_NUMBER is not defined"
#endif
#ifndef SWIFTASN1INTERNAL_VERSION_STRING
#error "SWIFTASN1INTERNAL_VERSION_STRING is not defined"
#endif

#define SWIFTASN1INTERNAL_STRINGIFY_(x) #x
#define SWIFTASN1INTERNAL_STRINGIFY(x) SWIFTASN1INTERNAL_STRINGIFY_(x)

__attribute__((visibility("default"))) const double SwiftASN1InternalVersionNumber = SWIFTASN1INTERNAL_VERSION_NUMBER;
__attribute__((visibility("default"))) const unsigned char SwiftASN1InternalVersionString[] =
	"@(#)PROGRAM:SwiftASN1Internal  PROJECT:swift-asn1-" SWIFTASN1INTERNAL_STRINGIFY(SWIFTASN1INTERNAL_VERSION_STRING) "\n";
