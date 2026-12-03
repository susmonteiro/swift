// RUN: %target-typecheck-verify-swift -verify-ignore-unrelated -I %S/Inputs -cxx-interoperability-mode=default

// TODO both language modes


import Sendable
import CxxStdlib

func requiresSendable<T: Sendable>(_ x: T.Type) {}

func valueTypes() {
    requiresSendable(CInt.self)
    // expected-warning@+1 {{conformance of 'UnsafeMutablePointer<Pointee>' to 'Sendable' is unavailable}}
    requiresSendable(Ptr.self)
    requiresSendable(Point.self)
    requiresSendable(Vector.self)
    requiresSendable(SpatialPoint.self)
    // TODO Buffer should not be sendable
    requiresSendable(Buffer.self)
    // TODO should not be sendable
    requiresSendable(Container.self)
    requiresSendable(SpecificContainer.self)
    // TODO CustomConstructor should not be sendable
    requiresSendable(CustomConstructor.self)

    requiresSendable(BoxInt.self)
    // TODO should not be sendable
    requiresSendable(BoxPtr.self)

    // requiresSendable(UnsafeBufferPointer<Int>.self)
    // requiresSendable(constGlobal)
}

func refCountedTypes() {
    // TODO define target
    // requiresSendable(ImmortalRef.self)

}

valueTypes()
