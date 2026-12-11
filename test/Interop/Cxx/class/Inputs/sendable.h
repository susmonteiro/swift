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
