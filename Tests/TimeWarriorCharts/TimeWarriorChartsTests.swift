import Testing

@Suite()
@MainActor
struct TimeWarriorChartsTests {

    init() throws {}

    @Test("Empty Test")
    func succeding() async throws {
        #expect(1 == 1)
    }
}
