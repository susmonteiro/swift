#include "swift/bridging"

struct HasPrivatePointerField {
private:
  const int *ptr;
};

struct HasProtectedPointerField {
protected:
  const int *ptr;
};

struct HasPublicPointerField {
  const int *ptr;
};

struct HasPrivateIntField {
private:
  int i;
};

struct HasProtectedIntField {
protected:
  int i;
};

struct HasPublicIntField {
  int i;
};

struct HasPrivateNonSendableField {
private:
  HasPrivatePointerField f;
};

struct HasProtectedNonSendableField {
protected:
  HasProtectedPointerField f;
};

struct HasPublicNonSendableField {
  HasPublicPointerField f;
};

struct HasPrivateSendableField {
private:
  HasPrivateIntField f;
};

struct HasProtectedSendableField {
protected:
  HasProtectedIntField f;
};

struct HasPublicSendableField {
  HasPublicIntField f;
};

struct DerivedFromHasPublicPointerField : HasPublicPointerField {};
struct DerivedFromHasPublicNonSendableField : HasPublicNonSendableField {};
struct DerivedFromHasPrivatePointerField : HasPrivatePointerField {};

struct DerivedPrivatelyFromHasPublicPointerField : private HasPublicPointerField {};
struct DerivedPrivatelyFromHasPublicNonSendableField : private HasPublicNonSendableField {};
struct DerivedPrivatelyFromHasPrivatePointerField : private HasPrivatePointerField {};

struct DerivedProtectedFromHasPublicPointerField : protected HasPublicPointerField {};
struct DerivedProtectedFromHasPublicNonSendableField : protected HasPublicNonSendableField {};
struct DerivedProtectedFromHasPrivatePointerField : protected HasPrivatePointerField {};

struct DerivedFromHasPublicSendableField : HasPublicSendableField {};
struct DerivedFromHasProtectedSendableField
    : protected HasProtectedSendableField {};
struct DerivedFromHasPrivateSendableField : private HasPrivateSendableField {};

class SendableKlass final {
public:
  void test() const {
  }
} __attribute__((swift_attr("~Copyable"))) __attribute__((swift_attr("@Sendable")));

struct __attribute__((swift_attr("@MainActor"))) MainActorStruct {};

template<typename T>
struct Box { T field; };

typedef int* Ptr;

using BoxInt = Box<int>;
using BoxPtr = Box<Ptr>;

struct SWIFT_IMMORTAL_REFERENCE ImmortalRef {
  int foo;
};

struct SWIFT_SHARED_REFERENCE(.retain, .release) SharedRef {
  mutable unsigned int counter = 0;
  void retain() const { ++counter; }
  void release() const {
    if (--counter)
      delete this;
  }
};

// MARK: StrictInteropConcurrency

// Unions and bitfields, whose members are imported as computed properties.
union IntUnion { int i; float f; };
union PointerUnion { int *p; int i; };
struct HasPointerUnion { PointerUnion u; };
struct HasAnonymousPointerUnion { union { int *p; int i; }; };
struct HasAnonymousIntUnion { union { int i; float f; }; };
struct Bitfields { int a : 3; unsigned b : 5; int : 0; };

// Unions nested in other aggregates.
union ArrayInUnion { int *p[2]; int i; };
struct HasAnonymousStructInAnonymousUnion { union { struct { int *p; }; int i; }; };
struct HasAnonymousUnionInAnonymousStruct { struct { union { int *p; int i; }; int j; }; };
template <typename T> union TemplatedUnion { T t; int i; };
using TemplatedPointerUnion = TemplatedUnion<int *>;
using TemplatedIntUnion = TemplatedUnion<int>;
using BoxOfPointerUnion = Box<PointerUnion>;

// Explicitly non-Sendable types make the types that contain them non-Sendable.
struct __attribute__((swift_attr("@_nonSendable"))) NonSendableEmptyBase {};
struct DerivedFromNonSendableEmptyBase : NonSendableEmptyBase { int y; };
union UnionOfAnnotatedNonSendable { NonSendableEmptyBase n; int i; };

// swift_attr("nonisolated") on a field does not make it Sendable; only the
// explicit 'nonisolated(unsafe)' opt-out does.
struct NonisolatedPointerField {
  __attribute__((swift_attr("nonisolated"))) int *p;
};
struct NonisolatedIntField {
  __attribute__((swift_attr("nonisolated"))) int x;
};
struct NonisolatedUnsafePointerField {
  __attribute__((swift_attr("nonisolated(unsafe)"))) int *p;
};
struct DerivedFromNonisolatedPointerField : NonisolatedPointerField {};

// Fields that are not imported do not block inference if their type is
// trivially Sendable.
struct Point { int x; int y; };
struct HasMemberPointerField { int Point::*m; };
struct HasNullptrField { decltype(nullptr) n; int x; };
union FunctionPointerUnion { void (*f)(); int i; };

// Fields that are not imported still make a type non-Sendable if their type
// is not Sendable.
struct HasAtomicPointerField { _Atomic(int *) p; };
struct HasFlexiblePointerArray { int n; int *data[]; };
// Not a POD for layout purposes (it has a protected member), so the tail
// padding after 'x' can be reused by the next field.
struct NonTrivialWithPointer {
  int *p;
protected:
  int x;
};
struct HasNoUniqueAddressPointerField {
  [[no_unique_address]] NonTrivialWithPointer f;
  int z;
};
union UnionWithAtomicPointer { _Atomic(int *) p; int i; };
struct HasAtomicPointerInAnonymousStruct { struct { _Atomic(int *) p; }; };
struct DerivedFromHasAtomicPointerField : HasAtomicPointerField {};

// Inference also applies to non-copyable types, but not to explicitly
// annotated ones.
struct __attribute__((swift_attr("~Copyable"))) NonCopyablePlain { int x; };
struct __attribute__((swift_attr("~Copyable"))) NonCopyableWithPointerUnion {
  PointerUnion u;
};
struct __attribute__((swift_attr("~Sendable"))) ExplicitlyNonSendable {
  int x;
};

// Used to check that conforming to a protocol that refines Sendable does not
// bypass inference.
struct HasPointerUnionForConformance { PointerUnion u; };
