# libfemto Reference

- [Introduction](#introduction)
- [Library Layout & Inclusion](#library-layout--inclusion)
- [ABI & Conventions](#abi--conventions)
  - [Registers](#registers)
  - [Multi-Byte Values](#multi-byte-values)
  - [Comparison Return Values](#comparison-return-values)
- [8-Bit Integer Operations](#8-bit-integer-operations)
  - [`__femto_mul_u8`](#__femto_mul_u8)
  - [`__femto_divmod_u8`](#__femto_divmod_u8)
- [16-Bit Unsigned Integer Operations](#16-bit-unsigned-integer-operations)
  - [`__femto_add_u16`](#__femto_add_u16)
  - [`__femto_sub_u16`](#__femto_sub_u16)
  - [`__femto_mul_u16`](#__femto_mul_u16)
  - [`__femto_divmod_u16`](#__femto_divmod_u16)
  - [`__femto_shl_u16`](#__femto_shl_u16)
  - [`__femto_shr_u16`](#__femto_shr_u16)
  - [`__femto_cmp_u16`](#__femto_cmp_u16)
- [16-Bit Signed Integer Operations](#16-bit-signed-integer-operations)
  - [`__femto_neg_i16`](#__femto_neg_i16)
  - [`__femto_abs_i16`](#__femto_abs_i16)
  - [`__femto_cmp_i16`](#__femto_cmp_i16)
  - [`__femto_sar_i16`](#__femto_sar_i16)
  - [`__femto_mul_i16`](#__femto_mul_i16)
  - [`__femto_divmod_i16`](#__femto_divmod_i16)
- [Memory Operations](#memory-operations)
  - [Generic 16-Bit Address Routines](#generic-16-bit-address-routines)
    - [`__femto_memcpy`](#__femto_memcpy)
    - [`__femto_memmove`](#__femto_memmove)
    - [`__femto_memset`](#__femto_memset)
  - [Stack-Relative (`FP`) Routines](#stack-relative-fp-routines)
    - [`__femto_smemcpy`](#__femto_smemcpy)
    - [`__femto_smemmove`](#__femto_smemmove)
    - [`__femto_smemset`](#__femto_smemset)
- [Appendix A](#appendix-a)

## Introduction

`libfemto` is the standard runtime library for the Femto-8 virtual CPU.

It provides modular assembly routines for multi-byte integer arithmetic, signed operations, and memory manipulation that are not directly available as native Femto-8 instructions.

Each operation lives in its own `.asm` source file with unique internal labels so that any combination of routines can be included into a single program without label collisions.

## Library Layout & Inclusion

Routines are organized by category under `libfemto/`:

```text
libfemto/
├── int/
│   ├── mul_u8.asm
│   ├── divmod_u8.asm
│   ├── add_u16.asm
│   ├── sub_u16.asm
│   ├── mul_u16.asm
│   ├── divmod_u16.asm
│   ├── shl_u16.asm
│   ├── shr_u16.asm
│   ├── cmp_u16.asm
│   ├── neg_i16.asm
│   ├── abs_i16.asm
│   ├── cmp_i16.asm
│   ├── sar_i16.asm
│   ├── mul_i16.asm
│   └── divmod_i16.asm
└── mem/
    ├── memcpy.asm
    ├── memmove.asm
    ├── memset.asm
    ├── smemcpy.asm
    ├── smemmove.asm
    └── smemset.asm
```

Include only the routines required by your program using the `.include` directive:

```asm
.include "libfemto/int/mul_u16.asm"
.include "libfemto/mem/memset.asm"
```

> Paths are resolved relative to the working directory from which the assembler is invoked.

## ABI & Conventions

All `libfemto` routines adhere to the official Femto-8 calling convention.

### Registers

- **Caller-saved (`R0`–`R5`):** Used for arguments, return values, and scratch work. Any routine may freely clobber these registers as documented in its signature.
- **Callee-saved (`R6`–`R10`):** Guaranteed to be preserved across every `libfemto` call. Routines that use them save and restore them on the stack.

### Multi-Byte Values

All multi-byte integers and 16-bit memory addresses are passed and returned in **little-endian register order**:

Width | Register Layout
------|----------------
`u16` / `i16` | Lower register = low byte (`lo`), higher register = high byte (`hi`)
`u32` / `i32` | `R0` = byte 0 (LSB), `R1` = byte 1, `R2` = byte 2, `R3` = byte 3 (MSB)

For example, a 16-bit value `0x1234` passed as the first argument occupies `R0 = 0x34` and `R1 = 0x12`.

### Comparison Return Values

All comparison routines return a single 8-bit status code in `R0`:

Value  | Meaning
-------|--------
`0x00` | `a == b`
`0x01` | `a > b`
`0xFF` | `a < b`

---

## 8-Bit Integer Operations

### `__femto_mul_u8`

- **File:** `libfemto/int/mul_u8.asm`
- **Description:** Computes the full 16-bit unsigned product of two 8-bit integers ($R0 \times R1$).

Register | Direction | Description
---------|-----------|------------
`R0`     | In        | Multiplier (`u8`)
`R1`     | In        | Multiplicand (`u8`)
`R0`     | Out       | Product low byte
`R1`     | Out       | Product high byte

- **Clobbers:** `R0`, `R1`, `R2`, `R3`, `R4`, `R5`

Example:

```asm
MOVI R0, 20
MOVI R1, 15
CALL __femto_mul_u8         ; R1:R0 = 300 (0x012C)
```

---

### `__femto_divmod_u8`

- **File:** `libfemto/int/divmod_u8.asm`
- **Description:** Computes the unsigned 8-bit quotient and remainder of $R0 \div R1$.

Register | Direction | Description
---------|-----------|------------
`R0`     | In        | Dividend (`u8`)
`R1`     | In        | Divisor (`u8`)
`R0`     | Out       | Remainder (`u8`)
`R1`     | Out       | Quotient (`u8`)

- **Clobbers:** `R0`, `R1`, `R2`, `R3`, `R4`

> Division by zero produces undefined results.

---

## 16-Bit Unsigned Integer Operations

### `__femto_add_u16`

- **File:** `libfemto/int/add_u16.asm`
- **Description:** Computes the 16-bit sum $a + b$ and returns the carry-out bit.

Register | Direction | Description
---------|-----------|------------
`R0`     | In        | `a` lo
`R1`     | In        | `a` hi
`R2`     | In        | `b` lo
`R3`     | In        | `b` hi
`R0`     | Out       | Sum lo
`R1`     | Out       | Sum hi
`R2`     | Out       | Carry out (`0` or `1`)

- **Clobbers:** `R0`, `R1`, `R2`, `R4`, `R5`

---

### `__femto_sub_u16`

- **File:** `libfemto/int/sub_u16.asm`
- **Description:** Computes the 16-bit difference $a - b$ and returns the borrow-out bit.

Register | Direction | Description
---------|-----------|------------
`R0`     | In        | `a` lo
`R1`     | In        | `a` hi
`R2`     | In        | `b` lo
`R3`     | In        | `b` hi
`R0`     | Out       | Difference lo
`R1`     | Out       | Difference hi
`R2`     | Out       | Borrow out (`1` if $a < b$, `0` otherwise)

- **Clobbers:** `R0`, `R1`, `R2`, `R4`, `R5`

---

### `__femto_mul_u16`

- **File:** `libfemto/int/mul_u16.asm`
- **Description:** Computes the full 32-bit unsigned product of two 16-bit integers.

Register | Direction | Description
---------|-----------|------------
`R0`     | In        | Multiplier lo
`R1`     | In        | Multiplier hi
`R2`     | In        | Multiplicand lo
`R3`     | In        | Multiplicand hi
`R0`     | Out       | Product byte 0 (LSB)
`R1`     | Out       | Product byte 1
`R2`     | Out       | Product byte 2
`R3`     | Out       | Product byte 3 (MSB)

- **Clobbers:** `R0`, `R1`, `R2`, `R3`, `R4`, `R5`

---

### `__femto_divmod_u16`

- **File:** `libfemto/int/divmod_u16.asm`
- **Description:** Computes the unsigned 16-bit quotient and remainder of $a \div b$.

Register | Direction | Description
---------|-----------|------------
`R0`     | In        | Dividend lo
`R1`     | In        | Dividend hi
`R2`     | In        | Divisor lo
`R3`     | In        | Divisor hi
`R0`     | Out       | Remainder lo
`R1`     | Out       | Remainder hi
`R2`     | Out       | Quotient lo
`R3`     | Out       | Quotient hi

- **Clobbers:** `R0`, `R1`, `R2`, `R3`, `R4`, `R5`

> Division by zero produces undefined results.

---

### `__femto_shl_u16`

- **File:** `libfemto/int/shl_u16.asm`
- **Description:** Performs a constant-time logical left shift of a 16-bit value by an 8-bit shift count (`0`–`255`). Shifts $\ge 16$ yield `0x0000`.

Register | Direction | Description
---------|-----------|------------
`R0`     | In        | Value lo
`R1`     | In        | Value hi
`R2`     | In        | Shift amount (`u8`)
`R0`     | Out       | Result lo
`R1`     | Out       | Result hi

- **Clobbers:** `R0`, `R1`, `R2`, `R3`, `R4`

---

### `__femto_shr_u16`

- **File:** `libfemto/int/shr_u16.asm`
- **Description:** Performs a constant-time logical right shift of a 16-bit value by an 8-bit shift count (`0`–`255`). Shifts $\ge 16$ yield `0x0000`.

Register | Direction | Description
---------|-----------|------------
`R0`     | In        | Value lo
`R1`     | In        | Value hi
`R2`     | In        | Shift amount (`u8`)
`R0`     | Out       | Result lo
`R1`     | Out       | Result hi

- **Clobbers:** `R0`, `R1`, `R2`, `R3`, `R4`

---

### `__femto_cmp_u16`

- **File:** `libfemto/int/cmp_u16.asm`
- **Description:** Compares two unsigned 16-bit integers $a$ and $b$.

Register | Direction | Description
---------|-----------|------------
`R0`     | In        | `a` lo
`R1`     | In        | `a` hi
`R2`     | In        | `b` lo
`R3`     | In        | `b` hi
`R0`     | Out       | `0x00` (`a == b`), `0x01` (`a > b`), or `0xFF` (`a < b`)

- **Clobbers:** `R0`

---

## 16-Bit Signed Integer Operations

Signed 16-bit values use two's-complement representation ($-32768$ to $+32767$).

> **Shared operations:** Two's-complement addition, subtraction, left shift, and low-16-bit multiplication are bit-identical to their unsigned counterparts. Use `__femto_add_u16`, `__femto_sub_u16`, `__femto_shl_u16`, and `__femto_mul_u16` (low bytes `R1:R0`) directly.

### `__femto_neg_i16`

- **File:** `libfemto/int/neg_i16.asm`
- **Description:** Computes the two's-complement negation $-x$.

Register | Direction | Description
---------|-----------|------------
`R0`     | In        | Value lo
`R1`     | In        | Value hi
`R0`     | Out       | `-value` lo
`R1`     | Out       | `-value` hi

- **Clobbers:** `R0`, `R1`, `R2`, `R3`

---

### `__femto_abs_i16`

- **File:** `libfemto/int/abs_i16.asm`
- **Description:** Computes the absolute value $|x|$.

Register | Direction | Description
---------|-----------|------------
`R0`     | In        | Value lo
`R1`     | In        | Value hi
`R0`     | Out       | `|value|` lo
`R1`     | Out       | `|value|` hi

- **Clobbers:** `R0`, `R1`, `R2`, `R3`

> Note: Negating `-32768` (`0x8000`) wraps to `0x8000` (`+32768` as `u16`).

---

### `__femto_cmp_i16`

- **File:** `libfemto/int/cmp_i16.asm`
- **Description:** Compares two signed 16-bit integers $a$ and $b$.

Register | Direction | Description
---------|-----------|------------
`R0`     | In        | `a` lo
`R1`     | In        | `a` hi
`R2`     | In        | `b` lo
`R3`     | In        | `b` hi
`R0`     | Out       | `0x00` (`a == b`), `0x01` (`a > b`), or `0xFF` (`a < b`)

- **Clobbers:** `R0`, `R4`, `R5`

---

### `__femto_sar_i16`

- **File:** `libfemto/int/sar_i16.asm`
- **Description:** Performs a constant-time arithmetic right shift of a signed 16-bit value by an 8-bit shift count (`0`–`255`), preserving the sign bit. Shifts $\ge 16$ yield `0x0000` for non-negative values and `0xFFFF` for negative values.

Register | Direction | Description
---------|-----------|------------
`R0`     | In        | Value lo
`R1`     | In        | Value hi
`R2`     | In        | Shift amount (`u8`)
`R0`     | Out       | Result lo
`R1`     | Out       | Result hi

- **Clobbers:** `R0`, `R1`, `R2`, `R3`, `R4`, `R5`

---

### `__femto_mul_i16`

- **File:** `libfemto/int/mul_i16.asm`
- **Description:** Computes the full 32-bit signed product of two `i16` integers.

Register | Direction | Description
---------|-----------|------------
`R0`     | In        | Multiplier lo
`R1`     | In        | Multiplier hi
`R2`     | In        | Multiplicand lo
`R3`     | In        | Multiplicand hi
`R0`     | Out       | Product byte 0 (LSB)
`R1`     | Out       | Product byte 1
`R2`     | Out       | Product byte 2
`R3`     | Out       | Product byte 3 (MSB)

- **Clobbers:** `R0`, `R1`, `R2`, `R3`, `R4`, `R5`

---

### `__femto_divmod_i16`

- **File:** `libfemto/int/divmod_i16.asm`
- **Description:** Computes the signed 16-bit quotient and remainder of $a \div b$ using truncation toward zero. The remainder has the same sign as the dividend $a$.

Register | Direction | Description
---------|-----------|------------
`R0`     | In        | Dividend lo
`R1`     | In        | Dividend hi
`R2`     | In        | Divisor lo
`R3`     | In        | Divisor hi
`R0`     | Out       | Remainder lo
`R1`     | Out       | Remainder hi
`R2`     | Out       | Quotient lo
`R3`     | Out       | Quotient hi

- **Clobbers:** `R0`, `R1`, `R2`, `R3`, `R4`, `R5`

> Division by zero produces undefined results. `-32768 / -1` wraps to `-32768` with remainder `0`.

---

## Memory Operations

### Generic 16-Bit Address Routines

These routines operate on arbitrary 16-bit addresses across the full 64 KiB address space with 16-bit byte counts (`n`).

#### `__femto_memcpy`

- **File:** `libfemto/mem/memcpy.asm`
- **Description:** Copies `n` bytes from `src` to `dst`. Source and destination regions must not overlap.

Register | Direction | Description
---------|-----------|------------
`R0`     | In        | `n` lo (byte count)
`R1`     | In        | `n` hi
`R2`     | In        | `src` lo
`R3`     | In        | `src` hi
`R4`     | In        | `dst` lo
`R5`     | In        | `dst` hi

- **Clobbers:** `R0`, `R1`, `R2`, `R3`, `R4`, `R5`

---

#### `__femto_memmove`

- **File:** `libfemto/mem/memmove.asm`
- **Description:** Copies `n` bytes from `src` to `dst`. Overlapping source and destination regions are handled safely.

Register | Direction | Description
---------|-----------|------------
`R0`     | In        | `n` lo (byte count)
`R1`     | In        | `n` hi
`R2`     | In        | `src` lo
`R3`     | In        | `src` hi
`R4`     | In        | `dst` lo
`R5`     | In        | `dst` hi

- **Clobbers:** `R0`, `R1`, `R2`, `R3`, `R4`, `R5`

---

#### `__femto_memset`

- **File:** `libfemto/mem/memset.asm`
- **Description:** Fills `n` bytes starting at `dst` with the 8-bit value `x`.

Register | Direction | Description
---------|-----------|------------
`R0`     | In        | `n` lo (byte count)
`R1`     | In        | `n` hi
`R2`     | In        | `x` (byte value to set)
`R3`     | In        | `dst` lo
`R4`     | In        | `dst` hi

- **Clobbers:** `R0`, `R1`, `R3`, `R4`, `R5` (preserves `R2`)

---

### Stack-Relative (`FP`) Routines

Lightweight routines operating on 8-bit byte counts and 8-bit offsets relative to the frame pointer (`FP`).

#### `__femto_smemcpy`

- **File:** `libfemto/mem/smemcpy.asm`
- **Description:** Copies `n` bytes from `mem[FP + src]` to `mem[FP + dst]`. Regions must not overlap.

Register | Direction | Description
---------|-----------|------------
`R0`     | In        | `n` (byte count, `u8`)
`R1`     | In        | `src` offset relative to `FP`
`R2`     | In        | `dst` offset relative to `FP`

- **Clobbers:** `R0`, `R1`, `R2`, `R3`

---

#### `__femto_smemmove`

- **File:** `libfemto/mem/smemmove.asm`
- **Description:** Copies `n` bytes from `mem[FP + src]` to `mem[FP + dst]`. Overlapping regions are handled safely.

Register | Direction | Description
---------|-----------|------------
`R0`     | In        | `n` (byte count, `u8`)
`R1`     | In        | `src` offset relative to `FP`
`R2`     | In        | `dst` offset relative to `FP`

- **Clobbers:** `R0`, `R1`, `R2`, `R3`

---

#### `__femto_smemset`

- **File:** `libfemto/mem/smemset.asm`
- **Description:** Fills `n` bytes starting at `mem[FP + dst]` with the 8-bit value `x`.

Register | Direction | Description
---------|-----------|------------
`R0`     | In        | `n` (byte count, `u8`)
`R1`     | In        | `x` (byte value to set)
`R2`     | In        | `dst` offset relative to `FP`

- **Clobbers:** `R0`, `R2`

---

## Appendix A

Quick reference of all routines currently in `libfemto`:

Symbol               | File                         | Inputs                          | Outputs
---------------------|------------------------------|---------------------------------|------------------------
`__femto_mul_u8`     | `libfemto/int/mul_u8.asm`    | `R0: a`, `R1: b`                | `R1:R0` (`u16`)
`__femto_divmod_u8`  | `libfemto/int/divmod_u8.asm` | `R0: a`, `R1: b`                | `R0: rem`, `R1: quot`
`__femto_add_u16`    | `libfemto/int/add_u16.asm`   | `R1:R0: a`, `R3:R2: b`          | `R1:R0: sum`, `R2: carry`
`__femto_sub_u16`    | `libfemto/int/sub_u16.asm`   | `R1:R0: a`, `R3:R2: b`          | `R1:R0: diff`, `R2: borrow`
`__femto_mul_u16`    | `libfemto/int/mul_u16.asm`   | `R1:R0: a`, `R3:R2: b`          | `R3:R2:R1:R0` (`u32`)
`__femto_divmod_u16` | `libfemto/int/divmod_u16.asm`| `R1:R0: a`, `R3:R2: b`          | `R1:R0: rem`, `R3:R2: quot`
`__femto_shl_u16`    | `libfemto/int/shl_u16.asm`   | `R1:R0: val`, `R2: shift`       | `R1:R0` (`u16`)
`__femto_shr_u16`    | `libfemto/int/shr_u16.asm`   | `R1:R0: val`, `R2: shift`       | `R1:R0` (`u16`)
`__femto_cmp_u16`    | `libfemto/int/cmp_u16.asm`   | `R1:R0: a`, `R3:R2: b`          | `R0` (`0x00`/`0x01`/`0xFF`)
`__femto_neg_i16`    | `libfemto/int/neg_i16.asm`   | `R1:R0: val`                    | `R1:R0` (`i16`)
`__femto_abs_i16`    | `libfemto/int/abs_i16.asm`   | `R1:R0: val`                    | `R1:R0` (`i16`)
`__femto_cmp_i16`    | `libfemto/int/cmp_i16.asm`   | `R1:R0: a`, `R3:R2: b`          | `R0` (`0x00`/`0x01`/`0xFF`)
`__femto_sar_i16`    | `libfemto/int/sar_i16.asm`   | `R1:R0: val`, `R2: shift`       | `R1:R0` (`i16`)
`__femto_mul_i16`    | `libfemto/int/mul_i16.asm`   | `R1:R0: a`, `R3:R2: b`          | `R3:R2:R1:R0` (`i32`)
`__femto_divmod_i16` | `libfemto/int/divmod_i16.asm`| `R1:R0: a`, `R3:R2: b`          | `R1:R0: rem`, `R3:R2: quot`
`__femto_memcpy`     | `libfemto/mem/memcpy.asm`    | `R1:R0: n`, `R3:R2: src`, `R5:R4: dst` | —
`__femto_memmove`    | `libfemto/mem/memmove.asm`   | `R1:R0: n`, `R3:R2: src`, `R5:R4: dst` | —
`__femto_memset`     | `libfemto/mem/memset.asm`    | `R1:R0: n`, `R2: x`, `R4:R3: dst` | —
`__femto_smemcpy`    | `libfemto/mem/smemcpy.asm`   | `R0: n`, `R1: src`, `R2: dst`   | —
`__femto_smemmove`   | `libfemto/mem/smemmove.asm`  | `R0: n`, `R1: src`, `R2: dst`   | —
`__femto_smemset`    | `libfemto/mem/smemset.asm`   | `R0: n`, `R1: x`, `R2: dst`     | —