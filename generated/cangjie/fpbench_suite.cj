foreign func fpbench_acos(width: Int32, a0: Float64): Float64
foreign func fpbench_atan(width: Int32, a0: Float64): Float64
foreign func fpbench_atan2(width: Int32, a0: Float64, a1: Float64): Float64
foreign func fpbench_copysign(width: Int32, a0: Float64, a1: Float64): Float64
foreign func fpbench_cos(width: Int32, a0: Float64): Float64
foreign func fpbench_exp(width: Int32, a0: Float64): Float64
foreign func fpbench_exp2(width: Int32, a0: Float64): Float64
foreign func fpbench_expm1(width: Int32, a0: Float64): Float64
foreign func fpbench_fabs(width: Int32, a0: Float64): Float64
foreign func fpbench_fmax(width: Int32, a0: Float64, a1: Float64): Float64
foreign func fpbench_fmin(width: Int32, a0: Float64, a1: Float64): Float64
foreign func fpbench_hypot(width: Int32, a0: Float64, a1: Float64): Float64
foreign func fpbench_log(width: Int32, a0: Float64): Float64
foreign func fpbench_log1p(width: Int32, a0: Float64): Float64
foreign func fpbench_pow(width: Int32, a0: Float64, a1: Float64): Float64
foreign func fpbench_sin(width: Int32, a0: Float64): Float64
foreign func fpbench_sqrt(width: Int32, a0: Float64): Float64
foreign func fpbench_tan(width: Int32, a0: Float64): Float64
foreign func fpbench_tanh(width: Int32, a0: Float64): Float64

class Checkpoint {
    var capped = false
    var unbounded = false
    func status(): String {
        if (capped) { "capped" } else if (unbounded) { "unbounded" } else { "returned" }
    }
}

struct Wide {
    let head: Float64
    let tail: Float64
    init(head: Float64, tail: Float64) {
        this.head = head
        this.tail = tail
    }
}

foreign func fpbench_wide_add(ah: Float64, al: Float64, bh: Float64, bl: Float64,
                             tail: CPointer<Float64>): Float64

func wideAdd(a: Wide, b: Wide): Wide {
    var tail = 0.0
    let head = unsafe { fpbench_wide_add(a.head, a.tail, b.head, b.tail, inout tail) }
    Wide(head, tail)
}

func minBudget(a: Int64, b: Int64): Int64 {
    if (a <= b) { a } else { b }
}

func floorDiv(a: Int64, b: Int64): Int64 {
    let quotient = a / b
    if (a % b != 0 && (a < 0) != (b < 0)) { quotient - 1 } else { quotient }
}
func kernel0(a0: Float64, a1: Float64, a2: Float64, a3: Float64, limit: Int64, checkpoint: Checkpoint): (Float64, Float64) {
    let v1: Float64 = Float64.fromBits(4607182418800017408u64)
    let v2: Float64 = Float64.fromBits(13830554455654793216u64)
    let v3: Float64 = Float64.fromBits(13830554455654793216u64)
    let v4: Float64 = Float64.fromBits(4602678819172646912u64)
    var v5: Float64 = a2
    var v6: Float64 = a3
    var v7: Float64 = a0
    var v8: Float64 = a1
    var v9: Int64 = 0i64
    while (true) {
        let v10: Float64 = (v7 - v5)
        let v11: Float64 = unsafe { fpbench_fabs(64i32, v10) }
        let v12: Float64 = (v8 - v6)
        let v13: Float64 = unsafe { fpbench_fabs(64i32, v12) }
        let v14: Float64 = unsafe { fpbench_fmax(64i32, v11, v13) }
        let v15: Bool = (v14 > Float64.fromBits(4472406533629990549u64))
        if (!v15) { break }
        if (v9 == limit) {
            checkpoint.capped = true
            break
        }
        v5 = v7
        v6 = v8
        let v16: Float64 = (v1 * v5)
        let v17: Float64 = (v2 * v6)
        let v18: Float64 = (v16 + v17)
        let v19: Float64 = (v4 * v18)
        let v20: Float64 = (v5 - v19)
        v7 = v20
        let v21: Float64 = (v4 / Float64.fromBits(4611686018427387904u64))
        let v22: Float64 = (v2 * v5)
        let v23: Float64 = (v22 - v3)
        let v24: Float64 = (v21 * v23)
        let v25: Float64 = (v6 + v24)
        let v26: Float64 = unsafe { fpbench_fmax(64i32, v25, Float64.fromBits(0u64)) }
        v8 = v26
        v9 += 1
    }
    let v27: (Float64, Float64) = (v7, v8)
    v27
}

func kernel1(a0: Float64, a1: Float64, limit: Int64, checkpoint: Checkpoint): (Float64, Float64) {
    let v1: Float64 = Float64.fromBits(4576918229304087675u64)
    var v2: Float64 = a1
    var v3: Float64 = a0
    var v4: Int64 = 0i64
    while (true) {
        if (!true) { break }
        if (v4 == minBudget(limit, 32)) {
            checkpoint.unbounded = true
            break
        }
        let v5: Float64 = (Float64.fromBits(4607182418800017408u64) - v1)
        let v6: Float64 = (v2 * v5)
        let v7: Float64 = (v1 * v3)
        let v8: Float64 = (v6 - v7)
        let v9: Float64 = v8
        let v10: Float64 = (v1 * v2)
        let v11: Float64 = (v3 + v10)
        let v12: Float64 = v11
        v2 = v9
        v3 = v12
        v4 += 1
    }
    let v13: (Float64, Float64) = (v3, v2)
    v13
}

func kernel2(a0: Float64, a1: Float64, limit: Int64, checkpoint: Checkpoint): Float64 {
    var v1: Float64 = a0
    var v2: Float64 = a1
    var v3: Int64 = 0i64
    while (true) {
        if (!true) { break }
        if (v3 == minBudget(limit, 32)) {
            checkpoint.unbounded = true
            break
        }
        let v4: Float64 = (Float64.fromBits(4604930618986332160u64) * v1)
        let v5: Float64 = (Float64.fromBits(4593671619917905920u64) * v2)
        let v6: Float64 = (v4 - v5)
        v1 = v6
        v2 = v1
        v3 += 1
    }
    v2
}

func kernel3(a0: Float64, a1: Float64, limit: Int64, checkpoint: Checkpoint): (Float64, Float64) {
    let v1: Float64 = Float64.fromBits(4591870180066957722u64)
    var v2: Float64 = a0
    var v3: Float64 = a1
    var v4: Int64 = 0i64
    while (true) {
        let v5: Bool = (v3 >= Float64.fromBits(4602678819172646912u64))
        if (!v5) { break }
        if (v4 == limit) {
            checkpoint.capped = true
            break
        }
        let v6: Float64 = (v1 / Float64.fromBits(4611686018427387904u64))
        let v7: Float64 = (Float64.fromBits(4607182418800017408u64) - v6)
        let v8: Float64 = (v7 * v2)
        let v9: Float64 = unsafe { fpbench_pow(64i32, v1, Float64.fromBits(4613937818241073152u64)) }
        let v10: Float64 = (v9 / Float64.fromBits(4616189618054758400u64))
        let v11: Float64 = (v1 - v10)
        let v12: Float64 = (v11 * v3)
        let v13: Float64 = (v8 + v12)
        v2 = v13
        let v14: Float64 = -v1
        let v15: Float64 = (v14 * v2)
        let v16: Float64 = (v1 / Float64.fromBits(4611686018427387904u64))
        let v17: Float64 = (Float64.fromBits(4607182418800017408u64) - v16)
        let v18: Float64 = (v17 * v3)
        let v19: Float64 = (v15 + v18)
        v3 = v19
        v4 += 1
    }
    let v20: (Float64, Float64) = (v2, v3)
    v20
}

func kernel4(a0: Float64, a1: Float64, limit: Int64, checkpoint: Checkpoint): (Float64, Float64) {
    var v1: Float64 = Float64.fromBits(0u64)
    var v2: Float64 = a0
    var v3: Float64 = a1
    var v4: Int64 = 0i64
    while (true) {
        if (!true) { break }
        if (v4 == minBudget(limit, 32)) {
            checkpoint.unbounded = true
            break
        }
        let v5: Float64 = (v2 * v2)
        let v6: Float64 = (Float64.fromBits(4591870180066957722u64) + v5)
        let v7: Float64 = (v3 * v3)
        let v8: Float64 = (v6 + v7)
        let v9: Float64 = (v8 / Float64.fromBits(4611686018427387904u64))
        v1 = v9
        let v10: Float64 = (v2 * v1)
        v2 = v10
        let v11: Float64 = (v3 * v1)
        v3 = v11
        v4 += 1
    }
    let v12: (Float64, Float64) = (v2, v3)
    v12
}

func kernel5(a0: Float64, a1: Float64, limit: Int64, checkpoint: Checkpoint): (Float64, Float64) {
    var v1: Float64 = a0
    var v2: Float64 = a1
    var v3: Int64 = 0i64
    while (true) {
        let v4: Float64 = (v1 * v1)
        let v5: Float64 = (Float64.fromBits(4594572339843380019u64) + v4)
        let v6: Float64 = (v2 * v2)
        let v7: Float64 = (v5 + v6)
        let v8: Float64 = (v7 / Float64.fromBits(4611686018427387904u64))
        let v9: Bool = (v8 > Float64.fromBits(4591870180066957722u64))
        if (!v9) { break }
        if (v3 == limit) {
            checkpoint.capped = true
            break
        }
        let v10: Float64 = (v1 * v1)
        let v11: Float64 = (Float64.fromBits(4594572339843380019u64) + v10)
        let v12: Float64 = (v2 * v2)
        let v13: Float64 = (v11 + v12)
        let v14: Float64 = (v13 / Float64.fromBits(4611686018427387904u64))
        let v15: Float64 = (v1 / v14)
        let v16: Float64 = v15
        let v17: Float64 = (v1 * v1)
        let v18: Float64 = (Float64.fromBits(4594572339843380019u64) + v17)
        let v19: Float64 = (v2 * v2)
        let v20: Float64 = (v18 + v19)
        let v21: Float64 = (v20 / Float64.fromBits(4611686018427387904u64))
        let v22: Float64 = (v2 * v21)
        let v23: Float64 = v22
        v1 = v16
        v2 = v23
        v3 += 1
    }
    let v24: (Float64, Float64) = (v1, v2)
    v24
}

func kernel6(a0: Float64, a1: Float64, limit: Int64, checkpoint: Checkpoint): Float64 {
    let v1: Float64 = (a0 * a0)
    let v2: Float64 = (a1 * a1)
    let v3: Float64 = (v1 + v2)
    let v4: Float64 = unsafe { fpbench_sqrt(64i32, v3) }
    v4
}

func kernel7(a0: Float64, a1: Float64, limit: Int64, checkpoint: Checkpoint): Float64 {
    let v1: Float64 = Float64.fromBits(4614256656552046314u64)
    let v2: Float64 = (a1 / a0)
    let v3: Float64 = unsafe { fpbench_atan(64i32, v2) }
    let v4: Float64 = v3
    let v5: Float64 = (Float64.fromBits(4640537203540230144u64) / v1)
    let v6: Float64 = (v4 * v5)
    v6
}

func kernel8(a0: Float64, a1: Float64, limit: Int64, checkpoint: Checkpoint): Float64 {
    let v1: Float64 = Float64.fromBits(4614256656552046314u64)
    let v2: Float64 = (v1 / Float64.fromBits(4640537203540230144u64))
    let v3: Float64 = (a1 * v2)
    let v4: Float64 = v3
    let v5: Float64 = unsafe { fpbench_cos(64i32, v4) }
    let v6: Float64 = (a0 * v5)
    v6
}

func kernel9(a0: Float64, a1: Float64, limit: Int64, checkpoint: Checkpoint): Float64 {
    let v1: Float64 = Float64.fromBits(4614256656552046314u64)
    let v2: Float64 = (v1 / Float64.fromBits(4640537203540230144u64))
    let v3: Float64 = (a1 * v2)
    let v4: Float64 = v3
    let v5: Float64 = unsafe { fpbench_sin(64i32, v4) }
    let v6: Float64 = (a0 * v5)
    v6
}

func kernel10(a0: Float64, a1: Float64, a2: Float64, a3: Float64, a4: Float64, limit: Int64, checkpoint: Checkpoint): Float64 {
    let v1: Float64 = Float64.fromBits(4614256656552046314u64)
    let v2: Float64 = a1
    let v3: Float64 = (Float64.fromBits(4611686018427387904u64) * v1)
    let v4: Float64 = (v3 * a2)
    let v5: Float64 = (v4 * a3)
    let v6: Float64 = v5
    let v7: Float64 = (v2 * v2)
    let v8: Float64 = (v6 * v6)
    let v9: Float64 = (v7 + v8)
    let v10: Float64 = v9
    let v11: Float64 = (a4 * v2)
    let v12: Float64 = (v11 / v10)
    let v13: Float64 = v12
    let v14: Float64 = (a4 * v6)
    let v15: Float64 = -v14
    let v16: Float64 = (v15 / v10)
    let v17: Float64 = v16
    let v18: Float64 = (v13 * v13)
    let v19: Float64 = (v17 * v17)
    let v20: Float64 = (v18 + v19)
    let v21: Float64 = unsafe { fpbench_sqrt(64i32, v20) }
    let v22: Float64 = v21
    let v23: Float64 = (v17 / v13)
    let v24: Float64 = unsafe { fpbench_atan(64i32, v23) }
    let v25: Float64 = v24
    let v26: Float64 = (Float64.fromBits(4611686018427387904u64) * v1)
    let v27: Float64 = (v26 * a2)
    let v28: Float64 = (v27 * a0)
    let v29: Float64 = (v28 + v25)
    let v30: Float64 = unsafe { fpbench_cos(64i32, v29) }
    let v31: Float64 = (v22 * v30)
    v31
}

func kernel11(a0: Float64, a1: Float64, a2: Float64, a3: Float64, a4: Float64, a5: Float64, a6: Float64, a7: Float64, a8: Float64, limit: Int64, checkpoint: Checkpoint): Float64 {
    let v1: Float64 = (a0 * a4)
    let v2: Float64 = (v1 * a8)
    let v3: Float64 = (a1 * a5)
    let v4: Float64 = (v3 * a6)
    let v5: Float64 = (v2 + v4)
    let v6: Float64 = (a2 * a3)
    let v7: Float64 = (v6 * a7)
    let v8: Float64 = (v5 + v7)
    let v9: Float64 = (a2 * a4)
    let v10: Float64 = (v9 * a6)
    let v11: Float64 = (a1 * a3)
    let v12: Float64 = (v11 * a8)
    let v13: Float64 = (v10 + v12)
    let v14: Float64 = (a0 * a5)
    let v15: Float64 = (v14 * a7)
    let v16: Float64 = (v13 + v15)
    let v17: Float64 = (v8 - v16)
    v17
}

func kernel12(a0: Float64, a1: Float64, a2: Float64, a3: Float64, a4: Float64, a5: Float64, a6: Float64, a7: Float64, a8: Float64, limit: Int64, checkpoint: Checkpoint): Float64 {
    let v1: Float64 = (a4 * a8)
    let v2: Float64 = (a0 * v1)
    let v3: Float64 = (a1 * a5)
    let v4: Float64 = (a6 * v3)
    let v5: Float64 = (a3 * a7)
    let v6: Float64 = (a2 * v5)
    let v7: Float64 = (v4 + v6)
    let v8: Float64 = (v2 + v7)
    let v9: Float64 = (a2 * a6)
    let v10: Float64 = (a4 * v9)
    let v11: Float64 = (a1 * a3)
    let v12: Float64 = (a8 * v11)
    let v13: Float64 = (a5 * a7)
    let v14: Float64 = (a0 * v13)
    let v15: Float64 = (v12 + v14)
    let v16: Float64 = (v10 + v15)
    let v17: Float64 = (v8 - v16)
    v17
}

func kernel13(a0: Float32, limit: Int64, checkpoint: Checkpoint): Float32 {
    let v1: Float32 = (a0 + Float32.fromBits(1065353216u32))
    let v2: Float64 = (Float64(a0) / Float64(v1))
    let v3: Float32 = Float32(v2)
    v3
}

func kernel14(a0: Float64, a1: Float64, a2: Float64, a3: Float64, a4: Float64, a5: Float64, limit: Int64, checkpoint: Checkpoint): Float64 {
    let v1: Float64 = -a1
    let v2: Float64 = (v1 * a2)
    let v3: Float64 = (a0 * a3)
    let v4: Float64 = (v2 - v3)
    let v5: Float64 = (a1 * a4)
    let v6: Float64 = (v4 + v5)
    let v7: Float64 = (a2 * a5)
    let v8: Float64 = (v6 + v7)
    let v9: Float64 = (a4 * a5)
    let v10: Float64 = (v8 - v9)
    let v11: Float64 = -a0
    let v12: Float64 = (v11 + a1)
    let v13: Float64 = (v12 + a2)
    let v14: Float64 = (v13 - a3)
    let v15: Float64 = (v14 + a4)
    let v16: Float64 = (v15 + a5)
    let v17: Float64 = (a0 * v16)
    let v18: Float64 = (v10 + v17)
    v18
}

func kernel15(a0: Float64, a1: Float64, a2: Float64, a3: Float64, a4: Float64, a5: Float64, limit: Int64, checkpoint: Checkpoint): Float64 {
    let v1: Float64 = (a0 * a3)
    let v2: Float64 = -a0
    let v3: Float64 = (v2 + a1)
    let v4: Float64 = (v3 + a2)
    let v5: Float64 = (v4 - a3)
    let v6: Float64 = (v5 + a4)
    let v7: Float64 = (v6 + a5)
    let v8: Float64 = (v1 * v7)
    let v9: Float64 = (a1 * a4)
    let v10: Float64 = (a0 - a1)
    let v11: Float64 = (v10 + a2)
    let v12: Float64 = (v11 + a3)
    let v13: Float64 = (v12 - a4)
    let v14: Float64 = (v13 + a5)
    let v15: Float64 = (v9 * v14)
    let v16: Float64 = (v8 + v15)
    let v17: Float64 = (a2 * a5)
    let v18: Float64 = (a0 + a1)
    let v19: Float64 = (v18 - a2)
    let v20: Float64 = (v19 + a3)
    let v21: Float64 = (v20 + a4)
    let v22: Float64 = (v21 - a5)
    let v23: Float64 = (v17 * v22)
    let v24: Float64 = (v16 + v23)
    let v25: Float64 = -a1
    let v26: Float64 = (v25 * a2)
    let v27: Float64 = (v26 * a3)
    let v28: Float64 = (v24 + v27)
    let v29: Float64 = -a0
    let v30: Float64 = (v29 * a2)
    let v31: Float64 = (v30 * a4)
    let v32: Float64 = (v28 + v31)
    let v33: Float64 = -a0
    let v34: Float64 = (v33 * a1)
    let v35: Float64 = (v34 * a5)
    let v36: Float64 = (v32 + v35)
    let v37: Float64 = -a3
    let v38: Float64 = (v37 * a4)
    let v39: Float64 = (v38 * a5)
    let v40: Float64 = (v36 + v39)
    v40
}

func kernel16(a0: Float64, limit: Int64, checkpoint: Checkpoint): Float64 {
    let v1: Float64 = (a0 + Float64.fromBits(4607182418800017408u64))
    let v2: Float64 = unsafe { fpbench_sqrt(64i32, v1) }
    let v3: Float64 = unsafe { fpbench_sqrt(64i32, a0) }
    let v4: Float64 = (v2 + v3)
    let v5: Float64 = (Float64.fromBits(4607182418800017408u64) / v4)
    v5
}

func kernel17(a0: Float64, limit: Int64, checkpoint: Checkpoint): Float64 {
    let v1: Float64 = unsafe { fpbench_exp(64i32, a0) }
    let v2: Float64 = (v1 - Float64.fromBits(4607182418800017408u64))
    let v3: Float64 = (v2 / a0)
    v3
}

func kernel18(a0: Float32, limit: Int64, checkpoint: Checkpoint): Float32 {
    let v1: Float32 = Float32(unsafe { fpbench_exp(32i32, Float64(a0)) })
    let v2: Float32 = (v1 - Float32.fromBits(1065353216u32))
    let v3: Float32 = (v2 / a0)
    v3
}

func kernel19(a0: Float64, a1: Float64, limit: Int64, checkpoint: Checkpoint): Float64 {
    let v1: Float64 = (a0 + a1)
    v1
}

func kernel20(a0: Float64, limit: Int64, checkpoint: Checkpoint): Float64 {
    let v1: Float64 = unsafe { fpbench_exp(64i32, a0) }
    let v2: Float64 = (v1 - Float64.fromBits(4607182418800017408u64))
    let v3: Float64 = unsafe { fpbench_exp(64i32, a0) }
    let v4: Float64 = unsafe { fpbench_log(64i32, v3) }
    let v5: Float64 = (v2 / v4)
    v5
}

func kernel21(a0: Float32, a1: Float32, limit: Int64, checkpoint: Checkpoint): Float32 {
    let v1: Float32 = (a0 + a1)
    let v2: Float32 = (a0 / v1)
    v2
}

func kernel22(a0: Float64, a1: Float64, limit: Int64, checkpoint: Checkpoint): Float64 {
    let v1: Float64 = (a0 * a0)
    let v2: Float64 = (a1 * a1)
    let v3: Float64 = (v1 + v2)
    let v4: Float64 = unsafe { fpbench_sqrt(64i32, v3) }
    v4
}

func kernel23(a0: Float32, a1: Float32, limit: Int64, checkpoint: Checkpoint): Float32 {
    let v1: Float32 = (a0 * a0)
    let v2: Float32 = (a1 * a1)
    let v3: Float32 = (v1 + v2)
    let v4: Float32 = Float32(unsafe { fpbench_sqrt(32i32, Float64(v3)) })
    v4
}

func kernel24(a0: Float64, limit: Int64, checkpoint: Checkpoint): Float64 {
    let v1: Float64 = unsafe { fpbench_exp(64i32, a0) }
    let v2: Float64 = (Float64.fromBits(4607182418800017408u64) + v1)
    let v3: Float64 = unsafe { fpbench_log(64i32, v2) }
    v3
}

func kernel25(a0: Float64, a1: Float64, a2: Float64, limit: Int64, checkpoint: Checkpoint): Float64 {
    let v1: Float64 = (a0 + a1)
    let v2: Float64 = (v1 - a2)
    let v3: Float64 = v2
    let v4: Float64 = (a1 + a2)
    let v5: Float64 = (v4 - a0)
    let v6: Float64 = v5
    let v7: Float64 = (a2 + a0)
    let v8: Float64 = (v7 - a1)
    let v9: Float64 = v8
    let v10: Float64 = (v3 + v6)
    let v11: Float64 = (v10 + v9)
    v11
}

func kernel26(a0: Float64, limit: Int64, checkpoint: Checkpoint): Float64 {
    let v1: Float64 = (a0 + Float64.fromBits(4607182418800017408u64))
    let v2: Float64 = (a0 / v1)
    v2
}

func kernel27(a0: Float64, a1: Float64, limit: Int64, checkpoint: Checkpoint): Float64 {
    let v1: Float64 = (a0 * a1)
    let v2: Float64 = v1
    let v3: Float64 = (v2 - Float64.fromBits(4607182418800017408u64))
    let v4: Float64 = (v2 * v2)
    let v5: Float64 = (v4 - Float64.fromBits(4607182418800017408u64))
    let v6: Float64 = (v3 / v5)
    v6
}

func kernel28(a0: Float32, a1: Float32, limit: Int64, checkpoint: Checkpoint): Float32 {
    let v1: Float32 = (a1 * a1)
    let v2: Float32 = (a0 + v1)
    let v3: Float32 = Float32(unsafe { fpbench_sqrt(32i32, Float64(v2)) })
    v3
}

func kernel29(a0: Float32, a1: Float32, limit: Int64, checkpoint: Checkpoint): Float32 {
    let v1: Float32 = (a0 * a1)
    let v2: Float32 = Float32(unsafe { fpbench_sin(32i32, Float64(v1)) })
    v2
}

func kernel30(a0: Float64, a1: Float64, limit: Int64, checkpoint: Checkpoint): Float64 {
    let v1: Float64 = (a0 * a0)
    let v2: Float64 = (v1 + a1)
    let v3: Float64 = (v2 - Float64.fromBits(4622382067542392832u64))
    let v4: Float64 = v3
    let v5: Float64 = (a1 * a1)
    let v6: Float64 = (a0 + v5)
    let v7: Float64 = (v6 - Float64.fromBits(4619567317775286272u64))
    let v8: Float64 = v7
    let v9: Float64 = (v4 * v4)
    let v10: Float64 = (v8 * v8)
    let v11: Float64 = (v9 + v10)
    v11
}

func kernel31(a0: Float64, limit: Int64, checkpoint: Checkpoint): Float64 {
    let v1: Float64 = unsafe { fpbench_exp(64i32, a0) }
    let v2: Float64 = v1
    let v3: Float64 = (Float64.fromBits(4607182418800017408u64) + v2)
    let v4: Float64 = unsafe { fpbench_log(64i32, v3) }
    v4
}

func kernel32(a0: Float64, a1: Float64, a2: Float64, a3: Float64, limit: Int64, checkpoint: Checkpoint): Float64 {
    let v1: Float64 = unsafe { fpbench_sin(64i32, a2) }
    let v2: Float64 = v1
    let v3: Float64 = unsafe { fpbench_cos(64i32, a3) }
    let v4: Float64 = v3
    let v5: Float64 = (a1 * v2)
    let v6: Float64 = (v5 * v4)
    let v7: Float64 = (a0 + v6)
    v7
}

func kernel33(a0: Float64, a1: Float64, a2: Float64, a3: Float64, limit: Int64, checkpoint: Checkpoint): Float64 {
    let v1: Float64 = (a3 - a2)
    let v2: Float64 = v1
    let v3: Float64 = unsafe { fpbench_sin(64i32, a0) }
    let v4: Float64 = v3
    let v5: Float64 = unsafe { fpbench_cos(64i32, a0) }
    let v6: Float64 = v5
    let v7: Float64 = unsafe { fpbench_sin(64i32, a1) }
    let v8: Float64 = v7
    let v9: Float64 = unsafe { fpbench_cos(64i32, a1) }
    let v10: Float64 = v9
    let v11: Float64 = unsafe { fpbench_sin(64i32, v2) }
    let v12: Float64 = v11
    let v13: Float64 = unsafe { fpbench_cos(64i32, v2) }
    let v14: Float64 = v13
    let v15: Float64 = (v10 * v12)
    let v16: Float64 = (v6 * v8)
    let v17: Float64 = (v4 * v10)
    let v18: Float64 = (v17 * v14)
    let v19: Float64 = (v16 - v18)
    let v20: Float64 = (v15 / v19)
    let v21: Float64 = unsafe { fpbench_atan(64i32, v20) }
    v21
}

func kernel34(a0: Float64, a1: Float64, a2: Float64, a3: Float64, a4: Float64, a5: Float64, limit: Int64, checkpoint: Checkpoint): Float64 {
    let v1: Float64 = (a0 - Float64.fromBits(4611686018427387904u64))
    let v2: Float64 = (a0 - Float64.fromBits(4611686018427387904u64))
    let v3: Float64 = (v1 * v2)
    let v4: Float64 = (Float64.fromBits(13851102128954671104u64) * v3)
    let v5: Float64 = (a1 - Float64.fromBits(4611686018427387904u64))
    let v6: Float64 = (a1 - Float64.fromBits(4611686018427387904u64))
    let v7: Float64 = (v5 * v6)
    let v8: Float64 = (v4 - v7)
    let v9: Float64 = (a2 - Float64.fromBits(4607182418800017408u64))
    let v10: Float64 = (a2 - Float64.fromBits(4607182418800017408u64))
    let v11: Float64 = (v9 * v10)
    let v12: Float64 = (v8 - v11)
    let v13: Float64 = (a3 - Float64.fromBits(4616189618054758400u64))
    let v14: Float64 = (a3 - Float64.fromBits(4616189618054758400u64))
    let v15: Float64 = (v13 * v14)
    let v16: Float64 = (v12 - v15)
    let v17: Float64 = (a4 - Float64.fromBits(4607182418800017408u64))
    let v18: Float64 = (a4 - Float64.fromBits(4607182418800017408u64))
    let v19: Float64 = (v17 * v18)
    let v20: Float64 = (v16 - v19)
    let v21: Float64 = (a5 - Float64.fromBits(4616189618054758400u64))
    let v22: Float64 = (a5 - Float64.fromBits(4616189618054758400u64))
    let v23: Float64 = (v21 * v22)
    let v24: Float64 = (v20 - v23)
    v24
}

func kernel35(a0: Float64, a1: Float64, limit: Int64, checkpoint: Checkpoint): Float64 {
    let v1: Float64 = -a0
    let v2: Float64 = (v1 - a1)
    v2
}

func kernel36(a0: Float64, a1: Float64, limit: Int64, checkpoint: Checkpoint): Float64 {
    let v1: Float64 = (Float64.fromBits(13846317054350589952u64) * a0)
    let v2: Float64 = (Float64.fromBits(4619567317775286272u64) * a1)
    let v3: Float64 = (v1 - v2)
    let v4: Float64 = (a1 * a1)
    let v5: Float64 = (v3 + v4)
    v5
}

func kernel37(a0: Float64, a1: Float64, a2: Float64, limit: Int64, checkpoint: Checkpoint): Float64 {
    let v1: Float64 = (a0 - Float64.fromBits(4600317131528053824u64))
    let v2: Float64 = (a0 - Float64.fromBits(4600317131528053824u64))
    let v3: Float64 = (v1 * v2)
    let v4: Float64 = (Float64.fromBits(4613937818241073152u64) * v3)
    let v5: Float64 = (a1 - Float64.fromBits(4593095159165602497u64))
    let v6: Float64 = (a1 - Float64.fromBits(4593095159165602497u64))
    let v7: Float64 = (v5 * v6)
    let v8: Float64 = (Float64.fromBits(4621819117588971520u64) * v7)
    let v9: Float64 = (v4 + v8)
    let v10: Float64 = (a2 - Float64.fromBits(4598486868639490454u64))
    let v11: Float64 = (a2 - Float64.fromBits(4598486868639490454u64))
    let v12: Float64 = (v10 * v11)
    let v13: Float64 = (Float64.fromBits(4629137466983448576u64) * v12)
    let v14: Float64 = (v9 + v13)
    let v15: Float64 = v14
    let v16: Float64 = (a0 - Float64.fromBits(4602136585777511504u64))
    let v17: Float64 = (a0 - Float64.fromBits(4602136585777511504u64))
    let v18: Float64 = (v16 * v17)
    let v19: Float64 = (Float64.fromBits(4591870180066957722u64) * v18)
    let v20: Float64 = (a1 - Float64.fromBits(4601574536544015666u64))
    let v21: Float64 = (a1 - Float64.fromBits(4601574536544015666u64))
    let v22: Float64 = (v20 * v21)
    let v23: Float64 = (Float64.fromBits(4621819117588971520u64) * v22)
    let v24: Float64 = (v19 + v23)
    let v25: Float64 = (a2 - Float64.fromBits(4604903597388567937u64))
    let v26: Float64 = (a2 - Float64.fromBits(4604903597388567937u64))
    let v27: Float64 = (v25 * v26)
    let v28: Float64 = (Float64.fromBits(4630122629401935872u64) * v27)
    let v29: Float64 = (v24 + v28)
    let v30: Float64 = v29
    let v31: Float64 = (a0 - Float64.fromBits(4592525904172702866u64))
    let v32: Float64 = (a0 - Float64.fromBits(4592525904172702866u64))
    let v33: Float64 = (v31 * v32)
    let v34: Float64 = (Float64.fromBits(4613937818241073152u64) * v33)
    let v35: Float64 = (a1 - Float64.fromBits(4606040305934516250u64))
    let v36: Float64 = (a1 - Float64.fromBits(4606040305934516250u64))
    let v37: Float64 = (v35 * v36)
    let v38: Float64 = (Float64.fromBits(4621819117588971520u64) * v37)
    let v39: Float64 = (v34 + v38)
    let v40: Float64 = (a2 - Float64.fromBits(4603171512971881244u64))
    let v41: Float64 = (a2 - Float64.fromBits(4603171512971881244u64))
    let v42: Float64 = (v40 * v41)
    let v43: Float64 = (Float64.fromBits(4629137466983448576u64) * v42)
    let v44: Float64 = (v39 + v43)
    let v45: Float64 = v44
    let v46: Float64 = (a0 - Float64.fromBits(4585658815460888334u64))
    let v47: Float64 = (a0 - Float64.fromBits(4585658815460888334u64))
    let v48: Float64 = (v46 * v47)
    let v49: Float64 = (Float64.fromBits(4591870180066957722u64) * v48)
    let v50: Float64 = (a1 - Float64.fromBits(4603348054077274168u64))
    let v51: Float64 = (a1 - Float64.fromBits(4603348054077274168u64))
    let v52: Float64 = (v50 * v51)
    let v53: Float64 = (Float64.fromBits(4621819117588971520u64) * v52)
    let v54: Float64 = (v49 + v53)
    let v55: Float64 = (a2 - Float64.fromBits(4606126775047361764u64))
    let v56: Float64 = (a2 - Float64.fromBits(4606126775047361764u64))
    let v57: Float64 = (v55 * v56)
    let v58: Float64 = (Float64.fromBits(4630122629401935872u64) * v57)
    let v59: Float64 = (v54 + v58)
    let v60: Float64 = v59
    let v61: Float64 = -v15
    let v62: Float64 = unsafe { fpbench_exp(64i32, v61) }
    let v63: Float64 = v62
    let v64: Float64 = -v30
    let v65: Float64 = unsafe { fpbench_exp(64i32, v64) }
    let v66: Float64 = v65
    let v67: Float64 = -v45
    let v68: Float64 = unsafe { fpbench_exp(64i32, v67) }
    let v69: Float64 = v68
    let v70: Float64 = -v60
    let v71: Float64 = unsafe { fpbench_exp(64i32, v70) }
    let v72: Float64 = v71
    let v73: Float64 = (Float64.fromBits(4607182418800017408u64) * v63)
    let v74: Float64 = (Float64.fromBits(4608083138725491507u64) * v66)
    let v75: Float64 = (v73 + v74)
    let v76: Float64 = (Float64.fromBits(4613937818241073152u64) * v69)
    let v77: Float64 = (v75 + v76)
    let v78: Float64 = (Float64.fromBits(4614388178203810202u64) * v72)
    let v79: Float64 = (v77 + v78)
    let v80: Float64 = -v79
    v80
}

func kernel38(a0: Float64, a1: Float64, a2: Float64, a3: Float64, a4: Float64, a5: Float64, limit: Int64, checkpoint: Checkpoint): Float64 {
    let v1: Float64 = (a0 - Float64.fromBits(4593894998459423497u64))
    let v2: Float64 = (a0 - Float64.fromBits(4593894998459423497u64))
    let v3: Float64 = (v1 * v2)
    let v4: Float64 = (Float64.fromBits(4621819117588971520u64) * v3)
    let v5: Float64 = (a1 - Float64.fromBits(4595278504264951713u64))
    let v6: Float64 = (a1 - Float64.fromBits(4595278504264951713u64))
    let v7: Float64 = (v5 * v6)
    let v8: Float64 = (Float64.fromBits(4613937818241073152u64) * v7)
    let v9: Float64 = (v4 + v8)
    let v10: Float64 = (a2 - Float64.fromBits(4603191328810241674u64))
    let v11: Float64 = (a2 - Float64.fromBits(4603191328810241674u64))
    let v12: Float64 = (v10 * v11)
    let v13: Float64 = (Float64.fromBits(4625478292286210048u64) * v12)
    let v14: Float64 = (v9 + v13)
    let v15: Float64 = (a3 - Float64.fromBits(4578301735109615891u64))
    let v16: Float64 = (a3 - Float64.fromBits(4578301735109615891u64))
    let v17: Float64 = (v15 * v16)
    let v18: Float64 = (Float64.fromBits(4615063718147915776u64) * v17)
    let v19: Float64 = (v14 + v18)
    let v20: Float64 = (a4 - Float64.fromBits(4605635882687978380u64))
    let v21: Float64 = (a4 - Float64.fromBits(4605635882687978380u64))
    let v22: Float64 = (v20 * v21)
    let v23: Float64 = (Float64.fromBits(4610334938539176755u64) * v22)
    let v24: Float64 = (v19 + v23)
    let v25: Float64 = (a5 - Float64.fromBits(4603476857026616964u64))
    let v26: Float64 = (a5 - Float64.fromBits(4603476857026616964u64))
    let v27: Float64 = (v25 * v26)
    let v28: Float64 = (Float64.fromBits(4620693217682128896u64) * v27)
    let v29: Float64 = (v24 + v28)
    let v30: Float64 = v29
    let v31: Float64 = (a0 - Float64.fromBits(4597559127116252132u64))
    let v32: Float64 = (a0 - Float64.fromBits(4597559127116252132u64))
    let v33: Float64 = (v31 * v32)
    let v34: Float64 = (Float64.fromBits(4587366580439587226u64) * v33)
    let v35: Float64 = (a1 - Float64.fromBits(4601120573701576720u64))
    let v36: Float64 = (a1 - Float64.fromBits(4601120573701576720u64))
    let v37: Float64 = (v35 * v36)
    let v38: Float64 = (Float64.fromBits(4621819117588971520u64) * v37)
    let v39: Float64 = (v34 + v38)
    let v40: Float64 = (a2 - Float64.fromBits(4605657499966189758u64))
    let v41: Float64 = (a2 - Float64.fromBits(4605657499966189758u64))
    let v42: Float64 = (v40 * v41)
    let v43: Float64 = (Float64.fromBits(4625478292286210048u64) * v42)
    let v44: Float64 = (v39 + v43)
    let v45: Float64 = (a3 - Float64.fromBits(4600401799201048389u64))
    let v46: Float64 = (a3 - Float64.fromBits(4600401799201048389u64))
    let v47: Float64 = (v45 * v46)
    let v48: Float64 = (Float64.fromBits(4591870180066957722u64) * v47)
    let v49: Float64 = (v44 + v48)
    let v50: Float64 = (a4 - Float64.fromBits(4591899003104572893u64))
    let v51: Float64 = (a4 - Float64.fromBits(4591899003104572893u64))
    let v52: Float64 = (v50 * v51)
    let v53: Float64 = (Float64.fromBits(4620693217682128896u64) * v52)
    let v54: Float64 = (v49 + v53)
    let v55: Float64 = (a5 - Float64.fromBits(4607174312320688141u64))
    let v56: Float64 = (a5 - Float64.fromBits(4607174312320688141u64))
    let v57: Float64 = (v55 * v56)
    let v58: Float64 = (Float64.fromBits(4624070917402656768u64) * v57)
    let v59: Float64 = (v54 + v58)
    let v60: Float64 = v59
    let v61: Float64 = (a0 - Float64.fromBits(4597627581830588164u64))
    let v62: Float64 = (a0 - Float64.fromBits(4597627581830588164u64))
    let v63: Float64 = (v61 * v62)
    let v64: Float64 = (Float64.fromBits(4613937818241073152u64) * v63)
    let v65: Float64 = (a1 - Float64.fromBits(4594395798737987096u64))
    let v66: Float64 = (a1 - Float64.fromBits(4594395798737987096u64))
    let v67: Float64 = (v65 * v66)
    let v68: Float64 = (Float64.fromBits(4615063718147915776u64) * v67)
    let v69: Float64 = (v64 + v68)
    let v70: Float64 = (a2 - Float64.fromBits(4600016291072945475u64))
    let v71: Float64 = (a2 - Float64.fromBits(4600016291072945475u64))
    let v72: Float64 = (v70 * v71)
    let v73: Float64 = (Float64.fromBits(4610334938539176755u64) * v72)
    let v74: Float64 = (v69 + v73)
    let v75: Float64 = (a3 - Float64.fromBits(4598865171008189576u64))
    let v76: Float64 = (a3 - Float64.fromBits(4598865171008189576u64))
    let v77: Float64 = (v75 * v76)
    let v78: Float64 = (Float64.fromBits(4621819117588971520u64) * v77)
    let v79: Float64 = (v74 + v78)
    let v80: Float64 = (a4 - Float64.fromBits(4599160607143745081u64))
    let v81: Float64 = (a4 - Float64.fromBits(4599160607143745081u64))
    let v82: Float64 = (v80 * v81)
    let v83: Float64 = (Float64.fromBits(4625478292286210048u64) * v82)
    let v84: Float64 = (v79 + v83)
    let v85: Float64 = (a5 - Float64.fromBits(4604165007049679176u64))
    let v86: Float64 = (a5 - Float64.fromBits(4604165007049679176u64))
    let v87: Float64 = (v85 * v86)
    let v88: Float64 = (Float64.fromBits(4620693217682128896u64) * v87)
    let v89: Float64 = (v84 + v88)
    let v90: Float64 = v89
    let v91: Float64 = (a0 - Float64.fromBits(4600962046994693279u64))
    let v92: Float64 = (a0 - Float64.fromBits(4600962046994693279u64))
    let v93: Float64 = (v91 * v92)
    let v94: Float64 = (Float64.fromBits(4625478292286210048u64) * v93)
    let v95: Float64 = (a1 - Float64.fromBits(4606126775047361764u64))
    let v96: Float64 = (a1 - Float64.fromBits(4606126775047361764u64))
    let v97: Float64 = (v95 * v96)
    let v98: Float64 = (Float64.fromBits(4620693217682128896u64) * v97)
    let v99: Float64 = (v94 + v98)
    let v100: Float64 = (a2 - Float64.fromBits(4606040305934516250u64))
    let v101: Float64 = (a2 - Float64.fromBits(4606040305934516250u64))
    let v102: Float64 = (v100 * v101)
    let v103: Float64 = (Float64.fromBits(4587366580439587226u64) * v102)
    let v104: Float64 = (v99 + v103)
    let v105: Float64 = (a3 - Float64.fromBits(4603348054077274168u64))
    let v106: Float64 = (a3 - Float64.fromBits(4603348054077274168u64))
    let v107: Float64 = (v105 * v106)
    let v108: Float64 = (Float64.fromBits(4621819117588971520u64) * v107)
    let v109: Float64 = (v104 + v108)
    let v110: Float64 = (a4 - Float64.fromBits(4592525904172702866u64))
    let v111: Float64 = (a4 - Float64.fromBits(4592525904172702866u64))
    let v112: Float64 = (v110 * v111)
    let v113: Float64 = (Float64.fromBits(4591870180066957722u64) * v112)
    let v114: Float64 = (v109 + v113)
    let v115: Float64 = (a5 - Float64.fromBits(4585651609701484541u64))
    let v116: Float64 = (a5 - Float64.fromBits(4585651609701484541u64))
    let v117: Float64 = (v115 * v116)
    let v118: Float64 = (Float64.fromBits(4624070917402656768u64) * v117)
    let v119: Float64 = (v114 + v118)
    let v120: Float64 = v119
    let v121: Float64 = -v30
    let v122: Float64 = unsafe { fpbench_exp(64i32, v121) }
    let v123: Float64 = v122
    let v124: Float64 = -v60
    let v125: Float64 = unsafe { fpbench_exp(64i32, v124) }
    let v126: Float64 = v125
    let v127: Float64 = -v90
    let v128: Float64 = unsafe { fpbench_exp(64i32, v127) }
    let v129: Float64 = v128
    let v130: Float64 = -v120
    let v131: Float64 = unsafe { fpbench_exp(64i32, v130) }
    let v132: Float64 = v131
    let v133: Float64 = (Float64.fromBits(4607182418800017408u64) * v123)
    let v134: Float64 = (Float64.fromBits(4608083138725491507u64) * v126)
    let v135: Float64 = (v133 + v134)
    let v136: Float64 = (Float64.fromBits(4613937818241073152u64) * v129)
    let v137: Float64 = (v135 + v136)
    let v138: Float64 = (Float64.fromBits(4614388178203810202u64) * v132)
    let v139: Float64 = (v137 + v138)
    let v140: Float64 = -v139
    v140
}

func kernel39(a0: Float64, a1: Float64, a2: Float64, a3: Float64, a4: Float64, a5: Float64, limit: Int64, checkpoint: Checkpoint): Float64 {
    let v1: Float64 = (a1 * a4)
    let v2: Float64 = (a2 * a5)
    let v3: Float64 = (v1 + v2)
    let v4: Float64 = (a1 * a2)
    let v5: Float64 = (v3 - v4)
    let v6: Float64 = (a4 * a5)
    let v7: Float64 = (v5 - v6)
    let v8: Float64 = -a0
    let v9: Float64 = (v8 + a1)
    let v10: Float64 = (v9 + a2)
    let v11: Float64 = (v10 - a3)
    let v12: Float64 = (v11 + a4)
    let v13: Float64 = (v12 + a5)
    let v14: Float64 = (a0 * v13)
    let v15: Float64 = (v7 + v14)
    v15
}

func kernel40(a0: Float64, a1: Float64, a2: Float64, a3: Float64, limit: Int64, checkpoint: Checkpoint): Float64 {
    let v1: Float64 = (a0 * a3)
    let v2: Float64 = -a0
    let v3: Float64 = (v2 + a1)
    let v4: Float64 = (v3 + a2)
    let v5: Float64 = (v4 - a3)
    let v6: Float64 = (v1 * v5)
    let v7: Float64 = (a0 - a1)
    let v8: Float64 = (v7 + a2)
    let v9: Float64 = (v8 + a3)
    let v10: Float64 = (a1 * v9)
    let v11: Float64 = (v6 + v10)
    let v12: Float64 = (a0 + a1)
    let v13: Float64 = (v12 - a2)
    let v14: Float64 = (v13 + a3)
    let v15: Float64 = (a2 * v14)
    let v16: Float64 = (v11 + v15)
    let v17: Float64 = (a1 * a2)
    let v18: Float64 = (v17 * a3)
    let v19: Float64 = (v16 - v18)
    let v20: Float64 = (a0 * a2)
    let v21: Float64 = (v19 - v20)
    let v22: Float64 = (a0 * a1)
    let v23: Float64 = (v21 - v22)
    let v24: Float64 = (v23 - a3)
    v24
}

func kernel41(a0: Float64, a1: Float64, a2: Float64, a3: Float64, a4: Float64, a5: Float64, limit: Int64, checkpoint: Checkpoint): Float64 {
    let v1: Float64 = (a0 * a3)
    let v2: Float64 = -a0
    let v3: Float64 = (v2 + a1)
    let v4: Float64 = (v3 + a2)
    let v5: Float64 = (v4 - a3)
    let v6: Float64 = (v5 + a4)
    let v7: Float64 = (v6 + a5)
    let v8: Float64 = (v1 * v7)
    let v9: Float64 = (a1 * a4)
    let v10: Float64 = (a0 - a1)
    let v11: Float64 = (v10 + a2)
    let v12: Float64 = (v11 + a3)
    let v13: Float64 = (v12 - a4)
    let v14: Float64 = (v13 + a5)
    let v15: Float64 = (v9 * v14)
    let v16: Float64 = (v8 + v15)
    let v17: Float64 = (a2 * a5)
    let v18: Float64 = (a0 + a1)
    let v19: Float64 = (v18 - a2)
    let v20: Float64 = (v19 + a3)
    let v21: Float64 = (v20 + a4)
    let v22: Float64 = (v21 - a5)
    let v23: Float64 = (v17 * v22)
    let v24: Float64 = (v16 + v23)
    let v25: Float64 = (a1 * a2)
    let v26: Float64 = (v25 * a3)
    let v27: Float64 = (v24 - v26)
    let v28: Float64 = (a0 * a2)
    let v29: Float64 = (v28 * a4)
    let v30: Float64 = (v27 - v29)
    let v31: Float64 = (a0 * a1)
    let v32: Float64 = (v31 * a5)
    let v33: Float64 = (v30 - v32)
    let v34: Float64 = (a3 * a4)
    let v35: Float64 = (v34 * a5)
    let v36: Float64 = (v33 - v35)
    v36
}

func kernel42(a0: Float64, limit: Int64, checkpoint: Checkpoint): Float64 {
    let v1: Float64 = (a0 + Float64.fromBits(4607182418800017408u64))
    let v2: Float64 = (a0 / v1)
    v2
}

func kernel43(a0: Float64, a1: Float64, limit: Int64, checkpoint: Checkpoint): Float64 {
    let v1: Float64 = (a0 * a1)
    let v2: Float64 = v1
    let v3: Float64 = (v2 - Float64.fromBits(4607182418800017408u64))
    let v4: Float64 = (v2 * v2)
    let v5: Float64 = (v4 - Float64.fromBits(4607182418800017408u64))
    let v6: Float64 = (v3 / v5)
    v6
}

func kernel44(a0: Float32, a1: Float32, a2: Float32, limit: Int64, checkpoint: Checkpoint): Float32 {
    let v1: Float32 = (a0 + a1)
    let v2: Float32 = (v1 - a2)
    let v3: Float32 = v2
    let v4: Float32 = (a1 + a2)
    let v5: Float32 = (v4 - a0)
    let v6: Float32 = v5
    let v7: Float32 = (a2 + a0)
    let v8: Float32 = (v7 - a1)
    let v9: Float32 = v8
    let v10: Float32 = (v3 + v6)
    let v11: Float32 = (v10 + v9)
    v11
}

func kernel45(a0: Float64, a1: Float64, a2: Float64, a3: Float64, a4: Float64, a5: Float64, a6: Float64, a7: Float64, limit: Int64, checkpoint: Checkpoint): Float64 {
    let v1: Float64 = (a0 + a1)
    let v2: Float64 = (v1 + a2)
    let v3: Float64 = (v2 + a3)
    let v4: Float64 = (v3 + a4)
    let v5: Float64 = (v4 + a5)
    let v6: Float64 = (v5 + a6)
    let v7: Float64 = (v6 + a7)
    v7
}

func kernel46(a0: Float64, a1: Float64, limit: Int64, checkpoint: Checkpoint): Float64 {
    let v1: Float64 = (a0 + a1)
    let v2: Float64 = (a0 - a1)
    let v3: Float64 = (v1 / v2)
    v3
}

func kernel47(a0: Float64, a1: Float64, a2: Float64, a3: Float64, a4: Float64, a5: Float64, a6: Float64, a7: Float64, a8: Float64, limit: Int64, checkpoint: Checkpoint): Float64 {
    let v1: Float64 = (Float64.fromBits(0u64) - a2)
    let v2: Float64 = (a5 * v1)
    let v3: Float64 = (a8 / a5)
    let v4: Float64 = (Float64.fromBits(4607182418800017408u64) * v3)
    let v5: Float64 = (a8 / a5)
    let v6: Float64 = (v4 * v5)
    let v7: Float64 = (Float64.fromBits(13837309855095848960u64) * v6)
    let v8: Float64 = (v2 * v7)
    let v9: Float64 = v8
    let v10: Float64 = (Float64.fromBits(0u64) - a1)
    let v11: Float64 = (a4 * v10)
    let v12: Float64 = (a7 / a4)
    let v13: Float64 = (Float64.fromBits(4607182418800017408u64) * v12)
    let v14: Float64 = (a7 / a4)
    let v15: Float64 = (v13 * v14)
    let v16: Float64 = (Float64.fromBits(13837309855095848960u64) * v15)
    let v17: Float64 = (v11 * v16)
    let v18: Float64 = v17
    let v19: Float64 = (Float64.fromBits(0u64) - a0)
    let v20: Float64 = (a3 * v19)
    let v21: Float64 = (a6 / a3)
    let v22: Float64 = (Float64.fromBits(4607182418800017408u64) * v21)
    let v23: Float64 = (a6 / a3)
    let v24: Float64 = (v22 * v23)
    let v25: Float64 = (Float64.fromBits(13837309855095848960u64) * v24)
    let v26: Float64 = (v20 * v25)
    let v27: Float64 = v26
    let v28: Float64 = (v27 * Float64.fromBits(4607182418800017408u64))
    let v29: Float64 = (v18 * Float64.fromBits(4607182418800017408u64))
    let v30: Float64 = (v9 * Float64.fromBits(4607182418800017408u64))
    let v31: Float64 = (v30 + Float64.fromBits(0u64))
    let v32: Float64 = (v29 + v31)
    let v33: Float64 = (v28 + v32)
    let v34: Float64 = (Float64.fromBits(0u64) + v33)
    v34
}

func kernel48(a0: Float64, limit: Int64, checkpoint: Checkpoint): Float64 {
    let v1: Float64 = (a0 - Float64.fromBits(4607182418800017408u64))
    let v2: Float64 = v1
    let v3: Float64 = (a0 * a0)
    let v4: Float64 = v3
    let v5: Float64 = (v4 - Float64.fromBits(4607182418800017408u64))
    let v6: Float64 = (v2 / v5)
    v6
}

func kernel49(a0: Float64, limit: Int64, checkpoint: Checkpoint): Float64 {
    let v1: Float64 = (a0 + Float64.fromBits(4607182418800017408u64))
    let v2: Float64 = (Float64.fromBits(4607182418800017408u64) / v1)
    v2
}

func kernel50(a0: Float32, a1: Float32, a2: Float32, a3: Float32, limit: Int64, checkpoint: Checkpoint): Float32 {
    let v1: Float32 = (a0 + a1)
    let v2: Float32 = (v1 + a2)
    let v3: Float32 = (v2 + a3)
    v3
}

func kernel51(a0: Float32, a1: Float32, a2: Float32, a3: Float32, limit: Int64, checkpoint: Checkpoint): Float32 {
    let v1: Float32 = (a0 + a1)
    let v2: Float32 = (a2 + a3)
    let v3: Float32 = (v1 + v2)
    v3
}

func kernel52(a0: Float64, a1: Float64, a2: Float64, a3: Float64, limit: Int64, checkpoint: Checkpoint): Float64 {
    let v1: Float64 = (a0 + a3)
    let v2: Float64 = unsafe { fpbench_pow(64i32, v1, Float64.fromBits(4611686018427387904u64)) }
    let v3: Float64 = (a1 - a2)
    let v4: Float64 = unsafe { fpbench_pow(64i32, v3, Float64.fromBits(4611686018427387904u64)) }
    let v5: Float64 = (v2 + v4)
    let v6: Float64 = unsafe { fpbench_sqrt(64i32, v5) }
    let v7: Float64 = (a0 - a3)
    let v8: Float64 = unsafe { fpbench_pow(64i32, v7, Float64.fromBits(4611686018427387904u64)) }
    let v9: Float64 = (a1 + a2)
    let v10: Float64 = unsafe { fpbench_pow(64i32, v9, Float64.fromBits(4611686018427387904u64)) }
    let v11: Float64 = (v8 + v10)
    let v12: Float64 = unsafe { fpbench_sqrt(64i32, v11) }
    let v13: Float64 = (v6 - v12)
    v13
}

func kernel53(a0: Float64, a1: Float64, a2: Float64, a3: Float64, limit: Int64, checkpoint: Checkpoint): Float64 {
    let v1: Float64 = (a0 * a0)
    let v2: Float64 = (a1 * a1)
    let v3: Float64 = (v1 + v2)
    let v4: Float64 = (a2 * a2)
    let v5: Float64 = (v3 + v4)
    let v6: Float64 = (a3 * a3)
    let v7: Float64 = (v5 + v6)
    let v8: Float64 = v7
    let v9: Float64 = (a0 * a3)
    let v10: Float64 = (a1 * a2)
    let v11: Float64 = (v9 - v10)
    let v12: Float64 = v11
    let v13: Float64 = (Float64.fromBits(4611686018427387904u64) * v12)
    let v14: Float64 = (v8 + v13)
    let v15: Float64 = unsafe { fpbench_sqrt(64i32, v14) }
    let v16: Float64 = (Float64.fromBits(4611686018427387904u64) * v12)
    let v17: Float64 = (v8 - v16)
    let v18: Float64 = unsafe { fpbench_sqrt(64i32, v17) }
    let v19: Float64 = (v15 - v18)
    v19
}

func kernel54(a0: Float64, a1: Float64, a2: Float64, a3: Float64, limit: Int64, checkpoint: Checkpoint): Float64 {
    let v1: Float64 = (a0 * a0)
    let v2: Float64 = (a1 * a1)
    let v3: Float64 = (v1 + v2)
    let v4: Float64 = (a2 * a2)
    let v5: Float64 = (v3 + v4)
    let v6: Float64 = (a3 * a3)
    let v7: Float64 = (v5 + v6)
    let v8: Float64 = v7
    let v9: Float64 = (a0 * a3)
    let v10: Float64 = (a1 * a2)
    let v11: Float64 = (v9 - v10)
    let v12: Float64 = v11
    let v13: Float64 = (Float64.fromBits(4611686018427387904u64) * v12)
    let v14: Float64 = unsafe { fpbench_sqrt(64i32, v8) }
    let v15: Float64 = (v13 / v14)
    v15
}

func kernel55(a0: Float64, limit: Int64, checkpoint: Checkpoint): Float64 {
    let v1: Float64 = (a0 + Float64.fromBits(4607182418800017408u64))
    let v2: Float64 = unsafe { fpbench_sqrt(64i32, v1) }
    let v3: Float64 = unsafe { fpbench_sqrt(64i32, a0) }
    let v4: Float64 = (v2 - v3)
    v4
}

func kernel56(a0: Float64, a1: Float64, limit: Int64, checkpoint: Checkpoint): Float64 {
    let v1: Float64 = (a0 + a1)
    let v2: Float64 = unsafe { fpbench_sin(64i32, v1) }
    let v3: Float64 = unsafe { fpbench_sin(64i32, a0) }
    let v4: Float64 = (v2 - v3)
    v4
}

func kernel57(a0: Float64, limit: Int64, checkpoint: Checkpoint): Float64 {
    let v1: Float64 = unsafe { fpbench_cos(64i32, a0) }
    let v2: Float64 = (Float64.fromBits(4607182418800017408u64) - v1)
    let v3: Float64 = unsafe { fpbench_sin(64i32, a0) }
    let v4: Float64 = (v2 / v3)
    v4
}

func kernel58(a0: Float64, limit: Int64, checkpoint: Checkpoint): Float64 {
    let v1: Float64 = (a0 + Float64.fromBits(4607182418800017408u64))
    let v2: Float64 = unsafe { fpbench_atan(64i32, v1) }
    let v3: Float64 = unsafe { fpbench_atan(64i32, a0) }
    let v4: Float64 = (v2 - v3)
    v4
}

func kernel59(a0: Float64, limit: Int64, checkpoint: Checkpoint): Float64 {
    let v1: Float64 = unsafe { fpbench_sqrt(64i32, a0) }
    let v2: Float64 = (Float64.fromBits(4607182418800017408u64) / v1)
    let v3: Float64 = (a0 + Float64.fromBits(4607182418800017408u64))
    let v4: Float64 = unsafe { fpbench_sqrt(64i32, v3) }
    let v5: Float64 = (Float64.fromBits(4607182418800017408u64) / v4)
    let v6: Float64 = (v2 - v5)
    v6
}

func kernel60(a0: Float64, limit: Int64, checkpoint: Checkpoint): Float64 {
    let v1: Float64 = (a0 + Float64.fromBits(4607182418800017408u64))
    let v2: Float64 = (Float64.fromBits(4607182418800017408u64) / v1)
    let v3: Float64 = (Float64.fromBits(4607182418800017408u64) / a0)
    let v4: Float64 = (v2 - v3)
    v4
}

func kernel61(a0: Float64, a1: Float64, limit: Int64, checkpoint: Checkpoint): Float64 {
    let v1: Float64 = (a0 + a1)
    let v2: Float64 = unsafe { fpbench_tan(64i32, v1) }
    let v3: Float64 = unsafe { fpbench_tan(64i32, a0) }
    let v4: Float64 = (v2 - v3)
    v4
}

func kernel62(a0: Float64, limit: Int64, checkpoint: Checkpoint): Float64 {
    let v1: Float64 = (a0 + Float64.fromBits(4607182418800017408u64))
    let v2: Float64 = (Float64.fromBits(4607182418800017408u64) / v1)
    let v3: Float64 = (Float64.fromBits(4611686018427387904u64) / a0)
    let v4: Float64 = (v2 - v3)
    let v5: Float64 = (a0 - Float64.fromBits(4607182418800017408u64))
    let v6: Float64 = (Float64.fromBits(4607182418800017408u64) / v5)
    let v7: Float64 = (v4 + v6)
    v7
}

func kernel63(a0: Float64, limit: Int64, checkpoint: Checkpoint): Float64 {
    let v1: Float64 = (a0 + Float64.fromBits(4607182418800017408u64))
    let v2: Float64 = (Float64.fromBits(4607182418800017408u64) / Float64.fromBits(4613937818241073152u64))
    let v3: Float64 = unsafe { fpbench_pow(64i32, v1, v2) }
    let v4: Float64 = (Float64.fromBits(4607182418800017408u64) / Float64.fromBits(4613937818241073152u64))
    let v5: Float64 = unsafe { fpbench_pow(64i32, a0, v4) }
    let v6: Float64 = (v3 - v5)
    v6
}

func kernel64(a0: Float64, a1: Float64, limit: Int64, checkpoint: Checkpoint): Float64 {
    let v1: Float64 = (a0 + a1)
    let v2: Float64 = unsafe { fpbench_cos(64i32, v1) }
    let v3: Float64 = unsafe { fpbench_cos(64i32, a0) }
    let v4: Float64 = (v2 - v3)
    v4
}

func kernel65(a0: Float64, limit: Int64, checkpoint: Checkpoint): Float64 {
    let v1: Float64 = (a0 + Float64.fromBits(4607182418800017408u64))
    let v2: Float64 = unsafe { fpbench_log(64i32, v1) }
    let v3: Float64 = unsafe { fpbench_log(64i32, a0) }
    let v4: Float64 = (v2 - v3)
    v4
}

func kernel66(a0: Float64, limit: Int64, checkpoint: Checkpoint): Float64 {
    let v1: Float64 = unsafe { fpbench_exp(64i32, a0) }
    let v2: Float64 = (v1 - Float64.fromBits(4611686018427387904u64))
    let v3: Float64 = -a0
    let v4: Float64 = unsafe { fpbench_exp(64i32, v3) }
    let v5: Float64 = (v2 + v4)
    v5
}

func kernel67(a0: Float64, a1: Float64, a2: Float64, limit: Int64, checkpoint: Checkpoint): Float64 {
    let v1: Float64 = -a1
    let v2: Float64 = (a1 * a1)
    let v3: Float64 = (a0 * a2)
    let v4: Float64 = (Float64.fromBits(4616189618054758400u64) * v3)
    let v5: Float64 = (v2 - v4)
    let v6: Float64 = unsafe { fpbench_sqrt(64i32, v5) }
    let v7: Float64 = (v1 + v6)
    let v8: Float64 = (Float64.fromBits(4611686018427387904u64) * a0)
    let v9: Float64 = (v7 / v8)
    v9
}

func kernel68(a0: Float64, a1: Float64, a2: Float64, limit: Int64, checkpoint: Checkpoint): Float64 {
    let v1: Float64 = -a1
    let v2: Float64 = (a1 * a1)
    let v3: Float64 = (a0 * a2)
    let v4: Float64 = (Float64.fromBits(4616189618054758400u64) * v3)
    let v5: Float64 = (v2 - v4)
    let v6: Float64 = unsafe { fpbench_sqrt(64i32, v5) }
    let v7: Float64 = (v1 - v6)
    let v8: Float64 = (Float64.fromBits(4611686018427387904u64) * a0)
    let v9: Float64 = (v7 / v8)
    v9
}

func kernel69(a0: Float64, a1: Float64, a2: Float64, limit: Int64, checkpoint: Checkpoint): Float64 {
    let v1: Float64 = -a1
    let v2: Float64 = (a1 * a1)
    let v3: Float64 = (a0 * a2)
    let v4: Float64 = (v2 - v3)
    let v5: Float64 = unsafe { fpbench_sqrt(64i32, v4) }
    let v6: Float64 = (v1 + v5)
    let v7: Float64 = (v6 / a0)
    v7
}

func kernel70(a0: Float64, a1: Float64, a2: Float64, limit: Int64, checkpoint: Checkpoint): Float64 {
    let v1: Float64 = -a1
    let v2: Float64 = (a1 * a1)
    let v3: Float64 = (a0 * a2)
    let v4: Float64 = (v2 - v3)
    let v5: Float64 = unsafe { fpbench_sqrt(64i32, v4) }
    let v6: Float64 = (v1 - v5)
    let v7: Float64 = (v6 / a0)
    v7
}

func kernel71(a0: Float64, limit: Int64, checkpoint: Checkpoint): Float64 {
    let v1: Float64 = unsafe { fpbench_exp(64i32, a0) }
    let v2: Float64 = (v1 - Float64.fromBits(4607182418800017408u64))
    v2
}

func kernel72(a0: Float64, limit: Int64, checkpoint: Checkpoint): Float64 {
    let v1: Float64 = (a0 + Float64.fromBits(4607182418800017408u64))
    let v2: Float64 = (a0 + Float64.fromBits(4607182418800017408u64))
    let v3: Float64 = unsafe { fpbench_log(64i32, v2) }
    let v4: Float64 = (v1 * v3)
    let v5: Float64 = unsafe { fpbench_log(64i32, a0) }
    let v6: Float64 = (a0 * v5)
    let v7: Float64 = (v4 - v6)
    let v8: Float64 = (v7 - Float64.fromBits(4607182418800017408u64))
    v8
}

func kernel73(a0: Float64, limit: Int64, checkpoint: Checkpoint): Float64 {
    let v1: Float64 = (Float64.fromBits(4607182418800017408u64) / a0)
    let v2: Float64 = unsafe { fpbench_tan(64i32, a0) }
    let v3: Float64 = (Float64.fromBits(4607182418800017408u64) / v2)
    let v4: Float64 = (v1 - v3)
    v4
}

func kernel74(a0: Float64, limit: Int64, checkpoint: Checkpoint): Float64 {
    let v1: Float64 = (Float64.fromBits(4607182418800017408u64) - a0)
    let v2: Float64 = unsafe { fpbench_log(64i32, v1) }
    let v3: Float64 = (Float64.fromBits(4607182418800017408u64) + a0)
    let v4: Float64 = unsafe { fpbench_log(64i32, v3) }
    let v5: Float64 = (v2 / v4)
    v5
}

func kernel75(a0: Float64, limit: Int64, checkpoint: Checkpoint): Float64 {
    let v1: Float64 = unsafe { fpbench_cos(64i32, a0) }
    let v2: Float64 = (Float64.fromBits(4607182418800017408u64) - v1)
    let v3: Float64 = (a0 * a0)
    let v4: Float64 = (v2 / v3)
    v4
}

func kernel76(a0: Float64, a1: Float64, a2: Float64, limit: Int64, checkpoint: Checkpoint): Float64 {
    let v1: Float64 = (a0 + a1)
    let v2: Float64 = (v1 * a2)
    let v3: Float64 = unsafe { fpbench_exp(64i32, v2) }
    let v4: Float64 = (v3 - Float64.fromBits(4607182418800017408u64))
    let v5: Float64 = (a2 * v4)
    let v6: Float64 = (a0 * a2)
    let v7: Float64 = unsafe { fpbench_exp(64i32, v6) }
    let v8: Float64 = (v7 - Float64.fromBits(4607182418800017408u64))
    let v9: Float64 = (a1 * a2)
    let v10: Float64 = unsafe { fpbench_exp(64i32, v9) }
    let v11: Float64 = (v10 - Float64.fromBits(4607182418800017408u64))
    let v12: Float64 = (v8 * v11)
    let v13: Float64 = (v5 / v12)
    v13
}

func kernel77(a0: Float64, limit: Int64, checkpoint: Checkpoint): Float64 {
    let v1: Float64 = (Float64.fromBits(4607182418800017408u64) - a0)
    let v2: Float64 = (Float64.fromBits(4607182418800017408u64) + a0)
    let v3: Float64 = (v1 / v2)
    let v4: Float64 = unsafe { fpbench_log(64i32, v3) }
    v4
}

func kernel78(a0: Float64, limit: Int64, checkpoint: Checkpoint): Float64 {
    let v1: Float64 = (Float64.fromBits(4611686018427387904u64) * a0)
    let v2: Float64 = unsafe { fpbench_exp(64i32, v1) }
    let v3: Float64 = (v2 - Float64.fromBits(4607182418800017408u64))
    let v4: Float64 = unsafe { fpbench_exp(64i32, a0) }
    let v5: Float64 = (v4 - Float64.fromBits(4607182418800017408u64))
    let v6: Float64 = (v3 / v5)
    let v7: Float64 = unsafe { fpbench_sqrt(64i32, v6) }
    v7
}

func kernel79(a0: Float64, limit: Int64, checkpoint: Checkpoint): Float64 {
    let v1: Float64 = unsafe { fpbench_sin(64i32, a0) }
    let v2: Float64 = (a0 - v1)
    let v3: Float64 = unsafe { fpbench_tan(64i32, a0) }
    let v4: Float64 = (a0 - v3)
    let v5: Float64 = (v2 / v4)
    v5
}

func kernel80(a0: Float64, a1: Float64, limit: Int64, checkpoint: Checkpoint): Float64 {
    let v1: Float64 = (a0 + Float64.fromBits(4607182418800017408u64))
    let v2: Float64 = (Float64.fromBits(4607182418800017408u64) / a1)
    let v3: Float64 = unsafe { fpbench_pow(64i32, v1, v2) }
    let v4: Float64 = (Float64.fromBits(4607182418800017408u64) / a1)
    let v5: Float64 = unsafe { fpbench_pow(64i32, a0, v4) }
    let v6: Float64 = (v3 - v5)
    v6
}

func kernel81(a0: Float64, a1: Float64, limit: Int64, checkpoint: Checkpoint): Float64 {
    let v1: Float64 = (a0 * a1)
    let v2: Float64 = unsafe { fpbench_exp(64i32, v1) }
    let v3: Float64 = (v2 - Float64.fromBits(4607182418800017408u64))
    v3
}

func kernel82(a0: Float64, limit: Int64, checkpoint: Checkpoint): Float64 {
    let v1: Float64 = unsafe { fpbench_exp(64i32, a0) }
    let v2: Float64 = unsafe { fpbench_exp(64i32, a0) }
    let v3: Float64 = (v2 - Float64.fromBits(4607182418800017408u64))
    let v4: Float64 = (v1 / v3)
    v4
}

func kernel83(a0: Float64, a1: Float64, limit: Int64, checkpoint: Checkpoint): Float64 {
    let v1: Float64 = (a0 * a0)
    let v2: Float64 = (a1 * a1)
    let v3: Float64 = (v1 + v2)
    let v4: Float64 = unsafe { fpbench_sqrt(64i32, v3) }
    let v5: Float64 = (v4 + a0)
    let v6: Float64 = (Float64.fromBits(4611686018427387904u64) * v5)
    let v7: Float64 = unsafe { fpbench_sqrt(64i32, v6) }
    let v8: Float64 = (Float64.fromBits(4602678819172646912u64) * v7)
    v8
}

func kernel84(a0: Float64, a1: Float64, limit: Int64, checkpoint: Checkpoint): Float64 {
    let v1: Float64 = unsafe { fpbench_sin(64i32, a0) }
    let v2: Float64 = (Float64.fromBits(4602678819172646912u64) * v1)
    let v3: Float64 = -a1
    let v4: Float64 = unsafe { fpbench_exp(64i32, v3) }
    let v5: Float64 = unsafe { fpbench_exp(64i32, a1) }
    let v6: Float64 = (v4 - v5)
    let v7: Float64 = (v2 * v6)
    v7
}

func kernel85(a0: Float64, a1: Float64, a2: Float64, a3: Float64, limit: Int64, checkpoint: Checkpoint): Float64 {
    let v1: Float64 = -a3
    let v2: Float64 = unsafe { fpbench_exp(64i32, v1) }
    let v3: Float64 = (Float64.fromBits(4607182418800017408u64) + v2)
    let v4: Float64 = (Float64.fromBits(4607182418800017408u64) / v3)
    let v5: Float64 = unsafe { fpbench_pow(64i32, v4, a0) }
    let v6: Float64 = -a3
    let v7: Float64 = unsafe { fpbench_exp(64i32, v6) }
    let v8: Float64 = (Float64.fromBits(4607182418800017408u64) + v7)
    let v9: Float64 = (Float64.fromBits(4607182418800017408u64) / v8)
    let v10: Float64 = (Float64.fromBits(4607182418800017408u64) - v9)
    let v11: Float64 = unsafe { fpbench_pow(64i32, v10, a1) }
    let v12: Float64 = (v5 * v11)
    let v13: Float64 = -a2
    let v14: Float64 = unsafe { fpbench_exp(64i32, v13) }
    let v15: Float64 = (Float64.fromBits(4607182418800017408u64) + v14)
    let v16: Float64 = (Float64.fromBits(4607182418800017408u64) / v15)
    let v17: Float64 = unsafe { fpbench_pow(64i32, v16, a0) }
    let v18: Float64 = -a2
    let v19: Float64 = unsafe { fpbench_exp(64i32, v18) }
    let v20: Float64 = (Float64.fromBits(4607182418800017408u64) + v19)
    let v21: Float64 = (Float64.fromBits(4607182418800017408u64) / v20)
    let v22: Float64 = (Float64.fromBits(4607182418800017408u64) - v21)
    let v23: Float64 = unsafe { fpbench_pow(64i32, v22, a1) }
    let v24: Float64 = (v17 * v23)
    let v25: Float64 = (v12 / v24)
    v25
}

func kernel86(a0: Float64, limit: Int64, checkpoint: Checkpoint): Float64 {
    let v1: Float64 = (Float64.fromBits(4593671619917905920u64) / a0)
    let v2: Float64 = (Float64.fromBits(4607182418800017408u64) + v1)
    let v3: Float64 = (a0 * a0)
    let v4: Float64 = (Float64.fromBits(4589730970243956736u64) / v3)
    let v5: Float64 = (v2 + v4)
    let v6: Float64 = (Float64.fromBits(4600858325139338833u64) * v5)
    let v7: Float64 = v6
    let v8: Float64 = unsafe { fpbench_exp(64i32, a0) }
    let v9: Float64 = (v8 * v7)
    let v10: Float64 = unsafe { fpbench_sqrt(64i32, a0) }
    let v11: Float64 = (v9 / v10)
    v11
}

func kernel87(a0: Float64, limit: Int64, checkpoint: Checkpoint): Float64 {
    let v1: Float64 = (Float64.fromBits(4593671619917905920u64) / a0)
    let v2: Float64 = (Float64.fromBits(4607182418800017408u64) + v1)
    let v3: Float64 = (a0 * a0)
    let v4: Float64 = (Float64.fromBits(4589730970243956736u64) / v3)
    let v5: Float64 = (v2 + v4)
    let v6: Float64 = (Float64.fromBits(4600858325139338833u64) * v5)
    let v7: Float64 = v6
    let v8: Float64 = (a0 / Float64.fromBits(4611686018427387904u64))
    let v9: Float64 = unsafe { fpbench_exp(64i32, v8) }
    let v10: Float64 = v9
    let v11: Float64 = unsafe { fpbench_sqrt(64i32, a0) }
    let v12: Float64 = (v7 / v11)
    let v13: Float64 = (v10 * v12)
    let v14: Float64 = (v13 * v10)
    v14
}

func kernel88(a0: Float32, limit: Int64, checkpoint: Checkpoint): Float32 {
    let v1: Float32 = Float32(unsafe { fpbench_exp(32i32, Float64(a0)) })
    let v2: Float32 = Float32(unsafe { fpbench_exp(32i32, Float64(a0)) })
    let v3: Float32 = (Float32.fromBits(1065353216u32) / v2)
    let v4: Float32 = (v1 - v3)
    let v5: Float32 = (v4 * Float32.fromBits(1056964608u32))
    v5
}

func kernel89(a0: Float32, limit: Int64, checkpoint: Checkpoint): Float32 {
    let v1: Float32 = (a0 * Float32.fromBits(1056964608u32))
    let v2: Float32 = Float32(unsafe { fpbench_exp(32i32, Float64(v1)) })
    let v3: Float32 = v2
    let v4: Float32 = (Float32.fromBits(1056964608u32) * v3)
    let v5: Float32 = (v4 * v3)
    let v6: Float32 = (v3 * v3)
    let v7: Float32 = (Float32.fromBits(1056964608u32) / v6)
    let v8: Float32 = (v5 - v7)
    v8
}

func kernel90(a0: Float64, limit: Int64, checkpoint: Checkpoint): Float64 {
    let v1: Float64 = unsafe { fpbench_log(64i32, Float64.fromBits(4611686018427387904u64)) }
    let v2: Float64 = (v1 * a0)
    let v3: Float64 = unsafe { fpbench_exp(64i32, v2) }
    v3
}

func kernel91(a0: Float64, limit: Int64, checkpoint: Checkpoint): Float64 {
    let v1: Float64 = unsafe { fpbench_exp2(64i32, a0) }
    v1
}

func kernel92(a0: Float32, limit: Int64, checkpoint: Checkpoint): Float32 {
    let v1: Float32 = -a0
    let v2: Float32 = Float32(unsafe { fpbench_exp(32i32, Float64(v1)) })
    let v3: Float32 = (Float32.fromBits(1065353216u32) + v2)
    let v4: Float32 = (Float32.fromBits(1065353216u32) / v3)
    let v5: Float32 = (v4 - Float32.fromBits(1065353216u32))
    v5
}

func kernel93(a0: Float32, limit: Int64, checkpoint: Checkpoint): Float32 {
    let v1: Float32 = -a0
    let v2: Float32 = Float32(unsafe { fpbench_exp(32i32, Float64(v1)) })
    let v3: Float32 = -a0
    let v4: Float32 = Float32(unsafe { fpbench_exp(32i32, Float64(v3)) })
    let v5: Float32 = (Float32.fromBits(1065353216u32) + v4)
    let v6: Float32 = (v2 / v5)
    let v7: Float32 = -v6
    v7
}

func kernel94(a0: Float32, a1: Float32, a2: Float32, limit: Int64, checkpoint: Checkpoint): Float32 {
    let v1: Float32 = Float32(unsafe { fpbench_fmax(32i32, Float64(a1), Float64(a2)) })
    let v2: Float32 = Float32(unsafe { fpbench_fmax(32i32, Float64(a0), Float64(v1)) })
    let v3: Float32 = v2
    let v4: Float32 = (a0 - v3)
    let v5: Float32 = (a0 - v3)
    let v6: Float32 = Float32(unsafe { fpbench_exp(32i32, Float64(v5)) })
    let v7: Float32 = (a1 - v3)
    let v8: Float32 = Float32(unsafe { fpbench_exp(32i32, Float64(v7)) })
    let v9: Float32 = (v6 + v8)
    let v10: Float32 = (a2 - v3)
    let v11: Float32 = Float32(unsafe { fpbench_exp(32i32, Float64(v10)) })
    let v12: Float32 = (v9 + v11)
    let v13: Float32 = Float32(unsafe { fpbench_log(32i32, Float64(v12)) })
    let v14: Float32 = (v4 - v13)
    v14
}

func kernel95(a0: Float32, a1: Float32, a2: Float32, limit: Int64, checkpoint: Checkpoint): Float32 {
    let v1: Float32 = (a1 - a0)
    let v2: Float32 = v1
    let v3: Float32 = (a2 - a0)
    let v4: Float32 = v3
    let v5: Float32 = Float32(unsafe { fpbench_fmax(32i32, Float64(v2), Float64(v4)) })
    let v6: Float32 = (v2 - v4)
    let v7: Float32 = Float32(unsafe { fpbench_fabs(32i32, Float64(v6)) })
    let v8: Float32 = -v7
    let v9: Float32 = Float32(unsafe { fpbench_exp(32i32, Float64(v8)) })
    let v10: Float32 = Float32(unsafe { fpbench_log1p(32i32, Float64(v9)) })
    let v11: Float32 = (v5 + v10)
    let v12: Float32 = v11
    let v13: Float32 = Float32(unsafe { fpbench_fmax(32i32, Float64(v12), Float64(Float32.fromBits(0u32))) })
    let v14: Float32 = Float32(unsafe { fpbench_fabs(32i32, Float64(v12)) })
    let v15: Float32 = -v14
    let v16: Float32 = Float32(unsafe { fpbench_exp(32i32, Float64(v15)) })
    let v17: Float32 = Float32(unsafe { fpbench_log1p(32i32, Float64(v16)) })
    let v18: Float32 = (v13 + v17)
    let v19: Float32 = -v18
    v19
}

func kernel96(a0: Float32, a1: Float32, limit: Int64, checkpoint: Checkpoint): Float32 {
    let v1: Float32 = -a1
    let v2: Float32 = Float32(unsafe { fpbench_exp(32i32, Float64(v1)) })
    let v3: Float32 = (Float32.fromBits(1065353216u32) + v2)
    let v4: Float32 = (Float32.fromBits(1065353216u32) / v3)
    let v5: Float32 = -a0
    let v6: Float32 = Float32(unsafe { fpbench_exp(32i32, Float64(v5)) })
    let v7: Float32 = (Float32.fromBits(1065353216u32) + v6)
    let v8: Float32 = (Float32.fromBits(1065353216u32) / v7)
    let v9: Float32 = (v4 - v8)
    v9
}

func kernel97(a0: Float32, a1: Float32, limit: Int64, checkpoint: Checkpoint): Float32 {
    let v1: Float32 = -a0
    let v2: Float32 = Float32(unsafe { fpbench_exp(32i32, Float64(v1)) })
    let v3: Float32 = (Float32.fromBits(1065353216u32) + v2)
    let v4: Float32 = (Float32.fromBits(1065353216u32) / v3)
    let v5: Float32 = v4
    let v6: Float32 = Float32(unsafe { fpbench_exp(32i32, Float64(a0)) })
    let v7: Float32 = (Float32.fromBits(1065353216u32) + v6)
    let v8: Float32 = (Float32.fromBits(1065353216u32) / v7)
    let v9: Float32 = v8
    let v10: Float32 = (a1 - a0)
    let v11: Float32 = v10
    let v12: Float32 = (v9 * v11)
    let v13: Float32 = v12
    let v14: Float32 = (v5 * v11)
    let v15: Float32 = -v14
    let v16: Float32 = v15
    let v17: Float32 = Float32(unsafe { fpbench_expm1(32i32, Float64(v13)) })
    let v18: Float32 = (v5 * v17)
    let v19: Float32 = Float32(unsafe { fpbench_expm1(32i32, Float64(v16)) })
    let v20: Float32 = (v9 * v19)
    let v21: Float32 = (v18 + v20)
    let v22: Float32 = Float32(unsafe { fpbench_log1p(32i32, Float64(v21)) })
    let v23: Float32 = (v13 - v22)
    let v24: Float32 = v23
    let v25: Float32 = Float32(unsafe { fpbench_fabs(32i32, Float64(v24)) })
    let v26: Bool = (v25 < Float32.fromBits(1065353216u32))
    var v27: Float32
    if (v26) {
        let v28: Float32 = Float32(unsafe { fpbench_expm1(32i32, Float64(v24)) })
        let v29: Float32 = (v5 * v28)
        v27 = v29
    }
    else {
        let v30: Float32 = -a1
        let v31: Float32 = Float32(unsafe { fpbench_exp(32i32, Float64(v30)) })
        let v32: Float32 = (Float32.fromBits(1065353216u32) + v31)
        let v33: Float32 = (Float32.fromBits(1065353216u32) / v32)
        let v34: Float32 = (v33 - v5)
        v27 = v34
    }
    v27
}

func kernel98(a0: Float32, a1: Float32, limit: Int64, checkpoint: Checkpoint): Float32 {
    let v1: Float32 = Float32(unsafe { fpbench_fmax(32i32, Float64(a0), Float64(a1)) })
    let v2: Float32 = v1
    let v3: Float32 = (a0 - v2)
    let v4: Float32 = Float32(unsafe { fpbench_exp(32i32, Float64(v3)) })
    let v5: Float32 = (a1 - v2)
    let v6: Float32 = Float32(unsafe { fpbench_exp(32i32, Float64(v5)) })
    let v7: Float32 = (v4 + v6)
    let v8: Float32 = v7
    let v9: Float32 = Float32(unsafe { fpbench_log(32i32, Float64(v8)) })
    let v10: Float32 = (v2 + v9)
    let v11: Float32 = (a0 - v10)
    v11
}

func kernel99(a0: Float32, a1: Float32, limit: Int64, checkpoint: Checkpoint): Float32 {
    let v1: Float32 = Float32(unsafe { fpbench_fmax(32i32, Float64(a0), Float64(a1)) })
    let v2: Float32 = v1
    let v3: Float32 = (a0 - v2)
    let v4: Float32 = Float32(unsafe { fpbench_exp(32i32, Float64(v3)) })
    let v5: Float32 = (a1 - v2)
    let v6: Float32 = Float32(unsafe { fpbench_exp(32i32, Float64(v5)) })
    let v7: Float32 = (v4 + v6)
    let v8: Float32 = v7
    let v9: Float32 = (a0 - v2)
    let v10: Float32 = Float32(unsafe { fpbench_log(32i32, Float64(v8)) })
    let v11: Float32 = (v9 - v10)
    v11
}

func kernel100(a0: Float32, limit: Int64, checkpoint: Checkpoint): Float32 {
    let v1: Float32 = Float32(unsafe { fpbench_exp(32i32, Float64(a0)) })
    let v2: Float32 = (v1 + Float32.fromBits(1065353216u32))
    let v3: Float32 = Float32(unsafe { fpbench_log(32i32, Float64(v2)) })
    v3
}

func kernel101(a0: Float32, limit: Int64, checkpoint: Checkpoint): Float32 {
    let v1: Bool = (a0 > Float32.fromBits(1096750082u32))
    var v2: Float32
    if (v1) {
        v2 = a0
    }
    else {
        let v3: Bool = (a0 < Float32.fromBits(3244233730u32))
        var v4: Float32
        if (v3) {
            let v5: Float32 = Float32(unsafe { fpbench_exp(32i32, Float64(a0)) })
            v4 = v5
        }
        else {
            let v6: Float32 = Float32(unsafe { fpbench_exp(32i32, Float64(a0)) })
            let v7: Float32 = (v6 + Float32.fromBits(1065353216u32))
            let v8: Float32 = Float32(unsafe { fpbench_log(32i32, Float64(v7)) })
            v4 = v8
        }
        v2 = v4
    }
    v2
}

func kernel102(a0: Float32, limit: Int64, checkpoint: Checkpoint): Float32 {
    let v1: Bool = (a0 > Float32.fromBits(1096750082u32))
    var v2: Float32
    if (v1) {
        v2 = a0
    }
    else {
        let v3: Bool = (a0 < Float32.fromBits(3244233730u32))
        var v4: Float32
        if (v3) {
            let v5: Float32 = Float32(unsafe { fpbench_exp(32i32, Float64(a0)) })
            v4 = v5
        }
        else {
            let v6: Float32 = Float32(unsafe { fpbench_exp(32i32, Float64(a0)) })
            let v7: Float32 = Float32(unsafe { fpbench_log1p(32i32, Float64(v6)) })
            v4 = v7
        }
        v2 = v4
    }
    v2
}

func kernel103(a0: Float32, limit: Int64, checkpoint: Checkpoint): Float32 {
    let v1: Float32 = Float32(unsafe { fpbench_exp(32i32, Float64(a0)) })
    let v2: Float32 = Float32(unsafe { fpbench_log1p(32i32, Float64(v1)) })
    v2
}

func kernel104(a0: Float32, limit: Int64, checkpoint: Checkpoint): Float32 {
    let v1: Float32 = Float32(unsafe { fpbench_fmax(32i32, Float64(a0), Float64(Float32.fromBits(0u32))) })
    let v2: Float32 = Float32(unsafe { fpbench_fmin(32i32, Float64(a0), Float64(Float32.fromBits(0u32))) })
    let v3: Float32 = (a0 - v2)
    let v4: Float32 = (v1 + v3)
    let v5: Float32 = (v4 / Float32.fromBits(1073741824u32))
    let v6: Float32 = Float32(unsafe { fpbench_fabs(32i32, Float64(a0)) })
    let v7: Float32 = -v6
    let v8: Float32 = Float32(unsafe { fpbench_exp(32i32, Float64(v7)) })
    let v9: Float32 = Float32(unsafe { fpbench_log1p(32i32, Float64(v8)) })
    let v10: Float32 = (v5 + v9)
    v10
}

func kernel105(a0: Float32, limit: Int64, checkpoint: Checkpoint): Float32 {
    let v1: Float32 = -a0
    let v2: Float32 = Float32(unsafe { fpbench_exp(32i32, Float64(v1)) })
    let v3: Float32 = (Float32.fromBits(1065353216u32) + v2)
    let v4: Float32 = (Float32.fromBits(1065353216u32) / v3)
    let v5: Float32 = v4
    let v6: Float32 = (Float32.fromBits(1065353216u32) / v5)
    let v7: Float32 = (Float32.fromBits(1065353216u32) - v5)
    let v8: Float32 = (Float32.fromBits(1065353216u32) / v7)
    let v9: Float32 = (v6 + v8)
    let v10: Float32 = Float32(unsafe { fpbench_log(32i32, Float64(v9)) })
    let v11: Float32 = -v10
    v11
}

func kernel106(a0: Float32, limit: Int64, checkpoint: Checkpoint): Float32 {
    let v1: Float32 = -a0
    let v2: Bool = (v1 > Float32.fromBits(1101004800u32))
    var v3: Float32
    if (v2) {
        let v4: Float32 = -a0
        v3 = v4
    }
    else {
        let v5: Float32 = -a0
        let v6: Float32 = Float32(unsafe { fpbench_exp(32i32, Float64(v5)) })
        let v7: Float32 = Float32(unsafe { fpbench_log1p(32i32, Float64(v6)) })
        v3 = v7
    }
    let v8: Float32 = -v3
    let v9: Bool = (a0 > Float32.fromBits(1101004800u32))
    var v10: Float32
    if (v9) {
        v10 = a0
    }
    else {
        let v11: Float32 = Float32(unsafe { fpbench_exp(32i32, Float64(a0)) })
        let v12: Float32 = Float32(unsafe { fpbench_log1p(32i32, Float64(v11)) })
        v10 = v12
    }
    let v13: Float32 = (v8 - v10)
    v13
}

func kernel107(a0: Float32, a1: Float32, a2: Float32, limit: Int64, checkpoint: Checkpoint): Float32 {
    let v1: Float32 = -a2
    let v2: Float32 = Float32(unsafe { fpbench_exp(32i32, Float64(v1)) })
    let v3: Float32 = (Float32.fromBits(1065353216u32) + v2)
    let v4: Float32 = (Float32.fromBits(1065353216u32) / v3)
    let v5: Float32 = v4
    let v6: Float32 = -v5
    let v7: Float32 = Float32(unsafe { fpbench_log1p(32i32, Float64(v6)) })
    let v8: Float32 = (a0 * v7)
    let v9: Float32 = Float32(unsafe { fpbench_log(32i32, Float64(v5)) })
    let v10: Float32 = (a1 * v9)
    let v11: Float32 = (v8 + v10)
    v11
}

func kernel108(a0: Float32, a1: Float32, a2: Float32, limit: Int64, checkpoint: Checkpoint): Float32 {
    let v1: Bool = (a2 > Float32.fromBits(1096750082u32))
    var v2: Float32
    if (v1) {
        v2 = a2
    }
    else {
        let v3: Bool = (a2 < Float32.fromBits(3244233730u32))
        var v4: Float32
        if (v3) {
            let v5: Float32 = Float32(unsafe { fpbench_exp(32i32, Float64(a2)) })
            v4 = v5
        }
        else {
            let v6: Float32 = Float32(unsafe { fpbench_exp(32i32, Float64(a2)) })
            let v7: Float32 = Float32(unsafe { fpbench_log1p(32i32, Float64(v6)) })
            v4 = v7
        }
        v2 = v4
    }
    let v8: Float32 = v2
    let v9: Float32 = -a2
    let v10: Bool = (v9 > Float32.fromBits(1096750082u32))
    var v11: Float32
    if (v10) {
        let v12: Float32 = -a2
        v11 = v12
    }
    else {
        let v13: Float32 = -a2
        let v14: Bool = (v13 < Float32.fromBits(3244233730u32))
        var v15: Float32
        if (v14) {
            let v16: Float32 = -a2
            let v17: Float32 = Float32(unsafe { fpbench_exp(32i32, Float64(v16)) })
            v15 = v17
        }
        else {
            let v18: Float32 = -a2
            let v19: Float32 = Float32(unsafe { fpbench_exp(32i32, Float64(v18)) })
            let v20: Float32 = Float32(unsafe { fpbench_log1p(32i32, Float64(v19)) })
            v15 = v20
        }
        v11 = v15
    }
    let v21: Float32 = v11
    let v22: Float32 = -v8
    let v23: Float32 = (a0 * v22)
    let v24: Float32 = -v21
    let v25: Float32 = (a1 * v24)
    let v26: Float32 = (v23 + v25)
    v26
}

func kernel109(a0: Float32, limit: Int64, checkpoint: Checkpoint): Float32 {
    let v1: Float32 = (a0 * a0)
    let v2: Float32 = (v1 + Float32.fromBits(1065353216u32))
    let v3: Float32 = Float32(unsafe { fpbench_sqrt(32i32, Float64(v2)) })
    let v4: Float32 = (a0 + v3)
    let v5: Float32 = Float32(unsafe { fpbench_log(32i32, Float64(v4)) })
    v5
}

func kernel110(a0: Float32, limit: Int64, checkpoint: Checkpoint): Float32 {
    let v1: Float32 = Float32(unsafe { fpbench_fabs(32i32, Float64(a0)) })
    let v2: Float32 = v1
    let v3: Bool = (v2 < Float32.fromBits(1602224127u32))
    var v4: Float32
    if (v3) {
        let v5: Float32 = (v2 * v2)
        let v6: Float32 = (v5 + Float32.fromBits(1065353216u32))
        let v7: Float32 = Float32(unsafe { fpbench_sqrt(32i32, Float64(v6)) })
        let v8: Float32 = (v2 + v7)
        let v9: Float32 = Float32(unsafe { fpbench_log(32i32, Float64(v8)) })
        v4 = v9
    }
    else {
        let v10: Float32 = Float32(unsafe { fpbench_log(32i32, Float64(v2)) })
        let v11: Float32 = Float32(unsafe { fpbench_log(32i32, Float64(Float32.fromBits(1073741824u32))) })
        let v12: Float32 = (v10 + v11)
        v4 = v12
    }
    let v13: Float32 = v4
    let v14: Float32 = Float32(unsafe { fpbench_copysign(32i32, Float64(v13), Float64(a0)) })
    v14
}

func kernel111(a0: Float32, limit: Int64, checkpoint: Checkpoint): Float32 {
    let v1: Float32 = Float32(unsafe { fpbench_fabs(32i32, Float64(a0)) })
    let v2: Float32 = v1
    let v3: Bool = (v2 >= Float32.fromBits(1602224127u32))
    var v4: Float32
    if (v3) {
        let v5: Float32 = Float32(unsafe { fpbench_log(32i32, Float64(v2)) })
        let v6: Float32 = Float32(unsafe { fpbench_log(32i32, Float64(Float32.fromBits(1073741824u32))) })
        let v7: Float32 = (v5 + v6)
        v4 = v7
    }
    else {
        let v8: Bool = (v2 <= Float32.fromBits(1065353216u32))
        var v9: Float32
        if (v8) {
            let v10: Float32 = (v2 * v2)
            let v11: Float32 = (v2 * v2)
            let v12: Float32 = (v11 + Float32.fromBits(1065353216u32))
            let v13: Float32 = Float32(unsafe { fpbench_sqrt(32i32, Float64(v12)) })
            let v14: Float32 = (Float32.fromBits(1065353216u32) + v13)
            let v15: Float32 = (v10 / v14)
            let v16: Float32 = (v2 + v15)
            let v17: Float32 = Float32(unsafe { fpbench_log1p(32i32, Float64(v16)) })
            v9 = v17
        }
        else {
            let v18: Float32 = (v2 * v2)
            let v19: Float32 = (v18 + Float32.fromBits(1065353216u32))
            let v20: Float32 = Float32(unsafe { fpbench_sqrt(32i32, Float64(v19)) })
            let v21: Float32 = (v2 + v20)
            let v22: Float32 = Float32(unsafe { fpbench_log(32i32, Float64(v21)) })
            v9 = v22
        }
        v4 = v9
    }
    let v23: Float32 = v4
    let v24: Float32 = Float32(unsafe { fpbench_copysign(32i32, Float64(v23), Float64(a0)) })
    v24
}

func kernel112(a0: Float32, limit: Int64, checkpoint: Checkpoint): Float32 {
    let v1: Float32 = (Float32.fromBits(1056964608u32) * a0)
    let v2: Float32 = Float32(unsafe { fpbench_tanh(32i32, Float64(v1)) })
    let v3: Float32 = (Float32.fromBits(1056964608u32) * v2)
    let v4: Float32 = (Float32.fromBits(1056964608u32) + v3)
    v4
}

func kernel113(a0: Float32, limit: Int64, checkpoint: Checkpoint): Float32 {
    let v1: Float32 = -a0
    let v2: Float32 = Float32(unsafe { fpbench_exp(32i32, Float64(v1)) })
    let v3: Float32 = (Float32.fromBits(1065353216u32) + v2)
    let v4: Float32 = (Float32.fromBits(1065353216u32) / v3)
    v4
}

func kernel114(a0: Float32, a1: Float32, a2: Float32, a3: Float32, limit: Int64, checkpoint: Checkpoint): Float32 {
    let v1: Float32 = (a0 + a1)
    let v2: Float32 = (v1 + a2)
    let v3: Float32 = (v2 + a3)
    let v4: Float32 = (v3 / Float32.fromBits(1082130432u32))
    let v5: Float32 = v4
    let v6: Float32 = (a0 * a0)
    let v7: Float32 = (a1 * a1)
    let v8: Float32 = (v6 + v7)
    let v9: Float32 = (a2 * a2)
    let v10: Float32 = (v8 + v9)
    let v11: Float32 = (a3 * a3)
    let v12: Float32 = (v10 + v11)
    let v13: Float32 = (v12 / Float32.fromBits(1082130432u32))
    let v14: Float32 = (v5 * v5)
    let v15: Float32 = (v13 - v14)
    v15
}

func kernel115(a0: Float32, a1: Float32, a2: Float32, a3: Float32, limit: Int64, checkpoint: Checkpoint): Float32 {
    let v1: Float32 = (a0 + a1)
    let v2: Float32 = (v1 + a2)
    let v3: Float32 = (v2 + a3)
    let v4: Float32 = (v3 / Float32.fromBits(1082130432u32))
    let v5: Float32 = v4
    let v6: Float32 = (a0 - v5)
    let v7: Float32 = (a0 - v5)
    let v8: Float32 = (v6 * v7)
    let v9: Float32 = (a1 - v5)
    let v10: Float32 = (a1 - v5)
    let v11: Float32 = (v9 * v10)
    let v12: Float32 = (v8 + v11)
    let v13: Float32 = (a2 - v5)
    let v14: Float32 = (a2 - v5)
    let v15: Float32 = (v13 * v14)
    let v16: Float32 = (v12 + v15)
    let v17: Float32 = (a3 - v5)
    let v18: Float32 = (a3 - v5)
    let v19: Float32 = (v17 * v18)
    let v20: Float32 = (v16 + v19)
    let v21: Float32 = (v20 / Float32.fromBits(1082130432u32))
    v21
}

func kernel116(a0: Float32, a1: Float32, limit: Int64, checkpoint: Checkpoint): Float32 {
    let v1: Float32 = (a0 * a0)
    let v2: Float32 = (v1 / a1)
    let v3: Float32 = (Float32.fromBits(1065353216u32) + v2)
    let v4: Float32 = Float32(unsafe { fpbench_log(32i32, Float64(v3)) })
    v4
}

func kernel117(a0: Float32, a1: Float32, limit: Int64, checkpoint: Checkpoint): Float32 {
    let v1: Float32 = (a0 * a0)
    let v2: Float32 = (v1 / a1)
    let v3: Float32 = Float32(unsafe { fpbench_log1p(32i32, Float64(v2)) })
    v3
}

func kernel118(a0: Float32, a1: Float32, a2: Float32, limit: Int64, checkpoint: Checkpoint): Float32 {
    let v1: Float32 = (a0 * a1)
    let v2: Float32 = (v1 * a2)
    let v3: Float32 = v2
    let v4: Float32 = (v3 * v3)
    let v5: Float32 = Float32(unsafe { fpbench_log(32i32, Float64(v4)) })
    v5
}

func kernel119(a0: Float32, a1: Float32, a2: Float32, limit: Int64, checkpoint: Checkpoint): Float32 {
    let v1: Float32 = Float32(unsafe { fpbench_log(32i32, Float64(a0)) })
    let v2: Float32 = Float32(unsafe { fpbench_log(32i32, Float64(a1)) })
    let v3: Float32 = (v1 + v2)
    let v4: Float32 = Float32(unsafe { fpbench_log(32i32, Float64(a2)) })
    let v5: Float32 = (v3 + v4)
    let v6: Float32 = (Float32.fromBits(1073741824u32) * v5)
    v6
}

func kernel120(a0: Float32, a1: Float32, a2: Float32, limit: Int64, checkpoint: Checkpoint): Float32 {
    let v1: Float32 = Float32(unsafe { fpbench_exp(32i32, Float64(a0)) })
    let v2: Float32 = Float32(unsafe { fpbench_exp(32i32, Float64(a1)) })
    let v3: Float32 = (v1 + v2)
    let v4: Float32 = Float32(unsafe { fpbench_exp(32i32, Float64(a2)) })
    let v5: Float32 = (v3 + v4)
    let v6: Float32 = Float32(unsafe { fpbench_log(32i32, Float64(v5)) })
    v6
}

func kernel121(a0: Float32, a1: Float32, a2: Float32, limit: Int64, checkpoint: Checkpoint): Float32 {
    let v1: Float32 = Float32(unsafe { fpbench_fmax(32i32, Float64(a1), Float64(a2)) })
    let v2: Float32 = Float32(unsafe { fpbench_fmax(32i32, Float64(a0), Float64(v1)) })
    let v3: Float32 = v2
    let v4: Float32 = (a0 - v3)
    let v5: Float32 = Float32(unsafe { fpbench_exp(32i32, Float64(v4)) })
    let v6: Float32 = (a1 - v3)
    let v7: Float32 = Float32(unsafe { fpbench_exp(32i32, Float64(v6)) })
    let v8: Float32 = (v5 + v7)
    let v9: Float32 = (a2 - v3)
    let v10: Float32 = Float32(unsafe { fpbench_exp(32i32, Float64(v9)) })
    let v11: Float32 = (v8 + v10)
    let v12: Float32 = Float32(unsafe { fpbench_log(32i32, Float64(v11)) })
    let v13: Float32 = (v12 + v3)
    v13
}

func kernel122(a0: Int64, limit: Int64, checkpoint: Checkpoint): Wide {
    let v1: Float64 = Float64.fromBits(4614256656552045848u64)
    let v2: Float64 = (v1 / Float64(a0))
    let v3: Float64 = v2
    let v4: Float64 = Float64.fromBits(0u64)
    var v5: Float64 = Float64.fromBits(0u64)
    var v6: Wide = Wide(Float64.fromBits(0u64), 0.0)
    var v7: Float64 = v4
    var v8: Int64 = 1i64
    var v9: Int64 = 0i64
    while (true) {
        let v10: Bool = (v8 <= a0)
        if (!v10) { break }
        if (v9 == limit) {
            checkpoint.capped = true
            break
        }
        let v11: Float64 = (Float64(v8) * v3)
        let v12: Float64 = v11
        var v13: Float32 = Float32.fromBits(1065353216u32)
        var v14: Float64 = v12
        var v15: Int64 = 1i64
        var v16: Int64 = 0i64
        while (true) {
            let v17: Bool = (Float64(v15) <= Float64.fromBits(4617315517961601024u64))
            if (!v17) { break }
            if (v16 == limit) {
                checkpoint.capped = true
                break
            }
            let v18: Float32 = (v13 * Float32.fromBits(1073741824u32))
            v13 = v18
            let v19: Float64 = (Float64(v13) * v12)
            let v20: Float64 = unsafe { fpbench_sin(64i32, v19) }
            let v21: Float64 = (v20 / Float64(v13))
            let v22: Float64 = (v14 + v21)
            v14 = v22
            let v23: Int64 = (v15 + 1i64)
            v15 = v23
            v16 += 1
        }
        v5 = v14
        let v24: Float64 = (v3 * v3)
        let v25: Float64 = (v5 - v7)
        let v26: Float64 = (v5 - v7)
        let v27: Float64 = (v25 * v26)
        let v28: Float64 = (v24 + v27)
        let v29: Float64 = unsafe { fpbench_sqrt(64i32, v28) }
        let v30: Float64 = v29
        let v31: Wide = wideAdd(v6, Wide(v30, 0.0))
        v6 = v31
        v7 = v5
        let v32: Int64 = (v8 + 1i64)
        v8 = v32
        v9 += 1
    }
    v6
}

func kernel123(a0: Float64, limit: Int64, checkpoint: Checkpoint): Wide {
    let v1: Float64 = unsafe { fpbench_acos(64i32, Float64.fromBits(13830554455654793216u64)) }
    let v2: Float64 = v1
    let v3: Float64 = (v2 / a0)
    let v4: Float64 = v3
    var v5: Wide = Wide(Float64.fromBits(0u64), 0.0)
    var v6: Float64 = Float64.fromBits(0u64)
    var v7: Float64 = Float64.fromBits(4607182418800017408u64)
    var v8: Int64 = 0i64
    while (true) {
        let v9: Bool = (v7 <= a0)
        if (!v9) { break }
        if (v8 == limit) {
            checkpoint.capped = true
            break
        }
        let v10: Float64 = (v7 * v4)
        let v11: Float64 = v10
        var v12: Float32 = Float32.fromBits(1073741824u32)
        var v13: Float64 = v11
        var v14: Float64 = Float64.fromBits(4607182418800017408u64)
        var v15: Int64 = 0i64
        while (true) {
            let v16: Bool = (v14 <= Float64.fromBits(4617315517961601024u64))
            if (!v16) { break }
            if (v15 == limit) {
                checkpoint.capped = true
                break
            }
            let v17: Float32 = (Float32.fromBits(1073741824u32) * v12)
            let v18: Float32 = v17
            let v19: Float64 = (Float64(v12) * v11)
            let v20: Float64 = unsafe { fpbench_sin(64i32, v19) }
            let v21: Float64 = (v20 / Float64(v12))
            let v22: Float64 = (v13 + v21)
            let v23: Float64 = v22
            let v24: Float64 = (v14 + Float64.fromBits(4607182418800017408u64))
            let v25: Float64 = v24
            v12 = v18
            v13 = v23
            v14 = v25
            v15 += 1
        }
        let v26: Float64 = v13
        let v27: Float64 = (v4 * v4)
        let v28: Float64 = (v26 - v6)
        let v29: Float64 = (v26 - v6)
        let v30: Float64 = (v28 * v29)
        let v31: Float64 = (v27 + v30)
        let v32: Float64 = unsafe { fpbench_sqrt(64i32, v31) }
        let v33: Float64 = v32
        let v34: Wide = wideAdd(v5, Wide(v33, 0.0))
        let v35: Wide = v34
        let v36: Float64 = (v7 * v4)
        let v37: Float64 = v36
        var v38: Float32 = Float32.fromBits(1073741824u32)
        var v39: Float64 = v37
        var v40: Float64 = Float64.fromBits(4607182418800017408u64)
        var v41: Int64 = 0i64
        while (true) {
            let v42: Bool = (v40 <= Float64.fromBits(4617315517961601024u64))
            if (!v42) { break }
            if (v41 == limit) {
                checkpoint.capped = true
                break
            }
            let v43: Float32 = (Float32.fromBits(1073741824u32) * v38)
            let v44: Float32 = v43
            let v45: Float64 = (Float64(v38) * v37)
            let v46: Float64 = unsafe { fpbench_sin(64i32, v45) }
            let v47: Float64 = (v46 / Float64(v38))
            let v48: Float64 = (v39 + v47)
            let v49: Float64 = v48
            let v50: Float64 = (v40 + Float64.fromBits(4607182418800017408u64))
            let v51: Float64 = v50
            v38 = v44
            v39 = v49
            v40 = v51
            v41 += 1
        }
        let v52: Float64 = v39
        let v53: Float64 = v52
        let v54: Float64 = (v7 + Float64.fromBits(4607182418800017408u64))
        let v55: Float64 = v54
        v5 = v35
        v6 = v53
        v7 = v55
        v8 += 1
    }
    v5
}

func kernel124(a0: Float64, a1: Float64, a2: Float64, limit: Int64, checkpoint: Checkpoint): Float64 {
    let v1: Float64 = (Float64.fromBits(4603579539098121011u64) * a2)
    let v2: Float64 = (Float64.fromBits(4644537666646730342u64) + v1)
    let v3: Float64 = v2
    let v4: Float64 = -v3
    let v5: Float64 = (v4 * a1)
    let v6: Float64 = (v3 + a0)
    let v7: Float64 = (v3 + a0)
    let v8: Float64 = (v6 * v7)
    let v9: Float64 = (v5 / v8)
    v9
}

func kernel125(a0: Float64, a1: Float64, a2: Float64, limit: Int64, checkpoint: Checkpoint): Float64 {
    let v1: Float64 = (Float64.fromBits(4603579539098121011u64) * a2)
    let v2: Float64 = (Float64.fromBits(4644537666646730342u64) + v1)
    let v3: Float64 = v2
    let v4: Float64 = -v3
    let v5: Float64 = (v4 * a1)
    let v6: Float64 = (v3 + a0)
    let v7: Float64 = (v3 + a0)
    let v8: Float64 = (v6 * v7)
    let v9: Float64 = (v5 / v8)
    v9
}

func kernel126(a0: Float64, a1: Float64, a2: Float64, limit: Int64, checkpoint: Checkpoint): Float64 {
    let v1: Float64 = (Float64.fromBits(4603579539098121011u64) * a2)
    let v2: Float64 = (Float64.fromBits(4644537666646730342u64) + v1)
    let v3: Float64 = v2
    let v4: Float64 = -v3
    let v5: Float64 = (v4 * a1)
    let v6: Float64 = (v3 + a0)
    let v7: Float64 = (v3 + a0)
    let v8: Float64 = (v6 * v7)
    let v9: Float64 = (v5 / v8)
    v9
}

func kernel127(a0: Float64, a1: Float64, a2: Float64, limit: Int64, checkpoint: Checkpoint): Float64 {
    let v1: Float64 = (a0 * a1)
    let v2: Float64 = -v1
    let v3: Float64 = (Float64.fromBits(4611686018427387904u64) * a1)
    let v4: Float64 = (v3 * a2)
    let v5: Float64 = (v2 - v4)
    let v6: Float64 = (v5 - a0)
    let v7: Float64 = (v6 - a2)
    v7
}

func kernel128(a0: Float64, a1: Float64, a2: Float64, limit: Int64, checkpoint: Checkpoint): Float64 {
    let v1: Float64 = (Float64.fromBits(4611686018427387904u64) * a0)
    let v2: Float64 = (v1 * a1)
    let v3: Float64 = (v2 * a2)
    let v4: Float64 = (Float64.fromBits(4613937818241073152u64) * a2)
    let v5: Float64 = (v4 * a2)
    let v6: Float64 = (v3 + v5)
    let v7: Float64 = (a1 * a0)
    let v8: Float64 = (v7 * a1)
    let v9: Float64 = (v8 * a2)
    let v10: Float64 = (v6 - v9)
    let v11: Float64 = (Float64.fromBits(4613937818241073152u64) * a2)
    let v12: Float64 = (v11 * a2)
    let v13: Float64 = (v10 + v12)
    let v14: Float64 = (v13 - a1)
    v14
}

func kernel129(a0: Float64, a1: Float64, limit: Int64, checkpoint: Checkpoint): Float64 {
    let v1: Float64 = (Float64.fromBits(4613937818241073152u64) * a0)
    let v2: Float64 = (v1 * a0)
    let v3: Float64 = (Float64.fromBits(4611686018427387904u64) * a1)
    let v4: Float64 = (v2 + v3)
    let v5: Float64 = (v4 - a0)
    let v6: Float64 = v5
    let v7: Float64 = (Float64.fromBits(4613937818241073152u64) * a0)
    let v8: Float64 = (v7 * a0)
    let v9: Float64 = (Float64.fromBits(4611686018427387904u64) * a1)
    let v10: Float64 = (v8 - v9)
    let v11: Float64 = (v10 - a0)
    let v12: Float64 = v11
    let v13: Float64 = (a0 * a0)
    let v14: Float64 = (v13 + Float64.fromBits(4607182418800017408u64))
    let v15: Float64 = v14
    let v16: Float64 = (v6 / v15)
    let v17: Float64 = v16
    let v18: Float64 = (v12 / v15)
    let v19: Float64 = v18
    let v20: Float64 = (Float64.fromBits(4611686018427387904u64) * a0)
    let v21: Float64 = (v20 * v17)
    let v22: Float64 = (v17 - Float64.fromBits(4613937818241073152u64))
    let v23: Float64 = (v21 * v22)
    let v24: Float64 = (a0 * a0)
    let v25: Float64 = (Float64.fromBits(4616189618054758400u64) * v17)
    let v26: Float64 = (v25 - Float64.fromBits(4618441417868443648u64))
    let v27: Float64 = (v24 * v26)
    let v28: Float64 = (v23 + v27)
    let v29: Float64 = (v28 * v15)
    let v30: Float64 = (Float64.fromBits(4613937818241073152u64) * a0)
    let v31: Float64 = (v30 * a0)
    let v32: Float64 = (v31 * v17)
    let v33: Float64 = (v29 + v32)
    let v34: Float64 = (a0 * a0)
    let v35: Float64 = (v34 * a0)
    let v36: Float64 = (v33 + v35)
    let v37: Float64 = (v36 + a0)
    let v38: Float64 = (Float64.fromBits(4613937818241073152u64) * v19)
    let v39: Float64 = (v37 + v38)
    let v40: Float64 = (a0 + v39)
    v40
}

func kernel130(a0: Float64, a1: Float64, a2: Float64, limit: Int64, checkpoint: Checkpoint): Float64 {
    let v1: Float64 = (a2 * a2)
    let v2: Float64 = (Float64.fromBits(4611686018427387904u64) / v1)
    let v3: Float64 = (Float64.fromBits(4613937818241073152u64) + v2)
    let v4: Float64 = (Float64.fromBits(4611686018427387904u64) * a0)
    let v5: Float64 = (Float64.fromBits(4613937818241073152u64) - v4)
    let v6: Float64 = (Float64.fromBits(4593671619917905920u64) * v5)
    let v7: Float64 = (a1 * a1)
    let v8: Float64 = (v7 * a2)
    let v9: Float64 = (v8 * a2)
    let v10: Float64 = (v6 * v9)
    let v11: Float64 = (Float64.fromBits(4607182418800017408u64) - a0)
    let v12: Float64 = (v10 / v11)
    let v13: Float64 = (v3 - v12)
    let v14: Float64 = (v13 - Float64.fromBits(4616752568008179712u64))
    v14
}

func kernel131(a0: Float64, a1: Float64, a2: Float64, limit: Int64, checkpoint: Checkpoint): Float64 {
    let v1: Float64 = (Float64.fromBits(4618441417868443648u64) * a0)
    let v2: Float64 = (Float64.fromBits(4602678819172646912u64) * a0)
    let v3: Float64 = (a1 * a1)
    let v4: Float64 = (v3 * a2)
    let v5: Float64 = (v4 * a2)
    let v6: Float64 = (v2 * v5)
    let v7: Float64 = (Float64.fromBits(4607182418800017408u64) - a0)
    let v8: Float64 = (v6 / v7)
    let v9: Float64 = (v1 - v8)
    let v10: Float64 = (v9 - Float64.fromBits(4612811918334230528u64))
    v10
}

func kernel132(a0: Float64, a1: Float64, a2: Float64, limit: Int64, checkpoint: Checkpoint): Float64 {
    let v1: Float64 = (a2 * a2)
    let v2: Float64 = (Float64.fromBits(4611686018427387904u64) / v1)
    let v3: Float64 = (Float64.fromBits(4613937818241073152u64) - v2)
    let v4: Float64 = (Float64.fromBits(4611686018427387904u64) * a0)
    let v5: Float64 = (Float64.fromBits(4607182418800017408u64) + v4)
    let v6: Float64 = (Float64.fromBits(4593671619917905920u64) * v5)
    let v7: Float64 = (a1 * a1)
    let v8: Float64 = (v7 * a2)
    let v9: Float64 = (v8 * a2)
    let v10: Float64 = (v6 * v9)
    let v11: Float64 = (Float64.fromBits(4607182418800017408u64) - a0)
    let v12: Float64 = (v10 / v11)
    let v13: Float64 = (v3 - v12)
    let v14: Float64 = (v13 - Float64.fromBits(4602678819172646912u64))
    v14
}

func kernel133(a0: Float64, limit: Int64, checkpoint: Checkpoint): Float64 {
    let v1: Float64 = Float64.fromBits(4616189618054758400u64)
    let v2: Float64 = Float64.fromBits(4607677814759028163u64)
    let v3: Float64 = (v1 * a0)
    let v4: Float64 = (a0 / v2)
    let v5: Float64 = (Float64.fromBits(4607182418800017408u64) + v4)
    let v6: Float64 = (v3 / v5)
    v6
}

func kernel134(a0: Float64, limit: Int64, checkpoint: Checkpoint): Float64 {
    let v1: Float64 = Float64.fromBits(4616189618054758400u64)
    let v2: Float64 = Float64.fromBits(4607677814759028163u64)
    let v3: Float64 = (v1 * a0)
    let v4: Float64 = (v3 * a0)
    let v5: Float64 = (a0 / v2)
    let v6: Float64 = (a0 / v2)
    let v7: Float64 = (v5 * v6)
    let v8: Float64 = (Float64.fromBits(4607182418800017408u64) + v7)
    let v9: Float64 = (v4 / v8)
    v9
}

func kernel135(a0: Float64, limit: Int64, checkpoint: Checkpoint): Float64 {
    let v1: Float64 = Float64.fromBits(4719966430336909312u64)
    let v2: Float64 = Float64.fromBits(4600895393720208196u64)
    let v3: Float64 = Float64.fromBits(4541426232537668655u64)
    let v4: Float64 = Float64.fromBits(4643985272004935680u64)
    let v5: Float64 = Float64.fromBits(4652007308841189376u64)
    let v6: Float64 = Float64.fromBits(4265103357012230254u64)
    let v7: Float64 = (v5 / a0)
    let v8: Float64 = (v2 * v7)
    let v9: Float64 = (v5 / a0)
    let v10: Float64 = (v8 * v9)
    let v11: Float64 = (v1 + v10)
    let v12: Float64 = (v5 * v3)
    let v13: Float64 = (a0 - v12)
    let v14: Float64 = (v11 * v13)
    let v15: Float64 = (v6 * v5)
    let v16: Float64 = (v15 * v4)
    let v17: Float64 = (v14 - v16)
    v17
}

func kernel136(a0: Float64, limit: Int64, checkpoint: Checkpoint): Float64 {
    let v1: Float64 = (a0 * a0)
    let v2: Float64 = (v1 * a0)
    let v3: Float64 = (v2 / Float64.fromBits(4618441417868443648u64))
    let v4: Float64 = (a0 - v3)
    let v5: Float64 = (a0 * a0)
    let v6: Float64 = (v5 * a0)
    let v7: Float64 = (v6 * a0)
    let v8: Float64 = (v7 * a0)
    let v9: Float64 = (v8 / Float64.fromBits(4638144666238189568u64))
    let v10: Float64 = (v4 + v9)
    let v11: Float64 = (a0 * a0)
    let v12: Float64 = (v11 * a0)
    let v13: Float64 = (v12 * a0)
    let v14: Float64 = (v13 * a0)
    let v15: Float64 = (v14 * a0)
    let v16: Float64 = (v15 * a0)
    let v17: Float64 = (v16 / Float64.fromBits(4662263553305083904u64))
    let v18: Float64 = (v10 - v17)
    v18
}

func kernel137(a0: Float64, limit: Int64, checkpoint: Checkpoint): Float64 {
    let v1: Float64 = (Float64.fromBits(4602678819172646912u64) * a0)
    let v2: Float64 = (Float64.fromBits(4607182418800017408u64) + v1)
    let v3: Float64 = (Float64.fromBits(4593671619917905920u64) * a0)
    let v4: Float64 = (v3 * a0)
    let v5: Float64 = (v2 - v4)
    let v6: Float64 = (Float64.fromBits(4589168020290535424u64) * a0)
    let v7: Float64 = (v6 * a0)
    let v8: Float64 = (v7 * a0)
    let v9: Float64 = (v5 + v8)
    let v10: Float64 = (Float64.fromBits(4585790320570007552u64) * a0)
    let v11: Float64 = (v10 * a0)
    let v12: Float64 = (v11 * a0)
    let v13: Float64 = (v12 * a0)
    let v14: Float64 = (v9 - v13)
    v14
}

func kernel138(a0: Float64, limit: Int64, checkpoint: Checkpoint): Float64 {
    let v1: Float64 = (Float64.fromBits(4606776461254110404u64) * a0)
    let v2: Float64 = (a0 * a0)
    let v3: Float64 = (v2 * a0)
    let v4: Float64 = (Float64.fromBits(4593815956241110911u64) * v3)
    let v5: Float64 = (v1 - v4)
    v5
}

func kernel139(a0: Float64, limit: Int64, checkpoint: Checkpoint): Float64 {
    let v1: Float64 = Float64.fromBits(4613937818241073152u64)
    let v2: Float64 = Float64.fromBits(4615063718147915776u64)
    let v3: Float64 = (v2 * v2)
    let v4: Float64 = (v1 * a0)
    let v5: Float64 = (v4 * Float64.fromBits(4616189618054758400u64))
    let v6: Float64 = (v3 - v5)
    let v7: Float64 = v6
    let v8: Float64 = (v2 * v2)
    let v9: Float64 = (v1 * a0)
    let v10: Float64 = (v8 - v9)
    let v11: Bool = (v10 > Float64.fromBits(4621819117588971520u64))
    var v12: Float64
    if (v11) {
        let v13: Bool = (v2 > Float64.fromBits(0u64))
        var v14: Float64
        if (v13) {
            let v15: Float64 = (a0 * Float64.fromBits(4611686018427387904u64))
            let v16: Float64 = -v2
            let v17: Float64 = unsafe { fpbench_sqrt(64i32, v7) }
            let v18: Float64 = (v16 - v17)
            let v19: Float64 = (v15 / v18)
            v14 = v19
        }
        else {
            let v20: Bool = (v2 < Float64.fromBits(0u64))
            var v21: Float64
            if (v20) {
                let v22: Float64 = -v2
                let v23: Float64 = unsafe { fpbench_sqrt(64i32, v7) }
                let v24: Float64 = (v22 + v23)
                let v25: Float64 = (v1 * Float64.fromBits(4611686018427387904u64))
                let v26: Float64 = (v24 / v25)
                v21 = v26
            }
            else {
                let v27: Float64 = -v2
                let v28: Float64 = unsafe { fpbench_sqrt(64i32, v7) }
                let v29: Float64 = (v27 + v28)
                let v30: Float64 = (v1 * Float64.fromBits(4611686018427387904u64))
                let v31: Float64 = (v29 / v30)
                v21 = v31
            }
            v14 = v21
        }
        v12 = v14
    }
    else {
        let v32: Float64 = -v2
        let v33: Float64 = unsafe { fpbench_sqrt(64i32, v7) }
        let v34: Float64 = (v32 + v33)
        let v35: Float64 = (v1 * Float64.fromBits(4611686018427387904u64))
        let v36: Float64 = (v34 / v35)
        v12 = v36
    }
    v12
}

func kernel140(a0: Float64, limit: Int64, checkpoint: Checkpoint): Float64 {
    let v1: Float64 = (a0 * a0)
    let v2: Float64 = (v1 - a0)
    let v3: Bool = (v2 >= Float64.fromBits(0u64))
    var v4: Float64
    if (v3) {
        let v5: Float64 = (a0 / Float64.fromBits(4621819117588971520u64))
        v4 = v5
    }
    else {
        let v6: Float64 = (a0 * a0)
        let v7: Float64 = (v6 + Float64.fromBits(4611686018427387904u64))
        v4 = v7
    }
    v4
}

func kernel141(a0: Float64, limit: Int64, checkpoint: Checkpoint): Float64 {
    let v1: Bool = (a0 < Float64.fromBits(4532020583610935537u64))
    var v2: Float64
    if (v1) {
        let v3: Float64 = (Float64.fromBits(4602678819172646912u64) * a0)
        let v4: Float64 = (Float64.fromBits(4607182418800017408u64) + v3)
        v2 = v4
    }
    else {
        let v5: Float64 = (Float64.fromBits(4607182418800017408u64) + a0)
        let v6: Float64 = unsafe { fpbench_sqrt(64i32, v5) }
        v2 = v6
    }
    v2
}

func kernel142(a0: Float64, limit: Int64, checkpoint: Checkpoint): Float64 {
    let v1: Bool = (a0 < Float64.fromBits(4547007122018943789u64))
    var v2: Float64
    if (v1) {
        let v3: Float64 = (Float64.fromBits(4602678819172646912u64) * a0)
        let v4: Float64 = (Float64.fromBits(4607182418800017408u64) + v3)
        v2 = v4
    }
    else {
        let v5: Float64 = (Float64.fromBits(4607182418800017408u64) + a0)
        let v6: Float64 = unsafe { fpbench_sqrt(64i32, v5) }
        v2 = v6
    }
    v2
}

func kernel143(a0: Float64, a1: Float64, a2: Float64, limit: Int64, checkpoint: Checkpoint): Float64 {
    let v1: Float64 = (a0 + a1)
    let v2: Float64 = (v1 + a2)
    let v3: Float64 = (v2 / Float64.fromBits(4611686018427387904u64))
    let v4: Float64 = v3
    let v5: Float64 = (v4 - a0)
    let v6: Float64 = (v4 * v5)
    let v7: Float64 = (v4 - a1)
    let v8: Float64 = (v6 * v7)
    let v9: Float64 = (v4 - a2)
    let v10: Float64 = (v8 * v9)
    let v11: Float64 = unsafe { fpbench_sqrt(64i32, v10) }
    v11
}

func kernel144(a0: Float64, a1: Float64, a2: Float64, limit: Int64, checkpoint: Checkpoint): Float64 {
    let v1: Float64 = (a0 + a1)
    let v2: Float64 = (v1 + a2)
    let v3: Float64 = (v2 / Float64.fromBits(4611686018427387904u64))
    let v4: Float64 = v3
    let v5: Float64 = (v4 - a0)
    let v6: Float64 = (v4 * v5)
    let v7: Float64 = (v4 - a1)
    let v8: Float64 = (v6 * v7)
    let v9: Float64 = (v4 - a2)
    let v10: Float64 = (v8 * v9)
    let v11: Float64 = unsafe { fpbench_sqrt(64i32, v10) }
    v11
}

func kernel145(a0: Float64, a1: Float64, a2: Float64, limit: Int64, checkpoint: Checkpoint): Float64 {
    let v1: Float64 = (a0 + a1)
    let v2: Float64 = (v1 + a2)
    let v3: Float64 = (v2 / Float64.fromBits(4611686018427387904u64))
    let v4: Float64 = v3
    let v5: Float64 = (v4 - a0)
    let v6: Float64 = (v4 * v5)
    let v7: Float64 = (v4 - a1)
    let v8: Float64 = (v6 * v7)
    let v9: Float64 = (v4 - a2)
    let v10: Float64 = (v8 * v9)
    let v11: Float64 = unsafe { fpbench_sqrt(64i32, v10) }
    v11
}

func kernel146(a0: Float64, a1: Float64, a2: Float64, limit: Int64, checkpoint: Checkpoint): Float64 {
    let v1: Float64 = (a0 + a1)
    let v2: Float64 = (v1 + a2)
    let v3: Float64 = (v2 / Float64.fromBits(4611686018427387904u64))
    let v4: Float64 = v3
    let v5: Float64 = (v4 - a0)
    let v6: Float64 = (v4 * v5)
    let v7: Float64 = (v4 - a1)
    let v8: Float64 = (v6 * v7)
    let v9: Float64 = (v4 - a2)
    let v10: Float64 = (v8 * v9)
    let v11: Float64 = unsafe { fpbench_sqrt(64i32, v10) }
    v11
}

func kernel147(a0: Float64, a1: Float64, a2: Float64, limit: Int64, checkpoint: Checkpoint): Float64 {
    let v1: Float64 = (a0 + a1)
    let v2: Float64 = (v1 + a2)
    let v3: Float64 = (v2 / Float64.fromBits(4611686018427387904u64))
    let v4: Float64 = v3
    let v5: Float64 = (v4 - a0)
    let v6: Float64 = (v4 * v5)
    let v7: Float64 = (v4 - a1)
    let v8: Float64 = (v6 * v7)
    let v9: Float64 = (v4 - a2)
    let v10: Float64 = (v8 * v9)
    let v11: Float64 = unsafe { fpbench_sqrt(64i32, v10) }
    v11
}

func kernel148(a0: Float64, a1: Float64, a2: Float64, limit: Int64, checkpoint: Checkpoint): Float64 {
    let v1: Float64 = (a0 + a1)
    let v2: Float64 = (v1 + a2)
    let v3: Float64 = (v2 / Float64.fromBits(4611686018427387904u64))
    let v4: Float64 = v3
    let v5: Float64 = (v4 - a0)
    let v6: Float64 = (v4 * v5)
    let v7: Float64 = (v4 - a1)
    let v8: Float64 = (v6 * v7)
    let v9: Float64 = (v4 - a2)
    let v10: Float64 = (v8 * v9)
    let v11: Float64 = unsafe { fpbench_sqrt(64i32, v10) }
    v11
}

func kernel149(a0: Float64, a1: Float64, a2: Float64, limit: Int64, checkpoint: Checkpoint): Float64 {
    let v1: Float64 = (a0 + a1)
    let v2: Float64 = (v1 + a2)
    let v3: Float64 = (v2 / Float64.fromBits(4611686018427387904u64))
    let v4: Float64 = v3
    let v5: Float64 = (v4 - a0)
    let v6: Float64 = (v4 * v5)
    let v7: Float64 = (v4 - a1)
    let v8: Float64 = (v6 * v7)
    let v9: Float64 = (v4 - a2)
    let v10: Float64 = (v8 * v9)
    let v11: Float64 = unsafe { fpbench_sqrt(64i32, v10) }
    v11
}

func kernel150(a0: Float64, a1: Float64, a2: Float64, limit: Int64, checkpoint: Checkpoint): Float64 {
    let v1: Float64 = (a0 + a1)
    let v2: Float64 = (v1 + a2)
    let v3: Float64 = (v2 / Float64.fromBits(4611686018427387904u64))
    let v4: Float64 = v3
    let v5: Float64 = (v4 - a0)
    let v6: Float64 = (v4 * v5)
    let v7: Float64 = (v4 - a1)
    let v8: Float64 = (v6 * v7)
    let v9: Float64 = (v4 - a2)
    let v10: Float64 = (v8 * v9)
    let v11: Float64 = unsafe { fpbench_sqrt(64i32, v10) }
    v11
}

func kernel151(a0: Float64, a1: Float64, a2: Float64, limit: Int64, checkpoint: Checkpoint): Float64 {
    let v1: Float64 = (a0 + a1)
    let v2: Float64 = (v1 + a2)
    let v3: Float64 = (v2 / Float64.fromBits(4611686018427387904u64))
    let v4: Float64 = v3
    let v5: Float64 = (v4 - a0)
    let v6: Float64 = (v4 * v5)
    let v7: Float64 = (v4 - a1)
    let v8: Float64 = (v6 * v7)
    let v9: Float64 = (v4 - a2)
    let v10: Float64 = (v8 * v9)
    let v11: Float64 = unsafe { fpbench_sqrt(64i32, v10) }
    v11
}

func kernel152(a0: Float64, a1: Float64, a2: Float64, limit: Int64, checkpoint: Checkpoint): Float64 {
    let v1: Float64 = (a0 + a1)
    let v2: Float64 = (v1 + a2)
    let v3: Float64 = (v2 / Float64.fromBits(4611686018427387904u64))
    let v4: Float64 = v3
    let v5: Float64 = (v4 - a0)
    let v6: Float64 = (v4 * v5)
    let v7: Float64 = (v4 - a1)
    let v8: Float64 = (v6 * v7)
    let v9: Float64 = (v4 - a2)
    let v10: Float64 = (v8 * v9)
    let v11: Float64 = unsafe { fpbench_sqrt(64i32, v10) }
    v11
}

func kernel153(a0: Float64, a1: Float64, a2: Float64, limit: Int64, checkpoint: Checkpoint): Float64 {
    let v1: Float64 = (a0 + a1)
    let v2: Float64 = (v1 + a2)
    let v3: Float64 = (v2 / Float64.fromBits(4611686018427387904u64))
    let v4: Float64 = v3
    let v5: Float64 = (v4 - a0)
    let v6: Float64 = (v4 * v5)
    let v7: Float64 = (v4 - a1)
    let v8: Float64 = (v6 * v7)
    let v9: Float64 = (v4 - a2)
    let v10: Float64 = (v8 * v9)
    let v11: Float64 = unsafe { fpbench_sqrt(64i32, v10) }
    v11
}

func kernel154(a0: Float64, a1: Float64, a2: Float64, limit: Int64, checkpoint: Checkpoint): Float64 {
    let v1: Float64 = (a0 + a1)
    let v2: Float64 = (v1 + a2)
    let v3: Float64 = (v2 / Float64.fromBits(4611686018427387904u64))
    let v4: Float64 = v3
    let v5: Float64 = (v4 - a0)
    let v6: Float64 = (v4 * v5)
    let v7: Float64 = (v4 - a1)
    let v8: Float64 = (v6 * v7)
    let v9: Float64 = (v4 - a2)
    let v10: Float64 = (v8 * v9)
    let v11: Float64 = unsafe { fpbench_sqrt(64i32, v10) }
    v11
}

func kernel155(a0: Float64, a1: Float64, a2: Float64, limit: Int64, checkpoint: Checkpoint): Float64 {
    let v1: Float64 = (a0 + a1)
    let v2: Float64 = (v1 + a2)
    let v3: Float64 = (v2 / Float64.fromBits(4611686018427387904u64))
    let v4: Float64 = v3
    let v5: Float64 = (v4 - a0)
    let v6: Float64 = (v4 * v5)
    let v7: Float64 = (v4 - a1)
    let v8: Float64 = (v6 * v7)
    let v9: Float64 = (v4 - a2)
    let v10: Float64 = (v8 * v9)
    let v11: Float64 = unsafe { fpbench_sqrt(64i32, v10) }
    v11
}

func kernel156(a0: Float64, limit: Int64, checkpoint: Checkpoint): Float64 {
    let v1: Float64 = (a0 * a0)
    let v2: Float64 = (v1 * a0)
    let v3: Float64 = -v2
    let v4: Float64 = (v3 / Float64.fromBits(4618441417868443648u64))
    v4
}

func kernel157(a0: Float64, a1: Float64, a2: Float64, limit: Int64, checkpoint: Checkpoint): Float64 {
    let v1: Bool = (a0 < a1)
    var v2: Float64
    if (v1) {
        let v3: Float64 = (a1 + a0)
        let v4: Float64 = (a2 + v3)
        let v5: Float64 = (a2 - a1)
        let v6: Float64 = (a0 - v5)
        let v7: Float64 = (v4 * v6)
        let v8: Float64 = (a2 - a1)
        let v9: Float64 = (a0 + v8)
        let v10: Float64 = (v7 * v9)
        let v11: Float64 = (a1 - a0)
        let v12: Float64 = (a2 + v11)
        let v13: Float64 = (v10 * v12)
        let v14: Float64 = unsafe { fpbench_sqrt(64i32, v13) }
        let v15: Float64 = (v14 / Float64.fromBits(4616189618054758400u64))
        v2 = v15
    }
    else {
        let v16: Float64 = (a0 + a1)
        let v17: Float64 = (a2 + v16)
        let v18: Float64 = (a2 - a0)
        let v19: Float64 = (a1 - v18)
        let v20: Float64 = (v17 * v19)
        let v21: Float64 = (a2 - a0)
        let v22: Float64 = (a1 + v21)
        let v23: Float64 = (v20 * v22)
        let v24: Float64 = (a0 - a1)
        let v25: Float64 = (a2 + v24)
        let v26: Float64 = (v23 * v25)
        let v27: Float64 = unsafe { fpbench_sqrt(64i32, v26) }
        let v28: Float64 = (v27 / Float64.fromBits(4616189618054758400u64))
        v2 = v28
    }
    v2
}

func kernel158(a0: Float64, a1: Float64, a2: Float64, a3: Float64, a4: Float64, a5: Float64, limit: Int64, checkpoint: Checkpoint): Float64 {
    let v1: Float64 = Float64.fromBits(4591870180066957722u64)
    let v2: Float64 = Float64.fromBits(4630752910647379422u64)
    var v3: Float64 = a0
    var v4: Float64 = a1
    var v5: Float64 = a2
    var v6: Float64 = a3
    var v7: Float64 = a4
    var v8: Float64 = a5
    var v9: Float64 = Float64.fromBits(0u64)
    var v10: Int64 = 0i64
    while (true) {
        let v11: Bool = (v9 < Float64.fromBits(4636737291354636288u64))
        if (!v11) { break }
        if (v10 == limit) {
            checkpoint.capped = true
            break
        }
        let v12: Float64 = (v3 * v3)
        let v13: Float64 = (v4 * v4)
        let v14: Float64 = (v12 + v13)
        let v15: Float64 = (v5 * v5)
        let v16: Float64 = (v14 + v15)
        let v17: Float64 = unsafe { fpbench_sqrt(64i32, v16) }
        let v18: Float64 = v17
        let v19: Float64 = (v18 * v18)
        let v20: Float64 = (v19 * v18)
        let v21: Float64 = (v1 / v20)
        let v22: Float64 = v21
        let v23: Float64 = (v3 * v2)
        let v24: Float64 = (v23 * v22)
        let v25: Float64 = (v6 - v24)
        let v26: Float64 = v25
        let v27: Float64 = (v1 * v26)
        let v28: Float64 = (v3 + v27)
        let v29: Float64 = v28
        let v30: Float64 = (v3 * v3)
        let v31: Float64 = (v4 * v4)
        let v32: Float64 = (v30 + v31)
        let v33: Float64 = (v5 * v5)
        let v34: Float64 = (v32 + v33)
        let v35: Float64 = unsafe { fpbench_sqrt(64i32, v34) }
        let v36: Float64 = v35
        let v37: Float64 = (v36 * v36)
        let v38: Float64 = (v37 * v36)
        let v39: Float64 = (v1 / v38)
        let v40: Float64 = v39
        let v41: Float64 = (v4 * v2)
        let v42: Float64 = (v41 * v40)
        let v43: Float64 = (v7 - v42)
        let v44: Float64 = v43
        let v45: Float64 = (v1 * v44)
        let v46: Float64 = (v4 + v45)
        let v47: Float64 = v46
        let v48: Float64 = (v3 * v3)
        let v49: Float64 = (v4 * v4)
        let v50: Float64 = (v48 + v49)
        let v51: Float64 = (v5 * v5)
        let v52: Float64 = (v50 + v51)
        let v53: Float64 = unsafe { fpbench_sqrt(64i32, v52) }
        let v54: Float64 = v53
        let v55: Float64 = (v54 * v54)
        let v56: Float64 = (v55 * v54)
        let v57: Float64 = (v1 / v56)
        let v58: Float64 = v57
        let v59: Float64 = (v5 * v2)
        let v60: Float64 = (v59 * v58)
        let v61: Float64 = (v8 - v60)
        let v62: Float64 = v61
        let v63: Float64 = (v1 * v62)
        let v64: Float64 = (v5 + v63)
        let v65: Float64 = v64
        let v66: Float64 = (v3 * v3)
        let v67: Float64 = (v4 * v4)
        let v68: Float64 = (v66 + v67)
        let v69: Float64 = (v5 * v5)
        let v70: Float64 = (v68 + v69)
        let v71: Float64 = unsafe { fpbench_sqrt(64i32, v70) }
        let v72: Float64 = v71
        let v73: Float64 = (v72 * v72)
        let v74: Float64 = (v73 * v72)
        let v75: Float64 = (v1 / v74)
        let v76: Float64 = v75
        let v77: Float64 = (v3 * v2)
        let v78: Float64 = (v77 * v76)
        let v79: Float64 = (v6 - v78)
        let v80: Float64 = v79
        let v81: Float64 = (v3 * v3)
        let v82: Float64 = (v4 * v4)
        let v83: Float64 = (v81 + v82)
        let v84: Float64 = (v5 * v5)
        let v85: Float64 = (v83 + v84)
        let v86: Float64 = unsafe { fpbench_sqrt(64i32, v85) }
        let v87: Float64 = v86
        let v88: Float64 = (v87 * v87)
        let v89: Float64 = (v88 * v87)
        let v90: Float64 = (v1 / v89)
        let v91: Float64 = v90
        let v92: Float64 = (v4 * v2)
        let v93: Float64 = (v92 * v91)
        let v94: Float64 = (v7 - v93)
        let v95: Float64 = v94
        let v96: Float64 = (v3 * v3)
        let v97: Float64 = (v4 * v4)
        let v98: Float64 = (v96 + v97)
        let v99: Float64 = (v5 * v5)
        let v100: Float64 = (v98 + v99)
        let v101: Float64 = unsafe { fpbench_sqrt(64i32, v100) }
        let v102: Float64 = v101
        let v103: Float64 = (v102 * v102)
        let v104: Float64 = (v103 * v102)
        let v105: Float64 = (v1 / v104)
        let v106: Float64 = v105
        let v107: Float64 = (v5 * v2)
        let v108: Float64 = (v107 * v106)
        let v109: Float64 = (v8 - v108)
        let v110: Float64 = v109
        let v111: Float64 = (v9 + Float64.fromBits(4607182418800017408u64))
        let v112: Float64 = v111
        v3 = v29
        v4 = v47
        v5 = v65
        v6 = v80
        v7 = v95
        v8 = v110
        v9 = v112
        v10 += 1
    }
    v3
}

func kernel159(a0: Float64, a1: Float64, a2: Float64, limit: Int64, checkpoint: Checkpoint): Float64 {
    let v1: Float64 = Float64.fromBits(4576918229304087675u64)
    let v2: Float64 = Float64.fromBits(4611686018427387904u64)
    let v3: Float64 = Float64.fromBits(4609434218613702656u64)
    let v4: Float64 = Float64.fromBits(4621710271215477509u64)
    var v5: Float64 = a0
    var v6: Float64 = a1
    var v7: Float64 = Float64.fromBits(0u64)
    var v8: Int64 = 0i64
    while (true) {
        let v9: Bool = (v7 < a2)
        if (!v9) { break }
        if (v8 == limit) {
            checkpoint.capped = true
            break
        }
        let v10: Float64 = -v4
        let v11: Float64 = (v10 / v2)
        let v12: Float64 = unsafe { fpbench_sin(64i32, v5) }
        let v13: Float64 = (v11 * v12)
        let v14: Float64 = v13
        let v15: Float64 = (v1 / Float64.fromBits(4611686018427387904u64))
        let v16: Float64 = (v15 * v14)
        let v17: Float64 = (v6 + v16)
        let v18: Float64 = v17
        let v19: Float64 = (v1 * v18)
        let v20: Float64 = (v5 + v19)
        let v21: Float64 = v20
        let v22: Float64 = -v4
        let v23: Float64 = (v22 / v2)
        let v24: Float64 = (v1 / Float64.fromBits(4611686018427387904u64))
        let v25: Float64 = (v24 * v6)
        let v26: Float64 = (v5 + v25)
        let v27: Float64 = unsafe { fpbench_sin(64i32, v26) }
        let v28: Float64 = (v23 * v27)
        let v29: Float64 = v28
        let v30: Float64 = (v1 * v29)
        let v31: Float64 = (v6 + v30)
        let v32: Float64 = v31
        let v33: Float64 = (v7 + Float64.fromBits(4607182418800017408u64))
        let v34: Float64 = v33
        v5 = v21
        v6 = v32
        v7 = v34
        v8 += 1
    }
    v5
}

func kernel160(a0: Float64, limit: Int64, checkpoint: Checkpoint): Float64 {
    var v1: Float64 = a0
    var v2: Float64 = Float64.fromBits(0u64)
    var v3: Int64 = 0i64
    while (true) {
        let v4: Bool = (v2 < Float64.fromBits(4621819117588971520u64))
        if (!v4) { break }
        if (v3 == limit) {
            checkpoint.capped = true
            break
        }
        let v5: Float64 = unsafe { fpbench_pow(64i32, v1, Float64.fromBits(4613937818241073152u64)) }
        let v6: Float64 = (v5 / Float64.fromBits(4618441417868443648u64))
        let v7: Float64 = (v1 - v6)
        let v8: Float64 = unsafe { fpbench_pow(64i32, v1, Float64.fromBits(4617315517961601024u64)) }
        let v9: Float64 = (v8 / Float64.fromBits(4638144666238189568u64))
        let v10: Float64 = (v7 + v9)
        let v11: Float64 = unsafe { fpbench_pow(64i32, v1, Float64.fromBits(4619567317775286272u64)) }
        let v12: Float64 = (v11 / Float64.fromBits(4662263553305083904u64))
        let v13: Float64 = (v10 + v12)
        let v14: Float64 = (v1 * v1)
        let v15: Float64 = (v14 / Float64.fromBits(4611686018427387904u64))
        let v16: Float64 = (Float64.fromBits(4607182418800017408u64) - v15)
        let v17: Float64 = unsafe { fpbench_pow(64i32, v1, Float64.fromBits(4616189618054758400u64)) }
        let v18: Float64 = (v17 / Float64.fromBits(4627448617123184640u64))
        let v19: Float64 = (v16 + v18)
        let v20: Float64 = unsafe { fpbench_pow(64i32, v1, Float64.fromBits(4618441417868443648u64)) }
        let v21: Float64 = (v20 / Float64.fromBits(4649544402794971136u64))
        let v22: Float64 = (v19 + v21)
        let v23: Float64 = (v13 / v22)
        let v24: Float64 = (v1 - v23)
        let v25: Float64 = v24
        let v26: Float64 = (v2 + Float64.fromBits(4607182418800017408u64))
        let v27: Float64 = v26
        v1 = v25
        v2 = v27
        v3 += 1
    }
    v1
}

func kernel161(a0: Float64, a1: Float64, limit: Int64, checkpoint: Checkpoint): Float64 {
    let v1: Float64 = unsafe { fpbench_pow(64i32, a1, Float64.fromBits(4618441417868443648u64)) }
    let v2: Float64 = (Float64.fromBits(4644579008283934720u64) * v1)
    let v3: Float64 = unsafe { fpbench_pow(64i32, a0, Float64.fromBits(4611686018427387904u64)) }
    let v4: Float64 = unsafe { fpbench_pow(64i32, a0, Float64.fromBits(4611686018427387904u64)) }
    let v5: Float64 = (Float64.fromBits(4622382067542392832u64) * v4)
    let v6: Float64 = unsafe { fpbench_pow(64i32, a1, Float64.fromBits(4611686018427387904u64)) }
    let v7: Float64 = (v5 * v6)
    let v8: Float64 = unsafe { fpbench_pow(64i32, a1, Float64.fromBits(4618441417868443648u64)) }
    let v9: Float64 = (v7 - v8)
    let v10: Float64 = unsafe { fpbench_pow(64i32, a1, Float64.fromBits(4616189618054758400u64)) }
    let v11: Float64 = (Float64.fromBits(4638215034982367232u64) * v10)
    let v12: Float64 = (v9 - v11)
    let v13: Float64 = (v12 - Float64.fromBits(4611686018427387904u64))
    let v14: Float64 = (v3 * v13)
    let v15: Float64 = (v2 + v14)
    let v16: Float64 = unsafe { fpbench_pow(64i32, a1, Float64.fromBits(4620693217682128896u64)) }
    let v17: Float64 = (Float64.fromBits(4617878467915022336u64) * v16)
    let v18: Float64 = (v15 + v17)
    let v19: Float64 = (Float64.fromBits(4611686018427387904u64) * a1)
    let v20: Float64 = (a0 / v19)
    let v21: Float64 = (v18 + v20)
    v21
}

func kernel162(a0: Float64, a1: Float64, limit: Int64, checkpoint: Checkpoint): Float64 {
    let v1: Float64 = (a1 * a1)
    let v2: Float64 = v1
    let v3: Float64 = (v2 * v2)
    let v4: Float64 = v3
    let v5: Float64 = (v4 * v2)
    let v6: Float64 = v5
    let v7: Float64 = (v4 * v4)
    let v8: Float64 = v7
    let v9: Float64 = (a0 * a0)
    let v10: Float64 = v9
    let v11: Float64 = (Float64.fromBits(4622382067542392832u64) * v10)
    let v12: Float64 = (v11 * v2)
    let v13: Float64 = (v12 - v6)
    let v14: Float64 = (Float64.fromBits(4638215034982367232u64) * v4)
    let v15: Float64 = (v13 - v14)
    let v16: Float64 = (v15 - Float64.fromBits(4611686018427387904u64))
    let v17: Float64 = v16
    let v18: Float64 = (Float64.fromBits(4644579008283934720u64) * v6)
    let v19: Float64 = (v10 * v17)
    let v20: Float64 = (v18 + v19)
    let v21: Float64 = (Float64.fromBits(4617878467915022336u64) * v8)
    let v22: Float64 = (v20 + v21)
    let v23: Float64 = (Float64.fromBits(4611686018427387904u64) * a1)
    let v24: Float64 = (a0 / v23)
    let v25: Float64 = (v22 + v24)
    v25
}

func kernel163(a0: Float64, a1: Float64, limit: Int64, checkpoint: Checkpoint): Float64 {
    let v1: Float64 = (a1 * a1)
    let v2: Float64 = v1
    let v3: Float64 = (v2 * v2)
    let v4: Float64 = v3
    let v5: Float64 = (v4 * v2)
    let v6: Float64 = v5
    let v7: Float64 = (v4 * v4)
    let v8: Float64 = v7
    let v9: Float64 = (a0 * a0)
    let v10: Float64 = v9
    let v11: Float64 = (Float64.fromBits(4622382067542392832u64) * v10)
    let v12: Float64 = (v11 * v2)
    let v13: Float64 = (Float64.fromBits(4638215034982367232u64) * v4)
    let v14: Float64 = (v12 - v13)
    let v15: Float64 = (v14 - Float64.fromBits(4611686018427387904u64))
    let v16: Float64 = v15
    let v17: Float64 = (Float64.fromBits(4644579008283934720u64) - v10)
    let v18: Float64 = (v17 * v6)
    let v19: Float64 = (v10 * v16)
    let v20: Float64 = (v18 + v19)
    let v21: Float64 = (Float64.fromBits(4617878467915022336u64) * v8)
    let v22: Float64 = (v20 + v21)
    let v23: Float64 = (Float64.fromBits(4611686018427387904u64) * a1)
    let v24: Float64 = (a0 / v23)
    let v25: Float64 = (v22 + v24)
    v25
}

func kernel164(a0: Float32, a1: Float32, limit: Int64, checkpoint: Checkpoint): Float32 {
    let v1: Float32 = Float32.fromBits(1036831949u32)
    let v2: Float32 = Float32.fromBits(1095069860u32)
    var v3: Float32 = Float32.fromBits(0u32)
    var v4: Float32 = Float32.fromBits(0u32)
    var v5: Float32 = Float32.fromBits(0u32)
    var v6: Float32 = Float32.fromBits(0u32)
    var v7: Float32 = Float32.fromBits(0u32)
    var v8: Float32 = Float32.fromBits(0u32)
    var v9: Float32 = Float32.fromBits(0u32)
    var v10: Float32 = Float32.fromBits(0u32)
    var v11: Float32 = Float32.fromBits(0u32)
    var v12: Float32 = Float32.fromBits(3212585206u32)
    var v13: Float32 = Float32.fromBits(0u32)
    var v14: Float32 = a1
    var v15: Float32 = a1
    var v16: Float32 = a0
    var v17: Float32 = Float32.fromBits(0u32)
    var v18: Int64 = 0i64
    while (true) {
        let v19: Bool = (v13 < Float32.fromBits(1148846080u32))
        if (!v19) { break }
        if (v18 == limit) {
            checkpoint.capped = true
            break
        }
        let v20: Float32 = (v2 * v15)
        v3 = v20
        let v21: Float32 = (v2 * v16)
        v4 = v21
        let v22: Float32 = (v3 + v4)
        let v23: Float32 = (v22 * Float32.fromBits(1056964608u32))
        v5 = v23
        let v24: Float32 = (v4 - v3)
        let v25: Float32 = (v24 * v1)
        v6 = v25
        let v26: Float32 = (v6 * Float32.fromBits(1056964608u32))
        let v27: Float32 = (v12 + v26)
        v7 = v27
        let v28: Float32 = (v7 * v7)
        let v29: Float32 = (v28 * Float32.fromBits(1056964608u32))
        let v30: Float32 = (Float32.fromBits(1065353216u32) - v29)
        let v31: Float32 = (v7 * v7)
        let v32: Float32 = (v31 * v7)
        let v33: Float32 = (v32 * v7)
        let v34: Float32 = (v33 * Float32.fromBits(1026206379u32))
        let v35: Float32 = (v30 + v34)
        v8 = v35
        let v36: Float32 = (v5 * v8)
        let v37: Float32 = (v9 + v36)
        v9 = v37
        let v38: Float32 = (v7 * v7)
        let v39: Float32 = (v38 * v7)
        let v40: Float32 = (v39 * Float32.fromBits(1042983595u32))
        let v41: Float32 = (v7 - v40)
        let v42: Float32 = (v7 * v7)
        let v43: Float32 = (v42 * v7)
        let v44: Float32 = (v43 * v7)
        let v45: Float32 = (v44 * v7)
        let v46: Float32 = (v45 * Float32.fromBits(1007192200u32))
        let v47: Float32 = (v41 + v46)
        v10 = v47
        let v48: Float32 = (v5 * v10)
        let v49: Float32 = (v11 + v48)
        v11 = v49
        let v50: Float32 = (v12 + v6)
        v12 = v50
        let v51: Float32 = (v13 + Float32.fromBits(1065353216u32))
        v13 = v51
        v14 = v15
        let v52: Bool = (v17 == Float32.fromBits(1112014848u32))
        var v53: Float32
        if (v52) {
            v53 = v16
        }
        else {
            v53 = v15
        }
        v15 = v53
        let v54: Bool = (v17 == Float32.fromBits(1112014848u32))
        var v55: Float32
        if (v54) {
            v55 = v14
        }
        else {
            v55 = v16
        }
        v16 = v55
        let v56: Bool = (v17 == Float32.fromBits(1112014848u32))
        var v57: Float32
        if (v56) {
            v57 = Float32.fromBits(0u32)
        }
        else {
            let v58: Float32 = (v17 + Float32.fromBits(1065353216u32))
            v57 = v58
        }
        v17 = v57
        v18 += 1
    }
    v9
}

func kernel165(a0: Float64, a1: Float64, a2: Float64, a3: Float64, a4: Float64, limit: Int64, checkpoint: Checkpoint): Float64 {
    let v1: Float64 = Float64.fromBits(4602678819172646912u64)
    let v2: Float64 = (Float64.fromBits(4607182418800017408u64) / v1)
    let v3: Float64 = v2
    var v4: Float64 = Float64.fromBits(0u64)
    var v5: Float64 = Float64.fromBits(0u64)
    var v6: Float64 = Float64.fromBits(0u64)
    var v7: Float64 = Float64.fromBits(0u64)
    var v8: Float64 = Float64.fromBits(0u64)
    var v9: Float64 = a0
    var v10: Float64 = Float64.fromBits(0u64)
    var v11: Float64 = Float64.fromBits(0u64)
    var v12: Int64 = 0i64
    while (true) {
        let v13: Bool = (v11 < Float64.fromBits(4636737291354636288u64))
        if (!v13) { break }
        if (v12 == limit) {
            checkpoint.capped = true
            break
        }
        let v14: Float64 = (a4 - v9)
        v4 = v14
        let v15: Float64 = (a1 * v4)
        v5 = v15
        let v16: Float64 = (a2 * v1)
        let v17: Float64 = (v16 * v4)
        let v18: Float64 = (v6 + v17)
        v6 = v18
        let v19: Float64 = (a3 * v3)
        let v20: Float64 = (v4 - v10)
        let v21: Float64 = (v19 * v20)
        v7 = v21
        let v22: Float64 = (v5 + v6)
        let v23: Float64 = (v22 + v7)
        v8 = v23
        let v24: Float64 = (Float64.fromBits(4576918229304087675u64) * v8)
        let v25: Float64 = (v9 + v24)
        v9 = v25
        v10 = v4
        let v26: Float64 = (v11 + v1)
        v11 = v26
        v12 += 1
    }
    v9
}

func kernel166(a0: Float32, a1: Float32, a2: Float32, limit: Int64, checkpoint: Checkpoint): Float32 {
    let v1: Float32 = (Float32.fromBits(1065353216u32) / Float32.fromBits(1086324736u32))
    let v2: Float32 = v1
    let v3: Float32 = Float32.fromBits(1000593162u32)
    let v4: Float32 = Float32.fromBits(1067030938u32)
    var v5: Float32 = a1
    var v6: Float32 = Float32.fromBits(0u32)
    var v7: Float32 = Float32.fromBits(1065353216u32)
    var v8: Int64 = 0i64
    while (true) {
        let v9: Bool = (v7 > v3)
        if (!v9) { break }
        if (v8 == limit) {
            checkpoint.capped = true
            break
        }
        let v10: Float32 = (a2 - v5)
        let v11: Float32 = v10
        let v12: Float32 = (v4 * v11)
        let v13: Float32 = (v12 * v11)
        let v14: Float32 = v13
        let v15: Float32 = (Float32.fromBits(1056964608u32) * a0)
        let v16: Float32 = (v15 * v14)
        let v17: Float32 = (v5 + v16)
        let v18: Float32 = (a2 - v17)
        let v19: Float32 = v18
        let v20: Float32 = (v4 * v19)
        let v21: Float32 = (v20 * v19)
        let v22: Float32 = v21
        let v23: Float32 = (Float32.fromBits(1056964608u32) * a0)
        let v24: Float32 = (v23 * v22)
        let v25: Float32 = (v5 + v24)
        let v26: Float32 = (a2 - v25)
        let v27: Float32 = v26
        let v28: Float32 = (v4 * v27)
        let v29: Float32 = (v28 * v27)
        let v30: Float32 = v29
        let v31: Float32 = (a0 * v30)
        let v32: Float32 = (v5 + v31)
        let v33: Float32 = (a2 - v32)
        let v34: Float32 = v33
        let v35: Float32 = (v4 * v34)
        let v36: Float32 = (v35 * v34)
        let v37: Float32 = v36
        let v38: Float32 = (v2 * a0)
        let v39: Float32 = (Float32.fromBits(1073741824u32) * v22)
        let v40: Float32 = (v14 + v39)
        let v41: Float32 = (Float32.fromBits(1073741824u32) * v30)
        let v42: Float32 = (v40 + v41)
        let v43: Float32 = (v42 + v37)
        let v44: Float32 = (v38 * v43)
        let v45: Float32 = (v5 + v44)
        let v46: Float32 = v45
        let v47: Float32 = (v6 + Float32.fromBits(1065353216u32))
        let v48: Float32 = v47
        let v49: Float32 = (v7 - v3)
        let v50: Float32 = v49
        v5 = v46
        v6 = v48
        v7 = v50
        v8 += 1
    }
    let v51: Float32 = Float32(unsafe { fpbench_fabs(32i32, Float64(v7)) })
    v51
}

func kernel167(a0: Float32, a1: Float32, limit: Int64, checkpoint: Checkpoint): Float32 {
    let v1: Float32 = Float32.fromBits(1008981770u32)
    let v2: Float32 = Float32.fromBits(3298820096u32)
    let v3: Float32 = Float32.fromBits(1056931054u32)
    let v4: Float32 = Float32.fromBits(3175926989u32)
    let v5: Float32 = Float32.fromBits(1008981770u32)
    let v6: Float32 = Float32.fromBits(1065353216u32)
    let v7: Float32 = Float32.fromBits(1065353216u32)
    let v8: Float32 = Float32.fromBits(0u32)
    let v9: Float32 = Float32.fromBits(1141710520u32)
    let v10: Float32 = Float32.fromBits(0u32)
    var v11: Float32 = Float32.fromBits(0u32)
    var v12: Float32 = Float32.fromBits(0u32)
    var v13: Float32 = Float32.fromBits(0u32)
    var v14: Float32 = Float32.fromBits(0u32)
    var v15: Float32 = Float32.fromBits(0u32)
    var v16: Float32 = Float32.fromBits(1065353216u32)
    var v17: Int64 = 0i64
    while (true) {
        let v18: Bool = (v16 > v1)
        if (!v18) { break }
        if (v17 == limit) {
            checkpoint.capped = true
            break
        }
        let v19: Float32 = (a0 - a1)
        let v20: Float32 = v19
        let v21: Bool = (v20 < Float32.fromBits(3212836864u32))
        var v22: Float32
        if (v21) {
            v22 = Float32.fromBits(3212836864u32)
        }
        else {
            let v23: Bool = (Float32.fromBits(1065353216u32) < v20)
            var v24: Float32
            if (v23) {
                v24 = Float32.fromBits(1065353216u32)
            }
            else {
                v24 = v20
            }
            v22 = v24
        }
        v11 = v22
        let v25: Float32 = (v9 * v13)
        let v26: Float32 = (v10 * v14)
        let v27: Float32 = (v2 * v11)
        let v28: Float32 = (v26 + v27)
        let v29: Float32 = (v25 + v28)
        v12 = v29
        let v30: Float32 = (v3 * v13)
        let v31: Float32 = (v4 * v14)
        let v32: Float32 = (v7 * v11)
        let v33: Float32 = (v31 + v32)
        let v34: Float32 = (v30 + v33)
        v13 = v34
        let v35: Float32 = (v5 * v13)
        let v36: Float32 = (v6 * v14)
        let v37: Float32 = (v8 * v11)
        let v38: Float32 = (v36 + v37)
        let v39: Float32 = (v35 + v38)
        v14 = v39
        let v40: Float32 = (v15 + Float32.fromBits(1065353216u32))
        v15 = v40
        let v41: Float32 = (v11 - v14)
        let v42: Float32 = Float32(unsafe { fpbench_fabs(32i32, Float64(v41)) })
        v16 = v42
        v17 += 1
    }
    v14
}

func kernel168(a0: Float64, limit: Int64, checkpoint: Checkpoint): Float64 {
    let v1: Float64 = Float64.fromBits(4598175219545276416u64)
    let v2: Float64 = Float64.fromBits(4662219572839972864u64)
    let v3: Float64 = Float64.fromBits(4627730092099895296u64)
    let v4: Float64 = (v2 - v1)
    let v5: Float64 = (v4 / v3)
    let v6: Float64 = v5
    var v7: Float64 = Float64.fromBits(0u64)
    var v8: Float64 = Float64.fromBits(0u64)
    var v9: Float64 = Float64.fromBits(4598175219545276416u64)
    var v10: Int64 = 0i64
    while (true) {
        let v11: Bool = (v9 < Float64.fromBits(4662219572839972864u64))
        if (!v11) { break }
        if (v10 == limit) {
            checkpoint.capped = true
            break
        }
        let v12: Float64 = (v9 + v6)
        let v13: Float64 = v12
        let v14: Bool = (v13 > Float64.fromBits(4662219572839972864u64))
        var v15: Float64
        if (v14) {
            v15 = Float64.fromBits(4662219572839972864u64)
        }
        else {
            v15 = v13
        }
        v7 = v15
        let v16: Float64 = (Float64.fromBits(4604480259023595110u64) * v9)
        let v17: Float64 = (v16 * v9)
        let v18: Float64 = (v17 * v9)
        let v19: Float64 = (Float64.fromBits(4603579539098121011u64) * v9)
        let v20: Float64 = (v19 * v9)
        let v21: Float64 = (v18 - v20)
        let v22: Float64 = (Float64.fromBits(4606281698874543309u64) * v9)
        let v23: Float64 = (v21 + v22)
        let v24: Float64 = (v23 - Float64.fromBits(4596373779694328218u64))
        let v25: Float64 = (a0 / v24)
        let v26: Float64 = v25
        let v27: Float64 = (Float64.fromBits(4604480259023595110u64) * v7)
        let v28: Float64 = (v27 * v7)
        let v29: Float64 = (v28 * v7)
        let v30: Float64 = (Float64.fromBits(4603579539098121011u64) * v7)
        let v31: Float64 = (v30 * v7)
        let v32: Float64 = (v29 - v31)
        let v33: Float64 = (Float64.fromBits(4606281698874543309u64) * v7)
        let v34: Float64 = (v32 + v33)
        let v35: Float64 = (v34 - Float64.fromBits(4596373779694328218u64))
        let v36: Float64 = (a0 / v35)
        let v37: Float64 = v36
        let v38: Float64 = (v26 + v37)
        let v39: Float64 = (v38 * Float64.fromBits(4602678819172646912u64))
        let v40: Float64 = (v39 * v6)
        let v41: Float64 = (v8 + v40)
        v8 = v41
        let v42: Float64 = (v9 + v6)
        v9 = v42
        v10 += 1
    }
    v8
}

func kernel169(a0: Float32, a1: Float32, limit: Int64, checkpoint: Checkpoint): Float32 {
    let v1: Float32 = Float32.fromBits(1254313984u32)
    let v2: Float32 = Float32.fromBits(781370587u32)
    let v3: Float32 = Float32.fromBits(1755193008u32)
    let v4: Float32 = Float32.fromBits(1036831949u32)
    let v5: Float32 = (Float32.fromBits(1103101952u32) * Float32.fromBits(1163984896u32))
    let v6: Float32 = v5
    let v7: Float32 = (v6 / v4)
    let v8: Float32 = v7
    let v9: Float32 = (Float32.fromBits(1137180672u32) * Float32.fromBits(1176256512u32))
    let v10: Float32 = (v9 + v1)
    let v11: Float32 = v10
    let v12: Float32 = Float32.fromBits(0u32)
    let v13: Float32 = Float32.fromBits(0u32)
    let v14: Float32 = (v2 * v3)
    let v15: Float32 = (v14 / v11)
    let v16: Float32 = Float32(unsafe { fpbench_sqrt(32i32, Float64(v15)) })
    let v17: Float32 = v16
    let v18: Float32 = (v17 / v11)
    let v19: Float32 = v18
    let v20: Float32 = v1
    let v21: Float32 = Float32.fromBits(0u32)
    let v22: Float32 = Float32.fromBits(0u32)
    let v23: Float32 = (v2 * v3)
    let v24: Float32 = (v23 / v1)
    let v25: Float32 = Float32(unsafe { fpbench_sqrt(32i32, Float64(v24)) })
    let v26: Float32 = v25
    let v27: Float32 = (v26 / v11)
    let v28: Float32 = v27
    let v29: Float32 = (Float32.fromBits(1066192077u32) * v28)
    let v30: Float32 = v29
    var v31: Float32 = Float32.fromBits(0u32)
    var v32: Float32 = Float32.fromBits(0u32)
    var v33: Float32 = Float32.fromBits(0u32)
    var v34: Float32 = Float32.fromBits(0u32)
    var v35: Float32 = Float32.fromBits(0u32)
    var v36: Float32 = Float32.fromBits(0u32)
    var v37: Float32 = Float32.fromBits(0u32)
    var v38: Float32 = Float32.fromBits(0u32)
    var v39: Float32 = Float32.fromBits(0u32)
    var v40: Float32 = Float32.fromBits(0u32)
    var v41: Float32 = Float32.fromBits(0u32)
    var v42: Float32 = Float32.fromBits(0u32)
    var v43: Float32 = Float32.fromBits(1065353216u32)
    var v44: Float32 = v11
    var v45: Float32 = v12
    var v46: Float32 = v13
    var v47: Float32 = v19
    var v48: Float32 = v20
    var v49: Float32 = v21
    var v50: Float32 = v22
    var v51: Float32 = v30
    var v52: Float32 = Float32.fromBits(0u32)
    var v53: Float32 = a0
    var v54: Int64 = 0i64
    while (true) {
        let v55: Bool = (v43 < Float32.fromBits(1240736768u32))
        if (!v55) { break }
        if (v54 == limit) {
            checkpoint.capped = true
            break
        }
        let v56: Float32 = (v52 + v4)
        v31 = v56
        let v57: Float32 = (a1 * v52)
        let v58: Float32 = (v53 - v57)
        v32 = v58
        let v59: Float32 = (v45 * v4)
        let v60: Float32 = (v59 + v44)
        v33 = v60
        let v61: Float32 = (v47 * v4)
        let v62: Float32 = (v61 + v46)
        v34 = v62
        let v63: Float32 = (v49 * v4)
        let v64: Float32 = (v63 + v48)
        v35 = v64
        let v65: Float32 = (v51 * v4)
        let v66: Float32 = (v65 + v50)
        v36 = v66
        let v67: Float32 = -v2
        let v68: Float32 = (v44 * v44)
        let v69: Float32 = (v3 / v68)
        let v70: Float32 = (v67 * v69)
        let v71: Float32 = (v70 * v4)
        let v72: Float32 = (v44 * v47)
        let v73: Float32 = (v47 * v4)
        let v74: Float32 = (v72 * v73)
        let v75: Float32 = (v71 + v74)
        v37 = v75
        let v76: Float32 = (v47 / v44)
        let v77: Float32 = (v45 * v76)
        let v78: Float32 = (Float32.fromBits(3221225472u32) * v77)
        let v79: Float32 = (v78 * v4)
        let v80: Float32 = (v79 + v47)
        v38 = v80
        let v81: Float32 = -v2
        let v82: Float32 = (v48 * v48)
        let v83: Float32 = (v3 / v82)
        let v84: Float32 = (v81 * v83)
        let v85: Float32 = (v84 * v4)
        let v86: Float32 = (v48 * v51)
        let v87: Float32 = (v51 * v4)
        let v88: Float32 = (v86 * v87)
        let v89: Float32 = (v85 + v88)
        let v90: Bool = (v53 > Float32.fromBits(0u32))
        var v91: Float32
        if (v90) {
            let v92: Float32 = (a1 * v49)
            let v93: Float32 = (a1 * v52)
            let v94: Float32 = (a0 - v93)
            let v95: Float32 = (v92 / v94)
            let v96: Float32 = (v95 * v4)
            v91 = v96
        }
        else {
            v91 = Float32.fromBits(0u32)
        }
        let v97: Float32 = (v91 + v49)
        let v98: Float32 = (v89 + v97)
        v39 = v98
        let v99: Float32 = (v51 / v48)
        let v100: Float32 = (v49 * v99)
        let v101: Float32 = (Float32.fromBits(3221225472u32) * v100)
        let v102: Float32 = (v101 * v4)
        let v103: Bool = (v53 > Float32.fromBits(0u32))
        var v104: Float32
        if (v103) {
            let v105: Float32 = (a1 * v52)
            let v106: Float32 = (a0 - v105)
            let v107: Float32 = (v51 / v106)
            let v108: Float32 = (v107 * v4)
            let v109: Float32 = (a1 * v108)
            v104 = v109
        }
        else {
            v104 = Float32.fromBits(0u32)
        }
        let v110: Float32 = (v104 + v51)
        let v111: Float32 = (v102 + v110)
        v40 = v111
        let v112: Float32 = Float32(unsafe { fpbench_cos(32i32, Float64(v34)) })
        let v113: Float32 = (v33 * v112)
        v41 = v113
        let v114: Float32 = Float32(unsafe { fpbench_sin(32i32, Float64(v34)) })
        let v115: Float32 = (v33 * v114)
        v42 = v115
        let v116: Float32 = (v43 + Float32.fromBits(1065353216u32))
        v43 = v116
        v44 = v33
        v45 = v37
        v46 = v34
        v47 = v38
        v48 = v35
        v49 = v39
        v50 = v36
        v51 = v40
        v52 = v31
        v53 = v32
        v54 += 1
    }
    v41
}

func kernel170(a0: Float32, a1: Float32, a2: Float32, a3: Float32, a4: Float32, a5: Float32, a6: Float32, a7: Float32, limit: Int64, checkpoint: Checkpoint): Float32 {
    let v1: Float32 = Float32.fromBits(590903210u32)
    var v2: Float32 = Float32.fromBits(0u32)
    var v3: Float32 = Float32.fromBits(0u32)
    var v4: Float32 = Float32.fromBits(0u32)
    var v5: Float32 = Float32.fromBits(0u32)
    var v6: Float32 = Float32.fromBits(0u32)
    var v7: Float32 = Float32.fromBits(1065353216u32)
    var v8: Float32 = Float32.fromBits(0u32)
    var v9: Float32 = Float32.fromBits(0u32)
    var v10: Float32 = Float32.fromBits(0u32)
    var v11: Float32 = Float32.fromBits(0u32)
    var v12: Int64 = 0i64
    while (true) {
        let v13: Bool = (v7 > v1)
        if (!v13) { break }
        if (v12 == limit) {
            checkpoint.capped = true
            break
        }
        let v14: Float32 = (a4 / a0)
        let v15: Float32 = (Float32.fromBits(1036831949u32) / a0)
        let v16: Float32 = (v15 * v9)
        let v17: Float32 = (v14 - v16)
        let v18: Float32 = (Float32.fromBits(1045220557u32) / a0)
        let v19: Float32 = (v18 * v10)
        let v20: Float32 = (v17 - v19)
        let v21: Float32 = (Float32.fromBits(1050253722u32) / a0)
        let v22: Float32 = (v21 * v11)
        let v23: Float32 = (v20 + v22)
        v2 = v23
        let v24: Float32 = (a5 / a1)
        let v25: Float32 = (Float32.fromBits(1050253722u32) / a1)
        let v26: Float32 = (v25 * v8)
        let v27: Float32 = (v24 - v26)
        let v28: Float32 = (Float32.fromBits(1036831949u32) / a1)
        let v29: Float32 = (v28 * v10)
        let v30: Float32 = (v27 + v29)
        let v31: Float32 = (Float32.fromBits(1045220557u32) / a1)
        let v32: Float32 = (v31 * v11)
        let v33: Float32 = (v30 - v32)
        v3 = v33
        let v34: Float32 = (a6 / a2)
        let v35: Float32 = (Float32.fromBits(1045220557u32) / a2)
        let v36: Float32 = (v35 * v8)
        let v37: Float32 = (v34 - v36)
        let v38: Float32 = (Float32.fromBits(1050253722u32) / a2)
        let v39: Float32 = (v38 * v9)
        let v40: Float32 = (v37 + v39)
        let v41: Float32 = (Float32.fromBits(1036831949u32) / a2)
        let v42: Float32 = (v41 * v11)
        let v43: Float32 = (v40 - v42)
        v4 = v43
        let v44: Float32 = (a7 / a3)
        let v45: Float32 = (Float32.fromBits(1036831949u32) / a3)
        let v46: Float32 = (v45 * v8)
        let v47: Float32 = (v44 + v46)
        let v48: Float32 = (Float32.fromBits(1045220557u32) / a3)
        let v49: Float32 = (v48 * v9)
        let v50: Float32 = (v47 - v49)
        let v51: Float32 = (Float32.fromBits(1050253722u32) / a3)
        let v52: Float32 = (v51 * v10)
        let v53: Float32 = (v50 - v52)
        v5 = v53
        let v54: Float32 = (v6 + Float32.fromBits(1065353216u32))
        v6 = v54
        let v55: Float32 = (v5 - v11)
        let v56: Float32 = Float32(unsafe { fpbench_fabs(32i32, Float64(v55)) })
        v7 = v56
        v8 = v2
        v9 = v3
        v10 = v4
        v11 = v5
        v12 += 1
    }
    v9
}

func kernel171(a0: Float32, limit: Int64, checkpoint: Checkpoint): Float32 {
    let v1: Float32 = Float32.fromBits(973279855u32)
    var v2: Float32 = Float32.fromBits(0u32)
    var v3: Float32 = Float32.fromBits(1065353216u32)
    var v4: Float32 = a0
    var v5: Float32 = Float32.fromBits(0u32)
    var v6: Int64 = 0i64
    while (true) {
        let v7: Bool = (v3 > v1)
        var v8: Bool = v7
        if (v8) {
            let v9: Bool = (v5 < Float32.fromBits(1203982336u32))
            v8 = v9
        }
        if (!v8) { break }
        if (v6 == limit) {
            checkpoint.capped = true
            break
        }
        let v10: Float32 = (v4 * v4)
        let v11: Float32 = (v4 * v4)
        let v12: Float32 = (v11 * v4)
        let v13: Float32 = (v10 * v12)
        let v14: Float32 = (Float32.fromBits(1092616192u32) * v4)
        let v15: Float32 = (v4 * v4)
        let v16: Float32 = (v15 * v4)
        let v17: Float32 = (v14 * v16)
        let v18: Float32 = (v13 - v17)
        let v19: Float32 = (Float32.fromBits(1109393408u32) * v4)
        let v20: Float32 = (v4 * v4)
        let v21: Float32 = (v19 * v20)
        let v22: Float32 = (v18 + v21)
        let v23: Float32 = (Float32.fromBits(1117782016u32) * v4)
        let v24: Float32 = (v23 * v4)
        let v25: Float32 = (v22 - v24)
        let v26: Float32 = (Float32.fromBits(1117782016u32) * v4)
        let v27: Float32 = (v25 + v26)
        let v28: Float32 = (v27 - Float32.fromBits(1107296256u32))
        let v29: Float32 = v28
        let v30: Float32 = (Float32.fromBits(1084227584u32) * v4)
        let v31: Float32 = (v4 * v4)
        let v32: Float32 = (v31 * v4)
        let v33: Float32 = (v30 * v32)
        let v34: Float32 = (Float32.fromBits(1109393408u32) * v4)
        let v35: Float32 = (v4 * v4)
        let v36: Float32 = (v34 * v35)
        let v37: Float32 = (v33 - v36)
        let v38: Float32 = (Float32.fromBits(1123024896u32) * v4)
        let v39: Float32 = (v38 * v4)
        let v40: Float32 = (v37 + v39)
        let v41: Float32 = (Float32.fromBits(1126170624u32) * v4)
        let v42: Float32 = (v40 - v41)
        let v43: Float32 = (v42 + Float32.fromBits(1117782016u32))
        let v44: Float32 = v43
        let v45: Float32 = (v29 / v44)
        let v46: Float32 = (v4 - v45)
        v2 = v46
        let v47: Float32 = (v4 - v2)
        let v48: Float32 = Float32(unsafe { fpbench_fabs(32i32, Float64(v47)) })
        v3 = v48
        v4 = v2
        let v49: Float32 = (v5 + Float32.fromBits(1065353216u32))
        v5 = v49
        v6 += 1
    }
    v4
}

func kernel172(a0: Float32, a1: Float32, a2: Float32, a3: Float32, a4: Float32, a5: Float32, a6: Float32, a7: Float32, a8: Float32, a9: Float32, a10: Float32, a11: Float32, a12: Float32, a13: Float32, a14: Float32, a15: Float32, a16: Float32, a17: Float32, a18: Float32, a19: Float32, limit: Int64, checkpoint: Checkpoint): Float32 {
    let v1: Float32 = Float32.fromBits(973279855u32)
    var v2: Float32 = Float32.fromBits(0u32)
    var v3: Float32 = Float32.fromBits(0u32)
    var v4: Float32 = Float32.fromBits(0u32)
    var v5: Float32 = Float32.fromBits(0u32)
    var v6: Float32 = Float32.fromBits(0u32)
    var v7: Float32 = a16
    var v8: Float32 = a17
    var v9: Float32 = a18
    var v10: Float32 = a19
    var v11: Float32 = Float32.fromBits(1065353216u32)
    var v12: Int64 = 0i64
    while (true) {
        let v13: Bool = (v11 > v1)
        if (!v13) { break }
        if (v12 == limit) {
            checkpoint.capped = true
            break
        }
        let v14: Float32 = (a0 * v7)
        let v15: Float32 = (a1 * v8)
        let v16: Float32 = (v14 + v15)
        let v17: Float32 = (a2 * v9)
        let v18: Float32 = (a3 * v10)
        let v19: Float32 = (v17 + v18)
        let v20: Float32 = (v16 + v19)
        v2 = v20
        let v21: Float32 = (a4 * v7)
        let v22: Float32 = (a5 * v8)
        let v23: Float32 = (v21 + v22)
        let v24: Float32 = (a6 * v9)
        let v25: Float32 = (a7 * v10)
        let v26: Float32 = (v24 + v25)
        let v27: Float32 = (v23 + v26)
        v3 = v27
        let v28: Float32 = (a8 * v7)
        let v29: Float32 = (a9 * v8)
        let v30: Float32 = (v28 + v29)
        let v31: Float32 = (a10 * v9)
        let v32: Float32 = (a11 * v10)
        let v33: Float32 = (v31 + v32)
        let v34: Float32 = (v30 + v33)
        v4 = v34
        let v35: Float32 = (a12 * v7)
        let v36: Float32 = (a13 * v8)
        let v37: Float32 = (v35 + v36)
        let v38: Float32 = (a14 * v9)
        let v39: Float32 = (a15 * v10)
        let v40: Float32 = (v38 + v39)
        let v41: Float32 = (v37 + v40)
        v5 = v41
        let v42: Float32 = (v6 + Float32.fromBits(1065353216u32))
        v6 = v42
        let v43: Float32 = (v2 / v5)
        v7 = v43
        let v44: Float32 = (v3 / v5)
        v8 = v44
        let v45: Float32 = (v4 / v5)
        v9 = v45
        v10 = Float32.fromBits(1065353216u32)
        let v46: Float32 = (Float32.fromBits(1065353216u32) - v7)
        let v47: Float32 = Float32(unsafe { fpbench_fabs(32i32, Float64(v46)) })
        v11 = v47
        v12 += 1
    }
    v7
}

func kernel173(a0: Float32, a1: Float32, a2: Float32, a3: Float32, a4: Float32, a5: Float32, a6: Float32, a7: Float32, a8: Float32, limit: Int64, checkpoint: Checkpoint): Float32 {
    let v1: Float32 = Float32.fromBits(916964780u32)
    var v2: Float32 = Float32.fromBits(0u32)
    var v3: Float32 = Float32.fromBits(0u32)
    var v4: Float32 = Float32.fromBits(0u32)
    var v5: Float32 = a6
    var v6: Float32 = a7
    var v7: Float32 = a8
    var v8: Float32 = Float32.fromBits(0u32)
    var v9: Float32 = Float32.fromBits(0u32)
    var v10: Float32 = Float32.fromBits(0u32)
    let v11: Float32 = (v5 * v5)
    let v12: Float32 = (v6 * v6)
    let v13: Float32 = (v11 + v12)
    let v14: Float32 = (v7 * v7)
    let v15: Float32 = (v13 + v14)
    var v16: Float32 = v15
    var v17: Float32 = Float32.fromBits(0u32)
    var v18: Float32 = Float32.fromBits(1092616192u32)
    var v19: Float32 = Float32.fromBits(1065353216u32)
    let v20: Float32 = Float32(unsafe { fpbench_sqrt(32i32, Float64(v16)) })
    var v21: Float32 = v20
    var v22: Int64 = 0i64
    while (true) {
        let v23: Bool = (v18 > v1)
        if (!v23) { break }
        if (v22 == limit) {
            checkpoint.capped = true
            break
        }
        let v24: Float32 = (a0 * v5)
        let v25: Float32 = (a3 * v6)
        let v26: Float32 = (v24 + v25)
        let v27: Float32 = (a6 * v7)
        let v28: Float32 = (v26 + v27)
        v2 = v28
        let v29: Float32 = (a1 * v5)
        let v30: Float32 = (a4 * v6)
        let v31: Float32 = (v29 + v30)
        let v32: Float32 = (a7 * v7)
        let v33: Float32 = (v31 + v32)
        v3 = v33
        let v34: Float32 = (a2 * v5)
        let v35: Float32 = (a5 * v6)
        let v36: Float32 = (v34 + v35)
        let v37: Float32 = (a8 * v7)
        let v38: Float32 = (v36 + v37)
        v4 = v38
        let v39: Float32 = (a0 * v2)
        let v40: Float32 = (a1 * v3)
        let v41: Float32 = (v39 + v40)
        let v42: Float32 = (a2 * v4)
        let v43: Float32 = (v41 + v42)
        let v44: Float32 = (v5 - v43)
        v5 = v44
        let v45: Float32 = (a3 * v2)
        let v46: Float32 = (a4 * v3)
        let v47: Float32 = (v45 + v46)
        let v48: Float32 = (a5 * v4)
        let v49: Float32 = (v47 + v48)
        let v50: Float32 = (v6 - v49)
        v6 = v50
        let v51: Float32 = (a6 * v2)
        let v52: Float32 = (a7 * v3)
        let v53: Float32 = (v51 + v52)
        let v54: Float32 = (a8 * v4)
        let v55: Float32 = (v53 + v54)
        let v56: Float32 = (v7 - v55)
        v7 = v56
        let v57: Float32 = (v8 + v2)
        v8 = v57
        let v58: Float32 = (v9 + v3)
        v9 = v58
        let v59: Float32 = (v10 + v4)
        v10 = v59
        let v60: Float32 = (v5 * v5)
        let v61: Float32 = (v6 * v6)
        let v62: Float32 = (v60 + v61)
        let v63: Float32 = (v7 * v7)
        let v64: Float32 = (v62 + v63)
        v16 = v64
        let v65: Float32 = Float32(unsafe { fpbench_sqrt(32i32, Float64(v16)) })
        v17 = v65
        let v66: Float32 = (v17 / v21)
        let v67: Float32 = (Float32.fromBits(1065353216u32) - v66)
        let v68: Float32 = Float32(unsafe { fpbench_fabs(32i32, Float64(v67)) })
        v18 = v68
        let v69: Float32 = (v19 + Float32.fromBits(1065353216u32))
        v19 = v69
        v21 = v17
        v22 += 1
    }
    v5
}

main(): Unit {
    let checkpoint0_8 = Checkpoint()
    let result0_8 = kernel0(Float64.fromBits(4604930618986332160u64), Float64.fromBits(4606056518893174784u64), Float64.fromBits(4602678819172646912u64), Float64.fromBits(4602678819172646912u64), 8, checkpoint0_8)
    println("apron/1,original" + ",8,0,64," + checkpoint0_8.status() + "," + result0_8[0].toBits().toString())
    println("apron/1,original" + ",8,1,64," + checkpoint0_8.status() + "," + result0_8[1].toBits().toString())
    let checkpoint0_2000000 = Checkpoint()
    let result0_2000000 = kernel0(Float64.fromBits(4604930618986332160u64), Float64.fromBits(4606056518893174784u64), Float64.fromBits(4602678819172646912u64), Float64.fromBits(4602678819172646912u64), 2000000, checkpoint0_2000000)
    println("apron/1,original" + ",2000000,0,64," + checkpoint0_2000000.status() + "," + result0_2000000[0].toBits().toString())
    println("apron/1,original" + ",2000000,1,64," + checkpoint0_2000000.status() + "," + result0_2000000[1].toBits().toString())
    let checkpoint1_8 = Checkpoint()
    let result1_8 = kernel1(Float64.fromBits(4602678819172646912u64), Float64.fromBits(4602678819172646912u64), 8, checkpoint1_8)
    println("apron/2,original" + ",8,0,64," + checkpoint1_8.status() + "," + result1_8[0].toBits().toString())
    println("apron/2,original" + ",8,1,64," + checkpoint1_8.status() + "," + result1_8[1].toBits().toString())
    let checkpoint1_2000000 = Checkpoint()
    let result1_2000000 = kernel1(Float64.fromBits(4602678819172646912u64), Float64.fromBits(4602678819172646912u64), 2000000, checkpoint1_2000000)
    println("apron/2,original" + ",2000000,0,64," + checkpoint1_2000000.status() + "," + result1_2000000[0].toBits().toString())
    println("apron/2,original" + ",2000000,1,64," + checkpoint1_2000000.status() + "," + result1_2000000[1].toBits().toString())
    let checkpoint2_8 = Checkpoint()
    let result2_8 = kernel2(Float64.fromBits(4602678819172646912u64), Float64.fromBits(4602678819172646912u64), 8, checkpoint2_8)
    println("apron/3,original" + ",8,0,64," + checkpoint2_8.status() + "," + result2_8.toBits().toString())
    let checkpoint2_2000000 = Checkpoint()
    let result2_2000000 = kernel2(Float64.fromBits(4602678819172646912u64), Float64.fromBits(4602678819172646912u64), 2000000, checkpoint2_2000000)
    println("apron/3,original" + ",2000000,0,64," + checkpoint2_2000000.status() + "," + result2_2000000.toBits().toString())
    let checkpoint3_8 = Checkpoint()
    let result3_8 = kernel3(Float64.fromBits(4602678819172646912u64), Float64.fromBits(13830554455654793216u64), 8, checkpoint3_8)
    println("apron/4,original" + ",8,0,64," + checkpoint3_8.status() + "," + result3_8[0].toBits().toString())
    println("apron/4,original" + ",8,1,64," + checkpoint3_8.status() + "," + result3_8[1].toBits().toString())
    let checkpoint3_2000000 = Checkpoint()
    let result3_2000000 = kernel3(Float64.fromBits(4602678819172646912u64), Float64.fromBits(13830554455654793216u64), 2000000, checkpoint3_2000000)
    println("apron/4,original" + ",2000000,0,64," + checkpoint3_2000000.status() + "," + result3_2000000[0].toBits().toString())
    println("apron/4,original" + ",2000000,1,64," + checkpoint3_2000000.status() + "," + result3_2000000[1].toBits().toString())
    let checkpoint4_8 = Checkpoint()
    let result4_8 = kernel4(Float64.fromBits(0u64), Float64.fromBits(0u64), 8, checkpoint4_8)
    println("apron/5,original" + ",8,0,64," + checkpoint4_8.status() + "," + result4_8[0].toBits().toString())
    println("apron/5,original" + ",8,1,64," + checkpoint4_8.status() + "," + result4_8[1].toBits().toString())
    let checkpoint4_2000000 = Checkpoint()
    let result4_2000000 = kernel4(Float64.fromBits(0u64), Float64.fromBits(0u64), 2000000, checkpoint4_2000000)
    println("apron/5,original" + ",2000000,0,64," + checkpoint4_2000000.status() + "," + result4_2000000[0].toBits().toString())
    println("apron/5,original" + ",2000000,1,64," + checkpoint4_2000000.status() + "," + result4_2000000[1].toBits().toString())
    let checkpoint5_8 = Checkpoint()
    let result5_8 = kernel5(Float64.fromBits(0u64), Float64.fromBits(0u64), 8, checkpoint5_8)
    println("apron/6,original" + ",8,0,64," + checkpoint5_8.status() + "," + result5_8[0].toBits().toString())
    println("apron/6,original" + ",8,1,64," + checkpoint5_8.status() + "," + result5_8[1].toBits().toString())
    let checkpoint5_2000000 = Checkpoint()
    let result5_2000000 = kernel5(Float64.fromBits(0u64), Float64.fromBits(0u64), 2000000, checkpoint5_2000000)
    println("apron/6,original" + ",2000000,0,64," + checkpoint5_2000000.status() + "," + result5_2000000[0].toBits().toString())
    println("apron/6,original" + ",2000000,1,64," + checkpoint5_2000000.status() + "," + result5_2000000[1].toBits().toString())
    let checkpoint6_8 = Checkpoint()
    let result6_8 = kernel6(Float64.fromBits(4632304060471443456u64), Float64.fromBits(4632304060471443456u64), 8, checkpoint6_8)
    println("daisy/1,original" + ",8,0,64," + checkpoint6_8.status() + "," + result6_8.toBits().toString())
    let checkpoint6_2000000 = Checkpoint()
    let result6_2000000 = kernel6(Float64.fromBits(4632304060471443456u64), Float64.fromBits(4632304060471443456u64), 2000000, checkpoint6_2000000)
    println("daisy/1,original" + ",2000000,0,64," + checkpoint6_2000000.status() + "," + result6_2000000.toBits().toString())
    let checkpoint7_8 = Checkpoint()
    let result7_8 = kernel7(Float64.fromBits(4632304060471443456u64), Float64.fromBits(4632304060471443456u64), 8, checkpoint7_8)
    println("daisy/2,original" + ",8,0,64," + checkpoint7_8.status() + "," + result7_8.toBits().toString())
    let checkpoint7_2000000 = Checkpoint()
    let result7_2000000 = kernel7(Float64.fromBits(4632304060471443456u64), Float64.fromBits(4632304060471443456u64), 2000000, checkpoint7_2000000)
    println("daisy/2,original" + ",2000000,0,64," + checkpoint7_2000000.status() + "," + result7_2000000.toBits().toString())
    let checkpoint8_8 = Checkpoint()
    let result8_8 = kernel8(Float64.fromBits(4617878467915022336u64), Float64.fromBits(4640537203540230144u64), 8, checkpoint8_8)
    println("daisy/3,original" + ",8,0,64," + checkpoint8_8.status() + "," + result8_8.toBits().toString())
    let checkpoint8_2000000 = Checkpoint()
    let result8_2000000 = kernel8(Float64.fromBits(4617878467915022336u64), Float64.fromBits(4640537203540230144u64), 2000000, checkpoint8_2000000)
    println("daisy/3,original" + ",2000000,0,64," + checkpoint8_2000000.status() + "," + result8_2000000.toBits().toString())
    let checkpoint9_8 = Checkpoint()
    let result9_8 = kernel9(Float64.fromBits(4617878467915022336u64), Float64.fromBits(4640537203540230144u64), 8, checkpoint9_8)
    println("daisy/4,original" + ",8,0,64," + checkpoint9_8.status() + "," + result9_8.toBits().toString())
    let checkpoint9_2000000 = Checkpoint()
    let result9_2000000 = kernel9(Float64.fromBits(4617878467915022336u64), Float64.fromBits(4640537203540230144u64), 2000000, checkpoint9_2000000)
    println("daisy/4,original" + ",2000000,0,64," + checkpoint9_2000000.status() + "," + result9_2000000.toBits().toString())
    let checkpoint10_8 = Checkpoint()
    let result10_8 = kernel10(Float64.fromBits(4639481672377565184u64), Float64.fromBits(4627870829588250624u64), Float64.fromBits(4632304060471443456u64), Float64.fromBits(4567911030049346683u64), Float64.fromBits(4619004367821864960u64), 8, checkpoint10_8)
    println("daisy/5,original" + ",8,0,64," + checkpoint10_8.status() + "," + result10_8.toBits().toString())
    let checkpoint10_2000000 = Checkpoint()
    let result10_2000000 = kernel10(Float64.fromBits(4639481672377565184u64), Float64.fromBits(4627870829588250624u64), Float64.fromBits(4632304060471443456u64), Float64.fromBits(4567911030049346683u64), Float64.fromBits(4619004367821864960u64), 2000000, checkpoint10_2000000)
    println("daisy/5,original" + ",2000000,0,64," + checkpoint10_2000000.status() + "," + result10_2000000.toBits().toString())
    let checkpoint11_8 = Checkpoint()
    let result11_8 = kernel11(Float64.fromBits(0u64), Float64.fromBits(0u64), Float64.fromBits(0u64), Float64.fromBits(0u64), Float64.fromBits(0u64), Float64.fromBits(0u64), Float64.fromBits(0u64), Float64.fromBits(0u64), Float64.fromBits(0u64), 8, checkpoint11_8)
    println("daisy/6,original" + ",8,0,64," + checkpoint11_8.status() + "," + result11_8.toBits().toString())
    let checkpoint11_2000000 = Checkpoint()
    let result11_2000000 = kernel11(Float64.fromBits(0u64), Float64.fromBits(0u64), Float64.fromBits(0u64), Float64.fromBits(0u64), Float64.fromBits(0u64), Float64.fromBits(0u64), Float64.fromBits(0u64), Float64.fromBits(0u64), Float64.fromBits(0u64), 2000000, checkpoint11_2000000)
    println("daisy/6,original" + ",2000000,0,64," + checkpoint11_2000000.status() + "," + result11_2000000.toBits().toString())
    let checkpoint12_8 = Checkpoint()
    let result12_8 = kernel12(Float64.fromBits(0u64), Float64.fromBits(0u64), Float64.fromBits(0u64), Float64.fromBits(0u64), Float64.fromBits(0u64), Float64.fromBits(0u64), Float64.fromBits(0u64), Float64.fromBits(0u64), Float64.fromBits(0u64), 8, checkpoint12_8)
    println("daisy/7,original" + ",8,0,64," + checkpoint12_8.status() + "," + result12_8.toBits().toString())
    let checkpoint12_2000000 = Checkpoint()
    let result12_2000000 = kernel12(Float64.fromBits(0u64), Float64.fromBits(0u64), Float64.fromBits(0u64), Float64.fromBits(0u64), Float64.fromBits(0u64), Float64.fromBits(0u64), Float64.fromBits(0u64), Float64.fromBits(0u64), Float64.fromBits(0u64), 2000000, checkpoint12_2000000)
    println("daisy/7,original" + ",2000000,0,64," + checkpoint12_2000000.status() + "," + result12_2000000.toBits().toString())
    let checkpoint13_8 = Checkpoint()
    let result13_8 = kernel13(Float32.fromBits(1140457472u32), 8, checkpoint13_8)
    println("fptaylor-extra/1,original" + ",8,0,32," + checkpoint13_8.status() + "," + result13_8.toBits().toString())
    let checkpoint13_2000000 = Checkpoint()
    let result13_2000000 = kernel13(Float32.fromBits(1140457472u32), 2000000, checkpoint13_2000000)
    println("fptaylor-extra/1,original" + ",2000000,0,32," + checkpoint13_2000000.status() + "," + result13_2000000.toBits().toString())
    let checkpoint14_8 = Checkpoint()
    let result14_8 = kernel14(Float64.fromBits(4617512775625279852u64), Float64.fromBits(4617512775625279852u64), Float64.fromBits(4617512775625279852u64), Float64.fromBits(4617512775625279852u64), Float64.fromBits(4617512775625279852u64), Float64.fromBits(4617512775625279852u64), 8, checkpoint14_8)
    println("fptaylor-extra/2,original" + ",8,0,64," + checkpoint14_8.status() + "," + result14_8.toBits().toString())
    let checkpoint14_2000000 = Checkpoint()
    let result14_2000000 = kernel14(Float64.fromBits(4617512775625279852u64), Float64.fromBits(4617512775625279852u64), Float64.fromBits(4617512775625279852u64), Float64.fromBits(4617512775625279852u64), Float64.fromBits(4617512775625279852u64), Float64.fromBits(4617512775625279852u64), 2000000, checkpoint14_2000000)
    println("fptaylor-extra/2,original" + ",2000000,0,64," + checkpoint14_2000000.status() + "," + result14_2000000.toBits().toString())
    let checkpoint15_8 = Checkpoint()
    let result15_8 = kernel15(Float64.fromBits(4617512775625279852u64), Float64.fromBits(4617512775625279852u64), Float64.fromBits(4617512775625279852u64), Float64.fromBits(4617512775625279852u64), Float64.fromBits(4617512775625279852u64), Float64.fromBits(4617512775625279852u64), 8, checkpoint15_8)
    println("fptaylor-extra/3,original" + ",8,0,64," + checkpoint15_8.status() + "," + result15_8.toBits().toString())
    let checkpoint15_2000000 = Checkpoint()
    let result15_2000000 = kernel15(Float64.fromBits(4617512775625279852u64), Float64.fromBits(4617512775625279852u64), Float64.fromBits(4617512775625279852u64), Float64.fromBits(4617512775625279852u64), Float64.fromBits(4617512775625279852u64), Float64.fromBits(4617512775625279852u64), 2000000, checkpoint15_2000000)
    println("fptaylor-extra/3,original" + ",2000000,0,64," + checkpoint15_2000000.status() + "," + result15_2000000.toBits().toString())
    let checkpoint16_8 = Checkpoint()
    let result16_8 = kernel16(Float64.fromBits(4647512505306841088u64), 8, checkpoint16_8)
    println("fptaylor-extra/4,original" + ",8,0,64," + checkpoint16_8.status() + "," + result16_8.toBits().toString())
    let checkpoint16_2000000 = Checkpoint()
    let result16_2000000 = kernel16(Float64.fromBits(4647512505306841088u64), 2000000, checkpoint16_2000000)
    println("fptaylor-extra/4,original" + ",2000000,0,64," + checkpoint16_2000000.status() + "," + result16_2000000.toBits().toString())
    let checkpoint17_8 = Checkpoint()
    let result17_8 = kernel17(Float64.fromBits(4598265291537823826u64), 8, checkpoint17_8)
    println("fptaylor-extra/5,original" + ",8,0,64," + checkpoint17_8.status() + "," + result17_8.toBits().toString())
    let checkpoint17_2000000 = Checkpoint()
    let result17_2000000 = kernel17(Float64.fromBits(4598265291537823826u64), 2000000, checkpoint17_2000000)
    println("fptaylor-extra/5,original" + ",2000000,0,64," + checkpoint17_2000000.status() + "," + result17_2000000.toBits().toString())
    let checkpoint18_8 = Checkpoint()
    let result18_8 = kernel18(Float32.fromBits(1048743772u32), 8, checkpoint18_8)
    println("fptaylor-extra/6,original" + ",8,0,32," + checkpoint18_8.status() + "," + result18_8.toBits().toString())
    let checkpoint18_2000000 = Checkpoint()
    let result18_2000000 = kernel18(Float32.fromBits(1048743772u32), 2000000, checkpoint18_2000000)
    println("fptaylor-extra/6,original" + ",2000000,0,32," + checkpoint18_2000000.status() + "," + result18_2000000.toBits().toString())
    let checkpoint19_8 = Checkpoint()
    let result19_8 = kernel19(Float64.fromBits(4610445769311256576u64), Float64.fromBits(4590364288941555712u64), 8, checkpoint19_8)
    println("fptaylor-extra/7,original" + ",8,0,64," + checkpoint19_8.status() + "," + result19_8.toBits().toString())
    let checkpoint19_2000000 = Checkpoint()
    let result19_2000000 = kernel19(Float64.fromBits(4610445769311256576u64), Float64.fromBits(4590364288941555712u64), 2000000, checkpoint19_2000000)
    println("fptaylor-extra/7,original" + ",2000000,0,64," + checkpoint19_2000000.status() + "," + result19_2000000.toBits().toString())
    let checkpoint20_8 = Checkpoint()
    let result20_8 = kernel20(Float64.fromBits(4598265291537823826u64), 8, checkpoint20_8)
    println("fptaylor-extra/8,original" + ",8,0,64," + checkpoint20_8.status() + "," + result20_8.toBits().toString())
    let checkpoint20_2000000 = Checkpoint()
    let result20_2000000 = kernel20(Float64.fromBits(4598265291537823826u64), 2000000, checkpoint20_2000000)
    println("fptaylor-extra/8,original" + ",2000000,0,64," + checkpoint20_2000000.status() + "," + result20_2000000.toBits().toString())
    let checkpoint21_8 = Checkpoint()
    let result21_8 = kernel21(Float32.fromBits(1075838976u32), Float32.fromBits(1075838976u32), 8, checkpoint21_8)
    println("fptaylor-extra/9,original" + ",8,0,32," + checkpoint21_8.status() + "," + result21_8.toBits().toString())
    let checkpoint21_2000000 = Checkpoint()
    let result21_2000000 = kernel21(Float32.fromBits(1075838976u32), Float32.fromBits(1075838976u32), 2000000, checkpoint21_2000000)
    println("fptaylor-extra/9,original" + ",2000000,0,32," + checkpoint21_2000000.status() + "," + result21_2000000.toBits().toString())
    let checkpoint22_8 = Checkpoint()
    let result22_8 = kernel22(Float64.fromBits(4632304060471443456u64), Float64.fromBits(4632304060471443456u64), 8, checkpoint22_8)
    println("fptaylor-extra/10,original" + ",8,0,64," + checkpoint22_8.status() + "," + result22_8.toBits().toString())
    let checkpoint22_2000000 = Checkpoint()
    let result22_2000000 = kernel22(Float64.fromBits(4632304060471443456u64), Float64.fromBits(4632304060471443456u64), 2000000, checkpoint22_2000000)
    println("fptaylor-extra/10,original" + ",2000000,0,64," + checkpoint22_2000000.status() + "," + result22_2000000.toBits().toString())
    let checkpoint23_8 = Checkpoint()
    let result23_8 = kernel23(Float32.fromBits(1112145920u32), Float32.fromBits(1112145920u32), 8, checkpoint23_8)
    println("fptaylor-extra/11,original" + ",8,0,32," + checkpoint23_8.status() + "," + result23_8.toBits().toString())
    let checkpoint23_2000000 = Checkpoint()
    let result23_2000000 = kernel23(Float32.fromBits(1112145920u32), Float32.fromBits(1112145920u32), 2000000, checkpoint23_2000000)
    println("fptaylor-extra/11,original" + ",2000000,0,32," + checkpoint23_2000000.status() + "," + result23_2000000.toBits().toString())
    let checkpoint24_8 = Checkpoint()
    let result24_8 = kernel24(Float64.fromBits(0u64), 8, checkpoint24_8)
    println("fptaylor-extra/12,original" + ",8,0,64," + checkpoint24_8.status() + "," + result24_8.toBits().toString())
    let checkpoint24_2000000 = Checkpoint()
    let result24_2000000 = kernel24(Float64.fromBits(0u64), 2000000, checkpoint24_2000000)
    println("fptaylor-extra/12,original" + ",2000000,0,64," + checkpoint24_2000000.status() + "," + result24_2000000.toBits().toString())
    let checkpoint25_8 = Checkpoint()
    let result25_8 = kernel25(Float64.fromBits(4609434218613702656u64), Float64.fromBits(4609434218613702656u64), Float64.fromBits(4609434218613702656u64), 8, checkpoint25_8)
    println("fptaylor-extra/13,original" + ",8,0,64," + checkpoint25_8.status() + "," + result25_8.toBits().toString())
    let checkpoint25_2000000 = Checkpoint()
    let result25_2000000 = kernel25(Float64.fromBits(4609434218613702656u64), Float64.fromBits(4609434218613702656u64), Float64.fromBits(4609434218613702656u64), 2000000, checkpoint25_2000000)
    println("fptaylor-extra/13,original" + ",2000000,0,64," + checkpoint25_2000000.status() + "," + result25_2000000.toBits().toString())
    let checkpoint26_8 = Checkpoint()
    let result26_8 = kernel26(Float64.fromBits(4647494913120796672u64), 8, checkpoint26_8)
    println("fptaylor-extra/14,original" + ",8,0,64," + checkpoint26_8.status() + "," + result26_8.toBits().toString())
    let checkpoint26_2000000 = Checkpoint()
    let result26_2000000 = kernel26(Float64.fromBits(4647494913120796672u64), 2000000, checkpoint26_2000000)
    println("fptaylor-extra/14,original" + ",2000000,0,64," + checkpoint26_2000000.status() + "," + result26_2000000.toBits().toString())
    let checkpoint27_8 = Checkpoint()
    let result27_8 = kernel27(Float64.fromBits(4609436470413516341u64), Float64.fromBits(4609436470413516341u64), 8, checkpoint27_8)
    println("fptaylor-extra/15,original" + ",8,0,64," + checkpoint27_8.status() + "," + result27_8.toBits().toString())
    let checkpoint27_2000000 = Checkpoint()
    let result27_2000000 = kernel27(Float64.fromBits(4609436470413516341u64), Float64.fromBits(4609436470413516341u64), 2000000, checkpoint27_2000000)
    println("fptaylor-extra/15,original" + ",2000000,0,64," + checkpoint27_2000000.status() + "," + result27_2000000.toBits().toString())
    let checkpoint28_8 = Checkpoint()
    let result28_8 = kernel28(Float32.fromBits(1084332442u32), Float32.fromBits(0u32), 8, checkpoint28_8)
    println("fptaylor-extra/16,original" + ",8,0,32," + checkpoint28_8.status() + "," + result28_8.toBits().toString())
    let checkpoint28_2000000 = Checkpoint()
    let result28_2000000 = kernel28(Float32.fromBits(1084332442u32), Float32.fromBits(0u32), 2000000, checkpoint28_2000000)
    println("fptaylor-extra/16,original" + ",2000000,0,32," + checkpoint28_2000000.status() + "," + result28_2000000.toBits().toString())
    let checkpoint29_8 = Checkpoint()
    let result29_8 = kernel29(Float32.fromBits(1084332442u32), Float32.fromBits(0u32), 8, checkpoint29_8)
    println("fptaylor-extra/17,original" + ",8,0,32," + checkpoint29_8.status() + "," + result29_8.toBits().toString())
    let checkpoint29_2000000 = Checkpoint()
    let result29_2000000 = kernel29(Float32.fromBits(1084332442u32), Float32.fromBits(0u32), 2000000, checkpoint29_2000000)
    println("fptaylor-extra/17,original" + ",2000000,0,32," + checkpoint29_2000000.status() + "," + result29_2000000.toBits().toString())
    let checkpoint30_8 = Checkpoint()
    let result30_8 = kernel30(Float64.fromBits(0u64), Float64.fromBits(0u64), 8, checkpoint30_8)
    println("fptaylor-extra/18,original" + ",8,0,64," + checkpoint30_8.status() + "," + result30_8.toBits().toString())
    let checkpoint30_2000000 = Checkpoint()
    let result30_2000000 = kernel30(Float64.fromBits(0u64), Float64.fromBits(0u64), 2000000, checkpoint30_2000000)
    println("fptaylor-extra/18,original" + ",2000000,0,64," + checkpoint30_2000000.status() + "," + result30_2000000.toBits().toString())
    let checkpoint31_8 = Checkpoint()
    let result31_8 = kernel31(Float64.fromBits(0u64), 8, checkpoint31_8)
    println("fptaylor-real2float/1,original" + ",8,0,64," + checkpoint31_8.status() + "," + result31_8.toBits().toString())
    let checkpoint31_2000000 = Checkpoint()
    let result31_2000000 = kernel31(Float64.fromBits(0u64), 2000000, checkpoint31_2000000)
    println("fptaylor-real2float/1,original" + ",2000000,0,64," + checkpoint31_2000000.status() + "," + result31_2000000.toBits().toString())
    let checkpoint32_8 = Checkpoint()
    let result32_8 = kernel32(Float64.fromBits(0u64), Float64.fromBits(4617315517961601024u64), Float64.fromBits(0u64), Float64.fromBits(0u64), 8, checkpoint32_8)
    println("fptaylor-real2float/2,original" + ",8,0,64," + checkpoint32_8.status() + "," + result32_8.toBits().toString())
    let checkpoint32_2000000 = Checkpoint()
    let result32_2000000 = kernel32(Float64.fromBits(0u64), Float64.fromBits(4617315517961601024u64), Float64.fromBits(0u64), Float64.fromBits(0u64), 2000000, checkpoint32_2000000)
    println("fptaylor-real2float/2,original" + ",2000000,0,64," + checkpoint32_2000000.status() + "," + result32_2000000.toBits().toString())
    let checkpoint33_8 = Checkpoint()
    let result33_8 = kernel33(Float64.fromBits(4596373779694328218u64), Float64.fromBits(4604930618986332160u64), Float64.fromBits(4609753056916591857u64), Float64.fromBits(13834250993678210289u64), 8, checkpoint33_8)
    println("fptaylor-real2float/3,original" + ",8,0,64," + checkpoint33_8.status() + "," + result33_8.toBits().toString())
    let checkpoint33_2000000 = Checkpoint()
    let result33_2000000 = kernel33(Float64.fromBits(4596373779694328218u64), Float64.fromBits(4604930618986332160u64), Float64.fromBits(4609753056916591857u64), Float64.fromBits(13834250993678210289u64), 2000000, checkpoint33_2000000)
    println("fptaylor-real2float/3,original" + ",2000000,0,64," + checkpoint33_2000000.status() + "," + result33_2000000.toBits().toString())
    let checkpoint34_8 = Checkpoint()
    let result34_8 = kernel34(Float64.fromBits(4611043903636766720u64), Float64.fromBits(4607375932846505984u64), Float64.fromBits(4607534262520905728u64), Float64.fromBits(4608167581218504704u64), Float64.fromBits(4600321466242695168u64), Float64.fromBits(4620592062612373504u64), 8, checkpoint34_8)
    println("fptaylor-real2float/4,original" + ",8,0,64," + checkpoint34_8.status() + "," + result34_8.toBits().toString())
    let checkpoint34_2000000 = Checkpoint()
    let result34_2000000 = kernel34(Float64.fromBits(4611043903636766720u64), Float64.fromBits(4607375932846505984u64), Float64.fromBits(4607534262520905728u64), Float64.fromBits(4608167581218504704u64), Float64.fromBits(4600321466242695168u64), Float64.fromBits(4620592062612373504u64), 2000000, checkpoint34_2000000)
    println("fptaylor-real2float/4,original" + ",2000000,0,64," + checkpoint34_2000000.status() + "," + result34_2000000.toBits().toString())
    let checkpoint35_8 = Checkpoint()
    let result35_8 = kernel35(Float64.fromBits(4608827288195170304u64), Float64.fromBits(4598245588289454080u64), 8, checkpoint35_8)
    println("fptaylor-real2float/5,original" + ",8,0,64," + checkpoint35_8.status() + "," + result35_8.toBits().toString())
    let checkpoint35_2000000 = Checkpoint()
    let result35_2000000 = kernel35(Float64.fromBits(4608827288195170304u64), Float64.fromBits(4598245588289454080u64), 2000000, checkpoint35_2000000)
    println("fptaylor-real2float/5,original" + ",2000000,0,64," + checkpoint35_2000000.status() + "," + result35_2000000.toBits().toString())
    let checkpoint36_8 = Checkpoint()
    let result36_8 = kernel36(Float64.fromBits(4603276953498157056u64), Float64.fromBits(4610423779078701056u64), 8, checkpoint36_8)
    println("fptaylor-real2float/6,original" + ",8,0,64," + checkpoint36_8.status() + "," + result36_8.toBits().toString())
    let checkpoint36_2000000 = Checkpoint()
    let result36_2000000 = kernel36(Float64.fromBits(4603276953498157056u64), Float64.fromBits(4610423779078701056u64), 2000000, checkpoint36_2000000)
    println("fptaylor-real2float/6,original" + ",2000000,0,64," + checkpoint36_2000000.status() + "," + result36_2000000.toBits().toString())
    let checkpoint37_8 = Checkpoint()
    let result37_8 = kernel37(Float64.fromBits(4602678819172646912u64), Float64.fromBits(4602678819172646912u64), Float64.fromBits(4602678819172646912u64), 8, checkpoint37_8)
    println("fptaylor-real2float/7,original" + ",8,0,64," + checkpoint37_8.status() + "," + result37_8.toBits().toString())
    let checkpoint37_2000000 = Checkpoint()
    let result37_2000000 = kernel37(Float64.fromBits(4602678819172646912u64), Float64.fromBits(4602678819172646912u64), Float64.fromBits(4602678819172646912u64), 2000000, checkpoint37_2000000)
    println("fptaylor-real2float/7,original" + ",2000000,0,64," + checkpoint37_2000000.status() + "," + result37_2000000.toBits().toString())
    let checkpoint38_8 = Checkpoint()
    let result38_8 = kernel38(Float64.fromBits(4602678819172646912u64), Float64.fromBits(4602678819172646912u64), Float64.fromBits(4602678819172646912u64), Float64.fromBits(4602678819172646912u64), Float64.fromBits(4602678819172646912u64), Float64.fromBits(4602678819172646912u64), 8, checkpoint38_8)
    println("fptaylor-real2float/8,original" + ",8,0,64," + checkpoint38_8.status() + "," + result38_8.toBits().toString())
    let checkpoint38_2000000 = Checkpoint()
    let result38_2000000 = kernel38(Float64.fromBits(4602678819172646912u64), Float64.fromBits(4602678819172646912u64), Float64.fromBits(4602678819172646912u64), Float64.fromBits(4602678819172646912u64), Float64.fromBits(4602678819172646912u64), Float64.fromBits(4602678819172646912u64), 2000000, checkpoint38_2000000)
    println("fptaylor-real2float/8,original" + ",2000000,0,64," + checkpoint38_2000000.status() + "," + result38_2000000.toBits().toString())
    let checkpoint39_8 = Checkpoint()
    let result39_8 = kernel39(Float64.fromBits(4617518179944832696u64), Float64.fromBits(4617518179944832696u64), Float64.fromBits(4617518179944832696u64), Float64.fromBits(4617518179944832696u64), Float64.fromBits(4617518179944832696u64), Float64.fromBits(4617518179944832696u64), 8, checkpoint39_8)
    println("fptaylor-real2float/9,original" + ",8,0,64," + checkpoint39_8.status() + "," + result39_8.toBits().toString())
    let checkpoint39_2000000 = Checkpoint()
    let result39_2000000 = kernel39(Float64.fromBits(4617518179944832696u64), Float64.fromBits(4617518179944832696u64), Float64.fromBits(4617518179944832696u64), Float64.fromBits(4617518179944832696u64), Float64.fromBits(4617518179944832696u64), Float64.fromBits(4617518179944832696u64), 2000000, checkpoint39_2000000)
    println("fptaylor-real2float/9,original" + ",2000000,0,64," + checkpoint39_2000000.status() + "," + result39_2000000.toBits().toString())
    let checkpoint40_8 = Checkpoint()
    let result40_8 = kernel40(Float64.fromBits(4617518179944832696u64), Float64.fromBits(4617518179944832696u64), Float64.fromBits(4617518179944832696u64), Float64.fromBits(4617518179944832696u64), 8, checkpoint40_8)
    println("fptaylor-real2float/10,original" + ",8,0,64," + checkpoint40_8.status() + "," + result40_8.toBits().toString())
    let checkpoint40_2000000 = Checkpoint()
    let result40_2000000 = kernel40(Float64.fromBits(4617518179944832696u64), Float64.fromBits(4617518179944832696u64), Float64.fromBits(4617518179944832696u64), Float64.fromBits(4617518179944832696u64), 2000000, checkpoint40_2000000)
    println("fptaylor-real2float/10,original" + ",2000000,0,64," + checkpoint40_2000000.status() + "," + result40_2000000.toBits().toString())
    let checkpoint41_8 = Checkpoint()
    let result41_8 = kernel41(Float64.fromBits(4617518179944832696u64), Float64.fromBits(4617518179944832696u64), Float64.fromBits(4617518179944832696u64), Float64.fromBits(4617518179944832696u64), Float64.fromBits(4617518179944832696u64), Float64.fromBits(4617518179944832696u64), 8, checkpoint41_8)
    println("fptaylor-real2float/11,original" + ",8,0,64," + checkpoint41_8.status() + "," + result41_8.toBits().toString())
    let checkpoint41_2000000 = Checkpoint()
    let result41_2000000 = kernel41(Float64.fromBits(4617518179944832696u64), Float64.fromBits(4617518179944832696u64), Float64.fromBits(4617518179944832696u64), Float64.fromBits(4617518179944832696u64), Float64.fromBits(4617518179944832696u64), Float64.fromBits(4617518179944832696u64), 2000000, checkpoint41_2000000)
    println("fptaylor-real2float/11,original" + ",2000000,0,64," + checkpoint41_2000000.status() + "," + result41_2000000.toBits().toString())
    let checkpoint42_8 = Checkpoint()
    let result42_8 = kernel42(Float64.fromBits(4647494913120796672u64), 8, checkpoint42_8)
    println("fptaylor-tests/1,original" + ",8,0,64," + checkpoint42_8.status() + "," + result42_8.toBits().toString())
    let checkpoint42_2000000 = Checkpoint()
    let result42_2000000 = kernel42(Float64.fromBits(4647494913120796672u64), 2000000, checkpoint42_2000000)
    println("fptaylor-tests/1,original" + ",2000000,0,64," + checkpoint42_2000000.status() + "," + result42_2000000.toBits().toString())
    let checkpoint43_8 = Checkpoint()
    let result43_8 = kernel43(Float64.fromBits(4609436470413516341u64), Float64.fromBits(4609436470413516341u64), 8, checkpoint43_8)
    println("fptaylor-tests/2,original" + ",8,0,64," + checkpoint43_8.status() + "," + result43_8.toBits().toString())
    let checkpoint43_2000000 = Checkpoint()
    let result43_2000000 = kernel43(Float64.fromBits(4609436470413516341u64), Float64.fromBits(4609436470413516341u64), 2000000, checkpoint43_2000000)
    println("fptaylor-tests/2,original" + ",2000000,0,64," + checkpoint43_2000000.status() + "," + result43_2000000.toBits().toString())
    let checkpoint44_8 = Checkpoint()
    let result44_8 = kernel44(Float32.fromBits(1069547520u32), Float32.fromBits(1069547520u32), Float32.fromBits(1069547520u32), 8, checkpoint44_8)
    println("fptaylor-tests/3,original" + ",8,0,32," + checkpoint44_8.status() + "," + result44_8.toBits().toString())
    let checkpoint44_2000000 = Checkpoint()
    let result44_2000000 = kernel44(Float32.fromBits(1069547520u32), Float32.fromBits(1069547520u32), Float32.fromBits(1069547520u32), 2000000, checkpoint44_2000000)
    println("fptaylor-tests/3,original" + ",2000000,0,32," + checkpoint44_2000000.status() + "," + result44_2000000.toBits().toString())
    let checkpoint45_8 = Checkpoint()
    let result45_8 = kernel45(Float64.fromBits(4609434218613702656u64), Float64.fromBits(4609434218613702656u64), Float64.fromBits(4609434218613702656u64), Float64.fromBits(4609434218613702656u64), Float64.fromBits(4609434218613702656u64), Float64.fromBits(4609434218613702656u64), Float64.fromBits(4609434218613702656u64), Float64.fromBits(4609434218613702656u64), 8, checkpoint45_8)
    println("fptaylor-tests/4,original" + ",8,0,64," + checkpoint45_8.status() + "," + result45_8.toBits().toString())
    let checkpoint45_2000000 = Checkpoint()
    let result45_2000000 = kernel45(Float64.fromBits(4609434218613702656u64), Float64.fromBits(4609434218613702656u64), Float64.fromBits(4609434218613702656u64), Float64.fromBits(4609434218613702656u64), Float64.fromBits(4609434218613702656u64), Float64.fromBits(4609434218613702656u64), Float64.fromBits(4609434218613702656u64), Float64.fromBits(4609434218613702656u64), 2000000, checkpoint45_2000000)
    println("fptaylor-tests/4,original" + ",2000000,0,64," + checkpoint45_2000000.status() + "," + result45_2000000.toBits().toString())
    let checkpoint46_8 = Checkpoint()
    let result46_8 = kernel46(Float64.fromBits(4602678819172646912u64), Float64.fromBits(13826501215990159770u64), 8, checkpoint46_8)
    println("fptaylor-tests/5,original" + ",8,0,64," + checkpoint46_8.status() + "," + result46_8.toBits().toString())
    let checkpoint46_2000000 = Checkpoint()
    let result46_2000000 = kernel46(Float64.fromBits(4602678819172646912u64), Float64.fromBits(13826501215990159770u64), 2000000, checkpoint46_2000000)
    println("fptaylor-tests/5,original" + ",2000000,0,64," + checkpoint46_2000000.status() + "," + result46_2000000.toBits().toString())
    let checkpoint47_8 = Checkpoint()
    let result47_8 = kernel47(Float64.fromBits(0u64), Float64.fromBits(0u64), Float64.fromBits(0u64), Float64.fromBits(4602678864208643186u64), Float64.fromBits(4602678864208643186u64), Float64.fromBits(4602678864208643186u64), Float64.fromBits(4602678864208643186u64), Float64.fromBits(4602678864208643186u64), Float64.fromBits(4602678864208643186u64), 8, checkpoint47_8)
    println("fptaylor-tests/6,original" + ",8,0,64," + checkpoint47_8.status() + "," + result47_8.toBits().toString())
    let checkpoint47_2000000 = Checkpoint()
    let result47_2000000 = kernel47(Float64.fromBits(0u64), Float64.fromBits(0u64), Float64.fromBits(0u64), Float64.fromBits(4602678864208643186u64), Float64.fromBits(4602678864208643186u64), Float64.fromBits(4602678864208643186u64), Float64.fromBits(4602678864208643186u64), Float64.fromBits(4602678864208643186u64), Float64.fromBits(4602678864208643186u64), 2000000, checkpoint47_2000000)
    println("fptaylor-tests/6,original" + ",2000000,0,64," + checkpoint47_2000000.status() + "," + result47_2000000.toBits().toString())
    let checkpoint48_8 = Checkpoint()
    let result48_8 = kernel48(Float64.fromBits(4609434241131700793u64), 8, checkpoint48_8)
    println("fptaylor-tests/7,original" + ",8,0,64," + checkpoint48_8.status() + "," + result48_8.toBits().toString())
    let checkpoint48_2000000 = Checkpoint()
    let result48_2000000 = kernel48(Float64.fromBits(4609434241131700793u64), 2000000, checkpoint48_2000000)
    println("fptaylor-tests/7,original" + ",2000000,0,64," + checkpoint48_2000000.status() + "," + result48_2000000.toBits().toString())
    let checkpoint49_8 = Checkpoint()
    let result49_8 = kernel49(Float64.fromBits(4609434241131700793u64), 8, checkpoint49_8)
    println("fptaylor-tests/8,original" + ",8,0,64," + checkpoint49_8.status() + "," + result49_8.toBits().toString())
    let checkpoint49_2000000 = Checkpoint()
    let result49_2000000 = kernel49(Float64.fromBits(4609434241131700793u64), 2000000, checkpoint49_2000000)
    println("fptaylor-tests/8,original" + ",2000000,0,64," + checkpoint49_2000000.status() + "," + result49_2000000.toBits().toString())
    let checkpoint50_8 = Checkpoint()
    let result50_8 = kernel50(Float32.fromBits(1056964608u32), Float32.fromBits(1056964608u32), Float32.fromBits(1056964608u32), Float32.fromBits(1056964608u32), 8, checkpoint50_8)
    println("fptaylor-tests/9,original" + ",8,0,32," + checkpoint50_8.status() + "," + result50_8.toBits().toString())
    let checkpoint50_2000000 = Checkpoint()
    let result50_2000000 = kernel50(Float32.fromBits(1056964608u32), Float32.fromBits(1056964608u32), Float32.fromBits(1056964608u32), Float32.fromBits(1056964608u32), 2000000, checkpoint50_2000000)
    println("fptaylor-tests/9,original" + ",2000000,0,32," + checkpoint50_2000000.status() + "," + result50_2000000.toBits().toString())
    let checkpoint51_8 = Checkpoint()
    let result51_8 = kernel51(Float32.fromBits(1056964608u32), Float32.fromBits(1056964608u32), Float32.fromBits(1056964608u32), Float32.fromBits(1056964608u32), 8, checkpoint51_8)
    println("fptaylor-tests/10,original" + ",8,0,32," + checkpoint51_8.status() + "," + result51_8.toBits().toString())
    let checkpoint51_2000000 = Checkpoint()
    let result51_2000000 = kernel51(Float32.fromBits(1056964608u32), Float32.fromBits(1056964608u32), Float32.fromBits(1056964608u32), Float32.fromBits(1056964608u32), 2000000, checkpoint51_2000000)
    println("fptaylor-tests/10,original" + ",2000000,0,32," + checkpoint51_2000000.status() + "," + result51_2000000.toBits().toString())
    let checkpoint52_8 = Checkpoint()
    let result52_8 = kernel52(Float64.fromBits(4607182418800017408u64), Float64.fromBits(4607182418800017408u64), Float64.fromBits(4607182418800017408u64), Float64.fromBits(4607182418800017408u64), 8, checkpoint52_8)
    println("graphics/1,original" + ",8,0,64," + checkpoint52_8.status() + "," + result52_8.toBits().toString())
    let checkpoint52_2000000 = Checkpoint()
    let result52_2000000 = kernel52(Float64.fromBits(4607182418800017408u64), Float64.fromBits(4607182418800017408u64), Float64.fromBits(4607182418800017408u64), Float64.fromBits(4607182418800017408u64), 2000000, checkpoint52_2000000)
    println("graphics/1,original" + ",2000000,0,64," + checkpoint52_2000000.status() + "," + result52_2000000.toBits().toString())
    let checkpoint53_8 = Checkpoint()
    let result53_8 = kernel53(Float64.fromBits(4607182418800017408u64), Float64.fromBits(4607182418800017408u64), Float64.fromBits(4607182418800017408u64), Float64.fromBits(4607182418800017408u64), 8, checkpoint53_8)
    println("graphics/1,alt1" + ",8,0,64," + checkpoint53_8.status() + "," + result53_8.toBits().toString())
    let checkpoint53_2000000 = Checkpoint()
    let result53_2000000 = kernel53(Float64.fromBits(4607182418800017408u64), Float64.fromBits(4607182418800017408u64), Float64.fromBits(4607182418800017408u64), Float64.fromBits(4607182418800017408u64), 2000000, checkpoint53_2000000)
    println("graphics/1,alt1" + ",2000000,0,64," + checkpoint53_2000000.status() + "," + result53_2000000.toBits().toString())
    let checkpoint54_8 = Checkpoint()
    let result54_8 = kernel54(Float64.fromBits(4607182418800017408u64), Float64.fromBits(4607182418800017408u64), Float64.fromBits(4607182418800017408u64), Float64.fromBits(4607182418800017408u64), 8, checkpoint54_8)
    println("graphics/1,alt2" + ",8,0,64," + checkpoint54_8.status() + "," + result54_8.toBits().toString())
    let checkpoint54_2000000 = Checkpoint()
    let result54_2000000 = kernel54(Float64.fromBits(4607182418800017408u64), Float64.fromBits(4607182418800017408u64), Float64.fromBits(4607182418800017408u64), Float64.fromBits(4607182418800017408u64), 2000000, checkpoint54_2000000)
    println("graphics/1,alt2" + ",2000000,0,64," + checkpoint54_2000000.status() + "," + result54_2000000.toBits().toString())
    let checkpoint55_8 = Checkpoint()
    let result55_8 = kernel55(Float64.fromBits(4611686018427387904u64), 8, checkpoint55_8)
    println("hamming-ch3/1,original" + ",8,0,64," + checkpoint55_8.status() + "," + result55_8.toBits().toString())
    let checkpoint55_2000000 = Checkpoint()
    let result55_2000000 = kernel55(Float64.fromBits(4611686018427387904u64), 2000000, checkpoint55_2000000)
    println("hamming-ch3/1,original" + ",2000000,0,64," + checkpoint55_2000000.status() + "," + result55_2000000.toBits().toString())
    let checkpoint56_8 = Checkpoint()
    let result56_8 = kernel56(Float64.fromBits(4607182418800017408u64), Float64.fromBits(4607182418800017408u64), 8, checkpoint56_8)
    println("hamming-ch3/2,original" + ",8,0,64," + checkpoint56_8.status() + "," + result56_8.toBits().toString())
    let checkpoint56_2000000 = Checkpoint()
    let result56_2000000 = kernel56(Float64.fromBits(4607182418800017408u64), Float64.fromBits(4607182418800017408u64), 2000000, checkpoint56_2000000)
    println("hamming-ch3/2,original" + ",2000000,0,64," + checkpoint56_2000000.status() + "," + result56_2000000.toBits().toString())
    let checkpoint57_8 = Checkpoint()
    let result57_8 = kernel57(Float64.fromBits(4607182418800017408u64), 8, checkpoint57_8)
    println("hamming-ch3/3,original" + ",8,0,64," + checkpoint57_8.status() + "," + result57_8.toBits().toString())
    let checkpoint57_2000000 = Checkpoint()
    let result57_2000000 = kernel57(Float64.fromBits(4607182418800017408u64), 2000000, checkpoint57_2000000)
    println("hamming-ch3/3,original" + ",2000000,0,64," + checkpoint57_2000000.status() + "," + result57_2000000.toBits().toString())
    let checkpoint58_8 = Checkpoint()
    let result58_8 = kernel58(Float64.fromBits(4607182418800017408u64), 8, checkpoint58_8)
    println("hamming-ch3/4,original" + ",8,0,64," + checkpoint58_8.status() + "," + result58_8.toBits().toString())
    let checkpoint58_2000000 = Checkpoint()
    let result58_2000000 = kernel58(Float64.fromBits(4607182418800017408u64), 2000000, checkpoint58_2000000)
    println("hamming-ch3/4,original" + ",2000000,0,64," + checkpoint58_2000000.status() + "," + result58_2000000.toBits().toString())
    let checkpoint59_8 = Checkpoint()
    let result59_8 = kernel59(Float64.fromBits(4611686018427387904u64), 8, checkpoint59_8)
    println("hamming-ch3/5,original" + ",8,0,64," + checkpoint59_8.status() + "," + result59_8.toBits().toString())
    let checkpoint59_2000000 = Checkpoint()
    let result59_2000000 = kernel59(Float64.fromBits(4611686018427387904u64), 2000000, checkpoint59_2000000)
    println("hamming-ch3/5,original" + ",2000000,0,64," + checkpoint59_2000000.status() + "," + result59_2000000.toBits().toString())
    let checkpoint60_8 = Checkpoint()
    let result60_8 = kernel60(Float64.fromBits(4607182418800017408u64), 8, checkpoint60_8)
    println("hamming-ch3/6,original" + ",8,0,64," + checkpoint60_8.status() + "," + result60_8.toBits().toString())
    let checkpoint60_2000000 = Checkpoint()
    let result60_2000000 = kernel60(Float64.fromBits(4607182418800017408u64), 2000000, checkpoint60_2000000)
    println("hamming-ch3/6,original" + ",2000000,0,64," + checkpoint60_2000000.status() + "," + result60_2000000.toBits().toString())
    let checkpoint61_8 = Checkpoint()
    let result61_8 = kernel61(Float64.fromBits(4607182418800017408u64), Float64.fromBits(4607182418800017408u64), 8, checkpoint61_8)
    println("hamming-ch3/7,original" + ",8,0,64," + checkpoint61_8.status() + "," + result61_8.toBits().toString())
    let checkpoint61_2000000 = Checkpoint()
    let result61_2000000 = kernel61(Float64.fromBits(4607182418800017408u64), Float64.fromBits(4607182418800017408u64), 2000000, checkpoint61_2000000)
    println("hamming-ch3/7,original" + ",2000000,0,64," + checkpoint61_2000000.status() + "," + result61_2000000.toBits().toString())
    let checkpoint62_8 = Checkpoint()
    let result62_8 = kernel62(Float64.fromBits(4607076865683750912u64), 8, checkpoint62_8)
    println("hamming-ch3/8,original" + ",8,0,64," + checkpoint62_8.status() + "," + result62_8.toBits().toString())
    let checkpoint62_2000000 = Checkpoint()
    let result62_2000000 = kernel62(Float64.fromBits(4607076865683750912u64), 2000000, checkpoint62_2000000)
    println("hamming-ch3/8,original" + ",2000000,0,64," + checkpoint62_2000000.status() + "," + result62_2000000.toBits().toString())
    let checkpoint63_8 = Checkpoint()
    let result63_8 = kernel63(Float64.fromBits(4611686018427387904u64), 8, checkpoint63_8)
    println("hamming-ch3/9,original" + ",8,0,64," + checkpoint63_8.status() + "," + result63_8.toBits().toString())
    let checkpoint63_2000000 = Checkpoint()
    let result63_2000000 = kernel63(Float64.fromBits(4611686018427387904u64), 2000000, checkpoint63_2000000)
    println("hamming-ch3/9,original" + ",2000000,0,64," + checkpoint63_2000000.status() + "," + result63_2000000.toBits().toString())
    let checkpoint64_8 = Checkpoint()
    let result64_8 = kernel64(Float64.fromBits(4607182418800017408u64), Float64.fromBits(4607182418800017408u64), 8, checkpoint64_8)
    println("hamming-ch3/10,original" + ",8,0,64," + checkpoint64_8.status() + "," + result64_8.toBits().toString())
    let checkpoint64_2000000 = Checkpoint()
    let result64_2000000 = kernel64(Float64.fromBits(4607182418800017408u64), Float64.fromBits(4607182418800017408u64), 2000000, checkpoint64_2000000)
    println("hamming-ch3/10,original" + ",2000000,0,64," + checkpoint64_2000000.status() + "," + result64_2000000.toBits().toString())
    let checkpoint65_8 = Checkpoint()
    let result65_8 = kernel65(Float64.fromBits(4611686018427387904u64), 8, checkpoint65_8)
    println("hamming-ch3/11,original" + ",8,0,64," + checkpoint65_8.status() + "," + result65_8.toBits().toString())
    let checkpoint65_2000000 = Checkpoint()
    let result65_2000000 = kernel65(Float64.fromBits(4611686018427387904u64), 2000000, checkpoint65_2000000)
    println("hamming-ch3/11,original" + ",2000000,0,64," + checkpoint65_2000000.status() + "," + result65_2000000.toBits().toString())
    let checkpoint66_8 = Checkpoint()
    let result66_8 = kernel66(Float64.fromBits(4607182418800017408u64), 8, checkpoint66_8)
    println("hamming-ch3/12,original" + ",8,0,64," + checkpoint66_8.status() + "," + result66_8.toBits().toString())
    let checkpoint66_2000000 = Checkpoint()
    let result66_2000000 = kernel66(Float64.fromBits(4607182418800017408u64), 2000000, checkpoint66_2000000)
    println("hamming-ch3/12,original" + ",2000000,0,64," + checkpoint66_2000000.status() + "," + result66_2000000.toBits().toString())
    let checkpoint67_8 = Checkpoint()
    let result67_8 = kernel67(Float64.fromBits(4611980687543631872u64), Float64.fromBits(4614909786520027136u64), Float64.fromBits(4607631019544150016u64), 8, checkpoint67_8)
    println("hamming-ch3/13,original" + ",8,0,64," + checkpoint67_8.status() + "," + result67_8.toBits().toString())
    let checkpoint67_2000000 = Checkpoint()
    let result67_2000000 = kernel67(Float64.fromBits(4611980687543631872u64), Float64.fromBits(4614909786520027136u64), Float64.fromBits(4607631019544150016u64), 2000000, checkpoint67_2000000)
    println("hamming-ch3/13,original" + ",2000000,0,64," + checkpoint67_2000000.status() + "," + result67_2000000.toBits().toString())
    let checkpoint68_8 = Checkpoint()
    let result68_8 = kernel68(Float64.fromBits(13820210250260676608u64), Float64.fromBits(13831680355561635840u64), Float64.fromBits(4613880643636428800u64), 8, checkpoint68_8)
    println("hamming-ch3/14,original" + ",8,0,64," + checkpoint68_8.status() + "," + result68_8.toBits().toString())
    let checkpoint68_2000000 = Checkpoint()
    let result68_2000000 = kernel68(Float64.fromBits(13820210250260676608u64), Float64.fromBits(13831680355561635840u64), Float64.fromBits(4613880643636428800u64), 2000000, checkpoint68_2000000)
    println("hamming-ch3/14,original" + ",2000000,0,64," + checkpoint68_2000000.status() + "," + result68_2000000.toBits().toString())
    let checkpoint69_8 = Checkpoint()
    let result69_8 = kernel69(Float64.fromBits(4607182418800017408u64), Float64.fromBits(4607182418800017408u64), Float64.fromBits(4607182418800017408u64), 8, checkpoint69_8)
    println("hamming-ch3/15,original" + ",8,0,64," + checkpoint69_8.status() + "," + result69_8.toBits().toString())
    let checkpoint69_2000000 = Checkpoint()
    let result69_2000000 = kernel69(Float64.fromBits(4607182418800017408u64), Float64.fromBits(4607182418800017408u64), Float64.fromBits(4607182418800017408u64), 2000000, checkpoint69_2000000)
    println("hamming-ch3/15,original" + ",2000000,0,64," + checkpoint69_2000000.status() + "," + result69_2000000.toBits().toString())
    let checkpoint70_8 = Checkpoint()
    let result70_8 = kernel70(Float64.fromBits(4607182418800017408u64), Float64.fromBits(4607182418800017408u64), Float64.fromBits(4607182418800017408u64), 8, checkpoint70_8)
    println("hamming-ch3/16,original" + ",8,0,64," + checkpoint70_8.status() + "," + result70_8.toBits().toString())
    let checkpoint70_2000000 = Checkpoint()
    let result70_2000000 = kernel70(Float64.fromBits(4607182418800017408u64), Float64.fromBits(4607182418800017408u64), Float64.fromBits(4607182418800017408u64), 2000000, checkpoint70_2000000)
    println("hamming-ch3/16,original" + ",2000000,0,64," + checkpoint70_2000000.status() + "," + result70_2000000.toBits().toString())
    let checkpoint71_8 = Checkpoint()
    let result71_8 = kernel71(Float64.fromBits(4607182418800017408u64), 8, checkpoint71_8)
    println("hamming-ch3/17,original" + ",8,0,64," + checkpoint71_8.status() + "," + result71_8.toBits().toString())
    let checkpoint71_2000000 = Checkpoint()
    let result71_2000000 = kernel71(Float64.fromBits(4607182418800017408u64), 2000000, checkpoint71_2000000)
    println("hamming-ch3/17,original" + ",2000000,0,64," + checkpoint71_2000000.status() + "," + result71_2000000.toBits().toString())
    let checkpoint72_8 = Checkpoint()
    let result72_8 = kernel72(Float64.fromBits(4611686018427387904u64), 8, checkpoint72_8)
    println("hamming-ch3/18,original" + ",8,0,64," + checkpoint72_8.status() + "," + result72_8.toBits().toString())
    let checkpoint72_2000000 = Checkpoint()
    let result72_2000000 = kernel72(Float64.fromBits(4611686018427387904u64), 2000000, checkpoint72_2000000)
    println("hamming-ch3/18,original" + ",2000000,0,64," + checkpoint72_2000000.status() + "," + result72_2000000.toBits().toString())
    let checkpoint73_8 = Checkpoint()
    let result73_8 = kernel73(Float64.fromBits(4607182418800017408u64), 8, checkpoint73_8)
    println("hamming-ch3/19,original" + ",8,0,64," + checkpoint73_8.status() + "," + result73_8.toBits().toString())
    let checkpoint73_2000000 = Checkpoint()
    let result73_2000000 = kernel73(Float64.fromBits(4607182418800017408u64), 2000000, checkpoint73_2000000)
    println("hamming-ch3/19,original" + ",2000000,0,64," + checkpoint73_2000000.status() + "," + result73_2000000.toBits().toString())
    let checkpoint74_8 = Checkpoint()
    let result74_8 = kernel74(Float64.fromBits(4598878906987053056u64), 8, checkpoint74_8)
    println("hamming-ch3/20,original" + ",8,0,64," + checkpoint74_8.status() + "," + result74_8.toBits().toString())
    let checkpoint74_2000000 = Checkpoint()
    let result74_2000000 = kernel74(Float64.fromBits(4598878906987053056u64), 2000000, checkpoint74_2000000)
    println("hamming-ch3/20,original" + ",2000000,0,64," + checkpoint74_2000000.status() + "," + result74_2000000.toBits().toString())
    let checkpoint75_8 = Checkpoint()
    let result75_8 = kernel75(Float64.fromBits(4607182418800017408u64), 8, checkpoint75_8)
    println("hamming-ch3/21,original" + ",8,0,64," + checkpoint75_8.status() + "," + result75_8.toBits().toString())
    let checkpoint75_2000000 = Checkpoint()
    let result75_2000000 = kernel75(Float64.fromBits(4607182418800017408u64), 2000000, checkpoint75_2000000)
    println("hamming-ch3/21,original" + ",2000000,0,64," + checkpoint75_2000000.status() + "," + result75_2000000.toBits().toString())
    let checkpoint76_8 = Checkpoint()
    let result76_8 = kernel76(Float64.fromBits(4607182418800017408u64), Float64.fromBits(4607182418800017408u64), Float64.fromBits(4607182418800017408u64), 8, checkpoint76_8)
    println("hamming-ch3/22,original" + ",8,0,64," + checkpoint76_8.status() + "," + result76_8.toBits().toString())
    let checkpoint76_2000000 = Checkpoint()
    let result76_2000000 = kernel76(Float64.fromBits(4607182418800017408u64), Float64.fromBits(4607182418800017408u64), Float64.fromBits(4607182418800017408u64), 2000000, checkpoint76_2000000)
    println("hamming-ch3/22,original" + ",2000000,0,64," + checkpoint76_2000000.status() + "," + result76_2000000.toBits().toString())
    let checkpoint77_8 = Checkpoint()
    let result77_8 = kernel77(Float64.fromBits(0u64), 8, checkpoint77_8)
    println("hamming-ch3/23,original" + ",8,0,64," + checkpoint77_8.status() + "," + result77_8.toBits().toString())
    let checkpoint77_2000000 = Checkpoint()
    let result77_2000000 = kernel77(Float64.fromBits(0u64), 2000000, checkpoint77_2000000)
    println("hamming-ch3/23,original" + ",2000000,0,64," + checkpoint77_2000000.status() + "," + result77_2000000.toBits().toString())
    let checkpoint78_8 = Checkpoint()
    let result78_8 = kernel78(Float64.fromBits(4607182418800017408u64), 8, checkpoint78_8)
    println("hamming-ch3/24,original" + ",8,0,64," + checkpoint78_8.status() + "," + result78_8.toBits().toString())
    let checkpoint78_2000000 = Checkpoint()
    let result78_2000000 = kernel78(Float64.fromBits(4607182418800017408u64), 2000000, checkpoint78_2000000)
    println("hamming-ch3/24,original" + ",2000000,0,64," + checkpoint78_2000000.status() + "," + result78_2000000.toBits().toString())
    let checkpoint79_8 = Checkpoint()
    let result79_8 = kernel79(Float64.fromBits(4607182418800017408u64), 8, checkpoint79_8)
    println("hamming-ch3/25,original" + ",8,0,64," + checkpoint79_8.status() + "," + result79_8.toBits().toString())
    let checkpoint79_2000000 = Checkpoint()
    let result79_2000000 = kernel79(Float64.fromBits(4607182418800017408u64), 2000000, checkpoint79_2000000)
    println("hamming-ch3/25,original" + ",2000000,0,64," + checkpoint79_2000000.status() + "," + result79_2000000.toBits().toString())
    let checkpoint80_8 = Checkpoint()
    let result80_8 = kernel80(Float64.fromBits(4611686018427387904u64), Float64.fromBits(4607182418800017408u64), 8, checkpoint80_8)
    println("hamming-ch3/26,original" + ",8,0,64," + checkpoint80_8.status() + "," + result80_8.toBits().toString())
    let checkpoint80_2000000 = Checkpoint()
    let result80_2000000 = kernel80(Float64.fromBits(4611686018427387904u64), Float64.fromBits(4607182418800017408u64), 2000000, checkpoint80_2000000)
    println("hamming-ch3/26,original" + ",2000000,0,64," + checkpoint80_2000000.status() + "," + result80_2000000.toBits().toString())
    let checkpoint81_8 = Checkpoint()
    let result81_8 = kernel81(Float64.fromBits(4607182418800017408u64), Float64.fromBits(4607182418800017408u64), 8, checkpoint81_8)
    println("hamming-ch3/27,original" + ",8,0,64," + checkpoint81_8.status() + "," + result81_8.toBits().toString())
    let checkpoint81_2000000 = Checkpoint()
    let result81_2000000 = kernel81(Float64.fromBits(4607182418800017408u64), Float64.fromBits(4607182418800017408u64), 2000000, checkpoint81_2000000)
    println("hamming-ch3/27,original" + ",2000000,0,64," + checkpoint81_2000000.status() + "," + result81_2000000.toBits().toString())
    let checkpoint82_8 = Checkpoint()
    let result82_8 = kernel82(Float64.fromBits(4607182418800017408u64), 8, checkpoint82_8)
    println("hamming-ch3/28,original" + ",8,0,64," + checkpoint82_8.status() + "," + result82_8.toBits().toString())
    let checkpoint82_2000000 = Checkpoint()
    let result82_2000000 = kernel82(Float64.fromBits(4607182418800017408u64), 2000000, checkpoint82_2000000)
    println("hamming-ch3/28,original" + ",2000000,0,64," + checkpoint82_2000000.status() + "," + result82_2000000.toBits().toString())
    let checkpoint83_8 = Checkpoint()
    let result83_8 = kernel83(Float64.fromBits(4607182418800017408u64), Float64.fromBits(4607182418800017408u64), 8, checkpoint83_8)
    println("herbie/1,original" + ",8,0,64," + checkpoint83_8.status() + "," + result83_8.toBits().toString())
    let checkpoint83_2000000 = Checkpoint()
    let result83_2000000 = kernel83(Float64.fromBits(4607182418800017408u64), Float64.fromBits(4607182418800017408u64), 2000000, checkpoint83_2000000)
    println("herbie/1,original" + ",2000000,0,64," + checkpoint83_2000000.status() + "," + result83_2000000.toBits().toString())
    let checkpoint84_8 = Checkpoint()
    let result84_8 = kernel84(Float64.fromBits(4607182418800017408u64), Float64.fromBits(4607182418800017408u64), 8, checkpoint84_8)
    println("herbie/2,original" + ",8,0,64," + checkpoint84_8.status() + "," + result84_8.toBits().toString())
    let checkpoint84_2000000 = Checkpoint()
    let result84_2000000 = kernel84(Float64.fromBits(4607182418800017408u64), Float64.fromBits(4607182418800017408u64), 2000000, checkpoint84_2000000)
    println("herbie/2,original" + ",2000000,0,64," + checkpoint84_2000000.status() + "," + result84_2000000.toBits().toString())
    let checkpoint85_8 = Checkpoint()
    let result85_8 = kernel85(Float64.fromBits(4611686018427387904u64), Float64.fromBits(4611686018427387904u64), Float64.fromBits(4607182418800017408u64), Float64.fromBits(4607182418800017408u64), 8, checkpoint85_8)
    println("herbie/3,original" + ",8,0,64," + checkpoint85_8.status() + "," + result85_8.toBits().toString())
    let checkpoint85_2000000 = Checkpoint()
    let result85_2000000 = kernel85(Float64.fromBits(4611686018427387904u64), Float64.fromBits(4611686018427387904u64), Float64.fromBits(4607182418800017408u64), Float64.fromBits(4607182418800017408u64), 2000000, checkpoint85_2000000)
    println("herbie/3,original" + ",2000000,0,64," + checkpoint85_2000000.status() + "," + result85_2000000.toBits().toString())
    let checkpoint86_8 = Checkpoint()
    let result86_8 = kernel86(Float64.fromBits(4649472978519630807u64), 8, checkpoint86_8)
    println("ml-frameworks/1,original" + ",8,0,64," + checkpoint86_8.status() + "," + result86_8.toBits().toString())
    let checkpoint86_2000000 = Checkpoint()
    let result86_2000000 = kernel86(Float64.fromBits(4649472978519630807u64), 2000000, checkpoint86_2000000)
    println("ml-frameworks/1,original" + ",2000000,0,64," + checkpoint86_2000000.status() + "," + result86_2000000.toBits().toString())
    let checkpoint87_8 = Checkpoint()
    let result87_8 = kernel87(Float64.fromBits(4649472978519630807u64), 8, checkpoint87_8)
    println("ml-frameworks/1,alt1" + ",8,0,64," + checkpoint87_8.status() + "," + result87_8.toBits().toString())
    let checkpoint87_2000000 = Checkpoint()
    let result87_2000000 = kernel87(Float64.fromBits(4649472978519630807u64), 2000000, checkpoint87_2000000)
    println("ml-frameworks/1,alt1" + ",2000000,0,64," + checkpoint87_2000000.status() + "," + result87_2000000.toBits().toString())
    let checkpoint88_8 = Checkpoint()
    let result88_8 = kernel88(Float32.fromBits(1118970184u32), 8, checkpoint88_8)
    println("ml-frameworks/2,original" + ",8,0,32," + checkpoint88_8.status() + "," + result88_8.toBits().toString())
    let checkpoint88_2000000 = Checkpoint()
    let result88_2000000 = kernel88(Float32.fromBits(1118970184u32), 2000000, checkpoint88_2000000)
    println("ml-frameworks/2,original" + ",2000000,0,32," + checkpoint88_2000000.status() + "," + result88_2000000.toBits().toString())
    let checkpoint89_8 = Checkpoint()
    let result89_8 = kernel89(Float32.fromBits(1118970184u32), 8, checkpoint89_8)
    println("ml-frameworks/2,alt1" + ",8,0,32," + checkpoint89_8.status() + "," + result89_8.toBits().toString())
    let checkpoint89_2000000 = Checkpoint()
    let result89_2000000 = kernel89(Float32.fromBits(1118970184u32), 2000000, checkpoint89_2000000)
    println("ml-frameworks/2,alt1" + ",2000000,0,32," + checkpoint89_2000000.status() + "," + result89_2000000.toBits().toString())
    let checkpoint90_8 = Checkpoint()
    let result90_8 = kernel90(Float64.fromBits(4649966571279572009u64), 8, checkpoint90_8)
    println("ml-frameworks/3,original" + ",8,0,64," + checkpoint90_8.status() + "," + result90_8.toBits().toString())
    let checkpoint90_2000000 = Checkpoint()
    let result90_2000000 = kernel90(Float64.fromBits(4649966571279572009u64), 2000000, checkpoint90_2000000)
    println("ml-frameworks/3,original" + ",2000000,0,64," + checkpoint90_2000000.status() + "," + result90_2000000.toBits().toString())
    let checkpoint91_8 = Checkpoint()
    let result91_8 = kernel91(Float64.fromBits(4649966571279572009u64), 8, checkpoint91_8)
    println("ml-frameworks/3,alt1" + ",8,0,64," + checkpoint91_8.status() + "," + result91_8.toBits().toString())
    let checkpoint91_2000000 = Checkpoint()
    let result91_2000000 = kernel91(Float64.fromBits(4649966571279572009u64), 2000000, checkpoint91_2000000)
    println("ml-frameworks/3,alt1" + ",2000000,0,64," + checkpoint91_2000000.status() + "," + result91_2000000.toBits().toString())
    let checkpoint92_8 = Checkpoint()
    let result92_8 = kernel92(Float32.fromBits(1110441984u32), 8, checkpoint92_8)
    println("ml-frameworks/4,original" + ",8,0,32," + checkpoint92_8.status() + "," + result92_8.toBits().toString())
    let checkpoint92_2000000 = Checkpoint()
    let result92_2000000 = kernel92(Float32.fromBits(1110441984u32), 2000000, checkpoint92_2000000)
    println("ml-frameworks/4,original" + ",2000000,0,32," + checkpoint92_2000000.status() + "," + result92_2000000.toBits().toString())
    let checkpoint93_8 = Checkpoint()
    let result93_8 = kernel93(Float32.fromBits(1110441984u32), 8, checkpoint93_8)
    println("ml-frameworks/4,alt1" + ",8,0,32," + checkpoint93_8.status() + "," + result93_8.toBits().toString())
    let checkpoint93_2000000 = Checkpoint()
    let result93_2000000 = kernel93(Float32.fromBits(1110441984u32), 2000000, checkpoint93_2000000)
    println("ml-frameworks/4,alt1" + ",2000000,0,32," + checkpoint93_2000000.status() + "," + result93_2000000.toBits().toString())
    let checkpoint94_8 = Checkpoint()
    let result94_8 = kernel94(Float32.fromBits(0u32), Float32.fromBits(0u32), Float32.fromBits(0u32), 8, checkpoint94_8)
    println("ml-frameworks/5,original" + ",8,0,32," + checkpoint94_8.status() + "," + result94_8.toBits().toString())
    let checkpoint94_2000000 = Checkpoint()
    let result94_2000000 = kernel94(Float32.fromBits(0u32), Float32.fromBits(0u32), Float32.fromBits(0u32), 2000000, checkpoint94_2000000)
    println("ml-frameworks/5,original" + ",2000000,0,32," + checkpoint94_2000000.status() + "," + result94_2000000.toBits().toString())
    let checkpoint95_8 = Checkpoint()
    let result95_8 = kernel95(Float32.fromBits(0u32), Float32.fromBits(0u32), Float32.fromBits(0u32), 8, checkpoint95_8)
    println("ml-frameworks/5,alt1" + ",8,0,32," + checkpoint95_8.status() + "," + result95_8.toBits().toString())
    let checkpoint95_2000000 = Checkpoint()
    let result95_2000000 = kernel95(Float32.fromBits(0u32), Float32.fromBits(0u32), Float32.fromBits(0u32), 2000000, checkpoint95_2000000)
    println("ml-frameworks/5,alt1" + ",2000000,0,32," + checkpoint95_2000000.status() + "," + result95_2000000.toBits().toString())
    let checkpoint96_8 = Checkpoint()
    let result96_8 = kernel96(Float32.fromBits(0u32), Float32.fromBits(0u32), 8, checkpoint96_8)
    println("ml-frameworks/6,original" + ",8,0,32," + checkpoint96_8.status() + "," + result96_8.toBits().toString())
    let checkpoint96_2000000 = Checkpoint()
    let result96_2000000 = kernel96(Float32.fromBits(0u32), Float32.fromBits(0u32), 2000000, checkpoint96_2000000)
    println("ml-frameworks/6,original" + ",2000000,0,32," + checkpoint96_2000000.status() + "," + result96_2000000.toBits().toString())
    let checkpoint97_8 = Checkpoint()
    let result97_8 = kernel97(Float32.fromBits(0u32), Float32.fromBits(0u32), 8, checkpoint97_8)
    println("ml-frameworks/6,alt1" + ",8,0,32," + checkpoint97_8.status() + "," + result97_8.toBits().toString())
    let checkpoint97_2000000 = Checkpoint()
    let result97_2000000 = kernel97(Float32.fromBits(0u32), Float32.fromBits(0u32), 2000000, checkpoint97_2000000)
    println("ml-frameworks/6,alt1" + ",2000000,0,32," + checkpoint97_2000000.status() + "," + result97_2000000.toBits().toString())
    let checkpoint98_8 = Checkpoint()
    let result98_8 = kernel98(Float32.fromBits(1174237904u32), Float32.fromBits(1174227904u32), 8, checkpoint98_8)
    println("ml-frameworks/7,original" + ",8,0,32," + checkpoint98_8.status() + "," + result98_8.toBits().toString())
    let checkpoint98_2000000 = Checkpoint()
    let result98_2000000 = kernel98(Float32.fromBits(1174237904u32), Float32.fromBits(1174227904u32), 2000000, checkpoint98_2000000)
    println("ml-frameworks/7,original" + ",2000000,0,32," + checkpoint98_2000000.status() + "," + result98_2000000.toBits().toString())
    let checkpoint99_8 = Checkpoint()
    let result99_8 = kernel99(Float32.fromBits(1174237904u32), Float32.fromBits(1174227904u32), 8, checkpoint99_8)
    println("ml-frameworks/7,alt1" + ",8,0,32," + checkpoint99_8.status() + "," + result99_8.toBits().toString())
    let checkpoint99_2000000 = Checkpoint()
    let result99_2000000 = kernel99(Float32.fromBits(1174237904u32), Float32.fromBits(1174227904u32), 2000000, checkpoint99_2000000)
    println("ml-frameworks/7,alt1" + ",2000000,0,32," + checkpoint99_2000000.status() + "," + result99_2000000.toBits().toString())
    let checkpoint100_8 = Checkpoint()
    let result100_8 = kernel100(Float32.fromBits(3265839104u32), 8, checkpoint100_8)
    println("ml-frameworks/8,original" + ",8,0,32," + checkpoint100_8.status() + "," + result100_8.toBits().toString())
    let checkpoint100_2000000 = Checkpoint()
    let result100_2000000 = kernel100(Float32.fromBits(3265839104u32), 2000000, checkpoint100_2000000)
    println("ml-frameworks/8,original" + ",2000000,0,32," + checkpoint100_2000000.status() + "," + result100_2000000.toBits().toString())
    let checkpoint101_8 = Checkpoint()
    let result101_8 = kernel101(Float32.fromBits(3265839104u32), 8, checkpoint101_8)
    println("ml-frameworks/8,alt1" + ",8,0,32," + checkpoint101_8.status() + "," + result101_8.toBits().toString())
    let checkpoint101_2000000 = Checkpoint()
    let result101_2000000 = kernel101(Float32.fromBits(3265839104u32), 2000000, checkpoint101_2000000)
    println("ml-frameworks/8,alt1" + ",2000000,0,32," + checkpoint101_2000000.status() + "," + result101_2000000.toBits().toString())
    let checkpoint102_8 = Checkpoint()
    let result102_8 = kernel102(Float32.fromBits(3265839104u32), 8, checkpoint102_8)
    println("ml-frameworks/8,alt2" + ",8,0,32," + checkpoint102_8.status() + "," + result102_8.toBits().toString())
    let checkpoint102_2000000 = Checkpoint()
    let result102_2000000 = kernel102(Float32.fromBits(3265839104u32), 2000000, checkpoint102_2000000)
    println("ml-frameworks/8,alt2" + ",2000000,0,32," + checkpoint102_2000000.status() + "," + result102_2000000.toBits().toString())
    let checkpoint103_8 = Checkpoint()
    let result103_8 = kernel103(Float32.fromBits(1119617024u32), 8, checkpoint103_8)
    println("ml-frameworks/9,original" + ",8,0,32," + checkpoint103_8.status() + "," + result103_8.toBits().toString())
    let checkpoint103_2000000 = Checkpoint()
    let result103_2000000 = kernel103(Float32.fromBits(1119617024u32), 2000000, checkpoint103_2000000)
    println("ml-frameworks/9,original" + ",2000000,0,32," + checkpoint103_2000000.status() + "," + result103_2000000.toBits().toString())
    let checkpoint104_8 = Checkpoint()
    let result104_8 = kernel104(Float32.fromBits(1119617024u32), 8, checkpoint104_8)
    println("ml-frameworks/9,alt1" + ",8,0,32," + checkpoint104_8.status() + "," + result104_8.toBits().toString())
    let checkpoint104_2000000 = Checkpoint()
    let result104_2000000 = kernel104(Float32.fromBits(1119617024u32), 2000000, checkpoint104_2000000)
    println("ml-frameworks/9,alt1" + ",2000000,0,32," + checkpoint104_2000000.status() + "," + result104_2000000.toBits().toString())
    let checkpoint105_8 = Checkpoint()
    let result105_8 = kernel105(Float32.fromBits(1110018048u32), 8, checkpoint105_8)
    println("ml-frameworks/10,original" + ",8,0,32," + checkpoint105_8.status() + "," + result105_8.toBits().toString())
    let checkpoint105_2000000 = Checkpoint()
    let result105_2000000 = kernel105(Float32.fromBits(1110018048u32), 2000000, checkpoint105_2000000)
    println("ml-frameworks/10,original" + ",2000000,0,32," + checkpoint105_2000000.status() + "," + result105_2000000.toBits().toString())
    let checkpoint106_8 = Checkpoint()
    let result106_8 = kernel106(Float32.fromBits(1110018048u32), 8, checkpoint106_8)
    println("ml-frameworks/10,alt1" + ",8,0,32," + checkpoint106_8.status() + "," + result106_8.toBits().toString())
    let checkpoint106_2000000 = Checkpoint()
    let result106_2000000 = kernel106(Float32.fromBits(1110018048u32), 2000000, checkpoint106_2000000)
    println("ml-frameworks/10,alt1" + ",2000000,0,32," + checkpoint106_2000000.status() + "," + result106_2000000.toBits().toString())
    let checkpoint107_8 = Checkpoint()
    let result107_8 = kernel107(Float32.fromBits(1099660288u32), Float32.fromBits(1105827840u32), Float32.fromBits(1110786048u32), 8, checkpoint107_8)
    println("ml-frameworks/11,original" + ",8,0,32," + checkpoint107_8.status() + "," + result107_8.toBits().toString())
    let checkpoint107_2000000 = Checkpoint()
    let result107_2000000 = kernel107(Float32.fromBits(1099660288u32), Float32.fromBits(1105827840u32), Float32.fromBits(1110786048u32), 2000000, checkpoint107_2000000)
    println("ml-frameworks/11,original" + ",2000000,0,32," + checkpoint107_2000000.status() + "," + result107_2000000.toBits().toString())
    let checkpoint108_8 = Checkpoint()
    let result108_8 = kernel108(Float32.fromBits(1099660288u32), Float32.fromBits(1105827840u32), Float32.fromBits(1110786048u32), 8, checkpoint108_8)
    println("ml-frameworks/11,alt1" + ",8,0,32," + checkpoint108_8.status() + "," + result108_8.toBits().toString())
    let checkpoint108_2000000 = Checkpoint()
    let result108_2000000 = kernel108(Float32.fromBits(1099660288u32), Float32.fromBits(1105827840u32), Float32.fromBits(1110786048u32), 2000000, checkpoint108_2000000)
    println("ml-frameworks/11,alt1" + ",2000000,0,32," + checkpoint108_2000000.status() + "," + result108_2000000.toBits().toString())
    let checkpoint109_8 = Checkpoint()
    let result109_8 = kernel109(Float32.fromBits(3190816768u32), 8, checkpoint109_8)
    println("ml-frameworks/12,original" + ",8,0,32," + checkpoint109_8.status() + "," + result109_8.toBits().toString())
    let checkpoint109_2000000 = Checkpoint()
    let result109_2000000 = kernel109(Float32.fromBits(3190816768u32), 2000000, checkpoint109_2000000)
    println("ml-frameworks/12,original" + ",2000000,0,32," + checkpoint109_2000000.status() + "," + result109_2000000.toBits().toString())
    let checkpoint110_8 = Checkpoint()
    let result110_8 = kernel110(Float32.fromBits(3190816768u32), 8, checkpoint110_8)
    println("ml-frameworks/12,alt1" + ",8,0,32," + checkpoint110_8.status() + "," + result110_8.toBits().toString())
    let checkpoint110_2000000 = Checkpoint()
    let result110_2000000 = kernel110(Float32.fromBits(3190816768u32), 2000000, checkpoint110_2000000)
    println("ml-frameworks/12,alt1" + ",2000000,0,32," + checkpoint110_2000000.status() + "," + result110_2000000.toBits().toString())
    let checkpoint111_8 = Checkpoint()
    let result111_8 = kernel111(Float32.fromBits(3190816768u32), 8, checkpoint111_8)
    println("ml-frameworks/12,alt2" + ",8,0,32," + checkpoint111_8.status() + "," + result111_8.toBits().toString())
    let checkpoint111_2000000 = Checkpoint()
    let result111_2000000 = kernel111(Float32.fromBits(3190816768u32), 2000000, checkpoint111_2000000)
    println("ml-frameworks/12,alt2" + ",2000000,0,32," + checkpoint111_2000000.status() + "," + result111_2000000.toBits().toString())
    let checkpoint112_8 = Checkpoint()
    let result112_8 = kernel112(Float32.fromBits(3260809216u32), 8, checkpoint112_8)
    println("ml-frameworks/13,original" + ",8,0,32," + checkpoint112_8.status() + "," + result112_8.toBits().toString())
    let checkpoint112_2000000 = Checkpoint()
    let result112_2000000 = kernel112(Float32.fromBits(3260809216u32), 2000000, checkpoint112_2000000)
    println("ml-frameworks/13,original" + ",2000000,0,32," + checkpoint112_2000000.status() + "," + result112_2000000.toBits().toString())
    let checkpoint113_8 = Checkpoint()
    let result113_8 = kernel113(Float32.fromBits(3260809216u32), 8, checkpoint113_8)
    println("ml-frameworks/13,alt1" + ",8,0,32," + checkpoint113_8.status() + "," + result113_8.toBits().toString())
    let checkpoint113_2000000 = Checkpoint()
    let result113_2000000 = kernel113(Float32.fromBits(3260809216u32), 2000000, checkpoint113_2000000)
    println("ml-frameworks/13,alt1" + ",2000000,0,32," + checkpoint113_2000000.status() + "," + result113_2000000.toBits().toString())
    let checkpoint114_8 = Checkpoint()
    let result114_8 = kernel114(Float32.fromBits(1120403456u32), Float32.fromBits(1120403456u32), Float32.fromBits(1120403456u32), Float32.fromBits(1120403456u32), 8, checkpoint114_8)
    println("ml-frameworks/14,original" + ",8,0,32," + checkpoint114_8.status() + "," + result114_8.toBits().toString())
    let checkpoint114_2000000 = Checkpoint()
    let result114_2000000 = kernel114(Float32.fromBits(1120403456u32), Float32.fromBits(1120403456u32), Float32.fromBits(1120403456u32), Float32.fromBits(1120403456u32), 2000000, checkpoint114_2000000)
    println("ml-frameworks/14,original" + ",2000000,0,32," + checkpoint114_2000000.status() + "," + result114_2000000.toBits().toString())
    let checkpoint115_8 = Checkpoint()
    let result115_8 = kernel115(Float32.fromBits(1120403456u32), Float32.fromBits(1120403456u32), Float32.fromBits(1120403456u32), Float32.fromBits(1120403456u32), 8, checkpoint115_8)
    println("ml-frameworks/14,alt1" + ",8,0,32," + checkpoint115_8.status() + "," + result115_8.toBits().toString())
    let checkpoint115_2000000 = Checkpoint()
    let result115_2000000 = kernel115(Float32.fromBits(1120403456u32), Float32.fromBits(1120403456u32), Float32.fromBits(1120403456u32), Float32.fromBits(1120403456u32), 2000000, checkpoint115_2000000)
    println("ml-frameworks/14,alt1" + ",2000000,0,32," + checkpoint115_2000000.status() + "," + result115_2000000.toBits().toString())
    let checkpoint116_8 = Checkpoint()
    let result116_8 = kernel116(Float32.fromBits(0u32), Float32.fromBits(1140459110u32), 8, checkpoint116_8)
    println("ml-frameworks/15,original" + ",8,0,32," + checkpoint116_8.status() + "," + result116_8.toBits().toString())
    let checkpoint116_2000000 = Checkpoint()
    let result116_2000000 = kernel116(Float32.fromBits(0u32), Float32.fromBits(1140459110u32), 2000000, checkpoint116_2000000)
    println("ml-frameworks/15,original" + ",2000000,0,32," + checkpoint116_2000000.status() + "," + result116_2000000.toBits().toString())
    let checkpoint117_8 = Checkpoint()
    let result117_8 = kernel117(Float32.fromBits(0u32), Float32.fromBits(1140459110u32), 8, checkpoint117_8)
    println("ml-frameworks/15,alt1" + ",8,0,32," + checkpoint117_8.status() + "," + result117_8.toBits().toString())
    let checkpoint117_2000000 = Checkpoint()
    let result117_2000000 = kernel117(Float32.fromBits(0u32), Float32.fromBits(1140459110u32), 2000000, checkpoint117_2000000)
    println("ml-frameworks/15,alt1" + ",2000000,0,32," + checkpoint117_2000000.status() + "," + result117_2000000.toBits().toString())
    let checkpoint118_8 = Checkpoint()
    let result118_8 = kernel118(Float32.fromBits(1073741824u32), Float32.fromBits(1073741824u32), Float32.fromBits(1073741824u32), 8, checkpoint118_8)
    println("ml-frameworks/16,original" + ",8,0,32," + checkpoint118_8.status() + "," + result118_8.toBits().toString())
    let checkpoint118_2000000 = Checkpoint()
    let result118_2000000 = kernel118(Float32.fromBits(1073741824u32), Float32.fromBits(1073741824u32), Float32.fromBits(1073741824u32), 2000000, checkpoint118_2000000)
    println("ml-frameworks/16,original" + ",2000000,0,32," + checkpoint118_2000000.status() + "," + result118_2000000.toBits().toString())
    let checkpoint119_8 = Checkpoint()
    let result119_8 = kernel119(Float32.fromBits(1073741824u32), Float32.fromBits(1073741824u32), Float32.fromBits(1073741824u32), 8, checkpoint119_8)
    println("ml-frameworks/16,alt1" + ",8,0,32," + checkpoint119_8.status() + "," + result119_8.toBits().toString())
    let checkpoint119_2000000 = Checkpoint()
    let result119_2000000 = kernel119(Float32.fromBits(1073741824u32), Float32.fromBits(1073741824u32), Float32.fromBits(1073741824u32), 2000000, checkpoint119_2000000)
    println("ml-frameworks/16,alt1" + ",2000000,0,32," + checkpoint119_2000000.status() + "," + result119_2000000.toBits().toString())
    let checkpoint120_8 = Checkpoint()
    let result120_8 = kernel120(Float32.fromBits(3288858624u32), Float32.fromBits(3288858624u32), Float32.fromBits(3288858624u32), 8, checkpoint120_8)
    println("ml-frameworks/17,original" + ",8,0,32," + checkpoint120_8.status() + "," + result120_8.toBits().toString())
    let checkpoint120_2000000 = Checkpoint()
    let result120_2000000 = kernel120(Float32.fromBits(3288858624u32), Float32.fromBits(3288858624u32), Float32.fromBits(3288858624u32), 2000000, checkpoint120_2000000)
    println("ml-frameworks/17,original" + ",2000000,0,32," + checkpoint120_2000000.status() + "," + result120_2000000.toBits().toString())
    let checkpoint121_8 = Checkpoint()
    let result121_8 = kernel121(Float32.fromBits(3288858624u32), Float32.fromBits(3288858624u32), Float32.fromBits(3288858624u32), 8, checkpoint121_8)
    println("ml-frameworks/17,alt1" + ",8,0,32," + checkpoint121_8.status() + "," + result121_8.toBits().toString())
    let checkpoint121_2000000 = Checkpoint()
    let result121_2000000 = kernel121(Float32.fromBits(3288858624u32), Float32.fromBits(3288858624u32), Float32.fromBits(3288858624u32), 2000000, checkpoint121_2000000)
    println("ml-frameworks/17,alt1" + ",2000000,0,32," + checkpoint121_2000000.status() + "," + result121_2000000.toBits().toString())
    let checkpoint122_8 = Checkpoint()
    let result122_8 = kernel122(10i64, 8, checkpoint122_8)
    println("precimonious/1,original" + ",8,0,80," + checkpoint122_8.status() + "," + result122_8.head.toBits().toString() + ":" + result122_8.tail.toBits().toString())
    let checkpoint122_2000000 = Checkpoint()
    let result122_2000000 = kernel122(10i64, 2000000, checkpoint122_2000000)
    println("precimonious/1,original" + ",2000000,0,80," + checkpoint122_2000000.status() + "," + result122_2000000.head.toBits().toString() + ":" + result122_2000000.tail.toBits().toString())
    let checkpoint123_8 = Checkpoint()
    let result123_8 = kernel123(Float64.fromBits(4621819117588971520u64), 8, checkpoint123_8)
    println("precimonious/2,original" + ",8,0,80," + checkpoint123_8.status() + "," + result123_8.head.toBits().toString() + ":" + result123_8.tail.toBits().toString())
    let checkpoint123_2000000 = Checkpoint()
    let result123_2000000 = kernel123(Float64.fromBits(4621819117588971520u64), 2000000, checkpoint123_2000000)
    println("precimonious/2,original" + ",2000000,0,80," + checkpoint123_2000000.status() + "," + result123_2000000.head.toBits().toString() + ":" + result123_2000000.tail.toBits().toString())
    let checkpoint124_8 = Checkpoint()
    let result124_8 = kernel124(Float64.fromBits(0u64), Float64.fromBits(4666728670025482240u64), Float64.fromBits(4621819117588971520u64), 8, checkpoint124_8)
    println("rosa/1,original" + ",8,0,64," + checkpoint124_8.status() + "," + result124_8.toBits().toString())
    let checkpoint124_2000000 = Checkpoint()
    let result124_2000000 = kernel124(Float64.fromBits(0u64), Float64.fromBits(4666728670025482240u64), Float64.fromBits(4621819117588971520u64), 2000000, checkpoint124_2000000)
    println("rosa/1,original" + ",2000000,0,64," + checkpoint124_2000000.status() + "," + result124_2000000.toBits().toString())
    let checkpoint125_8 = Checkpoint()
    let result125_8 = kernel125(Float64.fromBits(0u64), Float64.fromBits(4668101685170667520u64), Float64.fromBits(4621819117588971520u64), 8, checkpoint125_8)
    println("rosa/2,original" + ",8,0,64," + checkpoint125_8.status() + "," + result125_8.toBits().toString())
    let checkpoint125_2000000 = Checkpoint()
    let result125_2000000 = kernel125(Float64.fromBits(0u64), Float64.fromBits(4668101685170667520u64), Float64.fromBits(4621819117588971520u64), 2000000, checkpoint125_2000000)
    println("rosa/2,original" + ",2000000,0,64," + checkpoint125_2000000.status() + "," + result125_2000000.toBits().toString())
    let checkpoint126_8 = Checkpoint()
    let result126_8 = kernel126(Float64.fromBits(4631530004285489152u64), Float64.fromBits(4666893596769648640u64), Float64.fromBits(13845191154443747328u64), 8, checkpoint126_8)
    println("rosa/3,original" + ",8,0,64," + checkpoint126_8.status() + "," + result126_8.toBits().toString())
    let checkpoint126_2000000 = Checkpoint()
    let result126_2000000 = kernel126(Float64.fromBits(4631530004285489152u64), Float64.fromBits(4666893596769648640u64), Float64.fromBits(13845191154443747328u64), 2000000, checkpoint126_2000000)
    println("rosa/3,original" + ",2000000,0,64," + checkpoint126_2000000.status() + "," + result126_2000000.toBits().toString())
    let checkpoint127_8 = Checkpoint()
    let result127_8 = kernel127(Float64.fromBits(0u64), Float64.fromBits(0u64), Float64.fromBits(0u64), 8, checkpoint127_8)
    println("rosa/4,original" + ",8,0,64," + checkpoint127_8.status() + "," + result127_8.toBits().toString())
    let checkpoint127_2000000 = Checkpoint()
    let result127_2000000 = kernel127(Float64.fromBits(0u64), Float64.fromBits(0u64), Float64.fromBits(0u64), 2000000, checkpoint127_2000000)
    println("rosa/4,original" + ",2000000,0,64," + checkpoint127_2000000.status() + "," + result127_2000000.toBits().toString())
    let checkpoint128_8 = Checkpoint()
    let result128_8 = kernel128(Float64.fromBits(0u64), Float64.fromBits(0u64), Float64.fromBits(0u64), 8, checkpoint128_8)
    println("rosa/5,original" + ",8,0,64," + checkpoint128_8.status() + "," + result128_8.toBits().toString())
    let checkpoint128_2000000 = Checkpoint()
    let result128_2000000 = kernel128(Float64.fromBits(0u64), Float64.fromBits(0u64), Float64.fromBits(0u64), 2000000, checkpoint128_2000000)
    println("rosa/5,original" + ",2000000,0,64," + checkpoint128_2000000.status() + "," + result128_2000000.toBits().toString())
    let checkpoint129_8 = Checkpoint()
    let result129_8 = kernel129(Float64.fromBits(0u64), Float64.fromBits(13843502304583483392u64), 8, checkpoint129_8)
    println("rosa/6,original" + ",8,0,64," + checkpoint129_8.status() + "," + result129_8.toBits().toString())
    let checkpoint129_2000000 = Checkpoint()
    let result129_2000000 = kernel129(Float64.fromBits(0u64), Float64.fromBits(13843502304583483392u64), 2000000, checkpoint129_2000000)
    println("rosa/6,original" + ",2000000,0,64," + checkpoint129_2000000.status() + "," + result129_2000000.toBits().toString())
    let checkpoint130_8 = Checkpoint()
    let result130_8 = kernel130(Float64.fromBits(13835958775207637811u64), Float64.fromBits(4604029899060858061u64), Float64.fromBits(4618216237887075123u64), 8, checkpoint130_8)
    println("rosa/7,original" + ",8,0,64," + checkpoint130_8.status() + "," + result130_8.toBits().toString())
    let checkpoint130_2000000 = Checkpoint()
    let result130_2000000 = kernel130(Float64.fromBits(13835958775207637811u64), Float64.fromBits(4604029899060858061u64), Float64.fromBits(4618216237887075123u64), 2000000, checkpoint130_2000000)
    println("rosa/7,original" + ",2000000,0,64," + checkpoint130_2000000.status() + "," + result130_2000000.toBits().toString())
    let checkpoint131_8 = Checkpoint()
    let result131_8 = kernel131(Float64.fromBits(13835958775207637811u64), Float64.fromBits(4604029899060858061u64), Float64.fromBits(4618216237887075123u64), 8, checkpoint131_8)
    println("rosa/8,original" + ",8,0,64," + checkpoint131_8.status() + "," + result131_8.toBits().toString())
    let checkpoint131_2000000 = Checkpoint()
    let result131_2000000 = kernel131(Float64.fromBits(13835958775207637811u64), Float64.fromBits(4604029899060858061u64), Float64.fromBits(4618216237887075123u64), 2000000, checkpoint131_2000000)
    println("rosa/8,original" + ",2000000,0,64," + checkpoint131_2000000.status() + "," + result131_2000000.toBits().toString())
    let checkpoint132_8 = Checkpoint()
    let result132_8 = kernel132(Float64.fromBits(13835958775207637811u64), Float64.fromBits(4604029899060858061u64), Float64.fromBits(4618216237887075123u64), 8, checkpoint132_8)
    println("rosa/9,original" + ",8,0,64," + checkpoint132_8.status() + "," + result132_8.toBits().toString())
    let checkpoint132_2000000 = Checkpoint()
    let result132_2000000 = kernel132(Float64.fromBits(13835958775207637811u64), Float64.fromBits(4604029899060858061u64), Float64.fromBits(4618216237887075123u64), 2000000, checkpoint132_2000000)
    println("rosa/9,original" + ",2000000,0,64," + checkpoint132_2000000.status() + "," + result132_2000000.toBits().toString())
    let checkpoint133_8 = Checkpoint()
    let result133_8 = kernel133(Float64.fromBits(4596373779694328218u64), 8, checkpoint133_8)
    println("rosa/10,original" + ",8,0,64," + checkpoint133_8.status() + "," + result133_8.toBits().toString())
    let checkpoint133_2000000 = Checkpoint()
    let result133_2000000 = kernel133(Float64.fromBits(4596373779694328218u64), 2000000, checkpoint133_2000000)
    println("rosa/10,original" + ",2000000,0,64," + checkpoint133_2000000.status() + "," + result133_2000000.toBits().toString())
    let checkpoint134_8 = Checkpoint()
    let result134_8 = kernel134(Float64.fromBits(4596373779694328218u64), 8, checkpoint134_8)
    println("rosa/11,original" + ",8,0,64," + checkpoint134_8.status() + "," + result134_8.toBits().toString())
    let checkpoint134_2000000 = Checkpoint()
    let result134_2000000 = kernel134(Float64.fromBits(4596373779694328218u64), 2000000, checkpoint134_2000000)
    println("rosa/11,original" + ",2000000,0,64," + checkpoint134_2000000.status() + "," + result134_2000000.toBits().toString())
    let checkpoint135_8 = Checkpoint()
    let result135_8 = kernel135(Float64.fromBits(4599075939470750515u64), 8, checkpoint135_8)
    println("rosa/12,original" + ",8,0,64," + checkpoint135_8.status() + "," + result135_8.toBits().toString())
    let checkpoint135_2000000 = Checkpoint()
    let result135_2000000 = kernel135(Float64.fromBits(4599075939470750515u64), 2000000, checkpoint135_2000000)
    println("rosa/12,original" + ",2000000,0,64," + checkpoint135_2000000.status() + "," + result135_2000000.toBits().toString())
    let checkpoint136_8 = Checkpoint()
    let result136_8 = kernel136(Float64.fromBits(0u64), 8, checkpoint136_8)
    println("rosa/13,original" + ",8,0,64," + checkpoint136_8.status() + "," + result136_8.toBits().toString())
    let checkpoint136_2000000 = Checkpoint()
    let result136_2000000 = kernel136(Float64.fromBits(0u64), 2000000, checkpoint136_2000000)
    println("rosa/13,original" + ",2000000,0,64," + checkpoint136_2000000.status() + "," + result136_2000000.toBits().toString())
    let checkpoint137_8 = Checkpoint()
    let result137_8 = kernel137(Float64.fromBits(4602678819172646912u64), 8, checkpoint137_8)
    println("rosa/14,original" + ",8,0,64," + checkpoint137_8.status() + "," + result137_8.toBits().toString())
    let checkpoint137_2000000 = Checkpoint()
    let result137_2000000 = kernel137(Float64.fromBits(4602678819172646912u64), 2000000, checkpoint137_2000000)
    println("rosa/14,original" + ",2000000,0,64," + checkpoint137_2000000.status() + "," + result137_2000000.toBits().toString())
    let checkpoint138_8 = Checkpoint()
    let result138_8 = kernel138(Float64.fromBits(0u64), 8, checkpoint138_8)
    println("rosa/15,original" + ",8,0,64," + checkpoint138_8.status() + "," + result138_8.toBits().toString())
    let checkpoint138_2000000 = Checkpoint()
    let result138_2000000 = kernel138(Float64.fromBits(0u64), 2000000, checkpoint138_2000000)
    println("rosa/15,original" + ",2000000,0,64," + checkpoint138_2000000.status() + "," + result138_2000000.toBits().toString())
    let checkpoint139_8 = Checkpoint()
    let result139_8 = kernel139(Float64.fromBits(4607182418800017408u64), 8, checkpoint139_8)
    println("rosa/16,original" + ",8,0,64," + checkpoint139_8.status() + "," + result139_8.toBits().toString())
    let checkpoint139_2000000 = Checkpoint()
    let result139_2000000 = kernel139(Float64.fromBits(4607182418800017408u64), 2000000, checkpoint139_2000000)
    println("rosa/16,original" + ",2000000,0,64," + checkpoint139_2000000.status() + "," + result139_2000000.toBits().toString())
    let checkpoint140_8 = Checkpoint()
    let result140_8 = kernel140(Float64.fromBits(4617315517961601024u64), 8, checkpoint140_8)
    println("rosa/17,original" + ",8,0,64," + checkpoint140_8.status() + "," + result140_8.toBits().toString())
    let checkpoint140_2000000 = Checkpoint()
    let result140_2000000 = kernel140(Float64.fromBits(4617315517961601024u64), 2000000, checkpoint140_2000000)
    println("rosa/17,original" + ",2000000,0,64," + checkpoint140_2000000.status() + "," + result140_2000000.toBits().toString())
    let checkpoint141_8 = Checkpoint()
    let result141_8 = kernel141(Float64.fromBits(4617315517961601024u64), 8, checkpoint141_8)
    println("rosa/18,original" + ",8,0,64," + checkpoint141_8.status() + "," + result141_8.toBits().toString())
    let checkpoint141_2000000 = Checkpoint()
    let result141_2000000 = kernel141(Float64.fromBits(4617315517961601024u64), 2000000, checkpoint141_2000000)
    println("rosa/18,original" + ",2000000,0,64," + checkpoint141_2000000.status() + "," + result141_2000000.toBits().toString())
    let checkpoint142_8 = Checkpoint()
    let result142_8 = kernel142(Float64.fromBits(4617315517961601024u64), 8, checkpoint142_8)
    println("rosa/19,original" + ",8,0,64," + checkpoint142_8.status() + "," + result142_8.toBits().toString())
    let checkpoint142_2000000 = Checkpoint()
    let result142_2000000 = kernel142(Float64.fromBits(4617315517961601024u64), 2000000, checkpoint142_2000000)
    println("rosa/19,original" + ",2000000,0,64," + checkpoint142_2000000.status() + "," + result142_2000000.toBits().toString())
    let checkpoint143_8 = Checkpoint()
    let result143_8 = kernel143(Float64.fromBits(4621256167635550208u64), Float64.fromBits(4617090337980232499u64), Float64.fromBits(4617090337980232499u64), 8, checkpoint143_8)
    println("rosa/20,original" + ",8,0,64," + checkpoint143_8.status() + "," + result143_8.toBits().toString())
    let checkpoint143_2000000 = Checkpoint()
    let result143_2000000 = kernel143(Float64.fromBits(4621256167635550208u64), Float64.fromBits(4617090337980232499u64), Float64.fromBits(4617090337980232499u64), 2000000, checkpoint143_2000000)
    println("rosa/20,original" + ",2000000,0,64," + checkpoint143_2000000.status() + "," + result143_2000000.toBits().toString())
    let checkpoint144_8 = Checkpoint()
    let result144_8 = kernel144(Float64.fromBits(4617315517961601024u64), Float64.fromBits(4617315517961601024u64), Float64.fromBits(4617315517961601024u64), 8, checkpoint144_8)
    println("rosa/21,original" + ",8,0,64," + checkpoint144_8.status() + "," + result144_8.toBits().toString())
    let checkpoint144_2000000 = Checkpoint()
    let result144_2000000 = kernel144(Float64.fromBits(4617315517961601024u64), Float64.fromBits(4617315517961601024u64), Float64.fromBits(4617315517961601024u64), 2000000, checkpoint144_2000000)
    println("rosa/21,original" + ",2000000,0,64," + checkpoint144_2000000.status() + "," + result144_2000000.toBits().toString())
    let checkpoint145_8 = Checkpoint()
    let result145_8 = kernel145(Float64.fromBits(4617315517961601024u64), Float64.fromBits(4617315517961601024u64), Float64.fromBits(4617315517961601024u64), 8, checkpoint145_8)
    println("rosa/22,original" + ",8,0,64," + checkpoint145_8.status() + "," + result145_8.toBits().toString())
    let checkpoint145_2000000 = Checkpoint()
    let result145_2000000 = kernel145(Float64.fromBits(4617315517961601024u64), Float64.fromBits(4617315517961601024u64), Float64.fromBits(4617315517961601024u64), 2000000, checkpoint145_2000000)
    println("rosa/22,original" + ",2000000,0,64," + checkpoint145_2000000.status() + "," + result145_2000000.toBits().toString())
    let checkpoint146_8 = Checkpoint()
    let result146_8 = kernel146(Float64.fromBits(4617315517961601024u64), Float64.fromBits(4617315517961601024u64), Float64.fromBits(4617315517961601024u64), 8, checkpoint146_8)
    println("rosa/23,original" + ",8,0,64," + checkpoint146_8.status() + "," + result146_8.toBits().toString())
    let checkpoint146_2000000 = Checkpoint()
    let result146_2000000 = kernel146(Float64.fromBits(4617315517961601024u64), Float64.fromBits(4617315517961601024u64), Float64.fromBits(4617315517961601024u64), 2000000, checkpoint146_2000000)
    println("rosa/23,original" + ",2000000,0,64," + checkpoint146_2000000.status() + "," + result146_2000000.toBits().toString())
    let checkpoint147_8 = Checkpoint()
    let result147_8 = kernel147(Float64.fromBits(4617315517961601024u64), Float64.fromBits(4617315517961601024u64), Float64.fromBits(4617315517961601024u64), 8, checkpoint147_8)
    println("rosa/24,original" + ",8,0,64," + checkpoint147_8.status() + "," + result147_8.toBits().toString())
    let checkpoint147_2000000 = Checkpoint()
    let result147_2000000 = kernel147(Float64.fromBits(4617315517961601024u64), Float64.fromBits(4617315517961601024u64), Float64.fromBits(4617315517961601024u64), 2000000, checkpoint147_2000000)
    println("rosa/24,original" + ",2000000,0,64," + checkpoint147_2000000.status() + "," + result147_2000000.toBits().toString())
    let checkpoint148_8 = Checkpoint()
    let result148_8 = kernel148(Float64.fromBits(4617315517961601024u64), Float64.fromBits(4617315517961601024u64), Float64.fromBits(4617315517961601024u64), 8, checkpoint148_8)
    println("rosa/25,original" + ",8,0,64," + checkpoint148_8.status() + "," + result148_8.toBits().toString())
    let checkpoint148_2000000 = Checkpoint()
    let result148_2000000 = kernel148(Float64.fromBits(4617315517961601024u64), Float64.fromBits(4617315517961601024u64), Float64.fromBits(4617315517961601024u64), 2000000, checkpoint148_2000000)
    println("rosa/25,original" + ",2000000,0,64," + checkpoint148_2000000.status() + "," + result148_2000000.toBits().toString())
    let checkpoint149_8 = Checkpoint()
    let result149_8 = kernel149(Float64.fromBits(4617315517961601024u64), Float64.fromBits(4617315517961601024u64), Float64.fromBits(4617315517961601024u64), 8, checkpoint149_8)
    println("rosa/26,original" + ",8,0,64," + checkpoint149_8.status() + "," + result149_8.toBits().toString())
    let checkpoint149_2000000 = Checkpoint()
    let result149_2000000 = kernel149(Float64.fromBits(4617315517961601024u64), Float64.fromBits(4617315517961601024u64), Float64.fromBits(4617315517961601024u64), 2000000, checkpoint149_2000000)
    println("rosa/26,original" + ",2000000,0,64," + checkpoint149_2000000.status() + "," + result149_2000000.toBits().toString())
    let checkpoint150_8 = Checkpoint()
    let result150_8 = kernel150(Float64.fromBits(4617315517961601024u64), Float64.fromBits(4617315517961601024u64), Float64.fromBits(4617315517961601024u64), 8, checkpoint150_8)
    println("rosa/27,original" + ",8,0,64," + checkpoint150_8.status() + "," + result150_8.toBits().toString())
    let checkpoint150_2000000 = Checkpoint()
    let result150_2000000 = kernel150(Float64.fromBits(4617315517961601024u64), Float64.fromBits(4617315517961601024u64), Float64.fromBits(4617315517961601024u64), 2000000, checkpoint150_2000000)
    println("rosa/27,original" + ",2000000,0,64," + checkpoint150_2000000.status() + "," + result150_2000000.toBits().toString())
    let checkpoint151_8 = Checkpoint()
    let result151_8 = kernel151(Float64.fromBits(4617315517961601024u64), Float64.fromBits(4617315517961601024u64), Float64.fromBits(4617315517961601024u64), 8, checkpoint151_8)
    println("rosa/28,original" + ",8,0,64," + checkpoint151_8.status() + "," + result151_8.toBits().toString())
    let checkpoint151_2000000 = Checkpoint()
    let result151_2000000 = kernel151(Float64.fromBits(4617315517961601024u64), Float64.fromBits(4617315517961601024u64), Float64.fromBits(4617315517961601024u64), 2000000, checkpoint151_2000000)
    println("rosa/28,original" + ",2000000,0,64," + checkpoint151_2000000.status() + "," + result151_2000000.toBits().toString())
    let checkpoint152_8 = Checkpoint()
    let result152_8 = kernel152(Float64.fromBits(4617315517961601024u64), Float64.fromBits(4617315517961601024u64), Float64.fromBits(4617315517961601024u64), 8, checkpoint152_8)
    println("rosa/29,original" + ",8,0,64," + checkpoint152_8.status() + "," + result152_8.toBits().toString())
    let checkpoint152_2000000 = Checkpoint()
    let result152_2000000 = kernel152(Float64.fromBits(4617315517961601024u64), Float64.fromBits(4617315517961601024u64), Float64.fromBits(4617315517961601024u64), 2000000, checkpoint152_2000000)
    println("rosa/29,original" + ",2000000,0,64," + checkpoint152_2000000.status() + "," + result152_2000000.toBits().toString())
    let checkpoint153_8 = Checkpoint()
    let result153_8 = kernel153(Float64.fromBits(4617315517961601024u64), Float64.fromBits(4617315517961601024u64), Float64.fromBits(4617315517961601024u64), 8, checkpoint153_8)
    println("rosa/30,original" + ",8,0,64," + checkpoint153_8.status() + "," + result153_8.toBits().toString())
    let checkpoint153_2000000 = Checkpoint()
    let result153_2000000 = kernel153(Float64.fromBits(4617315517961601024u64), Float64.fromBits(4617315517961601024u64), Float64.fromBits(4617315517961601024u64), 2000000, checkpoint153_2000000)
    println("rosa/30,original" + ",2000000,0,64," + checkpoint153_2000000.status() + "," + result153_2000000.toBits().toString())
    let checkpoint154_8 = Checkpoint()
    let result154_8 = kernel154(Float64.fromBits(4617315517961601024u64), Float64.fromBits(4617315517961601024u64), Float64.fromBits(4617315517961601024u64), 8, checkpoint154_8)
    println("rosa/31,original" + ",8,0,64," + checkpoint154_8.status() + "," + result154_8.toBits().toString())
    let checkpoint154_2000000 = Checkpoint()
    let result154_2000000 = kernel154(Float64.fromBits(4617315517961601024u64), Float64.fromBits(4617315517961601024u64), Float64.fromBits(4617315517961601024u64), 2000000, checkpoint154_2000000)
    println("rosa/31,original" + ",2000000,0,64," + checkpoint154_2000000.status() + "," + result154_2000000.toBits().toString())
    let checkpoint155_8 = Checkpoint()
    let result155_8 = kernel155(Float64.fromBits(4617315517961601024u64), Float64.fromBits(4617315517961601024u64), Float64.fromBits(4617315517961601024u64), 8, checkpoint155_8)
    println("rosa/32,original" + ",8,0,64," + checkpoint155_8.status() + "," + result155_8.toBits().toString())
    let checkpoint155_2000000 = Checkpoint()
    let result155_2000000 = kernel155(Float64.fromBits(4617315517961601024u64), Float64.fromBits(4617315517961601024u64), Float64.fromBits(4617315517961601024u64), 2000000, checkpoint155_2000000)
    println("rosa/32,original" + ",2000000,0,64," + checkpoint155_2000000.status() + "," + result155_2000000.toBits().toString())
    let checkpoint156_8 = Checkpoint()
    let result156_8 = kernel156(Float64.fromBits(4602678819172646912u64), 8, checkpoint156_8)
    println("rosa/33,original" + ",8,0,64," + checkpoint156_8.status() + "," + result156_8.toBits().toString())
    let checkpoint156_2000000 = Checkpoint()
    let result156_2000000 = kernel156(Float64.fromBits(4602678819172646912u64), 2000000, checkpoint156_2000000)
    println("rosa/33,original" + ",2000000,0,64," + checkpoint156_2000000.status() + "," + result156_2000000.toBits().toString())
    let checkpoint157_8 = Checkpoint()
    let result157_8 = kernel157(Float64.fromBits(4617315517961601024u64), Float64.fromBits(4616189618054758400u64), Float64.fromBits(4620974692658839552u64), 8, checkpoint157_8)
    println("rosa/34,original" + ",8,0,64," + checkpoint157_8.status() + "," + result157_8.toBits().toString())
    let checkpoint157_2000000 = Checkpoint()
    let result157_2000000 = kernel157(Float64.fromBits(4617315517961601024u64), Float64.fromBits(4616189618054758400u64), Float64.fromBits(4620974692658839552u64), 2000000, checkpoint157_2000000)
    println("rosa/34,original" + ",2000000,0,64," + checkpoint157_2000000.status() + "," + result157_2000000.toBits().toString())
    let checkpoint158_8 = Checkpoint()
    let result158_8 = kernel158(Float64.fromBits(13818873244121300992u64), Float64.fromBits(4617808099170844672u64), Float64.fromBits(13812680794633666560u64), Float64.fromBits(4599899253777629184u64), Float64.fromBits(4609381442055569408u64), Float64.fromBits(13809162357424783360u64), 8, checkpoint158_8)
    println("rosa/35,original" + ",8,0,64," + checkpoint158_8.status() + "," + result158_8.toBits().toString())
    let checkpoint158_2000000 = Checkpoint()
    let result158_2000000 = kernel158(Float64.fromBits(13818873244121300992u64), Float64.fromBits(4617808099170844672u64), Float64.fromBits(13812680794633666560u64), Float64.fromBits(4599899253777629184u64), Float64.fromBits(4609381442055569408u64), Float64.fromBits(13809162357424783360u64), 2000000, checkpoint158_2000000)
    println("rosa/35,original" + ",2000000,0,64," + checkpoint158_2000000.status() + "," + result158_2000000.toBits().toString())
    let checkpoint159_8 = Checkpoint()
    let result159_8 = kernel159(Float64.fromBits(0u64), Float64.fromBits(0u64), Float64.fromBits(4652007308841189376u64), 8, checkpoint159_8)
    println("rosa/36,original" + ",8,0,64," + checkpoint159_8.status() + "," + result159_8.toBits().toString())
    let checkpoint159_2000000 = Checkpoint()
    let result159_2000000 = kernel159(Float64.fromBits(0u64), Float64.fromBits(0u64), Float64.fromBits(4652007308841189376u64), 2000000, checkpoint159_2000000)
    println("rosa/36,original" + ",2000000,0,64," + checkpoint159_2000000.status() + "," + result159_2000000.toBits().toString())
    let checkpoint160_8 = Checkpoint()
    let result160_8 = kernel160(Float64.fromBits(0u64), 8, checkpoint160_8)
    println("rosa/37,original" + ",8,0,64," + checkpoint160_8.status() + "," + result160_8.toBits().toString())
    let checkpoint160_2000000 = Checkpoint()
    let result160_2000000 = kernel160(Float64.fromBits(0u64), 2000000, checkpoint160_2000000)
    println("rosa/37,original" + ",2000000,0,64," + checkpoint160_2000000.status() + "," + result160_2000000.toBits().toString())
    let checkpoint161_8 = Checkpoint()
    let result161_8 = kernel161(Float64.fromBits(4680070212836392960u64), Float64.fromBits(4674781493187313664u64), 8, checkpoint161_8)
    println("rump/1,original" + ",8,0,64," + checkpoint161_8.status() + "," + result161_8.toBits().toString())
    let checkpoint161_2000000 = Checkpoint()
    let result161_2000000 = kernel161(Float64.fromBits(4680070212836392960u64), Float64.fromBits(4674781493187313664u64), 2000000, checkpoint161_2000000)
    println("rump/1,original" + ",2000000,0,64," + checkpoint161_2000000.status() + "," + result161_2000000.toBits().toString())
    let checkpoint162_8 = Checkpoint()
    let result162_8 = kernel162(Float64.fromBits(4680070212836392960u64), Float64.fromBits(4674781493187313664u64), 8, checkpoint162_8)
    println("rump/2,original" + ",8,0,64," + checkpoint162_8.status() + "," + result162_8.toBits().toString())
    let checkpoint162_2000000 = Checkpoint()
    let result162_2000000 = kernel162(Float64.fromBits(4680070212836392960u64), Float64.fromBits(4674781493187313664u64), 2000000, checkpoint162_2000000)
    println("rump/2,original" + ",2000000,0,64," + checkpoint162_2000000.status() + "," + result162_2000000.toBits().toString())
    let checkpoint163_8 = Checkpoint()
    let result163_8 = kernel163(Float64.fromBits(4680070212836392960u64), Float64.fromBits(4674781493187313664u64), 8, checkpoint163_8)
    println("rump/3,original" + ",8,0,64," + checkpoint163_8.status() + "," + result163_8.toBits().toString())
    let checkpoint163_2000000 = Checkpoint()
    let result163_2000000 = kernel163(Float64.fromBits(4680070212836392960u64), Float64.fromBits(4674781493187313664u64), 2000000, checkpoint163_2000000)
    println("rump/3,original" + ",2000000,0,64," + checkpoint163_2000000.status() + "," + result163_2000000.toBits().toString())
    let checkpoint164_8 = Checkpoint()
    let result164_8 = kernel164(Float32.fromBits(1033951612u32), Float32.fromBits(1029125118u32), 8, checkpoint164_8)
    println("salsa/1,original" + ",8,0,32," + checkpoint164_8.status() + "," + result164_8.toBits().toString())
    let checkpoint164_2000000 = Checkpoint()
    let result164_2000000 = kernel164(Float32.fromBits(1033951612u32), Float32.fromBits(1029125118u32), 2000000, checkpoint164_2000000)
    println("salsa/1,original" + ",2000000,0,32," + checkpoint164_2000000.status() + "," + result164_2000000.toBits().toString())
    let checkpoint165_8 = Checkpoint()
    let result165_8 = kernel165(Float64.fromBits(13840687554816376832u64), Float64.fromBits(4621510283244524588u64), Float64.fromBits(4604390727463002985u64), Float64.fromBits(4613589689989877413u64), Float64.fromBits(0u64), 8, checkpoint165_8)
    println("salsa/2,original" + ",8,0,64," + checkpoint165_8.status() + "," + result165_8.toBits().toString())
    let checkpoint165_2000000 = Checkpoint()
    let result165_2000000 = kernel165(Float64.fromBits(13840687554816376832u64), Float64.fromBits(4621510283244524588u64), Float64.fromBits(4604390727463002985u64), Float64.fromBits(4613589689989877413u64), Float64.fromBits(0u64), 2000000, checkpoint165_2000000)
    println("salsa/2,original" + ",2000000,0,64," + checkpoint165_2000000.status() + "," + result165_2000000.toBits().toString())
    let checkpoint166_8 = Checkpoint()
    let result166_8 = kernel166(Float32.fromBits(981668463u32), Float32.fromBits(1111752704u32), Float32.fromBits(1112276992u32), 8, checkpoint166_8)
    println("salsa/3,original" + ",8,0,32," + checkpoint166_8.status() + "," + result166_8.toBits().toString())
    let checkpoint166_2000000 = Checkpoint()
    let result166_2000000 = kernel166(Float32.fromBits(981668463u32), Float32.fromBits(1111752704u32), Float32.fromBits(1112276992u32), 2000000, checkpoint166_2000000)
    println("salsa/3,original" + ",2000000,0,32," + checkpoint166_2000000.status() + "," + result166_2000000.toBits().toString())
    let checkpoint167_8 = Checkpoint()
    let result167_8 = kernel167(Float32.fromBits(1075838976u32), Float32.fromBits(1084227584u32), 8, checkpoint167_8)
    println("salsa/4,original" + ",8,0,32," + checkpoint167_8.status() + "," + result167_8.toBits().toString())
    let checkpoint167_2000000 = Checkpoint()
    let result167_2000000 = kernel167(Float32.fromBits(1075838976u32), Float32.fromBits(1084227584u32), 2000000, checkpoint167_2000000)
    println("salsa/4,original" + ",2000000,0,32," + checkpoint167_2000000.status() + "," + result167_2000000.toBits().toString())
    let checkpoint168_8 = Checkpoint()
    let result168_8 = kernel168(Float64.fromBits(4610177312552218788u64), 8, checkpoint168_8)
    println("salsa/5,original" + ",8,0,64," + checkpoint168_8.status() + "," + result168_8.toBits().toString())
    let checkpoint168_2000000 = Checkpoint()
    let result168_2000000 = kernel168(Float64.fromBits(4610177312552218788u64), 2000000, checkpoint168_2000000)
    println("salsa/5,original" + ",2000000,0,64," + checkpoint168_2000000.status() + "," + result168_2000000.toBits().toString())
    let checkpoint169_8 = Checkpoint()
    let result169_8 = kernel169(Float32.fromBits(1209170944u32), Float32.fromBits(1124859904u32), 8, checkpoint169_8)
    println("salsa/6,original" + ",8,0,32," + checkpoint169_8.status() + "," + result169_8.toBits().toString())
    let checkpoint169_2000000 = Checkpoint()
    let result169_2000000 = kernel169(Float32.fromBits(1209170944u32), Float32.fromBits(1124859904u32), 2000000, checkpoint169_2000000)
    println("salsa/6,original" + ",2000000,0,32," + checkpoint169_2000000.status() + "," + result169_2000000.toBits().toString())
    let checkpoint170_8 = Checkpoint()
    let result170_8 = kernel170(Float32.fromBits(1058810102u32), Float32.fromBits(1058977874u32), Float32.fromBits(1058652396u32), Float32.fromBits(1058659107u32), Float32.fromBits(1056964608u32), Float32.fromBits(1051372203u32), Float32.fromBits(1048576000u32), Float32.fromBits(1045220557u32), 8, checkpoint170_8)
    println("salsa/7,original" + ",8,0,32," + checkpoint170_8.status() + "," + result170_8.toBits().toString())
    let checkpoint170_2000000 = Checkpoint()
    let result170_2000000 = kernel170(Float32.fromBits(1058810102u32), Float32.fromBits(1058977874u32), Float32.fromBits(1058652396u32), Float32.fromBits(1058659107u32), Float32.fromBits(1056964608u32), Float32.fromBits(1051372203u32), Float32.fromBits(1048576000u32), Float32.fromBits(1045220557u32), 2000000, checkpoint170_2000000)
    println("salsa/7,original" + ",2000000,0,32," + checkpoint170_2000000.status() + "," + result170_2000000.toBits().toString())
    let checkpoint171_8 = Checkpoint()
    let result171_8 = kernel171(Float32.fromBits(1074495488u32), 8, checkpoint171_8)
    println("salsa/8,original" + ",8,0,32," + checkpoint171_8.status() + "," + result171_8.toBits().toString())
    let checkpoint171_2000000 = Checkpoint()
    let result171_2000000 = kernel171(Float32.fromBits(1074495488u32), 2000000, checkpoint171_2000000)
    println("salsa/8,original" + ",2000000,0,32," + checkpoint171_2000000.status() + "," + result171_2000000.toBits().toString())
    let checkpoint172_8 = Checkpoint()
    let result172_8 = kernel172(Float32.fromBits(1080557568u32), Float32.fromBits(0u32), Float32.fromBits(0u32), Float32.fromBits(1080557568u32), Float32.fromBits(0u32), Float32.fromBits(1080557568u32), Float32.fromBits(0u32), Float32.fromBits(0u32), Float32.fromBits(0u32), Float32.fromBits(0u32), Float32.fromBits(1080557568u32), Float32.fromBits(0u32), Float32.fromBits(0u32), Float32.fromBits(0u32), Float32.fromBits(0u32), Float32.fromBits(1080557568u32), Float32.fromBits(0u32), Float32.fromBits(0u32), Float32.fromBits(0u32), Float32.fromBits(1065353216u32), 8, checkpoint172_8)
    println("salsa/9,original" + ",8,0,32," + checkpoint172_8.status() + "," + result172_8.toBits().toString())
    let checkpoint172_2000000 = Checkpoint()
    let result172_2000000 = kernel172(Float32.fromBits(1080557568u32), Float32.fromBits(0u32), Float32.fromBits(0u32), Float32.fromBits(1080557568u32), Float32.fromBits(0u32), Float32.fromBits(1080557568u32), Float32.fromBits(0u32), Float32.fromBits(0u32), Float32.fromBits(0u32), Float32.fromBits(0u32), Float32.fromBits(1080557568u32), Float32.fromBits(0u32), Float32.fromBits(0u32), Float32.fromBits(0u32), Float32.fromBits(0u32), Float32.fromBits(1080557568u32), Float32.fromBits(0u32), Float32.fromBits(0u32), Float32.fromBits(0u32), Float32.fromBits(1065353216u32), 2000000, checkpoint172_2000000)
    println("salsa/9,original" + ",2000000,0,32," + checkpoint172_2000000.status() + "," + result172_2000000.toBits().toString())
    let checkpoint173_8 = Checkpoint()
    let result173_8 = kernel173(Float32.fromBits(1015154721u32), Float32.fromBits(0u32), Float32.fromBits(0u32), Float32.fromBits(0u32), Float32.fromBits(999400116u32), Float32.fromBits(0u32), Float32.fromBits(969557384u32), Float32.fromBits(969511515u32), Float32.fromBits(969603572u32), 8, checkpoint173_8)
    println("salsa/10,original" + ",8,0,32," + checkpoint173_8.status() + "," + result173_8.toBits().toString())
    let checkpoint173_2000000 = Checkpoint()
    let result173_2000000 = kernel173(Float32.fromBits(1015154721u32), Float32.fromBits(0u32), Float32.fromBits(0u32), Float32.fromBits(0u32), Float32.fromBits(999400116u32), Float32.fromBits(0u32), Float32.fromBits(969557384u32), Float32.fromBits(969511515u32), Float32.fromBits(969603572u32), 2000000, checkpoint173_2000000)
    println("salsa/10,original" + ",2000000,0,32," + checkpoint173_2000000.status() + "," + result173_2000000.toBits().toString())
}
