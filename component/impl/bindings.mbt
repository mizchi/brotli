// Canonical ABI adapters for wit/world.wit.

///|
/// Re-export cabi_realloc for wasm linking
#export_name("cabi_realloc")
pub fn cabi_realloc(
  old_ptr : Int32,
  old_size : Int32,
  align : Int32,
  new_size : Int32,
) -> Int32 {
  @cabi.cabi_realloc(old_ptr, old_size, align, new_size)
}

///|
#export_name("mizchi:brotli/decompress#decompress")
pub fn wasmExportDecompress(data_ptr : Int32, data_len : Int32) -> Int32 {
  let result = decompress(read_input(data_ptr, data_len))
  // Lower result<list<u8>, string> to linear memory
  let retptr = @cabi.cabi_realloc(0, 0, 4, 12)
  match result {
    Ok(list) => {
      @cabi.cabi_write_i32(retptr, 0) // discriminant: Ok
      write_list(retptr + 4, list)
    }
    Err(msg) => {
      @cabi.cabi_write_i32(retptr, 1) // discriminant: Err
      let (ptr, len) = @cabi.cabi_lower_string(msg)
      @cabi.cabi_write_i32(retptr + 4, ptr)
      @cabi.cabi_write_i32(retptr + 8, len)
    }
  }
  retptr
}

///|
#export_name("cabi_post_mizchi:brotli/decompress#decompress")
pub fn wasmExportDecompressPostReturn(retptr : Int32) -> Unit {
  @cabi.cabi_free(@cabi.cabi_read_i32(retptr + 4))
  @cabi.cabi_free(retptr)
}

///|
#export_name("mizchi:brotli/compress#compress")
pub fn wasmExportCompress(data_ptr : Int32, data_len : Int32) -> Int32 {
  let result = compress(read_input(data_ptr, data_len))
  let retptr = @cabi.cabi_realloc(0, 0, 4, 8)
  write_list(retptr, result)
  retptr
}

///|
#export_name("cabi_post_mizchi:brotli/compress#compress")
pub fn wasmExportCompressPostReturn(retptr : Int32) -> Unit {
  @cabi.cabi_free(@cabi.cabi_read_i32(retptr))
  @cabi.cabi_free(retptr)
}

///|
#export_name("mizchi:brotli/compress#compress-with-quality")
pub fn wasmExportCompressWithQuality(
  data_ptr : Int32,
  data_len : Int32,
  quality : Int32,
) -> Int32 {
  let data = read_input(data_ptr, data_len)
  let result = compress_with_quality(data, quality.reinterpret_as_uint())
  let retptr = @cabi.cabi_realloc(0, 0, 4, 8)
  write_list(retptr, result)
  retptr
}

///|
#export_name("cabi_post_mizchi:brotli/compress#compress-with-quality")
pub fn wasmExportCompressWithQualityPostReturn(retptr : Int32) -> Unit {
  wasmExportCompressPostReturn(retptr)
}

///|
fn read_input(ptr : Int32, len : Int32) -> Array[Byte] {
  let data = Array(capacity=len)
  for i in 0..<len {
    data.push(@cabi.cabi_read_u8(ptr + i))
  }
  if len > 0 {
    @cabi.cabi_free(ptr)
  }
  data
}

///|
fn write_list(retptr : Int32, data : Array[Byte]) -> Unit {
  let len = data.length()
  let ptr = @cabi.cabi_realloc(0, 0, 1, len)
  for i, byte in data {
    @cabi.cabi_write_u8(ptr + i, byte)
  }
  @cabi.cabi_write_i32(retptr, ptr)
  @cabi.cabi_write_i32(retptr + 4, len)
}
