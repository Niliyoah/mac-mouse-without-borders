import Foundation

// Only synthetic wire packets reach this test. No input hooks or system events.
@main struct InputTests {
    static func main() {
        let receiver = RemoteInputGate()
        var received = [UInt32]()
        let localID: UInt32 = 3
        func packet(_ id: UInt32, _ kind: PackageType, _ flags: Int32,
                    source: UInt32 = 83, to: UInt32 = 3) -> DataPacket {
            var p = DataPacket(type: kind, id: id, src: source, des: to)
            if kind == .mouse { p.mouseFlags = flags }
            if kind == .keyboard { p.keyVk = 65; p.keyFlags = flags }
            return DataPacket.parse(p.serialize())!
        }
        func route(_ p: DataPacket) {
            receiver.deliver(p, localID: localID) { received.append(p.id) }
        }
        let series = [
            packet(1,.mouse,0x201),packet(2,.mouse,0x202),
            packet(3,.mouse,0x201),packet(4,.mouse,0x202),
            packet(5,.keyboard,0),packet(6,.keyboard,0x80),
            packet(7,.keyboard,0),packet(8,.keyboard,0),packet(9,.keyboard,0x80),
            packet(10,.mouse,0x20a),packet(11,.mouse,0x200)
        ]
        for p in series { route(p); route(p) }
        for p in series.reversed() { route(p) }
        precondition(received == Array(UInt32(1)...11))
        print("PASS double click, key down/up, intentional repeats, wheel, motion; 33 deliveries → 11 events")
        route(packet(12,.keyboard,0,to:4))
        route(packet(12,.keyboard,0,source:3))
        route(packet(12,.keyboard,0,to:255))
        route(packet(12,.keyboard,0,source:92))
        route(packet(12,.keyboard,0,source:92))
        precondition(received.suffix(2) == [12,12] && received.count == 13)
        route(packet(13,.clipboardText,0)); route(packet(13,.clipboardText,0))
        precondition(received.count == 15)
        print("PASS destination, broadcast, same ID from two PCs, clipboard unaffected")
        let parallel = RemoteInputGate()
        var order = [UInt32]()
        for batch in 0..<40 {
            let start = batch * 256
            let packets: [DataPacket] = (1...256).map { (offset: Int) -> DataPacket in
                let kind: PackageType = offset.isMultiple(of: 2) ? .keyboard : .mouse
                return packet(UInt32(start + offset), kind, 0)
            }
            DispatchQueue.concurrentPerform(iterations: 3) { _ in
                for p in packets {
                    parallel.deliver(p, localID: localID) { order.append(p.id) }
                }
            }
        }
        precondition(order == Array(UInt32(1)...10240))
        print("PASS 3 concurrent streams, 30720 deliveries → 10240 ordered events")
        route(packet(UInt32.max,.mouse,0x201))
        route(packet(0,.mouse,0x202));route(packet(0,.mouse,0x202))
        precondition(received.suffix(2) == [UInt32.max,0] && received.count == 17)
        print("PASS UInt32 wrap")
    }
}
