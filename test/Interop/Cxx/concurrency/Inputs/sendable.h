#include "swift/bridging"

const int constGlobal = 42;
int mutableGlobal = 42;

struct CustomConstructor {
  CustomConstructor() { mutableGlobal += 1; }
};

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

// TODO try annotations

// Special members. Only user-provided ones block Sendable inference under
// StrictInteropConcurrency.
struct CustomConstructorWithArgs {
  int x;
  CustomConstructorWithArgs(int x) : x(x) {}
};
struct CustomCopyConstructor {
  CustomCopyConstructor() = default;
  CustomCopyConstructor(const CustomCopyConstructor &) { mutableGlobal += 1; }
};
struct CustomMoveConstructor {
  CustomMoveConstructor() = default;
  CustomMoveConstructor(const CustomMoveConstructor &) = default;
  CustomMoveConstructor(CustomMoveConstructor &&) { mutableGlobal += 1; }
};
struct CustomCopyAssignment {
  CustomCopyAssignment &operator=(const CustomCopyAssignment &) {
    mutableGlobal += 1;
    return *this;
  }
};
struct CustomDestructor {
  ~CustomDestructor() { mutableGlobal -= 1; }
};
struct TemplatedConstructor {
  template <typename T> TemplatedConstructor(T) { mutableGlobal += 1; }
};
struct OutOfLineDefaultedConstructor {
  OutOfLineDefaultedConstructor();
};
inline OutOfLineDefaultedConstructor::OutOfLineDefaultedConstructor() = default;
struct DefaultedSpecialMembers {
  int x;
  DefaultedSpecialMembers() = default;
  DefaultedSpecialMembers(const DefaultedSpecialMembers &) = default;
  DefaultedSpecialMembers &operator=(const DefaultedSpecialMembers &) = default;
  ~DefaultedSpecialMembers() = default;
};
struct DeletedDefaultConstructor {
  int x;
  DeletedDefaultConstructor() = delete;
};
template <typename T>
struct BoxWithCustomConstructor {
  T field;
  BoxWithCustomConstructor() { mutableGlobal += 1; }
};
using BoxWithCustomConstructorInt = BoxWithCustomConstructor<int>;
struct SWIFT_UNCHECKED_SENDABLE AnnotatedSendableWithCustomConstructor {
  AnnotatedSendableWithCustomConstructor() { mutableGlobal += 1; }
};

// Default member initializers.
inline int sideEffect() { return mutableGlobal++; }
struct ConstantMemberInitializer { int x = 42; };
struct SideEffectMemberInitializer { int x = sideEffect(); };

// Base classes.
struct DerivedFromCustomConstructor : CustomConstructor { int y; };
struct DerivedFromCustomDestructor : CustomDestructor { int y; };
struct __attribute__((swift_attr("@_nonSendable"))) NonSendableEmptyBase {};
struct DerivedFromNonSendableEmptyBase : NonSendableEmptyBase { int y; };
struct DerivedFromAnnotatedSendable : AnnotatedSendableWithCustomConstructor {
  int y;
};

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
union UnionOfAnnotatedNonSendable { NonSendableEmptyBase n; int i; };

// More special members and initializers.
struct InheritedConstructor : CustomConstructorWithArgs {
  using CustomConstructorWithArgs::CustomConstructorWithArgs;
};
constexpr int constexprFunction() { return 3; }
struct ConstexprMemberInitializer { int x = constexprFunction(); };
struct SideEffectMemberInitializerInBase : SideEffectMemberInitializer {};
template <typename T> struct TemplatedMemberInitializer { T x = 1; };
using TemplatedConstantMemberInitializer = TemplatedMemberInitializer<int>;
template <typename T> struct TemplatedSideEffectInitializer { T x = sideEffect(); };
using TemplatedSideEffectMemberInitializer = TemplatedSideEffectInitializer<int>;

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
struct HasMemberPointerField { int Point::*m; };
struct HasNullptrField { decltype(nullptr) n; int x; };
struct HasAtomicPointerField { _Atomic(int *) p; };
union FunctionPointerUnion { void (*f)(); int i; };

// Fields that are not imported still make a type non-Sendable if their type
// is not Sendable.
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

// A zero-length array has no storage, whatever its element type.
struct HasZeroLengthPointerArray { int n; int *data[0]; };
// 'nonisolated(unsafe)' is only honored on fields Swift checks as storage.
union NonisolatedUnsafePointerUnion {
  __attribute__((swift_attr("nonisolated(unsafe)"))) int *p;
  int i;
};

// Inference also applies to non-copyable types, but not to global-actor
// isolated ones (which are implicitly Sendable) or to explicitly annotated
// ones.
struct __attribute__((swift_attr("~Copyable"))) NonCopyableWithDestructor {
  NonCopyableWithDestructor() = default;
  NonCopyableWithDestructor(NonCopyableWithDestructor &&) = default;
  ~NonCopyableWithDestructor() { mutableGlobal -= 1; }
};
struct __attribute__((swift_attr("~Copyable"))) NonCopyablePlain { int x; };
struct __attribute__((swift_attr("@MainActor"))) MainActorWithDestructor {
  ~MainActorWithDestructor() { mutableGlobal -= 1; }
};
struct __attribute__((swift_attr("~Sendable"))) ExplicitlyNonSendable {
  int x;
};

// Used to check that conforming to a protocol that refines Sendable does not
// bypass inference.
struct CustomDestructorForConformance {
  ~CustomDestructorForConformance() { mutableGlobal -= 1; }
};