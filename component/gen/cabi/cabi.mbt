// Canonical ABI helpers for the Brotli component.

///|
/// Load byte from linear memory (i32.load8_u)
extern "wasm" fn mem_load8(ptr : Int32) -> Int32 =
  #|(func (param i32) (result i32) (i32.load8_u (local.get 0)))

///|
/// Store byte to linear memory (i32.store8)
extern "wasm" fn mem_store8(ptr : Int32, val : Int32) -> Unit =
  #|(func (param i32 i32) (i32.store8 (local.get 0) (local.get 1)))

///|
/// Load i32 from linear memory (i32.load)
extern "wasm" fn mem_load32(ptr : Int32) -> Int32 =
  #|(func (param i32) (result i32) (i32.load (local.get 0)))

///|
/// Store i32 to linear memory (i32.store)
extern "wasm" fn mem_store32(ptr : Int32, val : Int32) -> Unit =
  #|(func (param i32 i32) (i32.store (local.get 0) (local.get 1)))

///|
/// Load i64 from linear memory (i64.load)
extern "wasm" fn mem_load64(ptr : Int32) -> Int64 =
  #|(func (param i32) (result i64) (i64.load (local.get 0)))

///|
/// Store i64 to linear memory (i64.store)
extern "wasm" fn mem_store64(ptr : Int32, val : Int64) -> Unit =
  #|(func (param i32 i64) (i64.store (local.get 0) (local.get 1)))

///|
/// Load f32 from linear memory (f32.load)
extern "wasm" fn mem_load_f32(ptr : Int32) -> Float =
  #|(func (param i32) (result f32) (f32.load (local.get 0)))

///|
/// Store f32 to linear memory (f32.store)
extern "wasm" fn mem_store_f32(ptr : Int32, val : Float) -> Unit =
  #|(func (param i32 f32) (f32.store (local.get 0) (local.get 1)))

///|
/// Load f64 from linear memory (f64.load)
extern "wasm" fn mem_load_f64(ptr : Int32) -> Double =
  #|(func (param i32) (result f64) (f64.load (local.get 0)))

///|
/// Store f64 to linear memory (f64.store)
extern "wasm" fn mem_store_f64(ptr : Int32, val : Double) -> Unit =
  #|(func (param i32 f64) (f64.store (local.get 0) (local.get 1)))

///|
/// Allocate canonical ABI storage through the MoonBit Wasm allocator.
fn cabi_malloc(size : Int32) -> Int32 {
  cabi_take_bytes(FixedArray::make(size, b'\x00'))
}

///|
#owned(bytes)
extern "wasm" fn cabi_take_bytes(bytes : FixedArray[Byte]) -> Int32 =
  #|(func (param i32) (result i32) local.get 0)

///|
extern "wasm" fn cabi_copy(dst : Int32, src : Int32, size : Int32) -> Unit =
  #|(func (param i32 i32 i32) local.get 0 local.get 1 local.get 2 memory.copy)

///|
extern "wasm" fn cabi_release(ptr : Int32) -> Unit =
  #|(func (param i32) local.get 0 call $moonbit.decref)

///|
pub fn cabi_free(ptr : Int32) -> Unit {
  if ptr != 0 {
    cabi_release(ptr)
  }
}

///|
/// Called by host to allocate memory for passing data
pub fn cabi_realloc(
  old_ptr : Int32,
  old_size : Int32,
  _align : Int32,
  new_size : Int32,
) -> Int32 {
  if new_size == 0 {
    if old_size != 0 {
      cabi_free(old_ptr)
    }
    return 0
  }
  let ptr = cabi_malloc(new_size)
  if old_size != 0 {
    let copied = if old_size < new_size { old_size } else { new_size }
    cabi_copy(ptr, old_ptr, copied)
    cabi_free(old_ptr)
  }
  ptr
}

///|
/// Lift a string from linear memory
pub fn cabi_lift_string(ptr : Int32, len : Int32) -> String {
  let bytes : Array[Byte] = Array(capacity=len)
  for i in 0..<len {
    bytes.push(mem_load8(ptr + i).to_byte())
  }
  @utf8.decode_lossy(Bytes::from_array(bytes[:])[:])
}

///|
/// Lower a string to linear memory, returns (ptr, len)
pub fn cabi_lower_string(s : String) -> (Int32, Int32) {
  let bytes = @utf8.encode(s)
  let len = bytes.length()
  let ptr = cabi_realloc(0, 0, 1, len)
  for i in 0..<len {
    mem_store8(ptr + i, bytes[i].to_int())
  }
  (ptr, len)
}

///|
/// Read i32 from linear memory
pub fn cabi_read_i32(ptr : Int32) -> Int32 {
  mem_load32(ptr)
}

///|
/// Write i32 to linear memory
pub fn cabi_write_i32(ptr : Int32, val : Int32) -> Unit {
  mem_store32(ptr, val)
}

///|
/// Read u8 from linear memory
pub fn cabi_read_u8(ptr : Int32) -> Byte {
  mem_load8(ptr).to_byte()
}

///|
/// Write u8 to linear memory
pub fn cabi_write_u8(ptr : Int32, val : Byte) -> Unit {
  mem_store8(ptr, val.to_int())
}

///|
/// Read i64 from linear memory
pub fn cabi_read_i64(ptr : Int32) -> Int64 {
  mem_load64(ptr)
}

///|
/// Write i64 to linear memory
pub fn cabi_write_i64(ptr : Int32, val : Int64) -> Unit {
  mem_store64(ptr, val)
}

///|
/// Read f32 from linear memory
pub fn cabi_read_f32(ptr : Int32) -> Float {
  mem_load_f32(ptr)
}

///|
/// Write f32 to linear memory
pub fn cabi_write_f32(ptr : Int32, val : Float) -> Unit {
  mem_store_f32(ptr, val)
}

///|
/// Read f64 from linear memory
pub fn cabi_read_f64(ptr : Int32) -> Double {
  mem_load_f64(ptr)
}

///|
/// Write f64 to linear memory
pub fn cabi_write_f64(ptr : Int32, val : Double) -> Unit {
  mem_store_f64(ptr, val)
}

///|
/// Read flags bitmask from linear memory
pub fn cabi_read_flags(ptr : Int32) -> Int32 {
  mem_load32(ptr)
}

///|
/// Write flags bitmask to linear memory
pub fn cabi_write_flags(ptr : Int32, val : Int32) -> Unit {
  mem_store32(ptr, val)
}
