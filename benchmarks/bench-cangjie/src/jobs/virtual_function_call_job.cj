package jsonschemavalidatorbenchmarks.jobs

import std.collection.ArrayList

public abstract class Calculator {
    public func calculate(a: Int64, b: Int64): Int64
}

public class AddCalculator <: Calculator {
    public func calculate(a: Int64, b: Int64): Int64 {
        return a + b
    }
}

public class SubtractCalculator <: Calculator {
    public func calculate(a: Int64, b: Int64): Int64 {
        return a - b
    }
}

public class MultiplyCalculator <: Calculator {
    public func calculate(a: Int64, b: Int64): Int64 {
        return a * b
    }
}

public class DivideCalculator <: Calculator {
    public func calculate(a: Int64, b: Int64): Int64 {
        if (b == 0) {
            return 0
        }
        return a / b
    }
}

public class ModuloCalculator <: Calculator {
    public func calculate(a: Int64, b: Int64): Int64 {
        if (b == 0) {
            return 0
        }
        return a % b
    }
}

public class VirtualFunctionCallJob <: BenchmarkJob {
    let calculators: ArrayList<Calculator> = ArrayList<Calculator>()

    public init() {
        calculators.add(AddCalculator())
        calculators.add(AddCalculator())
        calculators.add(AddCalculator())
        calculators.add(AddCalculator())
        calculators.add(AddCalculator())
    }

    public override func runIteration(): Unit {
        var result: Int64 = 0
        var calcIndex = 0
        var valueIndex = 0

        while (calcIndex < calculators.size) {
            let calculator = calculators[calcIndex]
            result = result + calculator.calculate(0, 1)
            calcIndex++
        }

        if (result < 0) {
            throw IllegalStateException("Unexpected result")
        }
    }
}
