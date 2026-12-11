// RUN: %target-typecheck-verify-swift -verify-ignore-unrelated -I %S/Inputs -cxx-interoperability-mode=default -target %target-swift-5.8-abi-triple -verify-additional-prefix unspecified-
// RUN: %target-typecheck-verify-swift -verify-ignore-unrelated -I %S/Inputs -cxx-interoperability-mode=default -target %target-swift-5.8-abi-triple -swift-version 6 -verify-additional-prefix swift6-
// RUN: %target-typecheck-verify-swift -verify-ignore-unrelated -I %S/Inputs -cxx-interoperability-mode=default -target %target-swift-5.8-abi-triple -swift-version 6 -verify-additional-prefix swift6- -verify-additional-prefix strict- -enable-experimental-feature StrictInteropConcurrency
// RUN: %target-typecheck-verify-swift -verify-ignore-unrelated -I %S/Inputs -cxx-interoperability-mode=default -target %target-swift-5.8-abi-triple -verify-additional-prefix unspecified- -verify-additional-prefix strict-swift5- -enable-experimental-feature StrictInteropConcurrency
mutableGlobal
// The notes point into the header, which -verify does not check.
// RUN: not %target-swift-frontend -typecheck -I %S/Inputs -cxx-interoperability-mode=default -target %target-swift-5.8-abi-triple -swift-version 6 -enable-experimental-feature StrictInteropConcurrency %s 2>&1 | %FileCheck %s --check-prefix=NOTE

// REQUIRES: swift_feature_StrictInteropConcurrency

// TODO make sure the new ones only emit an error with the experimental feature enabled



import Sendable // expected-swift6-warning {{add '@preconcurrency' to treat 'Sendable'-related errors from module 'Sendable' as warnings}}
// FIXME: Swift 5 suggests '@preconcurrency' even though the warning it would
// suppress is not emitted.
// expected-strict-swift5-warning@-3 {{add '@preconcurrency' to suppress 'Sendable'-related warnings from module 'Sendable'}}
import CxxStdlib

func requiresSendable<T: Sendable>(_ x: T.Type) {}
func requiresSendable<T>(_: T.Type) where T: Sendable, T: ~Copyable {}
func requiresSendable(_: @Sendable () -> Void) {}

func valueTypes() {
    requiresSendable(CInt.self)
    // expected-unspecified-warning@+2 {{conformance of 'UnsafeMutablePointer<Pointee>' to 'Sendable' is unavailable}}
    // expected-swift6-error@+1 {{conformance of 'UnsafeMutablePointer<Pointee>' to 'Sendable' is unavailable}}
    requiresSendable(Ptr.self)
    requiresSendable(Point.self)
    requiresSendable(Vector.self)
    requiresSendable(SpatialPoint.self)
    // TODO error instead
    // TODO should message be the same as in pure Swift?
    // expected-swift6-warning@+1 {{type 'Buffer' does not conform to the 'Sendable' protocol}}
    requiresSendable(Buffer.self)
    // expected-swift6-warning@+1 {{type 'Container' does not conform to the 'Sendable' protocol}}
    requiresSendable(Container.self)
    // expected-swift6-warning@+1 {{type 'SpecificContainer' does not conform to the 'Sendable' protocol}}
    requiresSendable(SpecificContainer.self)
    // TODO CustomConstructor should not be sendable
    // expected-strict-warning@+1 {{type 'CustomConstructor' does not conform to the 'Sendable' protocol}}
    requiresSendable(CustomConstructor.self)

    requiresSendable(BoxInt.self)
    // expected-swift6-warning@+1 {{type 'BoxPtr' (aka 'Box<UnsafeMutablePointer<CInt>>') does not conform to the 'Sendable' protocol}}
    requiresSendable(BoxPtr.self)

    requiresSendable(HasPrivatePointerField.self) // expected-swift6-warning {{type 'HasPrivatePointerField' does not conform to the 'Sendable' protocol}}
    requiresSendable(HasProtectedPointerField.self) // expected-swift6-warning {{type 'HasProtectedPointerField' does not conform to the 'Sendable' protocol}}
    requiresSendable(HasPublicPointerField.self) // expected-swift6-warning {{type 'HasPublicPointerField' does not conform to the 'Sendable' protocol}}

    requiresSendable(HasPrivateNonSendableField.self)  // expected-swift6-warning {{type 'HasPrivateNonSendableField' does not conform to the 'Sendable' protocol}}
    requiresSendable(HasProtectedNonSendableField.self)  // expected-swift6-warning {{type 'HasProtectedNonSendableField' does not conform to the 'Sendable' protocol}}
    requiresSendable(HasPublicNonSendableField.self)  // expected-swift6-warning {{type 'HasPublicNonSendableField' does not conform to the 'Sendable' protocol}}

    requiresSendable(HasPrivateNonSendableField.self)  // expected-swift6-warning {{type 'HasPrivateNonSendableField' does not conform to the 'Sendable' protocol}}
    requiresSendable(HasProtectedNonSendableField.self)  // expected-swift6-warning {{type 'HasProtectedNonSendableField' does not conform to the 'Sendable' protocol}}
    requiresSendable(HasPublicNonSendableField.self)  // expected-swift6-warning {{type 'HasPublicNonSendableField' does not conform to the 'Sendable' protocol}}

    requiresSendable(DerivedFromHasPublicPointerField.self)  // expected-swift6-warning {{type 'DerivedFromHasPublicPointerField' does not conform to the 'Sendable' protocol}}
    requiresSendable(DerivedFromHasPublicNonSendableField.self)  // expected-swift6-warning {{type 'DerivedFromHasPublicNonSendableField' does not conform to the 'Sendable' protocol}}
    requiresSendable(DerivedFromHasPrivatePointerField.self)  // expected-swift6-warning {{type 'DerivedFromHasPrivatePointerField' does not conform to the 'Sendable' protocol}}

    requiresSendable(DerivedPrivatelyFromHasPublicPointerField.self)  // expected-swift6-warning {{type 'DerivedPrivatelyFromHasPublicPointerField' does not conform to the 'Sendable' protocol}}
    requiresSendable(DerivedPrivatelyFromHasPublicNonSendableField.self)  // expected-swift6-warning {{type 'DerivedPrivatelyFromHasPublicNonSendableField' does not conform to the 'Sendable' protocol}}
    requiresSendable(DerivedPrivatelyFromHasPrivatePointerField.self)  // expected-swift6-warning {{type 'DerivedPrivatelyFromHasPrivatePointerField' does not conform to the 'Sendable' protocol}}

    requiresSendable(DerivedProtectedFromHasPublicPointerField.self)  // expected-swift6-warning {{type 'DerivedProtectedFromHasPublicPointerField' does not conform to the 'Sendable' protocol}}
    requiresSendable(DerivedProtectedFromHasPublicNonSendableField.self)  // expected-swift6-warning {{type 'DerivedProtectedFromHasPublicNonSendableField' does not conform to the 'Sendable' protocol}}
    requiresSendable(DerivedProtectedFromHasPrivatePointerField.self)  // expected-swift6-warning {{type 'DerivedProtectedFromHasPrivatePointerField' does not conform to the 'Sendable' protocol}}
}

func refCountedTypes() {
    // expected-swift6-warning@+1 {{type 'ImmortalRef' does not conform to the 'Sendable' protocol}}
    requiresSendable(ImmortalRef.self)
    // expected-swift6-warning@+1 {{type 'SharedRef' does not conform to the 'Sendable' protocol}}
    requiresSendable(SharedRef.self)
}

func specialMembers() {
    // expected-strict-warning@+1 {{type 'CustomConstructorWithArgs' does not conform to the 'Sendable' protocol}}
    requiresSendable(CustomConstructorWithArgs.self)
    // expected-strict-warning@+1 {{type 'CustomCopyConstructor' does not conform to the 'Sendable' protocol}}
    requiresSendable(CustomCopyConstructor.self)
    // expected-strict-warning@+1 {{type 'CustomMoveConstructor' does not conform to the 'Sendable' protocol}}
    requiresSendable(CustomMoveConstructor.self)
    // expected-strict-warning@+1 {{type 'CustomCopyAssignment' does not conform to the 'Sendable' protocol}}
    requiresSendable(CustomCopyAssignment.self)
    // expected-strict-warning@+1 {{type 'CustomDestructor' does not conform to the 'Sendable' protocol}}
    requiresSendable(CustomDestructor.self)
    // expected-strict-warning@+1 {{type 'TemplatedConstructor' does not conform to the 'Sendable' protocol}}
    requiresSendable(TemplatedConstructor.self)
    // expected-strict-warning@+1 {{type 'OutOfLineDefaultedConstructor' does not conform to the 'Sendable' protocol}}
    requiresSendable(OutOfLineDefaultedConstructor.self)
    // expected-strict-warning@+1 {{type 'BoxWithCustomConstructorInt' (aka 'BoxWithCustomConstructor<CInt>') does not conform to the 'Sendable' protocol}}
    requiresSendable(BoxWithCustomConstructorInt.self)

    // Defaulted and deleted special members are not user-provided.
    requiresSendable(DefaultedSpecialMembers.self)
    requiresSendable(DeletedDefaultConstructor.self)

    // Explicit annotations take precedence over inference.
    requiresSendable(AnnotatedSendableWithCustomConstructor.self)
}

func memberInitializers() {
    requiresSendable(ConstantMemberInitializer.self)
    // expected-strict-warning@+1 {{type 'SideEffectMemberInitializer' does not conform to the 'Sendable' protocol}}
    requiresSendable(SideEffectMemberInitializer.self)
}

func baseClasses() {
    // expected-strict-warning@+1 {{type 'DerivedFromCustomConstructor' does not conform to the 'Sendable' protocol}}
    requiresSendable(DerivedFromCustomConstructor.self)
    // expected-strict-warning@+1 {{type 'DerivedFromCustomDestructor' does not conform to the 'Sendable' protocol}}
    requiresSendable(DerivedFromCustomDestructor.self)
    // expected-strict-warning@+1 {{type 'DerivedFromNonSendableEmptyBase' does not conform to the 'Sendable' protocol}}
    requiresSendable(DerivedFromNonSendableEmptyBase.self)
    requiresSendable(DerivedFromAnnotatedSendable.self)
}

func unionsAndBitfields() {
    requiresSendable(IntUnion.self)
    // expected-strict-warning@+1 {{type 'PointerUnion' does not conform to the 'Sendable' protocol}}
    requiresSendable(PointerUnion.self)
    // expected-strict-warning@+1 {{type 'HasPointerUnion' does not conform to the 'Sendable' protocol}}
    requiresSendable(HasPointerUnion.self)
    // expected-strict-warning@+1 {{type 'HasAnonymousPointerUnion' does not conform to the 'Sendable' protocol}}
    requiresSendable(HasAnonymousPointerUnion.self)
    requiresSendable(HasAnonymousIntUnion.self)
    requiresSendable(Bitfields.self)
}

func nestedUnions() {
    // expected-strict-warning@+1 {{type 'ArrayInUnion' does not conform to the 'Sendable' protocol}}
    requiresSendable(ArrayInUnion.self)
    // expected-strict-warning@+1 {{type 'HasAnonymousStructInAnonymousUnion' does not conform to the 'Sendable' protocol}}
    requiresSendable(HasAnonymousStructInAnonymousUnion.self)
    // expected-strict-warning@+1 {{type 'HasAnonymousUnionInAnonymousStruct' does not conform to the 'Sendable' protocol}}
    requiresSendable(HasAnonymousUnionInAnonymousStruct.self)
    // expected-strict-warning@+1 {{type 'TemplatedPointerUnion' (aka 'TemplatedUnion<UnsafeMutablePointer<CInt>>') does not conform to the 'Sendable' protocol}}
    requiresSendable(TemplatedPointerUnion.self)
    requiresSendable(TemplatedIntUnion.self)
    // expected-strict-warning@+1 {{type 'BoxOfPointerUnion' (aka 'Box<PointerUnion>') does not conform to the 'Sendable' protocol}}
    requiresSendable(BoxOfPointerUnion.self)
    // expected-strict-warning@+1 {{type 'UnionOfAnnotatedNonSendable' does not conform to the 'Sendable' protocol}}
    requiresSendable(UnionOfAnnotatedNonSendable.self)
}

func moreSpecialMembersAndInitializers() {
    // expected-strict-warning@+1 {{type 'InheritedConstructor' does not conform to the 'Sendable' protocol}}
    requiresSendable(InheritedConstructor.self)
    requiresSendable(ConstexprMemberInitializer.self)
    // expected-strict-warning@+1 {{type 'SideEffectMemberInitializerInBase' does not conform to the 'Sendable' protocol}}
    requiresSendable(SideEffectMemberInitializerInBase.self)
    requiresSendable(TemplatedConstantMemberInitializer.self)
    // expected-strict-warning@+1 {{type 'TemplatedSideEffectMemberInitializer' (aka 'TemplatedSideEffectInitializer<CInt>') does not conform to the 'Sendable' protocol}}
    requiresSendable(TemplatedSideEffectMemberInitializer.self)
}

func nonisolatedFields() {
    // expected-strict-warning@+1 {{type 'NonisolatedPointerField' does not conform to the 'Sendable' protocol}}
    requiresSendable(NonisolatedPointerField.self)
    requiresSendable(NonisolatedIntField.self)
    requiresSendable(NonisolatedUnsafePointerField.self)
    // expected-strict-warning@+1 {{type 'DerivedFromNonisolatedPointerField' does not conform to the 'Sendable' protocol}}
    requiresSendable(DerivedFromNonisolatedPointerField.self)
}

func unimportedFields() {
    requiresSendable(HasMemberPointerField.self)
    requiresSendable(HasNullptrField.self)
    // expected-strict-warning@+1 {{type 'HasAtomicPointerField' does not conform to the 'Sendable' protocol}}
    requiresSendable(HasAtomicPointerField.self)
    requiresSendable(FunctionPointerUnion.self)
}

// None of these fields is imported, but their Clang types are not Sendable.
func unimportedNonSendableFields() {
    // expected-strict-warning@+1 {{type 'HasFlexiblePointerArray' does not conform to the 'Sendable' protocol}}
    requiresSendable(HasFlexiblePointerArray.self)
    // expected-strict-warning@+1 {{type 'HasNoUniqueAddressPointerField' does not conform to the 'Sendable' protocol}}
    requiresSendable(HasNoUniqueAddressPointerField.self)
    // expected-strict-warning@+1 {{type 'UnionWithAtomicPointer' does not conform to the 'Sendable' protocol}}
    requiresSendable(UnionWithAtomicPointer.self)
    // expected-strict-warning@+1 {{type 'HasAtomicPointerInAnonymousStruct' does not conform to the 'Sendable' protocol}}
    requiresSendable(HasAtomicPointerInAnonymousStruct.self)
    // expected-strict-warning@+1 {{type 'DerivedFromHasAtomicPointerField' does not conform to the 'Sendable' protocol}}
    requiresSendable(DerivedFromHasAtomicPointerField.self)
    requiresSendable(HasZeroLengthPointerArray.self)
    // expected-strict-warning@+1 {{type 'NonisolatedUnsafePointerUnion' does not conform to the 'Sendable' protocol}}
    requiresSendable(NonisolatedUnsafePointerUnion.self)
}

func annotationsAndIsolation() {
    // expected-strict-warning@+1 {{type 'NonCopyableWithDestructor' does not conform to the 'Sendable' protocol}}
    requiresSendable(NonCopyableWithDestructor.self)
    requiresSendable(NonCopyablePlain.self)
    requiresSendable(MainActorWithDestructor.self)
    // expected-swift6-warning@+1 {{type 'ExplicitlyNonSendable' does not conform to the 'Sendable' protocol}}
    requiresSendable(ExplicitlyNonSendable.self)
}

// A Swift type that stores an inferred non-Sendable C++ type.
struct SwiftWrapper: Sendable {
    // expected-strict-warning@+1 {{stored property 'd' of 'Sendable'-conforming struct 'SwiftWrapper' has non-Sendable type 'CustomDestructor'}}
    var d: CustomDestructor
}

// Conforming to a protocol that refines Sendable does not bypass inference.
protocol RefinesSendable: Sendable {}
// expected-strict-error@+2 {{struct 'CustomDestructorForConformance' cannot conform to 'Sendable'}}
// expected-strict-swift5-warning@+1 {{struct 'CustomDestructorForConformance' cannot conform to 'Sendable'; this is an error in the Swift 6 language mode}}
extension CustomDestructorForConformance: RefinesSendable {}

// NOTE-DAG: sendable.h:{{[0-9]+}}:{{[0-9]+}}: note: struct 'CustomDestructor' is not 'Sendable' because of how it is declared in C++
// NOTE-DAG: sendable.h:{{[0-9]+}}:{{[0-9]+}}: note: struct 'CustomDestructorForConformance' is not 'Sendable' because of how it is declared in C++
// NOTE-DAG: sendable.h:{{[0-9]+}}:{{[0-9]+}}: note: struct 'ExplicitlyNonSendable' explicitly suppresses conformance to 'Sendable' protocol

func checkSendableRef(k: borrowing SendableKlass) {
  requiresSendable(SendableKlass.self) // Ok
  // expected-unspecified-warning@+1 {{converting non-Sendable function value to '@Sendable () -> Void' may introduce data races}}
  requiresSendable(k.test) // Ok in Swift 6
}

requiresSendable(MainActorStruct.self)

valueTypes()
