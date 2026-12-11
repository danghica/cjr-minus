import std.collection.ArrayList
import std.convert.*
import std.env.getCommandLine
import std.fs.{File, OpenMode}
import std.math.numeric.BigInt

private enum Value {
    Integer(BigInt) | Truth(Bool) | Record(Array<Value>) | Procedure(String, String, Int64, ?Binding) | UnitValue

    func integer(): BigInt {
        match (this) {
            case Integer(n) => n
            case _ => throw IllegalArgumentException("expected a CJR integer")
        }
    }

    func boolean(): Bool {
        match (this) {
            case Truth(b) => b
            case _ => throw IllegalArgumentException("expected a CJR boolean")
        }
    }

    func field(i: Int64): Value {
        match (this) {
            case Record(fields) => fields[i]
            case _ => throw IllegalArgumentException("expected a CJR record")
        }
    }
}

private class Binding {
    let name: String
    let value: Value
    let parent: ?Binding

    init(name: String, value: Value, parent: ?Binding) {
        this.name = name
        this.value = value
        this.parent = parent
    }
}

private func bind(parent: ?Binding, name: String, value: Value): ?Binding {
    if (name == "-") { parent } else { Some(Binding(name, value, parent)) }
}

private func lookup(bindings: ?Binding, name: String): Value {
    var search = bindings
    while (let Some(binding) <- search) {
        if (binding.name == name) { return binding.value }
        search = binding.parent
    }
    throw IllegalArgumentException("unbound CJR input: " + name)
}

private enum Instruction {
    Constant(Value) | Fields(Array<Int64>) | Closure(String, String, Int64) |
    Variable(String) | Apply(Int64, Int64) | Let(String, Int64, Int64) |
    Branch(Int64, Int64, Int64) | Binary(String, Int64, Int64) | Project(Int64, Int64)

    func constant(): Value {
        match (this) {
            case Constant(v) => v
            case _ => throw IllegalArgumentException("runtime input must contain only CJR data")
        }
    }
}

private func binary(op: String, a: Value, b: Value): Value {
    if (op == "&&") {
        let p = a.boolean()
        let q = b.boolean()
        return Value.Truth(p && q)
    }
    let x = a.integer()
    let y = b.integer()
    match (op) {
        case "+" => Value.Integer(x + y)
        case "-" => Value.Integer(x - y)
        case "*" => Value.Integer(x * y)
        case "/" => Value.Integer(x / y)
        case "%" => Value.Integer(x % y)
        case "<=" => Value.Truth(x <= y)
        case "==" => Value.Truth(x == y)
        case "^" => Value.Integer(x ^ y)
        case "&" => Value.Integer(x & y)
        case _ => throw IllegalArgumentException("unknown CJR binary operator")
    }
}

private class Program {
    let root: Int64
    let code: ArrayList<Instruction> = ArrayList<Instruction>()

    init(source: String) {
        let rows = source.split("\n", removeEmpty: true)
        root = Int64.parse(rows[0])
        for (i in 1..rows.size) {
            let words = rows[i].split(" ")
            let n = { j: Int64 => Int64.parse(words[j]) }
            let node = match (words[0]) {
                case "int" => Instruction.Constant(Value.Integer(BigInt.parse(words[1])))
                case "bool" => Instruction.Constant(Value.Truth(words[1] == "1"))
                case "unit" => Instruction.Constant(Value.UnitValue)
                case "record" =>
                    let fields = Array<Int64>(words.size - 1, { j => n(j + 1) })
                    var allConstant = true
                    for (k in fields) {
                        match (code[k]) {
                            case Constant(_) => ()
                            case _ => allConstant = false
                        }
                    }
                    if (allConstant) {
                        Instruction.Constant(Value.Record(fields.map { k => code[k].constant() }))
                    } else {
                        Instruction.Fields(fields)
                    }
                case "struct" => Instruction.Fields(Array<Int64>(words.size - 1, { j => n(j + 1) }))
                case "fn" => Instruction.Closure(words[1], words[2], n(3))
                case "var" => Instruction.Variable(words[1])
                case "app" => Instruction.Apply(n(1), n(2))
                case "let" => Instruction.Let(words[1], n(2), n(3))
                case "if" => Instruction.Branch(n(1), n(2), n(3))
                case "bin" => Instruction.Binary(words[1], n(2), n(3))
                case "get" => Instruction.Project(n(1), n(2))
                case _ => throw IllegalArgumentException("unknown CJR instruction")
            }
            code.add(node)
        }
    }

    func invoke(input: Value): Value {
        let request = bind(None, "request", input.field(0))
        let calendars = bind(request, "calendars", input.field(1))
        return evaluate(root, bind(calendars, "envelope", input.field(2)))
    }

    // Tail transitions keep a long CJR stream traversal off the native stack.
    private func evaluate(entry: Int64, initial: ?Binding): Value {
        var pc = entry
        var env = initial
        while (true) {
            match (code[pc]) {
                case Constant(v) => return v
                case Fields(children) =>
                    let current = env
                    return Value.Record(children.map { child => evaluate(child, current) })
                case Closure(selfName, name, body) => return Value.Procedure(selfName, name, body, env)
                case Variable(name) => return lookup(env, name)
                case Project(record, field) => return evaluate(record, env).field(field)
                case Binary(op, left, right) =>
                    let a = evaluate(left, env)
                    let b = evaluate(right, env)
                    return binary(op, a, b)
                case Branch(test, yes, no) => pc = if (evaluate(test, env).boolean()) { yes } else { no }
                case Let(name, initialValue, body) =>
                    env = bind(env, name, evaluate(initialValue, env))
                    pc = body
                case Apply(fn, arg) =>
                    let callee = evaluate(fn, env)
                    let argument = evaluate(arg, env)
                    match (callee) {
                        case Procedure(selfName, name, body, closure) =>
                            env = bind(bind(closure, selfName, callee), name, argument)
                            pc = body
                        case _ => throw IllegalArgumentException("expected a CJR procedure")
                    }
            }
        }
        throw IllegalStateException("CJR evaluator stopped")
    }
}

private func writeResult(result: Value, path: String): Int64 {
    var cursor = result.field(1)
    if (result.field(0).integer() != BigInt(0)) {
        let error = StringBuilder()
        while (cursor.field(0).integer() != BigInt(0)) {
            error.append(Rune(cursor.field(1).integer().toUInt32()))
            cursor = cursor.field(2)
        }
        println(error.toString())
        return 1
    }
    if (cursor.field(0).integer() == BigInt(0)) { return 2 }
    cursor = cursor.field(1)
    let bytes = ArrayList<UInt8>()
    while (cursor.field(0).integer() != BigInt(0)) {
        bytes.add(cursor.field(1).integer().toUInt8())
        cursor = cursor.field(2)
    }
    let output = File(path, OpenMode.Write)
    try {
        output.write(bytes.toArray())
    } finally {
        output.close()
    }
    return 0
}

main(): Int64 {
    let args = getCommandLine()
    if (args.size != 3) {
        println("usage: schedule-cjr INPUT-VALUES OUTPUT")
        return 1
    }
    try {
        let input = Program(String.fromUtf8(File.readFrom(args[1])))
        let scheduler = Program(provedScheduleGraph())
        return writeResult(scheduler.invoke(input.code[input.root].constant()), args[2])
    } catch (e: Exception) {
        println(e.message)
        return 1
    }
}
