#include "swift/bridging"

const int constGlobal = 42;
int mutableGlobal = 42;

struct Point { int x; int y; };
struct Buffer { int *data; unsigned int size; };
struct Vector { Point from; Point to; };
struct Container { const unsigned int id; Buffer buffer; };
struct SpatialPoint : Point { int z; };
struct SpecificContainer : Container { double frequency; };

template<typename T>
struct Box { T field; };

typedef int* Ptr;

using BoxInt = Box<int>;
using BoxPtr = Box<Ptr>;

struct CustomConstructor {
  CustomConstructor() { mutableGlobal += 1; }
};

struct SWIFT_IMMORTAL_REFERENCE ImmortalRef {
  int foo;
};
