package illegalinstruction

import std.unittest.*
import std.unittest.testmacro.*

@Test
func can_compare_equal_numbers(): Unit {
    let isPng = isEqual(1, 1)
    @Expect(isPng, true)
}

@Test
func can_compare_different_numbers(): Unit {
    let isPng = isEqual(1, 2)
    @Expect(isPng, true)
}
