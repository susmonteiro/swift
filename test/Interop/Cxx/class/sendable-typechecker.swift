// RUN: %target-typecheck-verify-swift -verify-ignore-unrelated -I %S/Inputs -swift-version 6 -cxx-interoperability-mode=default -target %target-swift-5.8-abi-triple
// RUN: %target-typecheck-verify-swift -verify-ignore-unrelated -I %S/Inputs -swift-version 6 -cxx-interoperability-mode=default -target %target-swift-5.8-abi-triple -verify-additional-prefix strict- -enable-experimental-feature StrictInteropConcurrency

// REQUIRES: swift_feature_StrictInteropConcurrency

import Sendable // expected-warning {{add '@preconcurrency' to treat 'Sendable'-related errors from module 'Sendable' as warnings}}

func takesSendable<T: Sendable>(_ x: T.Type) {}
func takesSendable<T>(_: T.Type) where T: Sendable, T: ~Copyable {}
func takesSendable(_: @Sendable () -> Void) {}

takesSendable(HasPrivatePointerField.self) // expected-warning {{type 'HasPrivatePointerField' does not conform to the 'Sendable' protocol}}
takesSendable(HasProtectedPointerField.self) // expected-warning {{type 'HasProtectedPointerField' does not conform to the 'Sendable' protocol}}
takesSendable(HasPublicPointerField.self) // expected-warning {{type 'HasPublicPointerField' does not conform to the 'Sendable' protocol}}

takesSendable(HasPrivateIntField.self)
takesSendable(HasProtectedIntField.self)
takesSendable(HasPublicIntField.self)

takesSendable(HasPrivateNonSendableField.self) // expected-warning {{type 'HasPrivateNonSendableField' does not conform to the 'Sendable' protocol}}
takesSendable(HasProtectedNonSendableField.self) // expected-warning {{type 'HasProtectedNonSendableField' does not conform to the 'Sendable' protocol}}
takesSendable(HasPublicNonSendableField.self) // expected-warning {{type 'HasPublicNonSendableField' does not conform to the 'Sendable' protocol}}

takesSendable(HasPrivateSendableField.self)
takesSendable(HasProtectedSendableField.self)
takesSendable(HasPublicSendableField.self)

takesSendable(DerivedFromHasPublicPointerField.self) // expected-warning {{type 'DerivedFromHasPublicPointerField' does not conform to the 'Sendable' protocol}}
takesSendable(DerivedFromHasPublicNonSendableField.self) // expected-warning {{type 'DerivedFromHasPublicNonSendableField' does not conform to the 'Sendable' protocol}}
takesSendable(DerivedFromHasPrivatePointerField.self) // expected-warning {{type 'DerivedFromHasPrivatePointerField' does not conform to the 'Sendable' protocol}}

takesSendable(DerivedPrivatelyFromHasPublicPointerField.self) // expected-warning {{type 'DerivedPrivatelyFromHasPublicPointerField' does not conform to the 'Sendable' protocol}}
takesSendable(DerivedPrivatelyFromHasPublicNonSendableField.self) // expected-warning {{type 'DerivedPrivatelyFromHasPublicNonSendableField' does not conform to the 'Sendable' protocol}}
takesSendable(DerivedPrivatelyFromHasPrivatePointerField.self) // expected-warning {{type 'DerivedPrivatelyFromHasPrivatePointerField' does not conform to the 'Sendable' protocol}}

takesSendable(DerivedProtectedFromHasPublicPointerField.self) // expected-warning {{type 'DerivedProtectedFromHasPublicPointerField' does not conform to the 'Sendable' protocol}}
takesSendable(DerivedProtectedFromHasPublicNonSendableField.self) // expected-warning {{type 'DerivedProtectedFromHasPublicNonSendableField' does not conform to the 'Sendable' protocol}}
takesSendable(DerivedProtectedFromHasPrivatePointerField.self) // expected-warning {{type 'DerivedProtectedFromHasPrivatePointerField' does not conform to the 'Sendable' protocol}}

takesSendable(DerivedFromHasPublicSendableField.self)
takesSendable(DerivedFromHasProtectedSendableField.self)
takesSendable(DerivedFromHasPrivateSendableField.self)

takesSendable(BoxInt.self)
takesSendable(BoxPtr.self) // expected-warning {{type 'BoxPtr' (aka 'Box<UnsafeMutablePointer<CInt>>') does not conform to the 'Sendable' protocol}}

// MARK: ForeignReferenceTypes

takesSendable(ImmortalRef.self) // expected-warning {{type 'ImmortalRef' does not conform to the 'Sendable' protocol}}
takesSendable(SharedRef.self) // expected-warning {{type 'SharedRef' does not conform to the 'Sendable' protocol}}

func checkSendableRef(k: borrowing SendableKlass) {
  takesSendable(SendableKlass.self) // Ok
  takesSendable(k.test) // Ok
}

takesSendable(MainActorStruct.self)

// MARK: StrictInteropConcurrency

func unionsAndBitfields() {
  takesSendable(IntUnion.self)
  takesSendable(PointerUnion.self) // expected-strict-warning {{type 'PointerUnion' does not conform to the 'Sendable' protocol}}
  takesSendable(HasPointerUnion.self) // expected-strict-warning {{type 'HasPointerUnion' does not conform to the 'Sendable' protocol}}
  takesSendable(HasAnonymousPointerUnion.self) // expected-strict-warning {{type 'HasAnonymousPointerUnion' does not conform to the 'Sendable' protocol}}
  takesSendable(HasAnonymousIntUnion.self)
  takesSendable(Bitfields.self)
}

func nestedUnions() {
  takesSendable(ArrayInUnion.self) // expected-strict-warning {{type 'ArrayInUnion' does not conform to the 'Sendable' protocol}}
  takesSendable(HasAnonymousStructInAnonymousUnion.self) // expected-strict-warning {{type 'HasAnonymousStructInAnonymousUnion' does not conform to the 'Sendable' protocol}}
  takesSendable(HasAnonymousUnionInAnonymousStruct.self) // expected-strict-warning {{type 'HasAnonymousUnionInAnonymousStruct' does not conform to the 'Sendable' protocol}}
  takesSendable(TemplatedPointerUnion.self) // expected-strict-warning {{type 'TemplatedPointerUnion' (aka 'TemplatedUnion<UnsafeMutablePointer<CInt>>') does not conform to the 'Sendable' protocol}}
  takesSendable(TemplatedIntUnion.self)
  takesSendable(BoxOfPointerUnion.self) // expected-strict-warning {{type 'BoxOfPointerUnion' (aka 'Box<PointerUnion>') does not conform to the 'Sendable' protocol}}
}

func annotatedMembers() {
  takesSendable(DerivedFromNonSendableEmptyBase.self) // expected-strict-warning {{type 'DerivedFromNonSendableEmptyBase' does not conform to the 'Sendable' protocol}}
  takesSendable(UnionOfAnnotatedNonSendable.self) // expected-strict-warning {{type 'UnionOfAnnotatedNonSendable' does not conform to the 'Sendable' protocol}}
}

func nonisolatedFields() {
  takesSendable(NonisolatedPointerField.self) // expected-strict-warning {{type 'NonisolatedPointerField' does not conform to the 'Sendable' protocol}}
  takesSendable(NonisolatedIntField.self)
  takesSendable(NonisolatedUnsafePointerField.self)
  takesSendable(DerivedFromNonisolatedPointerField.self) // expected-strict-warning {{type 'DerivedFromNonisolatedPointerField' does not conform to the 'Sendable' protocol}}
}

func unimportedSendableFields() {
  takesSendable(HasMemberPointerField.self)
  takesSendable(HasNullptrField.self)
  takesSendable(FunctionPointerUnion.self)
}

// None of these fields is imported, but their Clang types are not Sendable.
func unimportedNonSendableFields() {
  takesSendable(HasAtomicPointerField.self) // expected-strict-warning {{type 'HasAtomicPointerField' does not conform to the 'Sendable' protocol}}
  takesSendable(HasFlexiblePointerArray.self) // expected-strict-warning {{type 'HasFlexiblePointerArray' does not conform to the 'Sendable' protocol}}
  takesSendable(HasNoUniqueAddressPointerField.self) // expected-strict-warning {{type 'HasNoUniqueAddressPointerField' does not conform to the 'Sendable' protocol}}
  takesSendable(UnionWithAtomicPointer.self) // expected-strict-warning {{type 'UnionWithAtomicPointer' does not conform to the 'Sendable' protocol}}
  takesSendable(HasAtomicPointerInAnonymousStruct.self) // expected-strict-warning {{type 'HasAtomicPointerInAnonymousStruct' does not conform to the 'Sendable' protocol}}
  takesSendable(DerivedFromHasAtomicPointerField.self) // expected-strict-warning {{type 'DerivedFromHasAtomicPointerField' does not conform to the 'Sendable' protocol}}
}

func annotationsAndCopyability() {
  takesSendable(NonCopyablePlain.self)
  takesSendable(NonCopyableWithPointerUnion.self) // expected-strict-warning {{type 'NonCopyableWithPointerUnion' does not conform to the 'Sendable' protocol}}
  takesSendable(ExplicitlyNonSendable.self) // expected-warning {{type 'ExplicitlyNonSendable' does not conform to the 'Sendable' protocol}}
}

// A Swift type that stores an inferred non-Sendable C++ type.
struct SwiftWrapper: Sendable {
  var u: HasPointerUnion // expected-strict-warning {{stored property 'u' of 'Sendable'-conforming struct 'SwiftWrapper' has non-Sendable type 'HasPointerUnion'}}
}

// Conforming to a protocol that refines Sendable does not bypass inference.
protocol RefinesSendable: Sendable {}
extension HasPointerUnionForConformance: RefinesSendable {} // expected-strict-error {{cannot both conform to and suppress conformance to 'Sendable'}}
